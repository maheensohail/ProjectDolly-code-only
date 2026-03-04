//
//  StoryAIEditViewModel.swift
//  Project Dolly
//
//  Orchestrates the AI-powered story edit pipeline:
//    Step 1: Send photo to Llama 3.2 Vision → get 3 edit suggestions
//    Step 2: Send each suggestion to FLUX.2 Klein → generate edited images
//
//  The carousel shows: Original (index 0) + 3 AI edits (indices 1-3).
//  Each edit slot shows a shimmer while generating, then swaps in the AI image.
//

import Combine
import Foundation
import os.log
import UIKit

private let pipelineLogger = Logger(subsystem: "com.meta.prototypes.orchard", category: "StoryAIEdit")

@MainActor
class StoryAIEditViewModel: ObservableObject {

    // MARK: - Published State

    /// The edit list powering the carousel: [Original, Edit 1, Edit 2, Edit 3]
    @Published var edits: [StoryEdit] = []

    /// True while either vision or generation is in progress
    @Published var isProcessing = false

    /// Non-nil if the pipeline hit a fatal error
    @Published var errorMessage: String?

    /// Tracks which step is active for the debug overlay
    @Published var currentStep: PipelineStep = .idle

    /// Step-by-step debug log visible in the overlay
    @Published var debugLog: [String] = []

    /// Pre-loaded demo images for the simple pager (original + 3 edits).
    /// Populated synchronously by `loadDemoEdits()` so they're always available.
    @Published var demoImages: [UIImage] = []

    enum PipelineStep: String {
        case idle = "Idle"
        case vision = "Step 1: Vision Analysis"
        case visionDone = "Step 1: Done"
        case generating = "Step 2: Generating Edits"
        case done = "Done"
        case failed = "Failed"
    }

    // MARK: - Prompt

    private let editSuggestionPrompt = """
    Analyze this image and suggest 3 edits that a user might want to make.

    You are a professional photographer giving instructions to a master at Photoshop. \
    Be creative, but respect the original intention of the image. We will use an image \
    editing model to execute these edits.

    **Important:** All suggestions must preserve the original aspect ratio. Do not suggest \
    crops or reframes that change it.

    Consider edits like:
    - Removing unwanted elements (people in background, objects, wires, distractions)
    - Fixing issues (lighting, blur, straightening)
    - Enhancing aesthetics (colors, background blur, style changes)

    **Prompting best practices for each edit:**
    - Be specific: use exact descriptions ("the red car," "the person on the left") rather than vague terms or pronouns
    - Use clear action verbs: "remove," "replace," "change," "add"
    - State what to preserve: include phrases like "while maintaining the same lighting/composition/style"
    - Keep edits focused: one clear change per suggestion

    Format as three numbered paragraphs. Each should be a concise, direct instruction—written \
    as if prompting an image editing model to make this exact edit.
    """

    // MARK: - Debug Log Helper

    private func log(_ message: String) {
        let timestamp = Self.timestampFormatter.string(from: Date())
        let entry = "[\(timestamp)] \(message)"
        debugLog.append(entry)
        pipelineLogger.info("\(message)")
    }

