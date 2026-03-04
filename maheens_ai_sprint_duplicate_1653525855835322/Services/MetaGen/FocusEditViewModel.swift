//
//  FocusEditViewModel.swift
//  Project Dolly
//
//  AI-powered depth-of-field / bokeh tool for the Focus editing feature.
//  Two-layer pipeline:
//    Step 1 (segmentation): SAM 3 segments the subject → binary mask
//    Step 2 (compositing):  Core Image applies blur using the mask (on-device, instant)
//
//  After the one-time SAM 3 call, all style and intensity adjustments are instant.
//

import Combine
import CoreImage
import CoreImage.CIFilterBuiltins
import Foundation
import os.log
import UIKit

private let focusLogger = Logger(subsystem: "com.meta.prototypes.orchard", category: "FocusEdit")

// MARK: - Focus Style

enum FocusStyle: String, CaseIterable, Identifiable {
    case portrait
    case tiltShift
    case cinematic
    case dreamy

    var id: String { rawValue }

    var label: String {
        switch self {
        case .portrait: return "Portrait"
        case .tiltShift: return "Tilt-Shift"
        case .cinematic: return "Cinematic"
        case .dreamy: return "Dreamy"
        }
    }

    var sfSymbol: String {
        switch self {
        case .portrait: return "person.fill"
        case .tiltShift: return "rectangle.compress.vertical"
        case .cinematic: return "film"
        case .dreamy: return "sparkles"
        }
    }

    var loadingMessage: String {
        switch self {
        case .portrait: return "Applying portrait blur..."
        case .tiltShift: return "Applying tilt-shift..."
        case .cinematic: return "Applying cinematic DOF..."
        case .dreamy: return "Applying dreamy glow..."
        }
    }

    /// Whether this style uses the SAM 3 subject mask or a synthetic mask.
    var usesSAM3Mask: Bool {
        switch self {
        case .portrait, .cinematic: return true
        case .tiltShift, .dreamy: return false
        }
    }

    var minRadius: CGFloat {
        switch self {
        case .portrait: return 8
        case .tiltShift: return 8
        case .cinematic: return 12
        case .dreamy: return 3
        }
    }

    var maxRadius: CGFloat {
        switch self {
        case .portrait: return 40
        case .tiltShift: return 40
        case .cinematic: return 50
        case .dreamy: return 15
        }
    }
}

// MARK: - Focus Edit ViewModel

@MainActor
class FocusEditViewModel: ObservableObject {

    // MARK: - Pipeline Steps

    enum PipelineStep: String {
        case idle = "Idle"
        case segmenting = "Segmenting"
        case ready = "Ready"
        case failed = "Failed"
    }

    // MARK: - Published State

    @Published var currentStep: PipelineStep = .idle
    @Published var debugLog: [String] = []
    @Published var errorMessage: String?

    @Published var isSegmenting = false
    @Published var selectedStyle: FocusStyle = .portrait
    @Published var intensityLevel: Int = 3
    @Published var editedImage: UIImage?

    // MARK: - Internal State

    private var subjectMask: CIImage?
    private var sourceCI: CIImage?
    private var sourceUIImage: UIImage?
    private let ciContext = CIContext(options: [.useSoftwareRenderer: false])

    var isProcessing: Bool { isSegmenting }

    /// 0...1 representation for slider fill, mapped from intensity 1-5.
    var normalizedIntensity: CGFloat {
        CGFloat(intensityLevel - 1) / 4.0
    }

    var intensityLabel: String {
        switch intensityLevel {
        case 1: return "Subtle"
        case 2: return "Light"
        case 3: return "Medium"
        case 4: return "Strong"
        case 5: return "Heavy"
        default: return "Medium"
        }
    }

    // MARK: - Intensity Controls

    func increment() {
        let newLevel = min(intensityLevel + 1, 5)
        guard newLevel != intensityLevel else { return }
        intensityLevel = newLevel
        applyBlur()
    }

    func decrement() {
        let newLevel = max(intensityLevel - 1, 1)
        guard newLevel != intensityLevel else { return }
        intensityLevel = newLevel
        applyBlur()
    }

