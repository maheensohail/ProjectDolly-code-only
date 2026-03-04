//
//  StickerPackViewModel.swift
//  Project Dolly
//
//  ViewModel for the Reaction Sticker Pack pipeline:
//  1. Vision: scene analysis + persona description (in PARALLEL)
//  2. Rewriter: generates 6 sticker prompts
//  3. Image gen: text-only prompts (2-3 at a time, no attachment)
//
//  Persona is cached — only analyzed once, reused across stories.
//

import Combine
import SwiftUI

// MARK: - Sticker Data Model

struct StickerItem: Identifiable {
    let id: Int
    let reaction: String
    let prompt: String
    var image: UIImage?
    var isLoading: Bool = false
    var error: String?
}

// MARK: - Pipeline Step

enum StickerPipelineStep: Int, CaseIterable {
    case idle = 0
    case analyzingScene = 1
    case writingPrompts = 2
    case generatingStickers = 3
    case complete = 4

    var label: String {
        switch self {
        case .idle: return "Ready"
        case .analyzingScene: return "Reading the vibe..."
        case .writingPrompts: return "Crafting reactions..."
        case .generatingStickers: return "Generating stickers..."
        case .complete: return "Done"
        }
    }
}

// MARK: - Model Selection

/// Vision models — /models/v1/chat/completions only supports GPT for image input
enum VisionModel: String, CaseIterable, Identifiable {
    case gpt4o = "gpt-4o"
    case gpt4oMini = "gpt-4o-mini"

    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .gpt4o: return "GPT-4o"
        case .gpt4oMini: return "GPT-4o Mini"
        }
    }
    var description: String {
        switch self {
        case .gpt4o: return "Best vision quality"
        case .gpt4oMini: return "Faster, good quality"
        }
    }
}

enum RewriterModel: String, CaseIterable, Identifiable {
    case gpt4oMini = "gpt-4o-mini"
    case gpt4o = "gpt-4o"
    case llamaMaverick = "llama4-maverick"
    case claudeSonnet45 = "claude-sonnet-4.5"
    case gpt5 = "gpt-5"

    var id: String { rawValue }
    var displayName: String {
        switch self {
        case .gpt4oMini: return "GPT-4o Mini"
        case .gpt4o: return "GPT-4o"
        case .llamaMaverick: return "Llama 4 Maverick"
        case .claudeSonnet45: return "Claude 4.5 Sonnet"
        case .gpt5: return "GPT-5"
        }
    }
    var description: String {
        switch self {
        case .gpt4oMini: return "Fastest, reliable"
        case .gpt4o: return "Strong quality"
        case .llamaMaverick: return "Fast prototyping"
        case .claudeSonnet45: return "Best creative output"
        case .gpt5: return "Strong prompt writing"
        }
    }
}

// MARK: - Pipeline Error

enum PipelineError: LocalizedError {
    case step(String, Error)
    var errorDescription: String? {
        switch self {
        case .step(let stepName, let underlying):
            return "[\(stepName)] \(underlying.localizedDescription)"
        }
    }
}

// MARK: - ViewModel

@MainActor
class StickerPackViewModel: ObservableObject {

    // MARK: - Constants

    static let defaultLikenessFilename = "96cfc2373aba0041d08bacfe3bea50585309d11ea92eb0ee0f80e211ed2461ec.jpg"

    // MARK: - Inputs

    @Published var sceneImage: UIImage?

    @Published var likenessImage: UIImage?

    // MARK: - Init

    init() {
        loadBundledLikeness()
    }

    func loadBundledLikeness() {
        let filename = Self.defaultLikenessFilename
        let baseName = filename.replacingOccurrences(of: ".jpg", with: "")

        if let path = Bundle.main.path(forResource: baseName, ofType: "jpg") {
            likenessImage = UIImage(contentsOfFile: path)
        } else if let url = Bundle.main.url(forResource: baseName, withExtension: "jpg") {
            likenessImage = UIImage(contentsOfFile: url.path)
        }
    }

    // MARK: - Model Selection

    @Published var selectedVisionModel: VisionModel = .gpt4oMini
    @Published var selectedRewriterModel: RewriterModel = .gpt4oMini

    // MARK: - Pipeline State

    @Published var pipelineStep: StickerPipelineStep = .idle
    @Published var sceneAnalysis: String?
    @Published var personaDescription: String?
    @Published var stickers: [StickerItem] = []
    @Published var errorMessage: String?

