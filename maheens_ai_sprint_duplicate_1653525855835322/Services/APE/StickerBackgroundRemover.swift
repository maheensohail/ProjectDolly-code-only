//
//  StickerBackgroundRemover.swift
//  Project Dolly
//
//  Chroma key background removal + white die-cut border for sticker images.
//  Stickers are generated on a green background (#00FF00 requested),
//  then this detects the actual green used and removes it.
//

import UIKit
import CoreImage
import CoreImage.CIFilterBuiltins

enum StickerBackgroundRemover {

    private static let ciContext = CIContext(options: [.useSoftwareRenderer: false])

    /// Remove the green background and add a white die-cut border.
    /// Auto-detects the actual background green from the image edges.
    static func removeGreenBackground(from image: UIImage) -> UIImage {
        guard let cgImage = image.cgImage else {
            print("🎨 BG Removal: No CGImage")
            return image
        }

        let width = cgImage.width
        let height = cgImage.height
        guard width > 0, height > 0 else { return image }

        // Detect the actual background color from the image edges
        let bg = detectBackgroundColor(cgImage: cgImage)
        print("🎨 BG Removal: Detected background RGB(\(Int(bg.r * 255)), \(Int(bg.g * 255)), \(Int(bg.b * 255)))")

        let ciInput = CIImage(cgImage: cgImage)

        // Chroma key against the detected color
        guard let keyed = applyChromaKey(to: ciInput, targetR: Float(bg.r), targetG: Float(bg.g), targetB: Float(bg.b)) else {
            print("🎨 BG Removal: Chroma key failed")
            return image
        }

        let outputRect = CGRect(x: 0, y: 0, width: width, height: height)
        guard let keyedCG = ciContext.createCGImage(keyed, from: outputRect) else {
            print("🎨 BG Removal: Failed to render")
            return image
        }

        // Add white die-cut border
        let cutoutImage = UIImage(cgImage: keyedCG, scale: image.scale, orientation: image.imageOrientation)
        let bordered = addDieCutBorder(to: cutoutImage, borderWidth: max(CGFloat(width) / 80, 4))

        print("🎨 BG Removal: Complete (\(width)x\(height))")
        return bordered
    }

    // MARK: - Background Color Detection

    private struct BGColor {
        let r: CGFloat, g: CGFloat, b: CGFloat
    }

    private static func detectBackgroundColor(cgImage: CGImage) -> BGColor {
        let width = cgImage.width
        let height = cgImage.height
        let bytesPerPixel = 4
        let bytesPerRow = width * bytesPerPixel

        var pixelData = [UInt8](repeating: 0, count: height * bytesPerRow)
        guard let context = CGContext(
            data: &pixelData,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: bytesPerRow,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ) else {
            return BGColor(r: 0, g: 1, b: 0) // fallback to pure green
        }
        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))

        var rSum: CGFloat = 0, gSum: CGFloat = 0, bSum: CGFloat = 0
        var count: CGFloat = 0

        // Sample corners heavily — that's where background is most reliable
        let cornerSize = max(width / 8, 10)
        let corners: [(Int, Int)] = [(0, 0), (width - cornerSize, 0), (0, height - cornerSize), (width - cornerSize, height - cornerSize)]

        for (startX, startY) in corners {
            for y in startY..<min(startY + cornerSize, height) {
                for x in startX..<min(startX + cornerSize, width) {
                    let i = (y * bytesPerRow) + (x * bytesPerPixel)
                    rSum += CGFloat(pixelData[i]) / 255.0
                    gSum += CGFloat(pixelData[i + 1]) / 255.0
                    bSum += CGFloat(pixelData[i + 2]) / 255.0
                    count += 1
                }
            }
        }

        guard count > 0 else { return BGColor(r: 0, g: 1, b: 0) }
        return BGColor(r: rSum / count, g: gSum / count, b: bSum / count)
    }

    // MARK: - Chroma Key via CIColorCube

    private static func applyChromaKey(to image: CIImage, targetR: Float, targetG: Float, targetB: Float) -> CIImage? {
        let size = 64
        let cubeDataSize = size * size * size * 4
        var cubeData = [Float](repeating: 0, count: cubeDataSize)

        // Tighter threshold to avoid eating into skin tones
        let threshold: Float = 0.25
        let smoothness: Float = 0.08

        var offset = 0
        for z in 0..<size {
            let blue = Float(z) / Float(size - 1)
            for y in 0..<size {
                let green = Float(y) / Float(size - 1)
                for x in 0..<size {
                    let red = Float(x) / Float(size - 1)

                    let dr = red - targetR
                    let dg = green - targetG
                    let db = blue - targetB
                    let distance = sqrt(dr * dr + dg * dg + db * db)

                    let alpha: Float
                    if distance < threshold {
                        alpha = 0.0
                    } else if distance < threshold + smoothness {
                        let t = (distance - threshold) / smoothness
                        alpha = t * t * (3.0 - 2.0 * t)
                    } else {
                        alpha = 1.0
                    }

                    cubeData[offset + 0] = red * alpha
                    cubeData[offset + 1] = green * alpha
                    cubeData[offset + 2] = blue * alpha
                    cubeData[offset + 3] = alpha
                    offset += 4
                }
            }
        }

        let data = cubeData.withUnsafeBufferPointer { Data(buffer: $0) }

        let filter = CIFilter.colorCubeWithColorSpace()
        filter.inputImage = image
        filter.cubeDimension = Float(size)
        filter.cubeData = data
        filter.colorSpace = CGColorSpaceCreateDeviceRGB()

        return filter.outputImage
    }

    // MARK: - Die-Cut White Border

    private static func addDieCutBorder(to image: UIImage, borderWidth: CGFloat) -> UIImage {
        let originalSize = image.size
        let expandedSize = CGSize(
            width: originalSize.width + borderWidth * 2,
            height: originalSize.height + borderWidth * 2
        )

        let renderer = UIGraphicsImageRenderer(size: expandedSize)

        return renderer.image { ctx in
            let context = ctx.cgContext
            let drawRect = CGRect(
                x: borderWidth,
                y: borderWidth,
                width: originalSize.width,
                height: originalSize.height
            )

            guard let cgImage = image.cgImage else { return }

            // Stamp the image silhouette in white at offsets around the border
            let steps = 32
            for i in 0..<steps {
                let angle = CGFloat(i) / CGFloat(steps) * .pi * 2
                let offsetX = cos(angle) * borderWidth
                let offsetY = sin(angle) * borderWidth

                let offsetRect = drawRect.offsetBy(dx: offsetX, dy: offsetY)

                context.saveGState()
                context.translateBy(x: 0, y: expandedSize.height)
                context.scaleBy(x: 1, y: -1)

                let flippedRect = CGRect(
                    x: offsetRect.origin.x,
                    y: expandedSize.height - offsetRect.origin.y - offsetRect.height,
                    width: offsetRect.width,
                    height: offsetRect.height
                )

                context.clip(to: flippedRect, mask: cgImage)
                context.setFillColor(UIColor.white.cgColor)
                context.fill(CGRect(origin: .zero, size: expandedSize))
                context.restoreGState()
            }

            // Draw the original on top
            image.draw(in: drawRect)
        }
    }
}
