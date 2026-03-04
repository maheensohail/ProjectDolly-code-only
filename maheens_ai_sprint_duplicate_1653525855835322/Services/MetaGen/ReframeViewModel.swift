//
//  ReframeViewModel.swift
//  Project Dolly
//
//  Orchestrates the AI-powered image expansion (outpainting) pipeline for the Reframe tool:
//    - User sets an expansion level via slider / +/- buttons (1.0x – 2.0x)
//    - Sends the photo to APE nano-banana with a zoom-out prompt
//    - Returns an expanded image showing more of the surrounding scene
//

import Combine
import Foundation
import os.log
import UIKit

private let reframeLogger = Logger(subsystem: "com.meta.prototypes.orchard", category: "Reframe")

@MainActor
class ReframeViewModel: ObservableObject {

    // MARK: - Pipeline Steps

    enum PipelineStep: String {
        case idle = "Idle"
        case generating = "Generating"
        case done = "Done"
        case failed = "Failed"
    }

    // MARK: - Published State

    @Published var currentStep: PipelineStep = .idle
    @Published var debugLog: [String] = []
    @Published var errorMessage: String?

    @Published var expansionLevel: CGFloat = 1.25
    @Published var isGenerating = false
    @Published var expandedImage: UIImage?

    // MARK: - Constants

    let minExpansion: CGFloat = 1.0
    let maxExpansion: CGFloat = 2.0
    let stepSize: CGFloat = 0.25

    /// 0…1 representation for slider fill.
    /// 1.0 = fully zoomed in (original image, no expansion).
    /// 0.0 = fully zoomed out (maximum expansion).
    var normalizedLevel: CGFloat {
        1.0 - (expansionLevel - minExpansion) / (maxExpansion - minExpansion)
    }

    // MARK: - Expansion Level Controls

    func increment() {
        expansionLevel = min(expansionLevel + stepSize, maxExpansion)
    }

    func decrement() {
        expansionLevel = max(expansionLevel - stepSize, minExpansion)
    }

    /// Set expansion from a 0…1 slider value (inverted: 1.0 = original, 0.0 = max expansion).
    /// Snaps to nearest step.
    func setNormalized(_ value: CGFloat) {
        let clamped = min(max(value, 0), 1)
        let inverted = 1.0 - clamped
        let raw = minExpansion + inverted * (maxExpansion - minExpansion)
        expansionLevel = (raw / stepSize).rounded() * stepSize
    }

    /// Human-readable label for the current level (e.g. "1.25x").
    var levelLabel: String {
        String(format: "%.2gx", expansionLevel)
    }

    // MARK: - Generation

    /// Always uses APE nano-banana to generate a real AI expansion of the image.
    func generateExpansion(sourceImage: UIImage) {
        guard !isGenerating else { return }
        guard expansionLevel > minExpansion else { return }

        isGenerating = true
        errorMessage = nil
        expandedImage = nil
        currentStep = .generating
        debugLog = []

        let level = expansionLevel
        log("Reframe started — expansion: \(String(format: "%.2f", level))x")
        log("Image size: \(Int(sourceImage.size.width))×\(Int(sourceImage.size.height))")

        let percentExpansion = Int((level - 1.0) * 100)

        Task {
            log("Sending to APE nano-banana for outpainting...")
            log("Expansion: \(percentExpansion)%")

            let prompt = """
            Zoom out and expand this image to show \(percentExpansion)% more of the surrounding \
            scene beyond its current borders. Seamlessly extend the environment in all directions, \
            maintaining consistent lighting, perspective, colors, textures, and artistic style. \
            The expanded areas should look natural and continuous with the original image content.
            """

            log("Prompt: \(prompt)")
            log("Model: APE nano-banana (image edit)")

            do {
                let editedData = try await ApeAPIService.shared.editImage(
                    image: sourceImage,
                    prompt: prompt
                )
                guard let generated = UIImage(data: editedData) else {
                    throw ApeAPIError.imageConversionFailed
                }
                expandedImage = generated
                currentStep = .done
                log("Expansion SUCCESS — \(Int(generated.size.width))×\(Int(generated.size.height))")
            } catch {
                let errMsg = "\(error)"
                log("Expansion FAILED: \(errMsg)")
                errorMessage = errMsg
                currentStep = .failed
            }

            isGenerating = false
            log("Pipeline finished — \(expandedImage != nil ? "image ready" : "no image")")
        }
    }

    func regenerate(sourceImage: UIImage) {
        expandedImage = nil
        isGenerating = false
        generateExpansion(sourceImage: sourceImage)
    }

    // MARK: - Debug Log

    private func log(_ message: String) {
        let timestamp = Self.timestampFormatter.string(from: Date())
        let entry = "[\(timestamp)] \(message)"
        debugLog.append(entry)
        print("🔲 [Reframe] \(entry)")
        reframeLogger.info("\(message)")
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
        isGenerating = false
        expansionLevel = 1.25
        expandedImage = nil
    }
}
