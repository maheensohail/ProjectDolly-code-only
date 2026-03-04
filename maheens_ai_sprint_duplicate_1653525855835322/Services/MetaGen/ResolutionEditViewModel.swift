//
//  ResolutionEditViewModel.swift
//  Project Dolly
//
//  AI-powered image upscale & deblur pipeline for the Resolution tool:
//    - Auto-detects whether the source image is blurry via Gemini vision analysis
//    - If blurry: deblurs + upscales in a single APE nano-banana pass
//    - If sharp: upscales only
//    - Upscale factor set by slider (1x, 1.5x, 2x, 3x, 4x)
//

import Combine
import Foundation
import os.log
import UIKit

private let resolutionLogger = Logger(subsystem: "com.meta.prototypes.orchard", category: "Resolution")

@MainActor
class ResolutionEditViewModel: ObservableObject {

    // MARK: - Pipeline Steps

    enum PipelineStep: String {
        case idle = "Idle"
        case analyzing = "Analyzing"
        case analysisReady = "Analysis Ready"
        case generating = "Generating"
        case done = "Done"
        case failed = "Failed"
    }

    // MARK: - Published State

    @Published var currentStep: PipelineStep = .idle
    @Published var debugLog: [String] = []
    @Published var errorMessage: String?

    @Published var isAnalyzing = false
    @Published var isGenerating = false
    @Published var isBlurry = false
    @Published var blurDescription: String = ""
    @Published var enhancedImage: UIImage?

    // MARK: - Upscale Levels

    let scales: [CGFloat] = [1, 1.5, 2, 3, 4]
    @Published var selectedScaleIndex: Int = 2

    var selectedScale: CGFloat { scales[selectedScaleIndex] }

    var normalizedScale: CGFloat {
        CGFloat(selectedScaleIndex) / CGFloat(scales.count - 1)
    }

    func setNormalized(_ value: CGFloat) {
        let clamped = min(max(value, 0), 1)
        selectedScaleIndex = Int((clamped * CGFloat(scales.count - 1)).rounded())
    }

    var scaleLabel: String {
        let s = selectedScale
        if s == s.rounded() {
            return "\(Int(s))x"
        }
        return "\(s)x"
    }

    var loadingMessage: String {
        if isBlurry {
            return "Deblurring & upscaling to \(scaleLabel)..."
        }
        return "Upscaling to \(scaleLabel)..."
    }

    // MARK: - Analysis

    private var analysisCache: [Int: (isBlurry: Bool, description: String)] = [:]

    func preAnalyze(image: UIImage) {
        guard !isAnalyzing, currentStep == .idle else { return }

        let cacheKey = image.hashValue
        if let cached = analysisCache[cacheKey] {
            isBlurry = cached.isBlurry
            blurDescription = cached.description
            currentStep = .analysisReady
            log("Using cached analysis — blurry: \(cached.isBlurry)")
            return
        }

        isAnalyzing = true
        currentStep = .analyzing
        debugLog = []
        log("Analyzing image sharpness...")

        Task {
            do {
                let prompt = """
                Analyze this image for blur and sharpness. Respond in exactly this JSON format:
                {"is_blurry": true/false, "description": "brief description of blur type if any"}

                Consider motion blur, out-of-focus blur, camera shake, and low resolution artifacts.
                Only mark as blurry if the blur meaningfully degrades image quality.
                """

                let response = try await ApeAPIService.shared.visionChat(
                    image: image,
                    prompt: prompt,
                    model: "gemini-2.5-flash",
                    maxDimension: 1024
                )

                log("Analysis response: \(response)")
                parseAnalysis(response, cacheKey: cacheKey)
                currentStep = .analysisReady
            } catch {
                log("Analysis FAILED: \(error)")
                isBlurry = false
                blurDescription = ""
                currentStep = .analysisReady
            }

            isAnalyzing = false
        }
    }

    private func parseAnalysis(_ response: String, cacheKey: Int) {
        let cleaned = response
            .replacingOccurrences(of: "```json", with: "")
            .replacingOccurrences(of: "```", with: "")
            .trimmingCharacters(in: .whitespacesAndNewlines)

        if let data = cleaned.data(using: .utf8),
           let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            isBlurry = json["is_blurry"] as? Bool ?? false
            blurDescription = json["description"] as? String ?? ""
        } else {
            let lower = response.lowercased()
            isBlurry = lower.contains("\"is_blurry\": true") || lower.contains("\"is_blurry\":true")
            blurDescription = ""
        }

        analysisCache[cacheKey] = (isBlurry: isBlurry, description: blurDescription)
        log("Blur detected: \(isBlurry) — \(blurDescription)")
    }

    // MARK: - Generation

    func generateEnhancement(sourceImage: UIImage) {
        guard !isGenerating else { return }
        guard selectedScale > 1 || isBlurry else { return }

        isGenerating = true
        errorMessage = nil
        enhancedImage = nil
        currentStep = .generating

        let scale = selectedScale
        let blur = isBlurry
        let blurDesc = blurDescription

        log("Resolution enhance started — scale: \(scaleLabel), deblur: \(blur)")

        Task {
            let prompt: String
            if blur && scale > 1 {
                prompt = """
                Enhance this image by removing blur (\(blurDesc)) and upscaling it to \(Int(scale))x \
                resolution. Restore sharp details, fix any motion blur or focus issues, and increase \
                the overall clarity and resolution. Preserve the original colors, composition, and \
                content exactly. The result should look like a high-resolution, perfectly focused \
                version of this image.
                """
            } else if blur {
                prompt = """
                Remove the blur from this image (\(blurDesc)). Restore sharp details and fix any \
                motion blur, camera shake, or focus issues. Preserve the original colors, composition, \
                and content exactly. The result should look like a perfectly focused version of this image.
                """
            } else {
                prompt = """
                Upscale and enhance this image to \(Int(scale))x resolution. Increase the overall \
                clarity, sharpen fine details, and improve the resolution while preserving the original \
                colors, composition, and content exactly. The result should look like a higher resolution \
                version of this image with enhanced detail.
                """
            }

            log("Prompt: \(prompt)")

            do {
                let editedData = try await ApeAPIService.shared.editImage(
                    image: sourceImage,
                    prompt: prompt
                )
                guard let generated = UIImage(data: editedData) else {
                    throw ApeAPIError.imageConversionFailed
                }
                enhancedImage = generated
                currentStep = .done
                log("Enhancement SUCCESS — \(Int(generated.size.width))×\(Int(generated.size.height))")
            } catch {
                let errMsg = "\(error)"
                log("Enhancement FAILED: \(errMsg)")
                errorMessage = errMsg
                currentStep = .failed
            }

            isGenerating = false
        }
    }

    func regenerate(sourceImage: UIImage) {
        enhancedImage = nil
        isGenerating = false
        generateEnhancement(sourceImage: sourceImage)
    }

    // MARK: - Debug Log

    private func log(_ message: String) {
        let timestamp = Self.timestampFormatter.string(from: Date())
        let entry = "[\(timestamp)] \(message)"
        debugLog.append(entry)
        print("🔍 [Resolution] \(entry)")
        resolutionLogger.info("\(message)")
    }

    private static let timestampFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss.SSS"
        return f
    }()

    // MARK: - Reset

    func reset() {
        currentStep = .idle
        debugLog = []
        errorMessage = nil
        isAnalyzing = false
        isGenerating = false
        isBlurry = false
        blurDescription = ""
        enhancedImage = nil
        selectedScaleIndex = 2
    }
}
