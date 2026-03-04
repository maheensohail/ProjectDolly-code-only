//
//  MetaGenVisionService.swift
//  Project Dolly
//
//  MetaGen Vision service for image understanding/analysis
//  using Llama 3.2 Vision models via the GenAI Dialog API.
//
//  Endpoint: https://genai-api.facebook.com/dialog-completions/
//  Auth: First-Party App Token via Authorization: Bearer header
//  VPN/Lighthouse required
//

import Combine
import Foundation
import os.log
import UIKit

private let visionLogger = Logger(subsystem: "com.meta.prototypes.orchard", category: "MetaGenVision")

// MARK: - Vision Models

/// Llama 3.2 Vision models for image understanding.
enum MetaGenVisionModel: String, CaseIterable, Identifiable {
    /// Llama 3.2 11B Vision — faster, good for prototyping
    case llama32Vision11B = "llama3.2-11b-vision-instruct"

    /// Llama 3.2 90B Vision — more accurate, slower
    case llama32Vision90B = "llama3.2-90b-vision-instruct"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .llama32Vision11B: return "Llama 3.2 11B Vision"
        case .llama32Vision90B: return "Llama 3.2 90B Vision"
        }
    }

    var subtitle: String {
        switch self {
        case .llama32Vision11B: return "Fast, good for prototyping"
        case .llama32Vision90B: return "More accurate, slower"
        }
    }

    var recommendedTimeout: TimeInterval {
        switch self {
        case .llama32Vision11B: return 60
        case .llama32Vision90B: return 120
        }
    }
}

// MARK: - Request Models (GenAI Dialog API format)

/// Top-level request body for dialog-completions endpoint.
///
/// ```json
/// {
///   "model": "llama3.2-11b-vision-instruct",
///   "dialog": { "messages": [...] },
///   "params": { "max_completion_tokens": 1024, "temperature": 0.7, "top_p": 1.0 }
/// }
/// ```
private struct DialogRequest: Encodable {
    let model: String
    let dialog: Dialog
    let params: Params

    struct Dialog: Encodable {
        let messages: [Message]
    }

    struct Message: Encodable {
        let source: Source
        let contents: [Content]
    }

    struct Source: Encodable {
        let role: String
    }

    /// A content item is either text or an attachment (not both).
    struct Content: Encodable {
        let text: TextContent?
        let attachment: Attachment?

        static func text(_ value: String) -> Content {
            Content(text: TextContent(text: value), attachment: nil)
        }

        static func image(base64: String, mime: String = "image/jpeg") -> Content {
            Content(text: nil, attachment: Attachment(type: "base64", data: base64, mime: mime))
        }
    }

    struct TextContent: Encodable {
        let text: String
    }

    struct Attachment: Encodable {
        let type: String
        let data: String
        let mime: String
    }

    struct Params: Encodable {
        let maxCompletionTokens: Int
        let temperature: Double
        let topP: Double

        enum CodingKeys: String, CodingKey {
            case maxCompletionTokens = "max_completion_tokens"
            case temperature
            case topP = "top_p"
        }
    }
}

// MARK: - Response Models

/// Response from the GenAI Dialog API.
/// We check multiple possible paths for the assistant's text output.
private struct DialogResponse: Decodable {
    let response: String?
    let message: ResponseMessage?
    let dialog: ResponseDialog?
    let candidates: [ResponseCandidate]?
    let error: ResponseError?
    let detail: String?

    struct ResponseCandidate: Decodable {
        let dialog: ResponseDialog?
    }

    struct ResponseMessage: Decodable {
        let source: ResponseSource?
        let contents: [ResponseContent]?
        let role: String?
        let content: String?
        let text: String?
    }

    struct ResponseSource: Decodable {
        let role: String?
    }

    struct ResponseContent: Decodable {
        let text: ResponseText?
    }

    struct ResponseText: Decodable {
        let text: String?
    }

    struct ResponseDialog: Decodable {
        let messages: [ResponseMessage]?
    }

    struct ResponseError: Decodable {
        let message: String?
        let code: String?
    }

