//
//  ApeAPIService.swift
//  Project Dolly
//
//  APE API service for chat/text generation, image generation,
//  and image editing via the APE platform.
//

import Foundation
import UIKit

// MARK: - API Errors

enum ApeAPIError: LocalizedError {
    case invalidURL
    case invalidResponse
    case networkError(Error)
    case apiError(String)
    case imageConversionFailed

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid API URL"
        case .invalidResponse:
            return "Invalid response from API"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .apiError(let message):
            return "API error: \(message)"
        case .imageConversionFailed:
            return "Failed to convert image to JPEG data"
        }
    }
}

// MARK: - APE API Service

actor ApeAPIService {
    static let shared = ApeAPIService()

    private let baseURL = "https://api.wearables-ape.io/"
    private let apiKey: String

    private init() {
        self.apiKey = Secrets.apeApiKey
    }

    // MARK: - Chat/Text Generation

    /// Generate a text response using any supported LLM model.
    /// - Parameters:
    ///   - prompt: The user's text prompt
    ///   - model: Model ID to use (default: "llama4-maverick")
    /// - Returns: The generated text response
    func chat(prompt: String, model: String = "llama4-maverick") async throws -> String {
        let request = ApeTextRequest(prompt: prompt, model: model)
        let response: ApeResponse = try await post(body: request)

        if response.hasError, let error = response.error {
            throw ApeAPIError.apiError(error)
        }

        guard let text = response.textOutput else {
            throw ApeAPIError.invalidResponse
        }

        return text
    }

    // MARK: - Vision/Multimodal Chat (OpenAI-compatible endpoint)

    /// Analyze an image with a text prompt using the OpenAI-compatible vision endpoint.
    /// Uses /models/v1/chat/completions with image_url content parts.
    /// - Parameters:
    ///   - image: The UIImage to analyze
    ///   - prompt: The text prompt describing what to extract/analyze
    ///   - model: Vision-capable model ID (default: "gemini-2.5-flash")
    ///   - maxDimension: Resize image to fit within this dimension
    /// - Returns: The generated text response
    func visionChat(image: UIImage, prompt: String, model: String = "gemini-2.5-flash", maxDimension: CGFloat = 1024) async throws -> String {
        let resized = resizeImage(image, maxDimension: maxDimension)

        guard let dataURI = imageToDataURI(resized) else {
            throw ApeAPIError.imageConversionFailed
        }

        print("🎨 Vision request: model=\(model), image=\(resized.size)")

        let requestBody = ApeVisionChatRequest(
            prompt: prompt,
            imageDataURI: dataURI,
            model: model
        )

        // Vision uses the OpenAI-compatible endpoint, NOT /conversations/sync
        guard let url = URL(string: "\(baseURL)models/v1/chat/completions") else {
            throw ApeAPIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "accept")
        request.timeoutInterval = 120
        request.httpBody = try JSONEncoder().encode(requestBody)

        let (data, response) = try await URLSession.shared.data(for: request)
        let rawBody = String(data: data, encoding: .utf8) ?? "<non-utf8>"

        guard let httpResponse = response as? HTTPURLResponse else {
            print("❌ [visionChat] No HTTP response object")
            throw ApeAPIError.invalidResponse
        }

        print("🎨 Vision HTTP \(httpResponse.statusCode), body: \(rawBody.prefix(300))")

        guard (200...299).contains(httpResponse.statusCode) else {
            throw ApeAPIError.apiError("HTTP \(httpResponse.statusCode): \(rawBody.prefix(500))")
        }

        let visionResponse: ApeVisionChatResponse
        do {
            visionResponse = try JSONDecoder().decode(ApeVisionChatResponse.self, from: data)
        } catch {
            print("❌ [visionChat] Decode error: \(error). Raw: \(rawBody.prefix(500))")
            throw ApeAPIError.apiError("Vision decode error: \(error.localizedDescription). Response: \(rawBody.prefix(300))")
        }

        if visionResponse.hasError, let error = visionResponse.error {
            throw ApeAPIError.apiError(error)
        }

        guard let text = visionResponse.textOutput else {
            throw ApeAPIError.apiError("Vision model returned no text. Raw: \(rawBody.prefix(300))")
        }

        return text
    }

    // MARK: - Image Generation

    /// Generate an image from a text prompt using the nano-banana model.
    /// - Parameter prompt: Description of the image to generate
    /// - Returns: The generated image as Data
    func generateImage(prompt: String) async throws -> Data {
        let request = ApeImageRequest(prompt: prompt)
        let response: ApeResponse = try await post(body: request)

        if response.hasError, let error = response.error {
            throw ApeAPIError.apiError(error)
        }

        guard let base64 = response.base64ImageData,
              let data = Data(base64Encoded: base64) else {
            throw ApeAPIError.invalidResponse
        }

        return data
    }

    // MARK: - Image Generation with Reference (Likeness)

    /// Generate an image from a prompt using a reference photo for likeness.
    /// Uses nano-banana with the image passed as an attachment.
    /// - Parameters:
    ///   - prompt: Description of the image to generate
    ///   - referenceImage: A reference photo (e.g. the person's likeness)
    ///   - maxDimension: Resize reference to keep payload small
    /// - Returns: The generated image as Data
    func generateImageWithReference(prompt: String, referenceImage: UIImage, maxDimension: CGFloat = 512) async throws -> Data {
        let resized = resizeImage(referenceImage, maxDimension: maxDimension)

        guard let dataURI = imageToDataURI(resized) else {
            throw ApeAPIError.imageConversionFailed
        }

        // Use the edit request format (attachment + file_id) since that's how nano-banana accepts images
        let editRequest = ApeEditRequest(prompt: prompt, imageDataURI: dataURI)
        let editResponse: ApeEditResponse = try await postWithDiagnostics(body: editRequest, label: "generateWithRef", timeout: 90)

        if editResponse.hasError, let error = editResponse.error {
            throw ApeAPIError.apiError(error)
        }

        guard let fileId = editResponse.firstFileId else {
            throw ApeAPIError.apiError("No file_id in response")
        }

        let imageData = try await downloadFile(fileId: fileId)
        return imageData
    }

    // MARK: - Image Editing

    /// Edit an existing image with a text prompt.
    /// Uses the 3-step flow: convert → edit request → download.
    /// - Parameters:
    ///   - image: The source UIImage to edit
    ///   - prompt: Edit instructions (e.g., "Add a worm", "Make it red")
    /// - Returns: The edited image as Data
    func editImage(image: UIImage, prompt: String) async throws -> Data {
        // Step 1: Convert image to data URI
        guard let dataURI = imageToDataURI(image) else {
            throw ApeAPIError.imageConversionFailed
        }

        // Step 2: Send edit request to get file_id
        let editRequest = ApeEditRequest(prompt: prompt, imageDataURI: dataURI)
        let editResponse: ApeEditResponse = try await post(body: editRequest)

        if editResponse.hasError, let error = editResponse.error {
            throw ApeAPIError.apiError(error)
        }

        guard let fileId = editResponse.firstFileId else {
            throw ApeAPIError.invalidResponse
        }

        // Step 3: Download the edited image
        let imageData = try await downloadFile(fileId: fileId)
        return imageData
    }

    // MARK: - SAM3 Image Segmentation

    /// Segment objects in an image using SAM3 via the custom model invoke endpoint.
    /// - Parameters:
    ///   - image: The source UIImage to segment
    ///   - prompt: Text prompt describing what to find (e.g., "dog", "person")
    ///   - boxes: Optional bounding boxes [[x1,y1,x2,y2],...] to guide segmentation
    ///   - boxLabels: Optional labels for boxes [1=include, 0=exclude]
    ///   - maxDimension: Maximum image dimension (resizes large images to reduce payload)
    /// - Returns: Tuple of (SAM3Result, rawJSON) for both display and debugging
    func segmentImage(
        image: UIImage,
        text prompt: String,
        boxes: [[Int]]? = nil,
        boxLabels: [Int]? = nil,
        maxDimension: CGFloat = 1024
    ) async throws -> (result: SAM3Result, rawJSON: String) {
        // Resize image if needed to keep payload manageable
        let resized = resizeImage(image, maxDimension: maxDimension)

        guard let jpegData = resized.jpegData(compressionQuality: 0.85) else {
            throw ApeAPIError.imageConversionFailed
        }
        let base64 = jpegData.base64EncodedString()

        let requestBody = SAM3SegmentRequest(
            imageBase64: base64,
            prompt: prompt,
            boxes: boxes,
            boxLabels: boxLabels
        )

        // SAM3 uses the custom model invoke endpoint (not /conversations/sync)
        guard let url = URL(string: "\(baseURL)models/custom/invoke") else {
            throw ApeAPIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("application/json", forHTTPHeaderField: "accept")
        request.timeoutInterval = 120 // SAM3 can take longer than LLM calls

        let encodedBody = try JSONEncoder().encode(requestBody)
        request.httpBody = encodedBody

        // Debug: Log request payload (with truncated image data)
        if let bodyString = String(data: encodedBody, encoding: .utf8) {
            let truncated = bodyString.replacingOccurrences(
                of: "\"image\":\"[^\"]{100,}\"",
                with: "\"image\":\"<BASE64_TRUNCATED>\"",
                options: .regularExpression
            )
            print("🔬 SAM3 Request URL: \(url.absoluteString)")
            print("🔬 SAM3 Request Body: \(truncated)")
        }

        let (data, response) = try await URLSession.shared.data(for: request)

        let rawJSON = String(data: data, encoding: .utf8) ?? "{}"
        print("🔬 SAM3 Response (\(data.count) bytes): \(rawJSON.prefix(500))")

        guard let httpResponse = response as? HTTPURLResponse else {
            throw ApeAPIError.invalidResponse
        }
        print("🔬 SAM3 HTTP Status: \(httpResponse.statusCode)")

        guard (200...299).contains(httpResponse.statusCode) else {
            throw ApeAPIError.apiError("HTTP \(httpResponse.statusCode): \(rawJSON.prefix(500))")
        }

        let sam3Response = try JSONDecoder().decode(SAM3Response.self, from: data)

        if let errorMsg = sam3Response.errorMessage {
            throw ApeAPIError.apiError(errorMsg)
        }

        guard let result = sam3Response.modelResponse else {
            throw ApeAPIError.apiError("No segmentation result. Response: \(rawJSON.prefix(500))")
        }

        return (result, rawJSON)
    }

    // MARK: - Private Helpers

    /// Resize an image to fit within a maximum dimension while preserving aspect ratio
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

    /// Convert UIImage to data URI format for the edit API
    private func imageToDataURI(_ image: UIImage) -> String? {
        guard let jpegData = image.jpegData(compressionQuality: 0.8) else {
            return nil
        }
        let base64String = jpegData.base64EncodedString()
        return "data:image/jpeg;base64,\(base64String)"
    }

    /// Generic POST request to the APE API
    private func post<T: Encodable, R: Decodable>(body: T) async throws -> R {
        return try await postWithDiagnostics(body: body, label: "post")
    }

    /// POST with detailed error diagnostics — logs response body on failure
    private func postWithDiagnostics<T: Encodable, R: Decodable>(body: T, label: String = "request", timeout: TimeInterval = 90) async throws -> R {
        guard let url = URL(string: "\(baseURL)conversations/sync") else {
            throw ApeAPIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = timeout
        request.httpBody = try JSONEncoder().encode(body)

        let (data, response) = try await URLSession.shared.data(for: request)

        let rawBody = String(data: data, encoding: .utf8) ?? "<non-utf8>"

        guard let httpResponse = response as? HTTPURLResponse else {
            print("❌ [\(label)] No HTTP response object")
            throw ApeAPIError.invalidResponse
        }

        guard (200...299).contains(httpResponse.statusCode) else {
            print("❌ [\(label)] HTTP \(httpResponse.statusCode): \(rawBody.prefix(500))")
            throw ApeAPIError.apiError("HTTP \(httpResponse.statusCode): \(rawBody.prefix(500))")
        }

        do {
            return try JSONDecoder().decode(R.self, from: data)
        } catch {
            print("❌ [\(label)] Decode failed: \(error). Raw: \(rawBody.prefix(500))")
            throw ApeAPIError.apiError("Decode error: \(error.localizedDescription). Response: \(rawBody.prefix(300))")
        }
    }

    /// Download an edited image by file ID
    private func downloadFile(fileId: String) async throws -> Data {
        guard let url = URL(string: "\(baseURL)files/\(fileId)?file_type=web_generated") else {
            throw ApeAPIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.timeoutInterval = 30

        let (data, response) = try await URLSession.shared.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw ApeAPIError.invalidResponse
        }

        return data
    }
}