    // Debug
    @Published var rawSceneAnalysis: String?
    @Published var rawRewriterOutput: String?

    // MARK: - Computed

    var canRun: Bool {
        likenessImage != nil && sceneImage != nil && pipelineStep == .idle
    }

    var isRunning: Bool {
        pipelineStep != .idle && pipelineStep != .complete
    }

    var progress: Double {
        switch pipelineStep {
        case .idle: return 0
        case .analyzingScene: return 0.15
        case .writingPrompts: return 0.35
        case .generatingStickers:
            let done = stickers.filter { $0.image != nil }.count
            return 0.35 + (Double(done) / 6.0 * 0.65)
        case .complete: return 1.0
        }
    }

    // MARK: - Run Full Pipeline

    func runPipeline() {
        guard let likeness = likenessImage, let scene = sceneImage else {
            errorMessage = "Add a likeness photo and select a scene photo first."
            return
        }

        errorMessage = nil
        stickers = []
        sceneAnalysis = nil
        personaDescription = nil
        rawSceneAnalysis = nil
        rawRewriterOutput = nil

        Task {
            do {
                // ── Step 1: Scene analysis ──
                pipelineStep = .analyzingScene
                print("🎨 Step 1: Analyzing scene...")

                let analysis: String
                do {
                    analysis = try await withRetry(maxAttempts: 3, delay: 3) {
                        try await self.analyzeScene(scene)
                    }
                } catch {
                    throw PipelineError.step("Scene analysis", error)
                }

                self.sceneAnalysis = analysis
                self.rawSceneAnalysis = analysis
                print("🎨 Scene analysis done (\(analysis.count) chars)")

                // ── Step 2: Generate 6 sticker prompts ──
                pipelineStep = .writingPrompts
                print("🎨 Step 2: Writing prompts with \(selectedRewriterModel.displayName)...")

                let stickerPrompts: [(id: Int, reaction: String, prompt: String)]
                do {
                    stickerPrompts = try await withRetry(maxAttempts: 2, delay: 2) {
                        try await self.rewriteToStickerPrompts(sceneAnalysis: analysis)
                    }
                } catch {
                    throw PipelineError.step("Prompt rewriting", error)
                }
                self.rawRewriterOutput = stickerPrompts.map { "[\($0.reaction)] \($0.prompt)" }.joined(separator: "\n\n")
                print("🎨 Got \(stickerPrompts.count) sticker prompts")

                self.stickers = stickerPrompts.map { item in
                    StickerItem(id: item.id, reaction: item.reaction, prompt: item.prompt, isLoading: true)
                }

                // ── Step 3: Generate sticker images (with likeness photo) ──
                pipelineStep = .generatingStickers
                print("🎨 Step 3: Generating \(stickers.count) stickers with likeness reference...")
                await generateStickerImages(likeness: likeness)

                pipelineStep = .complete
                print("🎨 Pipeline complete!")

            } catch let error as PipelineError {
                self.errorMessage = error.localizedDescription
                self.pipelineStep = .idle
            } catch {
                self.errorMessage = "[\(pipelineStep.label)] \(error.localizedDescription)"
                self.pipelineStep = .idle
            }
        }
    }

    // MARK: - Reset

    func reset() {
        pipelineStep = .idle
        sceneAnalysis = nil
        personaDescription = nil
        stickers = []
        errorMessage = nil
        rawSceneAnalysis = nil
        rawRewriterOutput = nil
    }

    func fullReset() {
        reset()
        sceneImage = nil
        loadBundledLikeness()
    }

    // MARK: - Scene Analysis (Vision)

    private nonisolated func analyzeScene(_ image: UIImage) async throws -> String {
        let prompt = """
        Briefly describe this photo for a sticker artist. Be concise — bullet points only, no sentences:

        • SETTING: (one line, e.g. "sunflower field at golden hour")
        • PROPS: 3 specific objects visible (e.g. "birthday cake, party hats, balloons")
        • MOOD: one or two words (e.g. "joyful celebration")
        • ACTIVITY: what's happening (e.g. "blowing out candles")
        • COLORS: 3 dominant colors (e.g. "gold, pink, green")
        • OCCASION: if any (e.g. "birthday party")
        • SIGNATURE DETAIL: the ONE standout visual element

        Keep total response under 100 words. Bullet points only.
        """

        return try await ApeAPIService.shared.visionChat(
            image: image,
            prompt: prompt,
            model: await selectedVisionModel.rawValue
        )
    }