    func setNormalized(_ value: CGFloat) {
        let clamped = min(max(value, 0), 1)
        let raw = 1.0 + clamped * 4.0
        let snapped = max(1, min(5, Int(raw.rounded())))
        guard snapped != intensityLevel else { return }
        intensityLevel = snapped
        applyBlur()
    }

    func selectStyle(_ style: FocusStyle) {
        guard style != selectedStyle else { return }
        selectedStyle = style
        applyBlur()
    }

    // MARK: - Step 1: SAM 3 Segmentation

    func segmentSubject(image: UIImage) {
        guard !isSegmenting else { return }

        sourceUIImage = image
        sourceCI = CIImage(image: image)
        isSegmenting = true
        errorMessage = nil
        editedImage = nil
        subjectMask = nil
        currentStep = .segmenting
        debugLog = []

        log("Segmentation started")
        log("Image size: \(Int(image.size.width))x\(Int(image.size.height))")

        Task {
            defer {
                isSegmenting = false
                log("Pipeline finished — \(subjectMask != nil ? "mask ready" : "no mask")")
            }

            // Step 1a: Ask Gemini to identify subject AND its bounding box
            var subjectLabel = "person"
            var boundingBox: [Int]? = nil

            do {
                log("Asking Gemini for subject label + bounding box...")

                // Determine resized dimensions (matching SAM 3's maxDimension: 1024)
                let scale = min(1024 / image.size.width, 1024 / image.size.height, 1.0)
                let resizedW = Int(image.size.width * scale)
                let resizedH = Int(image.size.height * scale)

                let response = try await ApeAPIService.shared.visionChat(
                    image: image,
                    prompt: """
                    Identify the single main foreground subject in this photo.
                    The image will be resized to \(resizedW)x\(resizedH) pixels.

                    Reply in EXACTLY this format (two lines, nothing else):
                    LABEL: <short noun phrase, 1-3 words, e.g. "person", "dog", "coffee cup">
                    BOX: <x1>,<y1>,<x2>,<y2>

                    The BOX coordinates should be the tight bounding box around the subject \
                    in pixel coordinates for the \(resizedW)x\(resizedH) image. \
                    x1,y1 is top-left corner. x2,y2 is bottom-right corner.
                    """,
                    model: "gemini-2.5-flash",
                    maxDimension: 512
                )

                log("Gemini response: \(response)")

                let lines = response.components(separatedBy: .newlines)
                    .map { $0.trimmingCharacters(in: .whitespaces) }
                    .filter { !$0.isEmpty }

                for line in lines {
                    if line.uppercased().hasPrefix("LABEL:") {
                        let label = line.dropFirst(6).trimmingCharacters(in: .whitespaces)
                            .replacingOccurrences(of: "\"", with: "")
                            .lowercased()
                        if !label.isEmpty && label.count < 50 {
                            subjectLabel = label
                        }
                    } else if line.uppercased().hasPrefix("BOX:") {
                        let coords = line.dropFirst(4).trimmingCharacters(in: .whitespaces)
                            .components(separatedBy: ",")
                            .compactMap { Int($0.trimmingCharacters(in: .whitespaces)) }
                        if coords.count == 4 {
                            boundingBox = coords
                        }
                    }
                }

                log("Parsed — label: \"\(subjectLabel)\", box: \(boundingBox?.description ?? "nil")")
            } catch {
                log("Gemini analysis failed: \(error) — will try SAM 3 with defaults")
            }

            // Step 1b: Send to SAM 3 with label + bounding box
            do {
                let boxes: [[Int]]? = boundingBox != nil ? [boundingBox!] : nil
                let boxLabels: [Int]? = boundingBox != nil ? [1] : nil

                log("Sending to SAM 3 — prompt: \"\(subjectLabel)\", box: \(boxes?.description ?? "none")")

                let (result, rawJSON) = try await ApeAPIService.shared.segmentImage(
                    image: image,
                    text: subjectLabel,
                    boxes: boxes,
                    boxLabels: boxLabels,
                    maxDimension: 1024
                )

                let objectCount = result.count ?? 0
                log("SAM 3 returned \(objectCount) object(s)")
                log("SAM 3 response (first 200): \(rawJSON.prefix(200))")

                if let masks = result.masks, !masks.isEmpty {
                    log("Decoding \(masks.count) mask(s)...")
                    let unionMask = Self.unionMasks(masks, imageSize: image.size)
                    subjectMask = unionMask
                    if let mask = unionMask {
                        log("Mask ready — extent: \(mask.extent)")
                    } else {
                        log("WARNING: Mask decode failed")
                    }
                } else {
                    log("SAM 3 returned 0 masks — trying with box-only prompt...")

                    // Retry: if we have a box, try with just the box (no text)
                    if let box = boundingBox {
                        let (retryResult, retryJSON) = try await ApeAPIService.shared.segmentImage(
                            image: image,
                            text: "object",
                            boxes: [box],
                            boxLabels: [1],
                            maxDimension: 1024
                        )
                        log("SAM 3 retry returned \(retryResult.count ?? 0) object(s)")
                        log("SAM 3 retry response (first 200): \(retryJSON.prefix(200))")

                        if let masks = retryResult.masks, !masks.isEmpty {
                            let unionMask = Self.unionMasks(masks, imageSize: image.size)
                            subjectMask = unionMask
                            if unionMask != nil { log("Retry mask ready") }
                        }
                    }
                }

                currentStep = .ready
                applyBlur()
            } catch {
                let errMsg = "\(error)"
                log("SAM 3 FAILED: \(errMsg)")
                errorMessage = errMsg
                log("Applying fallback full-frame blur...")
                currentStep = .ready
                applyBlur()
            }
        }
    }

