//
//  KineticSandLoadingView.swift
//  Project Dolly
//
//  Metal-rendered kinetic sand particle effect for AI content loading states.
//  Lifecycle:
//    1. Source image distorted through flowing sand particles (loading)
//    2. Particles fade out → blurred background visible
//    3. SwiftUI overlay fades → sharp result image underneath ("unblur")
//

import SwiftUI
import MetalKit
import CoreImage
import CoreImage.CIFilterBuiltins

// MARK: - SwiftUI View

struct KineticSandLoadingView: UIViewRepresentable {
    var isDarkMode: Bool = true
    var sourceImage: UIImage? = nil
    var isFadingOut: Bool = false

    func makeUIView(context: Context) -> MTKView {
        let mtkView = MTKView()
        guard let device = MTLCreateSystemDefaultDevice() else { return mtkView }

        mtkView.device = device
        mtkView.colorPixelFormat = .bgra8Unorm
        mtkView.framebufferOnly = false
        mtkView.isOpaque = true
        mtkView.preferredFramesPerSecond = 60
        mtkView.enableSetNeedsDisplay = false
        mtkView.isPaused = false

        if let renderer = KineticSandRenderer(device: device, view: mtkView, sourceImage: sourceImage) {
            renderer.isDarkMode = isDarkMode
            context.coordinator.renderer = renderer
            mtkView.delegate = renderer
        }

        return mtkView
    }

    func updateUIView(_ mtkView: MTKView, context: Context) {
        context.coordinator.renderer?.isDarkMode = isDarkMode
        if isFadingOut, !context.coordinator.hasStartedFade {
            context.coordinator.renderer?.startFadeOut()
            context.coordinator.hasStartedFade = true
        }
    }

    func makeCoordinator() -> Coordinator { Coordinator() }

    class Coordinator {
        var renderer: KineticSandRenderer?
        var hasStartedFade = false
    }
}

// MARK: - GPU Data Structures

private struct GPUParticle {
    var position: SIMD2<Float>
    var basePosition: SIMD2<Float>
    var random: Float
    var amplitude: Float
    var fadeDelay: Float
    var transitionDelay: Float
}

private struct GPUUniforms {
    var time: Float
    var _pad0: Float
    var resolution: SIMD2<Float>
    var aspectRatio: Float
    var blendFactor: Float
    var particleOpacity: Float
    var useGradient: Float
    var fadeProgress: Float
    var fadeDirection: Float
    var transitionProgress: Float
    var isTransitioning: Float
    var backgroundTransitionProgress: Float
    var gradientSeed: Float
    var transitioningToGradient: Float
    var oldGradientSeed: Float
    var transitioningGradients: Float
    var currentlyOnGradient: Float
    var darkMode: Float
    var _pad1: Float
    var uvTransformA: simd_float3x3
    var uvTransformB: simd_float3x3
    var particleCountSetting: Float
}

// MARK: - Renderer

final class KineticSandRenderer: NSObject, MTKViewDelegate {
    private let device: MTLDevice
    private let commandQueue: MTLCommandQueue
    private let computePipeline: MTLComputePipelineState
    private let particleRenderPipeline: MTLRenderPipelineState
    private let backgroundRenderPipeline: MTLRenderPipelineState
    private let particleBuffer: MTLBuffer
    private let particleCount: UInt32
    private let dummyTexture: MTLTexture
    private let samplerState: MTLSamplerState
    private let startTime: CFTimeInterval
    private let gradientSeed: Float

    private let sourceTexture: MTLTexture?
    private let backgroundTexture: MTLTexture?
    private var fadeOutStartTime: CFTimeInterval?
    private let fadeDuration: CFTimeInterval = 0.6

    var isDarkMode: Bool = true