    /// Walk a messages array looking for assistant text.
    private static func extractText(from messages: [ResponseMessage]?) -> String? {
        guard let msgs = messages else { return nil }
        for msg in msgs.reversed() {
            if let content = msg.content, !content.isEmpty { return content }
            if let text = msg.text, !text.isEmpty { return text }
            if let contents = msg.contents {
                for c in contents {
                    if let t = c.text?.text, !t.isEmpty { return t }
                }
            }
        }
        return nil
    }

    /// Extract assistant text from whichever field the API returns it in.
    var textContent: String? {
        // Direct "response" field
        if let response, !response.isEmpty { return response }
        // Top-level message.content / message.text
        if let content = message?.content, !content.isEmpty { return content }
        if let text = message?.text, !text.isEmpty { return text }
        // Top-level message.contents[].text.text
        if let contents = message?.contents {
            for c in contents {
                if let t = c.text?.text, !t.isEmpty { return t }
            }
        }
        // candidates[].dialog.messages — the format returned by the current API
        if let candidates {
            for candidate in candidates {
                if let result = Self.extractText(from: candidate.dialog?.messages) {
                    return result
                }
            }
        }
        // dialog.messages — find assistant reply
        if let result = Self.extractText(from: dialog?.messages) {
            return result
        }
        // "detail" field (sometimes used for errors as plain text)
        if let detail, !detail.isEmpty { return nil }
        return nil
    }
}

// MARK: - Vision Error

enum MetaGenVisionError: LocalizedError {
    case invalidURL
    case invalidResponse
    case apiError(String)
    case imageConversionFailed
    case noTextReturned
    case missingCredentials(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid MetaGen Vision API URL"
        case .invalidResponse:
            return "Invalid response from MetaGen Vision"
        case .apiError(let message):
            return "MetaGen Vision error: \(message)"
        case .imageConversionFailed:
            return "Failed to convert image to JPEG for upload"
        case .noTextReturned:
            return "Vision model returned no text"
        case .missingCredentials(let detail):
            return "Missing MetaGen credentials: \(detail)"
        }
    }
}

// MARK: - MetaGen Vision Service (Actor)