    // MARK: - Step 2: On-Device Blur Compositing

    func applyBlur() {
        guard let source = sourceCI, let uiImage = sourceUIImage else {
            log("applyBlur: sourceCI or sourceUIImage is nil — skipping")
            return
        }

        let style = selectedStyle
        let radius = style.minRadius + (style.maxRadius - style.minRadius) * CGFloat(intensityLevel - 1) / 4.0

        log("Applying \(style.label) blur — intensity \(intensityLevel), radius \(String(format: "%.1f", radius)), mask: \(subjectMask != nil ? "yes" : "no")")

        let result: CIImage?

        switch style {
        case .portrait:
            result = applyMaskedBlur(source: source, radius: radius, imageSize: uiImage.size)

        case .tiltShift:
            result = applyTiltShift(source: source, radius: radius, imageSize: uiImage.size)

        case .cinematic:
            result = applyCinematicBlur(source: source, radius: radius, imageSize: uiImage.size)

        case .dreamy:
            result = applyDreamyBlur(source: source, radius: radius)
        }

        guard let output = result else {
            log("Blur compositing returned nil — CIFilter pipeline failed")
            return
        }

        let extent = output.extent
        log("CIImage output extent: \(extent) — rendering to CGImage...")

        guard let cgImage = ciContext.createCGImage(output, from: extent) else {
            log("ciContext.createCGImage failed for extent \(extent)")
            return
        }

        editedImage = UIImage(cgImage: cgImage, scale: uiImage.scale, orientation: uiImage.imageOrientation)
        log("Blur applied successfully — output \(Int(extent.width))x\(Int(extent.height))")
    }

    // MARK: - Blur Implementations

    /// Portrait: Gaussian blur on background, sharp foreground via SAM 3 mask.
    private func applyMaskedBlur(source: CIImage, radius: CGFloat, imageSize: CGSize) -> CIImage? {
        let blurred = source.applyingGaussianBlur(sigma: Double(radius))
            .cropped(to: source.extent)

        guard let mask = subjectMask else {
            return blurred
        }

        let scaledMask = mask.transformed(by: CGAffineTransform(
            scaleX: source.extent.width / mask.extent.width,
            y: source.extent.height / mask.extent.height
        ))

        return source.applyingFilter("CIBlendWithMask", parameters: [
            kCIInputBackgroundImageKey: blurred,
            kCIInputMaskImageKey: scaledMask
        ])
    }