    init?(device: MTLDevice, view: MTKView, sourceImage: UIImage? = nil) {
        guard let queue = device.makeCommandQueue(),
              let library = device.makeDefaultLibrary() else { return nil }

        self.device = device
        self.commandQueue = queue
        self.startTime = CACurrentMediaTime()
        self.gradientSeed = Float.random(in: 0...100)

        guard let computeFunc = library.makeFunction(name: "updateParticles"),
              let computePipe = try? device.makeComputePipelineState(function: computeFunc)
        else { return nil }
        self.computePipeline = computePipe

        guard let particleVert = library.makeFunction(name: "particleVertex"),
              let particleFrag = library.makeFunction(name: "particleFragment")
        else { return nil }
        let particleDesc = MTLRenderPipelineDescriptor()
        particleDesc.vertexFunction = particleVert
        particleDesc.fragmentFunction = particleFrag
        particleDesc.colorAttachments[0].pixelFormat = view.colorPixelFormat
        particleDesc.colorAttachments[0].isBlendingEnabled = true
        particleDesc.colorAttachments[0].sourceRGBBlendFactor = .one
        particleDesc.colorAttachments[0].destinationRGBBlendFactor = .oneMinusSourceAlpha
        particleDesc.colorAttachments[0].sourceAlphaBlendFactor = .one
        particleDesc.colorAttachments[0].destinationAlphaBlendFactor = .oneMinusSourceAlpha
        guard let particlePipe = try? device.makeRenderPipelineState(descriptor: particleDesc)
        else { return nil }
        self.particleRenderPipeline = particlePipe

        guard let bgVert = library.makeFunction(name: "backgroundVertex"),
              let bgFrag = library.makeFunction(name: "backgroundFragment")
        else { return nil }
        let bgDesc = MTLRenderPipelineDescriptor()
        bgDesc.vertexFunction = bgVert
        bgDesc.fragmentFunction = bgFrag
        bgDesc.colorAttachments[0].pixelFormat = view.colorPixelFormat
        guard let bgPipe = try? device.makeRenderPipelineState(descriptor: bgDesc)
        else { return nil }
        self.backgroundRenderPipeline = bgPipe

        // --- Source image textures (sharp for particles, blurred for background) ---
        let loader = MTKTextureLoader(device: device)
        let texOptions: [MTKTextureLoader.Option: Any] = [
            .textureUsage: NSNumber(value: MTLTextureUsage.shaderRead.rawValue),
            .SRGB: false
        ]

        if let cgImage = sourceImage?.cgImage {
            self.sourceTexture = try? loader.newTexture(cgImage: cgImage, options: texOptions)
            if let blurred = Self.blurImage(sourceImage!, radius: 30),
               let blurCG = blurred.cgImage {
                self.backgroundTexture = try? loader.newTexture(cgImage: blurCG, options: texOptions)
            } else {
                self.backgroundTexture = self.sourceTexture
            }
        } else {
            self.sourceTexture = nil
            self.backgroundTexture = nil
        }

        // --- Particle buffer ---
        let screen = UIScreen.main
        let scale = Float(screen.scale)
        let drawableW = Float(screen.bounds.width) * scale
        let drawableH = Float(screen.bounds.height) * scale

        let pixelSpacing: Float = 3.0
        let cols = Int(drawableW / pixelSpacing) + 2
        let rows = Int(drawableH / pixelSpacing) + 2
        let count = UInt32(cols * rows)
        self.particleCount = count

        let ndcRange: Float = 2.2
        let ndcSpacingX = ndcRange / Float(cols)
        let ndcSpacingY = ndcRange / Float(rows)

        var particles = [GPUParticle]()
        particles.reserveCapacity(Int(count))

        for row in 0..<rows {
            for col in 0..<cols {
                let x = -1.1 + (Float(col) + 0.5) * ndcSpacingX
                let y = -1.1 + (Float(row) + 0.5) * ndcSpacingY
                let pos = SIMD2<Float>(x, y)
                particles.append(GPUParticle(
                    position: pos,
                    basePosition: pos,
                    random: Float.random(in: 0...1),
                    amplitude: 1.0,
                    fadeDelay: 0,
                    transitionDelay: 0
                ))
            }
        }

        guard let buffer = device.makeBuffer(
            bytes: &particles,
            length: MemoryLayout<GPUParticle>.stride * Int(count),
            options: .storageModeShared
        ) else { return nil }
        self.particleBuffer = buffer

        let texDesc = MTLTextureDescriptor.texture2DDescriptor(
            pixelFormat: .bgra8Unorm, width: 1, height: 1, mipmapped: false
        )
        texDesc.usage = [.shaderRead]
        guard let tex = device.makeTexture(descriptor: texDesc) else { return nil }
        self.dummyTexture = tex

        let samplerDesc = MTLSamplerDescriptor()
        samplerDesc.minFilter = .linear
        samplerDesc.magFilter = .linear
        samplerDesc.sAddressMode = .clampToEdge
        samplerDesc.tAddressMode = .clampToEdge
        guard let sampler = device.makeSamplerState(descriptor: samplerDesc) else { return nil }
        self.samplerState = sampler

        super.init()
    }

    private static func blurImage(_ image: UIImage, radius: CGFloat) -> UIImage? {
        guard let ciImage = CIImage(image: image) else { return nil }
        let blur = CIFilter.gaussianBlur()
        blur.inputImage = ciImage
        blur.radius = Float(radius)
        guard let output = blur.outputImage else { return nil }
        let ctx = CIContext(options: nil)
        let cropped = output.cropped(to: ciImage.extent)
        guard let cg = ctx.createCGImage(cropped, from: cropped.extent) else { return nil }
        return UIImage(cgImage: cg)
    }

    // MARK: - Fade Out

    func startFadeOut() {
        guard fadeOutStartTime == nil else { return }
        fadeOutStartTime = CACurrentMediaTime()
    }