    // MARK: - Step 2: Rewriter → 6 Sticker Prompts

    private func rewriteToStickerPrompts(
        sceneAnalysis: String
    ) async throws -> [(id: Int, reaction: String, prompt: String)] {

        let fullPrompt = """
        SYSTEM:
        \(Self.rewriterSystemPrompt)

        USER:
        \(Self.rewriterUserPrompt(sceneAnalysis: sceneAnalysis))
        """

        let rawResponse = try await ApeAPIService.shared.chat(
            prompt: fullPrompt,
            model: selectedRewriterModel.rawValue
        )

        return Self.parseStickerPrompts(from: rawResponse)
    }

    // MARK: - Step 3: Generate Sticker Images (with likeness reference)

    private func generateStickerImages(likeness: UIImage) async {
        for i in 0..<stickers.count {
            let prompt = stickers[i].prompt
            var succeeded = false

            for attempt in 1...3 {
                do {
                    let data = try await ApeAPIService.shared.generateImageWithReference(
                        prompt: prompt,
                        referenceImage: likeness
                    )
                    if let rawImage = UIImage(data: data) {
                        let image = StickerBackgroundRemover.removeGreenBackground(from: rawImage)
                        stickers[i].image = image
                        stickers[i].error = nil
                        succeeded = true
                        break
                    }
                } catch {
                    print("🎨 Sticker \(i+1) attempt \(attempt)/3 failed: \(error.localizedDescription)")
                    if attempt < 3 {
                        try? await Task.sleep(nanoseconds: 3_000_000_000)
                    } else {
                        stickers[i].error = error.localizedDescription
                    }
                }
            }
            stickers[i].isLoading = false

            if succeeded && i < stickers.count - 1 {
                try? await Task.sleep(nanoseconds: 2_000_000_000)
            }
        }
    }

    // MARK: - Regenerate Single Sticker

    func regenerateSticker(at index: Int) {
        guard index < stickers.count, let likeness = likenessImage else { return }
        let prompt = stickers[index].prompt
        stickers[index].image = nil
        stickers[index].error = nil
        stickers[index].isLoading = true

        Task {
            for attempt in 1...3 {
                do {
                    let data = try await ApeAPIService.shared.generateImageWithReference(
                        prompt: prompt,
                        referenceImage: likeness
                    )
                    if let rawImage = UIImage(data: data) {
                        let image = StickerBackgroundRemover.removeGreenBackground(from: rawImage)
                        stickers[index].image = image
                        stickers[index].error = nil
                        break
                    }
                } catch {
                    if attempt == 3 {
                        stickers[index].error = error.localizedDescription
                    } else {
                        try? await Task.sleep(nanoseconds: 3_000_000_000)
                    }
                }
            }
            stickers[index].isLoading = false
        }
    }

    // MARK: - Prompt Definitions

    static let rewriterSystemPrompt: String = """
    You are a prompt engineer for a cute sticker generator.

    Your job: write EXACTLY 6 image prompts for cute, fun cartoon reaction stickers. A reference photo of the person will be passed to the image model — you do NOT need to describe their appearance.

    STYLE — every prompt MUST include:
    "Cute cartoon sticker of the person in the reference photo on a solid bright green #00FF00 background. Adorable chibi-style — big head, soft rounded features, expressive face. Flattering and charming. Clean lines, smooth cel-shading, vibrant colors. Thick white die-cut sticker outline around the character. The background MUST be solid flat #00FF00 green with no gradients or patterns. Character fills the frame. Simple clean composition."

    KEY PRINCIPLES:
    - CUTE & FLATTERING: Make the person look adorable. Soft features, warm expression.
    - SIMPLE: Clean composition, not cluttered. One character, one prop max.
    - FUN: Playful, lighthearted energy. Should make someone smile.
    - EXPRESSIVE: Clear readable emotion even at small sizes.
    - Do NOT describe the person's appearance — the image model has their photo.

    SCENE PROPS:
    Each sticker can have ONE simple prop from the scene analysis to tie it to the moment.

    REACTIONS — match the scene vibe. If it's happy, keep reactions happy and warm.

    RULES:
    1. Do NOT describe the person's appearance. Just say "the person from the reference photo."
    2. Focus on the reaction, expression, pose, and one scene prop.
    3. Keep each prompt under 80 words.
    4. No text, words, letters, logos, watermarks.
    5. Background MUST be solid #00FF00 bright green. Not white. GREEN.
    6. End every prompt with: "Solid #00FF00 green background. Thick white die-cut outline. No text, no words, no watermarks."

    OUTPUT FORMAT — EXACTLY this, nothing else:

    STICKER 1 | [reaction label]
    [prompt]

    STICKER 2 | [reaction label]
    [prompt]

    ... (through STICKER 6)
    """