    /// Tilt-shift: Gradient mask (sharp band in center, blurred top/bottom).
    private func applyTiltShift(source: CIImage, radius: CGFloat, imageSize: CGSize) -> CIImage? {
        let blurred = source.applyingGaussianBlur(sigma: Double(radius))
            .cropped(to: source.extent)

        let extent = source.extent
        let centerY = extent.midY
        let bandHeight = extent.height * 0.3

        let gradientMask = CIFilter.linearGradient()
        gradientMask.point0 = CGPoint(x: extent.midX, y: centerY + bandHeight / 2)
        gradientMask.point1 = CGPoint(x: extent.midX, y: centerY + bandHeight)
        gradientMask.color0 = CIColor.white
        gradientMask.color1 = CIColor.black

        let gradientMask2 = CIFilter.linearGradient()
        gradientMask2.point0 = CGPoint(x: extent.midX, y: centerY - bandHeight / 2)
        gradientMask2.point1 = CGPoint(x: extent.midX, y: centerY - bandHeight)
        gradientMask2.color0 = CIColor.white
        gradientMask2.color1 = CIColor.black

        guard let top = gradientMask.outputImage?.cropped(to: extent),
              let bottom = gradientMask2.outputImage?.cropped(to: extent) else {
            return blurred
        }

        let combinedMask = top.applyingFilter("CIDarkenBlendMode", parameters: [
            kCIInputBackgroundImageKey: bottom
        ])

        return source.applyingFilter("CIBlendWithMask", parameters: [
            kCIInputBackgroundImageKey: blurred,
            kCIInputMaskImageKey: combinedMask
        ])
    }

    /// Cinematic: Larger blur + subtle vignette, using SAM 3 mask.
    private func applyCinematicBlur(source: CIImage, radius: CGFloat, imageSize: CGSize) -> CIImage? {
        let blurred = source.applyingGaussianBlur(sigma: Double(radius))
            .cropped(to: source.extent)

        let composited: CIImage
        if let mask = subjectMask {
            let scaledMask = mask.transformed(by: CGAffineTransform(
                scaleX: source.extent.width / mask.extent.width,
                y: source.extent.height / mask.extent.height
            ))
            composited = source.applyingFilter("CIBlendWithMask", parameters: [
                kCIInputBackgroundImageKey: blurred,
                kCIInputMaskImageKey: scaledMask
            ])
        } else {
            composited = blurred
        }

        return composited.applyingFilter("CIVignette", parameters: [
            kCIInputIntensityKey: 0.8,
            kCIInputRadiusKey: 2.0
        ])
    }

    /// Dreamy: Light blur + bloom on the full image (no mask), ethereal glow.
    private func applyDreamyBlur(source: CIImage, radius: CGFloat) -> CIImage? {
        let softBlur = source.applyingGaussianBlur(sigma: Double(radius))
            .cropped(to: source.extent)

        let bloomed = softBlur.applyingFilter("CIBloom", parameters: [
            kCIInputIntensityKey: 0.6,
            kCIInputRadiusKey: 10.0
        ])

        return source.applyingFilter("CISourceOverCompositing", parameters: [
            kCIInputBackgroundImageKey: bloomed
        ]).applyingFilter("CISepiaTone", parameters: [
            kCIInputIntensityKey: 0.05
        ])
    }

    // MARK: - Mask Helpers

    /// Decode base64 PNG masks and union them into a single CIImage mask.
    /// Uses UIImage as an intermediate step since SAM3 returns PNG data
    /// that UIImage can decode more reliably than CIImage(data:).
    private static func unionMasks(_ maskStrings: [String], imageSize: CGSize) -> CIImage? {
        var accumulated: CIImage?

        for (i, base64) in maskStrings.enumerated() {
            guard let data = Data(base64Encoded: base64) else {
                print("🔍 [FocusEdit] Mask \(i): base64 decode failed")
                continue
            }

            // Decode via UIImage first (more reliable for SAM3 PNG masks)
            guard let uiMask = UIImage(data: data),
                  let ciMask = CIImage(image: uiMask) else {
                // Fallback: try direct CIImage(data:)
                if let ciDirect = CIImage(data: data) {
                    print("🔍 [FocusEdit] Mask \(i): decoded via CIImage(data:) — extent \(ciDirect.extent)")
                    if let existing = accumulated {
                        accumulated = existing.applyingFilter("CILightenBlendMode", parameters: [
                            kCIInputBackgroundImageKey: ciDirect
                        ])
                    } else {
                        accumulated = ciDirect
                    }
                    continue
                }
                print("🔍 [FocusEdit] Mask \(i): all decode paths failed")
                continue
            }

            print("🔍 [FocusEdit] Mask \(i): decoded via UIImage — size \(uiMask.size), CIImage extent \(ciMask.extent)")

            if let existing = accumulated {
                accumulated = existing.applyingFilter("CILightenBlendMode", parameters: [
                    kCIInputBackgroundImageKey: ciMask
                ])
            } else {
                accumulated = ciMask
            }
        }

        return accumulated
    }