    private static let timestampFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss.SSS"
        return f
    }()

    // MARK: - Demo Mode

    /// Demo image filenames in the bundle (original + 3 edits).
    /// Drop your pre-baked images into Assets/ with these names.
    static let demoSourceImage = "ai-edit-demo-original"
    static let demoEditImages = [
        "ai-edit-demo-edit1.png",
        "ai-edit-demo-edit2.png",
        "ai-edit-demo-edit3.png",
    ]

    /// Load pre-baked demo edits. Loads all images synchronously into `demoImages`.
    func loadDemoEdits() {
        debugLog = []
        log("DEMO MODE — loading pre-baked images")

        let names = [
            "ai-edit-demo-original",
            "ai-edit-demo-edit1",
            "ai-edit-demo-edit2",
            "ai-edit-demo-edit3",
        ]

        var loaded: [UIImage] = []

        for name in names {
            // Try UIImage(named:) first, then Bundle.main.path, then BundleImage
            if let img = UIImage(named: name) {
                loaded.append(img)
                log("OK \(name) via UIImage(named:) — \(Int(img.size.width))x\(Int(img.size.height))")
            } else if let path = Bundle.main.path(forResource: name, ofType: "png"),
                      let img = UIImage(contentsOfFile: path) {
                loaded.append(img)
                log("OK \(name) via Bundle.main.path — \(Int(img.size.width))x\(Int(img.size.height))")
            } else if let img = BundleImage.loadUIImage(named: name + ".png") {
                loaded.append(img)
                log("OK \(name) via BundleImage — \(Int(img.size.width))x\(Int(img.size.height))")
            } else {
                log("MISSING: \(name) — tried all 3 loaders, not found")
            }
        }

        demoImages = loaded
        currentStep = .done
        log("Demo ready — \(loaded.count)/4 images loaded")
    }

    // MARK: - Pipeline

    /// Kick off the full pipeline: Vision analysis first, then FLUX.2 generation.
    func analyzeAndGenerateEdits(for image: UIImage) {
        guard !isProcessing else { return }
        isProcessing = true
        errorMessage = nil
        currentStep = .vision
        debugLog = []

        log("Pipeline started")
        log("Image size: \(Int(image.size.width))x\(Int(image.size.height))")

        // Seed the carousel with Original + 3 loading placeholders
        edits = [
            StoryEdit(id: 0, name: "Original", description: "No edits applied", filterType: .original),
            StoryEdit(id: 1, name: "Edit 1", description: "Analyzing image...", loadingMessage: "Removing chairs...", filterType: .aiGenerated, isLoading: true),
            StoryEdit(id: 2, name: "Edit 2", description: "Analyzing image...", loadingMessage: "Changing colors...", filterType: .aiGenerated, isLoading: true),
            StoryEdit(id: 3, name: "Edit 3", description: "Analyzing image...", loadingMessage: "Removing objects...", filterType: .aiGenerated, isLoading: true),
        ]

        Task {
            // ── Step 1: Vision ──────────────────────────────────────
            log("Step 1: Sending image to Llama 3.2 Vision (11B)...")
            log("Endpoint: metagen/chat_completion/")
            log("Model: llama3.2-11b-vision-instruct")

            let suggestionsRaw: String
            do {
                suggestionsRaw = try await MetaGenVisionService.shared.analyzeImage(
                    image, prompt: editSuggestionPrompt, model: .llama32Vision11B
                )
                log("Vision SUCCESS (\(suggestionsRaw.count) chars)")
                log("Raw response: \(String(suggestionsRaw.prefix(400)))")
            } catch {
                let errMsg = "\(error)"
                log("Vision FAILED: \(errMsg)")
                errorMessage = errMsg
                currentStep = .failed
                isProcessing = false
                for i in 1...3 { edits[i].isLoading = false }
                return
            }

            // Parse the 3 edit suggestions
            let suggestions = Self.parseEditSuggestions(suggestionsRaw)
            log("Parsed \(suggestions.count) edit suggestions")

            for (i, s) in suggestions.enumerated() {
                log("  Edit \(i + 1): \(String(s.prefix(100)))...")
            }

            guard suggestions.count >= 3 else {
                let msg = "Only parsed \(suggestions.count) edits (need 3)"
                log("FAILED: \(msg)")
                log("Full response was: \(suggestionsRaw)")
                errorMessage = msg
                currentStep = .failed
                isProcessing = false
                for i in 1...3 { edits[i].isLoading = false }
                return
            }

            // Update edit names and descriptions
            for i in 0..<3 {
                edits[i + 1].name = Self.shortName(from: suggestions[i])
                edits[i + 1].description = suggestions[i]
            }
            currentStep = .visionDone
            log("Step 1 COMPLETE — 3 edits parsed")

            // ── Step 2: FLUX.2 Klein ────────────────────────────────
            log("Step 2: Generating 3 images with FLUX.2 Klein...")
            currentStep = .generating

            let fluxPrompts: [(index: Int, prompt: String)] = (0..<3).map { i in
                (i, suggestions[i])
            }

            for item in fluxPrompts {
                log("FLUX[\(item.index)]: \(String(item.prompt.prefix(120)))...")
            }

            await withTaskGroup(of: (Int, UIImage?, String?).self) { group in
                for item in fluxPrompts {
                    let index = item.index
                    let prompt = item.prompt
                    group.addTask {
                        do {
                            let generated = try await MetaGenImageService.shared.generateImage(
                                prompt: prompt,
                                model: .flux2Klein,
                                size: .story
                            )
                            return (index, generated, nil)
                        } catch {
                            return (index, nil, "\(error)")
                        }
                    }
                }

                for await (index, image, error) in group {
                    let editIndex = index + 1
                    edits[editIndex].isLoading = false
                    if let image {
                        edits[editIndex].generatedImage = image
                        log("FLUX[\(index)] SUCCESS — \(Int(image.size.width))x\(Int(image.size.height))")
                    } else {
                        edits[editIndex].name = "Failed"
                        log("FLUX[\(index)] FAILED: \(error ?? "unknown")")
                    }
                }
            }

            let successCount = edits.filter { $0.generatedImage != nil }.count
            currentStep = successCount > 0 ? .done : .failed
            isProcessing = false
            log("Pipeline finished — \(successCount)/3 edits generated")
        }
    }

    /// Reset for a new image
    func reset() {
        edits = []
        demoImages = []
        isProcessing = false
        errorMessage = nil
        currentStep = .idle
        debugLog = []
    }

    // MARK: - Parsing

    /// Parse 3 numbered edit suggestions from the Vision model's response.
    /// Handles formats like "1. ...", "1) ...", "1: ..." across multiple lines.
    static func parseEditSuggestions(_ response: String) -> [String] {
        let lines = response.components(separatedBy: .newlines)
        var results: [String] = []
        var currentEdit = ""

        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)

            if trimmed.range(of: #"^\d+[\.\)\:]\s"#, options: .regularExpression) != nil {
                if !currentEdit.isEmpty {
                    results.append(currentEdit.trimmingCharacters(in: .whitespacesAndNewlines))
                }
                currentEdit = trimmed.replacingOccurrences(
                    of: #"^\d+[\.\)\:]\s*"#, with: "", options: .regularExpression
                )
            } else if !trimmed.isEmpty && !currentEdit.isEmpty {
                currentEdit += " " + trimmed
            }
        }

        if !currentEdit.isEmpty {
            results.append(currentEdit.trimmingCharacters(in: .whitespacesAndNewlines))
        }

        return Array(results.prefix(3))
    }

    /// Extract a short display name from an edit description (first ~4 words).
    static func shortName(from editDescription: String) -> String {
        let words = editDescription.split(separator: " ").prefix(4)
        let name = words.joined(separator: " ")
        return name.count > 25 ? String(name.prefix(22)) + "..." : name
    }
}