/// Thread-safe API client for Llama 3.2 Vision image analysis.
/// Auth is via First-Party App Token in the `Authorization: Bearer` header.
actor MetaGenVisionService {
    static let shared = MetaGenVisionService()

    private let baseURL = "https://genai-api.facebook.com/dialog-completions/"
    private let appToken: String

    private init() {
        self.appToken = Secrets.metaGenAppToken
    }

    /// Initialize with a custom App Token (format: AppID|RandomString)
    init(appToken: String) {
        self.appToken = appToken
    }

    // MARK: - Core Vision API

    /// Analyze an image with a text prompt using Llama 3.2 Vision.
    /// - Parameters:
    ///   - image: The UIImage to analyze
    ///   - prompt: What to ask about the image
    ///   - model: Vision model to use (default: 11B for speed)
    ///   - temperature: Creativity level 0.0–1.0 (default: 0.7)
    ///   - maxTokens: Maximum response length (default: 1024)
    ///   - maxDimension: Resize image to fit within this dimension (default: 1024)
    /// - Returns: The model's text response
    func analyzeImage(
        _ image: UIImage,
        prompt: String,
        model: MetaGenVisionModel = .llama32Vision11B,
        temperature: Double = 0.7,
        maxTokens: Int = 1024,
        maxDimension: CGFloat = 1024
    ) async throws -> String {
        try validateCredentials()

        let resized = resizeImage(image, maxDimension: maxDimension)
        guard let jpegData = resized.jpegData(compressionQuality: 0.85) else {
            throw MetaGenVisionError.imageConversionFailed
        }
        let base64 = jpegData.base64EncodedString()

        print("👁️ [MetaGen Vision] Analyzing image with \(model.displayName)")
        print("👁️ [MetaGen Vision] Image: \(Int(resized.size.width))x\(Int(resized.size.height)), base64: \(base64.count) chars")
        print("👁️ [MetaGen Vision] Prompt: \(prompt.prefix(100))...")
        visionLogger.info("Analyzing image with \(model.displayName)")
        visionLogger.info("Image: \(Int(resized.size.width))x\(Int(resized.size.height)), base64: \(base64.count) chars")
        visionLogger.debug("Prompt: \(prompt.prefix(100))...")

        guard let url = URL(string: baseURL) else {
            throw MetaGenVisionError.invalidURL
        }

        let requestBody = DialogRequest(
            model: model.rawValue,
            dialog: DialogRequest.Dialog(
                messages: [
                    DialogRequest.Message(
                        source: DialogRequest.Source(role: "user"),
                        contents: [
                            .text(prompt),
                            .image(base64: base64, mime: "image/jpeg"),
                        ]
                    )
                ]
            ),
            params: DialogRequest.Params(
                maxCompletionTokens: maxTokens,
                temperature: temperature,
                topP: 1.0
            )
        )

        visionLogger.info("POST \(url.absoluteString)")

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.setValue("Bearer \(appToken)", forHTTPHeaderField: "Authorization")
        request.timeoutInterval = model.recommendedTimeout
        request.httpBody = try JSONEncoder().encode(requestBody)

        let (data, response) = try await URLSession.shared.data(for: request)

        let rawBody = String(data: data, encoding: .utf8) ?? "<non-utf8>"
        print("👁️ [MetaGen Vision] RAW RESPONSE (\(data.count) bytes): \(rawBody.prefix(500))")

        // Detect HTML responses (wrong endpoint, login redirect, etc.)
        if rawBody.trimmingCharacters(in: .whitespaces).hasPrefix("<") {
            let snippet = rawBody
                .replacingOccurrences(of: "<[^>]+>", with: " ", options: .regularExpression)
                .components(separatedBy: .whitespacesAndNewlines)
                .filter { !$0.isEmpty }
                .prefix(30)
                .joined(separator: " ")
            visionLogger.error("Got HTML instead of JSON: \(snippet)")
            throw MetaGenVisionError.apiError(
                "API returned HTML (wrong endpoint or not on VPN). Content: \(snippet.prefix(200))"
            )
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            visionLogger.error("No HTTP response object returned")
            throw MetaGenVisionError.invalidResponse
        }

        visionLogger.info("HTTP \(httpResponse.statusCode), body: \(rawBody.prefix(300))")

        guard (200...299).contains(httpResponse.statusCode) else {
            visionLogger.error("API error HTTP \(httpResponse.statusCode): \(rawBody.prefix(500))")
            throw MetaGenVisionError.apiError("HTTP \(httpResponse.statusCode): \(rawBody.prefix(500))")
        }

        let dialogResponse: DialogResponse
        do {
            dialogResponse = try JSONDecoder().decode(DialogResponse.self, from: data)
        } catch {
            visionLogger.error("Decode error: \(error). Raw: \(rawBody.prefix(500))")
            throw MetaGenVisionError.apiError(
                "JSON decode error: \(error.localizedDescription). Raw: \(rawBody.prefix(300))"
            )
        }

        if let apiError = dialogResponse.error, let message = apiError.message {
            throw MetaGenVisionError.apiError(message)
        }

        if let detail = dialogResponse.detail, !detail.isEmpty {
            throw MetaGenVisionError.apiError(detail)
        }

        guard let text = dialogResponse.textContent else {
            visionLogger.warning("No text in response. Raw: \(rawBody.prefix(500))")
            throw MetaGenVisionError.noTextReturned
        }

        visionLogger.info("Vision response: \(text.count) chars")
        return text
    }

    // MARK: - Instagram Convenience Methods

    /// Describe what's in an image.
    func describeImage(
        _ image: UIImage,
        model: MetaGenVisionModel = .llama32Vision11B
    ) async throws -> String {
        try await analyzeImage(
            image,
            prompt: "Describe this image in detail. What do you see? Include the setting, subjects, mood, colors, and any notable details.",
            model: model
        )
    }

    /// Suggest Instagram hashtags for an image.
    func suggestHashtags(
        _ image: UIImage,
        count: Int = 15,
        model: MetaGenVisionModel = .llama32Vision11B
    ) async throws -> String {
        try await analyzeImage(
            image,
            prompt: "Suggest \(count) relevant Instagram hashtags for this image. Return only the hashtags, each starting with #, separated by spaces. Include a mix of popular and niche hashtags.",
            model: model
        )
    }

    /// Generate an Instagram caption for an image.
    func generateCaption(
        _ image: UIImage,
        tone: String = "casual and engaging",
        model: MetaGenVisionModel = .llama32Vision11B
    ) async throws -> String {
        try await analyzeImage(
            image,
            prompt: "Write an Instagram caption for this image. The tone should be \(tone). Include 2-3 relevant emojis. Keep it under 150 words. Don't include hashtags.",
            model: model
        )
    }

    /// Extract text (OCR) from an image.
    func extractText(
        _ image: UIImage,
        model: MetaGenVisionModel = .llama32Vision11B
    ) async throws -> String {
        try await analyzeImage(
            image,
            prompt: "Extract and transcribe all visible text from this image. Preserve the layout and formatting as closely as possible. If no text is visible, respond with 'No text found in image.'",
            model: model
        )
    }

    // MARK: - Private Helpers

    private func validateCredentials() throws {
        if appToken.isEmpty || appToken.hasPrefix("YOUR_") {
            throw MetaGenVisionError.missingCredentials(
                "App Token not set. Create a First-Party App at developers.facebook.com and get a token from Graph API Explorer."
            )
        }
        if !appToken.contains("|") {
            throw MetaGenVisionError.missingCredentials(
                "App Token format is invalid. Expected format: AppID|RandomString"
            )
        }
    }

    private func resizeImage(_ image: UIImage, maxDimension: CGFloat) -> UIImage {
        let size = image.size
        let scale = min(maxDimension / size.width, maxDimension / size.height)
        if scale >= 1 { return image }

        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
    }
}