    // MARK: - Tap-to-Focus (add/replace subject at tap point)

    /// Add an object at the given tap point to the focus mask.
    /// `tapPoint` is in normalized 0...1 coordinates (relative to image bounds).
    /// If `replace` is true, replaces the entire mask. If false, unions with existing.
    func addFocusAtPoint(_ tapPoint: CGPoint, replace: Bool = false) {
        guard let image = sourceUIImage, !isSegmenting else { return }

        let scale = min(1024 / image.size.width, 1024 / image.size.height, 1.0)
        let resizedW = image.size.width * scale
        let resizedH = image.size.height * scale

        let pixelX = Int(tapPoint.x * resizedW)
        let pixelY = Int(tapPoint.y * resizedH)

        let boxSize = Int(min(resizedW, resizedH) * 0.05)
        let x1 = max(0, pixelX - boxSize)
        let y1 = max(0, pixelY - boxSize)
        let x2 = min(Int(resizedW), pixelX + boxSize)
        let y2 = min(Int(resizedH), pixelY + boxSize)
        let box = [x1, y1, x2, y2]

        log("Tap-to-focus at normalized (\(String(format: "%.2f", tapPoint.x)), \(String(format: "%.2f", tapPoint.y))) → pixel (\(pixelX), \(pixelY)), box: \(box)")

        isSegmenting = true

        Task {
            defer {
                isSegmenting = false
            }

            do {
                let (result, _) = try await ApeAPIService.shared.segmentImage(
                    image: image,
                    text: "object",
                    boxes: [box],
                    boxLabels: [1],
                    maxDimension: 1024
                )

                let objectCount = result.count ?? 0
                log("Tap SAM 3 returned \(objectCount) object(s)")

                if let masks = result.masks, !masks.isEmpty {
                    let newMask = Self.unionMasks(masks, imageSize: image.size)

                    if let new = newMask {
                        if replace || subjectMask == nil {
                            subjectMask = new
                            log("Tap mask replaced — extent: \(new.extent)")
                        } else {
                            subjectMask = subjectMask!.applyingFilter("CILightenBlendMode", parameters: [
                                kCIInputBackgroundImageKey: new
                            ])
                            log("Tap mask unioned with existing")
                        }
                    }
                } else {
                    log("Tap SAM 3 returned 0 masks for box \(box)")
                }

                applyBlur()
            } catch {
                log("Tap segmentation failed: \(error)")
            }
        }
    }

    /// Replace the focus subject entirely with the object at the tap point.
    func replaceFocusAtPoint(_ tapPoint: CGPoint) {
        addFocusAtPoint(tapPoint, replace: true)
    }

    // MARK: - Reset

    func reset() {
        currentStep = .idle
        debugLog = []
        errorMessage = nil
        isSegmenting = false
        selectedStyle = .portrait
        intensityLevel = 3
        editedImage = nil
        subjectMask = nil
        sourceCI = nil
        sourceUIImage = nil
    }

    func resetMask() {
        subjectMask = nil
        editedImage = nil
        currentStep = .idle
    }

    // MARK: - Debug Log

    private func log(_ message: String) {
        let timestamp = Self.timestampFormatter.string(from: Date())
        let entry = "[\(timestamp)] \(message)"
        debugLog.append(entry)
        print("🔍 [FocusEdit] \(entry)")
        focusLogger.info("\(message)")
    }

    private static let timestampFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss.SSS"
        return f
    }()
}
