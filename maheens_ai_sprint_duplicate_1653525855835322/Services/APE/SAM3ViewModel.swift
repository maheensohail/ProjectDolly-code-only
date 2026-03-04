//
//  SAM3ViewModel.swift
//  Project Dolly
//
//  ViewModel for the SAM3 segmentation sandbox.
//  Manages image selection, segmentation requests, mask rendering,
//  and debug output for experimenting with SAM3 capabilities.
//

import SwiftUI
import UIKit
import Combine

@MainActor
class SAM3ViewModel: ObservableObject {

    // MARK: - Input State

    @Published var selectedImage: UIImage?
    @Published var prompt: String = ""

    // MARK: - Output State

    @Published var isSegmenting = false
    @Published var errorMessage: String?
    @Published var result: SAM3Result?
    @Published var detectedObjects: [SAM3DetectedObject] = []
    @Published var compositeImage: UIImage?
    @Published var rawJSON: String?

    // MARK: - Display Options

    @Published var showMasks = true
    @Published var showBoxes = true
    @Published var showScores = true
    @Published var maskOpacity: Double = 0.35

    // MARK: - Image Info

    /// Size of the selected image (for coordinate reference)
    var imageSize: CGSize {
        selectedImage?.size ?? .zero
    }

    // MARK: - Segment

    /// Run SAM3 segmentation on the selected image with the current text prompt.
    func segment() {
        guard let image = selectedImage else {
            errorMessage = "Please select an image first."
            return
        }
        guard !prompt.trimmingCharacters(in: .whitespaces).isEmpty else {
            errorMessage = "Please enter a text prompt."
            return
        }

        isSegmenting = true
        errorMessage = nil
        result = nil
        detectedObjects = []
        compositeImage = nil
        rawJSON = nil

        Task {
            do {
                let (segResult, json) = try await ApeAPIService.shared.segmentImage(
                    image: image,
                    text: prompt
                )
                self.result = segResult
                self.rawJSON = json
                self.detectedObjects = SAM3DetectedObject.fromResult(segResult)
                self.renderComposite(segResult, originalImage: image)
            } catch let error as ApeAPIError {
                self.errorMessage = error.errorDescription
            } catch {
                self.errorMessage = error.localizedDescription
            }
            self.isSegmenting = false
        }
    }

    /// Run segmentation with a specific bounding box prompt (e.g., from a user tap).
    func segmentWithBox(box: CGRect, label: Int = 1) {
        guard let image = selectedImage else { return }

        let boxArray = [[
            Int(box.minX), Int(box.minY),
            Int(box.maxX), Int(box.maxY)
        ]]

        isSegmenting = true
        errorMessage = nil
        result = nil
        detectedObjects = []
        compositeImage = nil
        rawJSON = nil

        Task {
            do {
                let (segResult, json) = try await ApeAPIService.shared.segmentImage(
                    image: image,
                    text: prompt.isEmpty ? "object" : prompt,
                    boxes: boxArray,
                    boxLabels: [label]
                )
                self.result = segResult
                self.rawJSON = json
                self.detectedObjects = SAM3DetectedObject.fromResult(segResult)
                self.renderComposite(segResult, originalImage: image)
            } catch let error as ApeAPIError {
                self.errorMessage = error.errorDescription
            } catch {
                self.errorMessage = error.localizedDescription
            }
            self.isSegmenting = false
        }
    }

    /// Clear all results and reset the sandbox.
    func clearResults() {
        result = nil
        detectedObjects = []
        compositeImage = nil
        rawJSON = nil
        errorMessage = nil
    }

    /// Clear everything including the selected image.
    func reset() {
        selectedImage = nil
        prompt = ""
        clearResults()
    }

    // MARK: - Composite Rendering

    /// Render the original image with mask overlays and bounding boxes.
    private func renderComposite(_ result: SAM3Result, originalImage: UIImage) {
        let objects = SAM3DetectedObject.fromResult(result)
        guard !objects.isEmpty else { return }

        let renderer = UIGraphicsImageRenderer(size: originalImage.size)

        let composite = renderer.image { ctx in
            // Draw original image
            originalImage.draw(at: .zero)

            let rect = CGRect(origin: .zero, size: originalImage.size)

            // Overlay masks
            if showMasks, let maskStrings = result.masks {
                for (i, maskBase64) in maskStrings.enumerated() {
                    guard let maskData = Data(base64Encoded: maskBase64),
                          let maskImage = UIImage(data: maskData),
                          let maskCG = maskImage.cgImage else { continue }

                    let color = SAM3DetectedObject.overlayColors[i % SAM3DetectedObject.overlayColors.count]

                    ctx.cgContext.saveGState()
                    // CG clip(to:mask:) treats white=visible, black=clipped
                    ctx.cgContext.clip(to: rect, mask: maskCG)
                    color.withAlphaComponent(CGFloat(maskOpacity)).setFill()
                    ctx.cgContext.fill(rect)
                    ctx.cgContext.restoreGState()
                }
            }

            // Draw bounding boxes
            if showBoxes, let boxes = result.boxes {
                for (i, box) in boxes.enumerated() {
                    guard box.count == 4 else { continue }
                    let color = SAM3DetectedObject.overlayColors[i % SAM3DetectedObject.overlayColors.count]
                    let boxRect = CGRect(
                        x: box[0], y: box[1],
                        width: box[2] - box[0],
                        height: box[3] - box[1]
                    )

                    ctx.cgContext.setStrokeColor(color.cgColor)
                    ctx.cgContext.setLineWidth(3)
                    ctx.cgContext.stroke(boxRect)

                    // Score label
                    if showScores, let scores = result.scores, i < scores.count {
                        let scoreText = String(format: "%.0f%%", scores[i] * 100)
                        let attributes: [NSAttributedString.Key: Any] = [
                            .font: UIFont.boldSystemFont(ofSize: max(14, originalImage.size.width / 50)),
                            .foregroundColor: UIColor.white,
                            .backgroundColor: color.withAlphaComponent(0.75)
                        ]
                        let textSize = scoreText.size(withAttributes: attributes)
                        let labelOrigin = CGPoint(
                            x: box[0],
                            y: max(0, box[1] - textSize.height - 4)
                        )
                        scoreText.draw(at: labelOrigin, withAttributes: attributes)
                    }
                }
            }
        }

        self.compositeImage = composite
    }

    /// Re-render the composite with updated display options.
    func refreshComposite() {
        guard let result = result, let image = selectedImage else { return }
        renderComposite(result, originalImage: image)
    }
}