    static func rewriterUserPrompt(sceneAnalysis: String) -> String {
        return """
        SCENE (pick one simple prop per sticker from this):
        \(sceneAnalysis)

        Write 6 cute cartoon sticker prompts. The image model has the person's reference photo — don't describe their appearance. Focus on the reaction, pose, and one scene element per sticker. Keep them simple, fun, and flattering.
        """
    }

    // MARK: - Parse Rewriter Output

    static func parseStickerPrompts(from rawOutput: String) -> [(id: Int, reaction: String, prompt: String)] {
        var results: [(id: Int, reaction: String, prompt: String)] = []

        let pattern = #"STICKER\s+(\d)\s*\|\s*(.+)\n([\s\S]*?)(?=STICKER\s+\d|$)"#
        guard let regex = try? NSRegularExpression(pattern: pattern, options: []) else {
            return fallbackParse(rawOutput)
        }

        let nsString = rawOutput as NSString
        let matches = regex.matches(in: rawOutput, range: NSRange(location: 0, length: nsString.length))

        for match in matches {
            guard match.numberOfRanges >= 4 else { continue }
            let idString = nsString.substring(with: match.range(at: 1))
            let reaction = nsString.substring(with: match.range(at: 2)).trimmingCharacters(in: .whitespacesAndNewlines)
            let prompt = nsString.substring(with: match.range(at: 3)).trimmingCharacters(in: .whitespacesAndNewlines)
            if let id = Int(idString), !prompt.isEmpty {
                results.append((id: id, reaction: reaction, prompt: prompt))
            }
        }

        if results.count < 6 {
            let fallback = fallbackParse(rawOutput)
            if fallback.count > results.count { return fallback }
        }

        return results
    }

    // MARK: - Retry Helper

    private nonisolated func withRetry<T>(maxAttempts: Int, delay: TimeInterval, operation: @escaping () async throws -> T) async throws -> T {
        var lastError: Error?
        for attempt in 1...maxAttempts {
            do {
                return try await operation()
            } catch {
                lastError = error
                print("🎨 Attempt \(attempt)/\(maxAttempts) failed: \(error.localizedDescription)")
                if attempt < maxAttempts {
                    try? await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                }
            }
        }
        throw lastError!
    }

    private static func fallbackParse(_ text: String) -> [(id: Int, reaction: String, prompt: String)] {
        let lines = text.components(separatedBy: "\n").filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
        var results: [(id: Int, reaction: String, prompt: String)] = []
        var currentId = 1
        var currentReaction = ""
        var currentPrompt = ""

        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.uppercased().contains("STICKER") || trimmed.matches(of: /^\d[\.\:\)]\s/).count > 0 {
                if !currentPrompt.isEmpty {
                    results.append((id: currentId, reaction: currentReaction.isEmpty ? "Reaction \(currentId)" : currentReaction, prompt: currentPrompt))
                    currentId += 1
                }
                if let pipeIndex = trimmed.firstIndex(of: "|") {
                    currentReaction = String(trimmed[trimmed.index(after: pipeIndex)...]).trimmingCharacters(in: .whitespaces)
                } else if let colonIndex = trimmed.firstIndex(of: ":") {
                    currentReaction = String(trimmed[trimmed.index(after: colonIndex)...]).trimmingCharacters(in: .whitespaces)
                } else {
                    currentReaction = trimmed
                }
                currentPrompt = ""
            } else {
                currentPrompt += (currentPrompt.isEmpty ? "" : " ") + trimmed
            }
        }
        if !currentPrompt.isEmpty {
            results.append((id: currentId, reaction: currentReaction.isEmpty ? "Reaction \(currentId)" : currentReaction, prompt: currentPrompt))
        }
        return results
    }
}