// MARK: - MetaGen Vision ViewModel

/// View-facing interface for MetaGen Vision image analysis.
/// Wraps the `MetaGenVisionService` actor with @Published state for SwiftUI views.
@MainActor
class MetaGenVisionViewModel: ObservableObject {
    @Published var selectedImage: UIImage?
    @Published var resultText: String?
    @Published var isAnalyzing = false
    @Published var errorMessage: String?
    @Published var selectedModel: MetaGenVisionModel = .llama32Vision11B
    @Published var lastAction: String?

    // MARK: - Core Analysis

    /// Analyze an image with a custom prompt
    func analyze(prompt: String) {
        guard let image = selectedImage else {
            errorMessage = "No image selected"
            return
        }
        runTask(action: "Custom Prompt") {
            try await MetaGenVisionService.shared.analyzeImage(
                image, prompt: prompt, model: self.selectedModel
            )
        }
    }

    // MARK: - Instagram Quick Actions

    func describeImage() {
        guard let image = selectedImage else { errorMessage = "No image selected"; return }
        runTask(action: "Describe Image") {
            try await MetaGenVisionService.shared.describeImage(image, model: self.selectedModel)
        }
    }

    func suggestHashtags() {
        guard let image = selectedImage else { errorMessage = "No image selected"; return }
        runTask(action: "Suggest Hashtags") {
            try await MetaGenVisionService.shared.suggestHashtags(image, model: self.selectedModel)
        }
    }

    func generateCaption() {
        guard let image = selectedImage else { errorMessage = "No image selected"; return }
        runTask(action: "Generate Caption") {
            try await MetaGenVisionService.shared.generateCaption(image, model: self.selectedModel)
        }
    }

    func extractText() {
        guard let image = selectedImage else { errorMessage = "No image selected"; return }
        runTask(action: "Extract Text") {
            try await MetaGenVisionService.shared.extractText(image, model: self.selectedModel)
        }
    }

    // MARK: - State Management

    func clearResults() {
        resultText = nil
        errorMessage = nil
        lastAction = nil
    }

    func reset() {
        selectedImage = nil
        clearResults()
    }

    // MARK: - Private

    private func runTask(action: String, work: @escaping () async throws -> String) {
        isAnalyzing = true
        errorMessage = nil
        resultText = nil
        lastAction = action

        Task {
            do {
                let result = try await work()
                self.resultText = result
            } catch let error as MetaGenVisionError {
                self.errorMessage = error.errorDescription
            } catch {
                self.errorMessage = error.localizedDescription
            }
            self.isAnalyzing = false
        }
    }
}