    private func aspectFillUVTransform(textureWidth: Float, textureHeight: Float,
                                       viewWidth: Float, viewHeight: Float) -> simd_float3x3 {
        let texAspect = textureWidth / textureHeight
        let viewAspect = viewWidth / viewHeight

        if texAspect > viewAspect {
            let s = viewAspect / texAspect
            return simd_float3x3(columns: (
                SIMD3<Float>(s, 0, 0),
                SIMD3<Float>(0, 1, 0),
                SIMD3<Float>((1 - s) / 2, 0, 1)
            ))
        } else {
            let s = texAspect / viewAspect
            return simd_float3x3(columns: (
                SIMD3<Float>(1, 0, 0),
                SIMD3<Float>(0, s, 0),
                SIMD3<Float>(0, (1 - s) / 2, 1)
            ))
        }
    }

    // MARK: - Draw

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

    func draw(in view: MTKView) {
        guard let drawable = view.currentDrawable,
              let passDescriptor = view.currentRenderPassDescriptor,
              let commandBuffer = commandQueue.makeCommandBuffer()
        else { return }

        let time = Float(CACurrentMediaTime() - startTime)
        let size = view.drawableSize
        let aspect = Float(size.width / size.height)

        let hasSource = sourceTexture != nil

        // Particle opacity: 1.0 during loading, eases to 0.0 during fade-out
        var opacity: Float = 1.0
        if let fadeStart = fadeOutStartTime {
            let fadeProgress = min(Float((CACurrentMediaTime() - fadeStart) / fadeDuration), 1.0)
            let eased = fadeProgress * fadeProgress * (3.0 - 2.0 * fadeProgress)
            opacity = 1.0 - eased
        }

        let texA = sourceTexture ?? dummyTexture
        let texABg = backgroundTexture ?? texA

        let uvTransformA: simd_float3x3
        if let tex = sourceTexture {
            uvTransformA = aspectFillUVTransform(
                textureWidth: Float(tex.width), textureHeight: Float(tex.height),
                viewWidth: Float(size.width), viewHeight: Float(size.height)
            )
        } else {
            uvTransformA = matrix_identity_float3x3
        }

        var uniforms = GPUUniforms(
            time: time,
            _pad0: 0,
            resolution: SIMD2<Float>(Float(size.width), Float(size.height)),
            aspectRatio: aspect,
            blendFactor: 0,
            particleOpacity: opacity,
            useGradient: hasSource ? 0.0 : 1.0,
            fadeProgress: 0,
            fadeDirection: 0,
            transitionProgress: 0,
            isTransitioning: 0,
            backgroundTransitionProgress: 0,
            gradientSeed: gradientSeed,
            transitioningToGradient: 0,
            oldGradientSeed: 0,
            transitioningGradients: 0,
            currentlyOnGradient: hasSource ? 0.0 : 1.0,
            darkMode: isDarkMode ? 1.0 : 0.0,
            _pad1: 0,
            uvTransformA: uvTransformA,
            uvTransformB: matrix_identity_float3x3,
            particleCountSetting: 1.0
        )

        // Compute pass
        if let compute = commandBuffer.makeComputeCommandEncoder() {
            compute.setComputePipelineState(computePipeline)
            compute.setBuffer(particleBuffer, offset: 0, index: 0)
            compute.setBytes(&uniforms, length: MemoryLayout<GPUUniforms>.stride, index: 1)
            var count = particleCount
            compute.setBytes(&count, length: MemoryLayout<UInt32>.stride, index: 2)

            let w = computePipeline.threadExecutionWidth
            let groups = (Int(particleCount) + w - 1) / w
            compute.dispatchThreadgroups(
                MTLSize(width: groups, height: 1, depth: 1),
                threadsPerThreadgroup: MTLSize(width: w, height: 1, depth: 1)
            )
            compute.endEncoding()
        }

        // Render pass
        passDescriptor.colorAttachments[0].loadAction = .clear
        passDescriptor.colorAttachments[0].clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 1)

        if let render = commandBuffer.makeRenderCommandEncoder(descriptor: passDescriptor) {
            // Background (blurred source image)
            render.setRenderPipelineState(backgroundRenderPipeline)
            render.setVertexBytes(&uniforms, length: MemoryLayout<GPUUniforms>.stride, index: 0)
            render.setFragmentBytes(&uniforms, length: MemoryLayout<GPUUniforms>.stride, index: 0)
            render.setFragmentTexture(texABg, index: 0)
            render.setFragmentTexture(dummyTexture, index: 1)
            render.setFragmentSamplerState(samplerState, index: 0)
            render.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)

            // Particles (sharp source image, fading opacity)
            render.setRenderPipelineState(particleRenderPipeline)
            render.setVertexBuffer(particleBuffer, offset: 0, index: 0)
            render.setVertexBytes(&uniforms, length: MemoryLayout<GPUUniforms>.stride, index: 1)
            render.setFragmentBytes(&uniforms, length: MemoryLayout<GPUUniforms>.stride, index: 0)
            render.setFragmentTexture(texA, index: 0)
            render.setFragmentTexture(dummyTexture, index: 1)
            render.setFragmentSamplerState(samplerState, index: 0)
            render.drawPrimitives(type: .point, vertexStart: 0, vertexCount: Int(particleCount))

            render.endEncoding()
        }

        commandBuffer.present(drawable)
        commandBuffer.commit()
    }
}
