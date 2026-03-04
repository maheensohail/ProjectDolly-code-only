//
//  MetaGenImageService.swift
//  Project Dolly
//
//  MetaGen image generation service for Meta's internal
//  Midjourney and Flux image generation APIs.
//
//  Setup:
//    1. Get API key: https://fburl.com/metagen_keys (or `bunnylol mg keys`)
//    2. Get OAuth token: https://www.internalfb.com/intern/oauth (search "MetaGen")
//    3. Add both to Secrets.swift
//    4. VPN/Lighthouse required — API only works on Meta network
//    5. Test prompts: https://www.internalfb.com/metagen/tools/playground
//

import Combine
import Foundation
import os.log
import UIKit

private let logger = Logger(subsystem: "com.meta.prototypes.orchard", category: "MetaGen")

// MARK: - Configuration

/// Configuration for MetaGen API authentication.
struct MetaGenConfig {
    /// MetaGen API key from https://fburl.com/metagen_keys
    let apiKey: String

    /// OAuth token from https://www.internalfb.com/intern/oauth
    let oauthToken: String

    /// Default configuration using stored secrets
    static var `default`: MetaGenConfig {
        MetaGenConfig(
            apiKey: Secrets.metaGenApiKey,
            oauthToken: Secrets.metaGenOAuthToken
        )
    }
}

// MARK: - Available Models

/// MetaGen image generation models.
/// Test models at: https://www.internalfb.com/metagen/tools/playground
enum MetaGenModel: String, CaseIterable, Identifiable {
    /// Midjourney V7 — highest quality, slower (~30-60s)
    case midjourneyV7 = "mj_t2i_v7_byoc"

    /// Midjourney V7 Draft — fast, good for prototyping (~10-20s)
    case midjourneyV7Draft = "mj_t2i_v7_draft_byoc"

    /// Midjourney V7 SuperDraft — fastest, lower quality (~5-10s)
    case midjourneyV7SuperDraft = "mj_t2i_v7_superdraft_byoc"

    /// Flux Pro — high quality alternative
    case fluxPro = "bfl_t2i_pro_byoc"

    /// Flux Kontext Pro — context-aware generation
    case fluxKontextPro = "bfl_t2i_kontext_pro_byoc"

    /// FLUX.2 Pro — high quality (~10s)
    case flux2Pro = "bfl_flux2_pro"

    /// FLUX.2 Flex — flexible settings (guidance scale, steps)
    case flux2Flex = "bfl_flux2_flex"

    /// FLUX.2 Klein — newest, fastest
    case flux2Klein = "bfl_flux2_klein_9b"

    var id: String { rawValue }

    var displayName: String {
        switch self {
        case .midjourneyV7: return "Midjourney V7"
        case .midjourneyV7Draft: return "Midjourney V7 Draft"
        case .midjourneyV7SuperDraft: return "Midjourney V7 SuperDraft"
        case .fluxPro: return "Flux Pro"
        case .fluxKontextPro: return "Flux Kontext Pro"
        case .flux2Pro: return "FLUX.2 Pro"
        case .flux2Flex: return "FLUX.2 Flex"
        case .flux2Klein: return "FLUX.2 Klein"
        }
    }

    var subtitle: String {
        switch self {
        case .midjourneyV7: return "Highest quality, slower"
        case .midjourneyV7Draft: return "Fast, good for prototyping"
        case .midjourneyV7SuperDraft: return "Fastest, lower quality"
        case .fluxPro: return "High quality alternative"
        case .fluxKontextPro: return "Context-aware generation"
        case .flux2Pro: return "High quality, ~10s"
        case .flux2Flex: return "Flexible settings"
        case .flux2Klein: return "Newest, fastest"
        }
    }

    /// Recommended timeout based on typical model response time
    var recommendedTimeout: TimeInterval {
        switch self {
        case .midjourneyV7: return 120
        case .midjourneyV7Draft: return 60
        case .midjourneyV7SuperDraft: return 30
        case .fluxPro: return 90
        case .fluxKontextPro: return 90
        case .flux2Pro: return 60
        case .flux2Flex: return 60
        case .flux2Klein: return 30
        }
    }
}

// MARK: - Instagram Image Sizes

/// Preset image sizes for common Instagram formats.
enum MetaGenImageSize {
    /// 1080x1080 — Feed post square
    case square

    /// 1080x1920 — Story / Reel
    case story

    /// Custom dimensions
    case custom(width: Int, height: Int)

    var width: Int {
        switch self {
        case .square: return 1080
        case .story: return 1080
        case .custom(let w, _): return w
        }
    }

    var height: Int {
        switch self {
        case .square: return 1080
        case .story: return 1920
        case .custom(_, let h): return h
        }
    }

    var displayName: String {
        switch self {
        case .square: return "Square (1080\u{00D7}1080)"
        case .story: return "Story (1080\u{00D7}1920)"
        case .custom(let w, let h): return "Custom (\(w)\u{00D7}\(h))"
        }
    }
}

// MARK: - Errors

enum MetaGenError: LocalizedError {
    case invalidURL
    case invalidResponse
    case networkError(Error)
    case apiError(String)
    case noImagesReturned
    case imageDecodeFailed
    case missingCredentials(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid MetaGen API URL"
        case .invalidResponse:
            return "Invalid response from MetaGen"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .apiError(let message):
            return "MetaGen API error: \(message)"
        case .noImagesReturned:
            return "No images returned from MetaGen"
        case .imageDecodeFailed:
            return "Failed to decode generated image"
        case .missingCredentials(let detail):
            return "Missing MetaGen credentials: \(detail)"
        }
    }
}

// MARK: - Response Models

/// Top-level response from the MetaGen image_generation endpoint.
/// Format: { "success": true, "response": [{ "prompt": "...", "uri": "https://..." }] }
private struct MetaGenResponse: Decodable {
    let success: Bool?
    let response: [MetaGenImageResult]?
    let images: [MetaGenImage]?
    let error: MetaGenResponseError?

    struct MetaGenImageResult: Decodable {
        let uri: String?
        let prompt: String?
    }

    struct MetaGenImage: Decodable {
        let url: String?
        let base64: String?

        enum CodingKeys: String, CodingKey {
            case url
            case base64 = "b64_json"
        }
    }

    struct MetaGenResponseError: Decodable {
        let message: String?
        let code: String?
    }
}

// MARK: - MetaGen Image Service (Actor)

/// Thread-safe API client for MetaGen image generation.
/// Uses the same actor-based pattern as `ApeAPIService`.
actor MetaGenImageService {
    static let shared = MetaGenImageService()

    private let baseURL = "https://interngraph.intern.facebook.com/metagen/image_generation/"
    private let config: MetaGenConfig

    private init() {
        self.config = .default
    }

    /// Initialize with custom configuration
    init(config: MetaGenConfig) {
        self.config = config
    }

    // MARK: - Image Generation

    /// Generate images from a text prompt.
    /// - Parameters:
    ///   - prompt: Text description of the desired image
    ///   - model: MetaGen model to use (default: V7 Draft for fast iteration)
    ///   - size: Image dimensions (default: 1080x1080 square)
    ///   - numImages: Number of images to generate (default: 1)
    /// - Returns: Array of generated UIImages
    func generateImages(
        prompt: String,
        model: MetaGenModel = .midjourneyV7Draft,
        size: MetaGenImageSize = .square,
        numImages: Int = 1
    ) async throws -> [UIImage] {
        try validateCredentials()

        guard var components = URLComponents(string: baseURL) else {
            throw MetaGenError.invalidURL
        }

        let params: [String: Any] = [
            "model": model.rawValue,
            "num_images": numImages,
            "width": size.width,
            "height": size.height,
        ]
        let paramsJSON = String(data: try JSONSerialization.data(withJSONObject: params), encoding: .utf8) ?? "{}"

        components.queryItems = [
            URLQueryItem(name: "caller", value: config.apiKey),
            URLQueryItem(name: "prompt", value: prompt),
            URLQueryItem(name: "parameters", value: paramsJSON),
        ]

        guard let url = components.url else {
            throw MetaGenError.invalidURL
        }

        print("🔍 [MetaGen Image] FULL URL: \(url.absoluteString)")
        print("🖼️ [MetaGen Image] Generating \(numImages) image(s) with \(model.displayName)")
        print("🖼️ [MetaGen Image] Size: \(size.width)x\(size.height)")
        logger.info("Generating \(numImages) image(s) with \(model.displayName)")

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(config.oauthToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = model.recommendedTimeout

        let (data, response) = try await URLSession.shared.data(for: request)

        let rawBody = String(data: data, encoding: .utf8) ?? "<non-utf8>"
        print("🖼️ [MetaGen Image] RAW RESPONSE (\(data.count) bytes): \(rawBody.prefix(500))")

        guard let httpResponse = response as? HTTPURLResponse else {
            logger.error("No HTTP response object returned")
            throw MetaGenError.invalidResponse
        }

        print("🖼️ [MetaGen Image] HTTP \(httpResponse.statusCode)")
        logger.info("HTTP \(httpResponse.statusCode), body: \(rawBody.prefix(300))")

        guard (200...299).contains(httpResponse.statusCode) else {
            if httpResponse.statusCode == 401 || httpResponse.statusCode == 403 {
                throw MetaGenError.apiError(
                    "Auth failed (HTTP \(httpResponse.statusCode)). Check Secrets.metaGenAppToken."
                )
            }
            logger.error("API error HTTP \(httpResponse.statusCode): \(rawBody.prefix(500))")
            throw MetaGenError.apiError("HTTP \(httpResponse.statusCode): \(rawBody.prefix(500))")
        }

        let metaGenResponse: MetaGenResponse
        do {
            metaGenResponse = try JSONDecoder().decode(MetaGenResponse.self, from: data)
        } catch {
            logger.error("Decode error: \(error). Raw: \(rawBody.prefix(500))")
            throw MetaGenError.apiError("Decode error: \(error.localizedDescription). Raw: \(rawBody.prefix(300))")
        }

        if let apiError = metaGenResponse.error, let message = apiError.message {
            throw MetaGenError.apiError(message)
        }

        var result: [UIImage] = []

        // New format: response[].uri
        if let responseItems = metaGenResponse.response {
            for (index, item) in responseItems.enumerated() {
                if let uriString = item.uri, let imageURL = URL(string: uriString) {
                    print("🖼️ [MetaGen Image] Downloading image \(index + 1) from uri...")
                    let uiImage = try await downloadImage(from: imageURL)
                    result.append(uiImage)
                    logger.info("Downloaded image \(index + 1)/\(responseItems.count)")
                }
            }
        }

        // Legacy format: images[].url or images[].b64_json
        if result.isEmpty, let images = metaGenResponse.images {
            for (index, imageData) in images.enumerated() {
                if let urlString = imageData.url, let imageURL = URL(string: urlString) {
                    let uiImage = try await downloadImage(from: imageURL)
                    result.append(uiImage)
                    logger.info("Downloaded image \(index + 1)/\(images.count)")
                } else if let base64String = imageData.base64,
                          let decodedData = Data(base64Encoded: base64String),
                          let uiImage = UIImage(data: decodedData) {
                    result.append(uiImage)
                    logger.info("Decoded base64 image \(index + 1)/\(images.count)")
                }
            }
        }

        guard !result.isEmpty else {
            throw MetaGenError.noImagesReturned
        }

        logger.info("Successfully generated \(result.count) image(s)")
        return result
    }

    /// Generate a single image (convenience wrapper).
    /// - Parameters:
    ///   - prompt: Text description of the desired image
    ///   - model: MetaGen model to use
    ///   - size: Image dimensions
    /// - Returns: The generated UIImage
    func generateImage(
        prompt: String,
        model: MetaGenModel = .midjourneyV7Draft,
        size: MetaGenImageSize = .square
    ) async throws -> UIImage {
        let images = try await generateImages(
            prompt: prompt, model: model, size: size, numImages: 1
        )
        guard let first = images.first else {
            throw MetaGenError.noImagesReturned
        }
        return first
    }

    // MARK: - Image Editing (source image + prompt)

    /// Edit an existing image with a text prompt via MetaGen.
    /// Sends the source image as base64 alongside the edit instruction.
    /// - Parameters:
    ///   - sourceImage: The original UIImage to edit
    ///   - prompt: Edit instruction (e.g. "make it snowy")
    ///   - model: MetaGen model to use (default: Flux Kontext Pro for editing)
    ///   - size: Output dimensions
    /// - Returns: The edited UIImage
    func editImage(
        sourceImage: UIImage,
        prompt: String,
        model: MetaGenModel = .fluxKontextPro,
        size: MetaGenImageSize = .story
    ) async throws -> UIImage {
        try validateCredentials()

        let maxDim: CGFloat = 1024
        let resized = resizeForUpload(sourceImage, maxDimension: maxDim)
        guard let jpegData = resized.jpegData(compressionQuality: 0.85) else {
            throw MetaGenError.imageDecodeFailed
        }

        // Step 1: Upload to Everstore
        print("🖼️ [MetaGen Edit] Step 1: Uploading source image...")
        let everstoreHandle = try await uploadToEverstore(imageData: jpegData)
        print("🖼️ [MetaGen Edit] Handle: \(everstoreHandle.prefix(80))...")

        // Step 2: Generate with source_images using the handle
        guard var components = URLComponents(string: baseURL) else {
            throw MetaGenError.invalidURL
        }

        let params: [String: Any] = [
            "model": model.rawValue,
            "num_images": 1,
            "source_images": [everstoreHandle],
        ]
        let paramsJSON = String(data: try JSONSerialization.data(withJSONObject: params), encoding: .utf8) ?? "{}"

        components.queryItems = [
            URLQueryItem(name: "caller", value: config.apiKey),
            URLQueryItem(name: "prompt", value: prompt),
            URLQueryItem(name: "parameters", value: paramsJSON),
        ]

        guard let url = components.url else {
            throw MetaGenError.invalidURL
        }

        print("🖼️ [MetaGen Edit] Step 2: GET /image_generation/ with source_images handle")
        print("🖼️ [MetaGen Edit] Model: \(model.rawValue)")
        print("🖼️ [MetaGen Edit] Prompt: \(prompt)")
        logger.info("Editing image with \(model.displayName)")

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(config.oauthToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = model.recommendedTimeout

        let (data, response) = try await URLSession.shared.data(for: request)

        let rawBody = String(data: data, encoding: .utf8) ?? "<non-utf8>"
        print("🖼️ [MetaGen Edit] RAW RESPONSE (\(data.count) bytes): \(rawBody.prefix(500))")

        guard let httpResponse = response as? HTTPURLResponse else {
            throw MetaGenError.invalidResponse
        }

        print("🖼️ [MetaGen Edit] HTTP \(httpResponse.statusCode)")

        guard (200...299).contains(httpResponse.statusCode) else {
            if httpResponse.statusCode == 401 || httpResponse.statusCode == 403 {
                throw MetaGenError.apiError(
                    "OAuth token expired (HTTP \(httpResponse.statusCode)). "
                    + "Refresh at internalfb.com/intern/oauth"
                )
            }
            throw MetaGenError.apiError("HTTP \(httpResponse.statusCode): \(rawBody.prefix(500))")
        }

        let metaGenResponse: MetaGenResponse
        do {
            metaGenResponse = try JSONDecoder().decode(MetaGenResponse.self, from: data)
        } catch {
            throw MetaGenError.apiError("Decode error: \(error.localizedDescription). Raw: \(rawBody.prefix(300))")
        }

        if let apiError = metaGenResponse.error, let message = apiError.message {
            throw MetaGenError.apiError(message)
        }

        // New format: response[].uri
        if let responseItems = metaGenResponse.response,
           let firstUri = responseItems.first?.uri,
           let imageURL = URL(string: firstUri) {
            print("🖼️ [MetaGen Edit] Downloading edited image from uri...")
            let result = try await downloadImage(from: imageURL)
            logger.info("Edit complete — downloaded \(Int(result.size.width))x\(Int(result.size.height))")
            return result
        }

        // Legacy format
        if let images = metaGenResponse.images, let imageData = images.first {
            if let urlString = imageData.url, let imageURL = URL(string: urlString) {
                let result = try await downloadImage(from: imageURL)
                logger.info("Edit complete — downloaded \(Int(result.size.width))x\(Int(result.size.height))")
                return result
            } else if let base64String = imageData.base64,
                      let decodedData = Data(base64Encoded: base64String),
                      let result = UIImage(data: decodedData) {
                logger.info("Edit complete — decoded \(Int(result.size.width))x\(Int(result.size.height))")
                return result
            }
        }

        throw MetaGenError.imageDecodeFailed
    }

    // MARK: - Everstore Upload

    private func uploadToEverstore(imageData: Data) async throws -> String {
        // Retry rupload -- the 412 "temporary failure" is marked retriable
        let maxRetries = 3
        let namespace = "metagen_playground"

        for attempt in 1...maxRetries {
            let sessionId = UUID().uuidString
            guard let url = URL(string: "https://rupload.facebook.com/\(namespace)/\(sessionId)") else {
                throw MetaGenError.invalidURL
            }

            print("🖼️ [Upload] Attempt \(attempt)/\(maxRetries) — \(namespace)/\(sessionId.prefix(8))...")

            // GET to init session
            var initRequest = URLRequest(url: url)
            initRequest.httpMethod = "GET"
            initRequest.setValue("OAuth \(config.oauthToken)", forHTTPHeaderField: "Authorization")
            initRequest.setValue("image/jpeg", forHTTPHeaderField: "X-Entity-Type")
            initRequest.setValue("\(imageData.count)", forHTTPHeaderField: "X-Entity-Length")
            initRequest.setValue("source.jpg", forHTTPHeaderField: "X-Entity-Name")
            initRequest.timeoutInterval = 15

            let (initData, initResponse) = try await URLSession.shared.data(for: initRequest)
            let initStatus = (initResponse as? HTTPURLResponse)?.statusCode ?? -1
            let initBody = String(data: initData, encoding: .utf8) ?? ""
            print("🖼️ [Upload] GET HTTP \(initStatus): \(initBody.prefix(200))")

            if initStatus == 412 {
                if attempt < maxRetries {
                    print("🖼️ [Upload] Retriable — waiting 2s before retry...")
                    try? await Task.sleep(for: .seconds(2))
                    continue
                }
            }

            guard (200...299).contains(initStatus) else {
                if attempt == maxRetries { break }
                continue
            }

            // POST the image bytes
            var uploadRequest = URLRequest(url: url)
            uploadRequest.httpMethod = "POST"
            uploadRequest.setValue("OAuth \(config.oauthToken)", forHTTPHeaderField: "Authorization")
            uploadRequest.setValue("image/jpeg", forHTTPHeaderField: "X-Entity-Type")
            uploadRequest.setValue("\(imageData.count)", forHTTPHeaderField: "X-Entity-Length")
            uploadRequest.setValue("0", forHTTPHeaderField: "Offset")
            uploadRequest.setValue("source.jpg", forHTTPHeaderField: "X-Entity-Name")
            uploadRequest.httpBody = imageData
            uploadRequest.timeoutInterval = 30

            let (data, response) = try await URLSession.shared.data(for: uploadRequest)
            let status = (response as? HTTPURLResponse)?.statusCode ?? -1
            let rawBody = String(data: data, encoding: .utf8) ?? ""
            print("🖼️ [Upload] POST HTTP \(status): \(rawBody.prefix(300))")

            if (200...299).contains(status),
               let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let handle = json["h"] as? String {
                print("🖼️ [Upload] SUCCESS — handle: \(handle.prefix(80))...")
                return handle
            }
        }

        // Fallback: try Graph API photo upload
        print("🖼️ [Upload] rupload failed — trying Graph API fallback...")
        return try await uploadViaGraphAPI(imageData: imageData)
    }

    private func uploadViaGraphAPI(imageData: Data) async throws -> String {
        let endpoints = [
            "https://graph.intern.facebook.com/me/photos",
            "https://graph.facebook.com/me/photos",
        ]

        for endpoint in endpoints {
            guard let url = URL(string: endpoint) else { continue }

            let boundary = UUID().uuidString
            var body = Data()
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"published\"\r\n\r\nfalse\r\n".data(using: .utf8)!)
            body.append("--\(boundary)\r\n".data(using: .utf8)!)
            body.append("Content-Disposition: form-data; name=\"source\"; filename=\"source.jpg\"\r\n".data(using: .utf8)!)
            body.append("Content-Type: image/jpeg\r\n\r\n".data(using: .utf8)!)
            body.append(imageData)
            body.append("\r\n--\(boundary)--\r\n".data(using: .utf8)!)

            var request = URLRequest(url: url)
            request.httpMethod = "POST"
            request.setValue("Bearer \(config.oauthToken)", forHTTPHeaderField: "Authorization")
            request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
            request.httpBody = body
            request.timeoutInterval = 30

            do {
                let (data, response) = try await URLSession.shared.data(for: request)
                let status = (response as? HTTPURLResponse)?.statusCode ?? -1
                let rawBody = String(data: data, encoding: .utf8) ?? ""
                print("🖼️ [Graph Upload] \(endpoint) HTTP \(status): \(rawBody.prefix(300))")

                if (200...299).contains(status),
                   let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
                    // Could be "id", "photo_id", or "post_id"
                    if let photoId = json["id"] as? String {
                        print("🖼️ [Graph Upload] SUCCESS — ID: \(photoId)")
                        return photoId
                    }
                    // Dump full response so we can see what's available
                    print("🖼️ [Graph Upload] Full JSON: \(json)")
                }
            } catch {
                print("🖼️ [Graph Upload] \(endpoint) error: \(error.localizedDescription)")
            }
        }

        throw MetaGenError.apiError("Image upload failed — could not get image URL/handle for source_images.")
    }

    private func resizeForUpload(_ image: UIImage, maxDimension: CGFloat) -> UIImage {
        let size = image.size
        let scale = min(maxDimension / size.width, maxDimension / size.height)
        if scale >= 1 { return image }
        let newSize = CGSize(width: size.width * scale, height: size.height * scale)
        let renderer = UIGraphicsImageRenderer(size: newSize)
        return renderer.image { _ in
            image.draw(in: CGRect(origin: .zero, size: newSize))
        }
    }

    // MARK: - Instagram Convenience Methods

    /// Generate an Instagram feed post image (1080x1080 square).
    func generateFeedImage(
        prompt: String,
        model: MetaGenModel = .midjourneyV7Draft
    ) async throws -> UIImage {
        try await generateImage(prompt: prompt, model: model, size: .square)
    }

    /// Generate an Instagram story image (1080x1920).
    func generateStoryImage(
        prompt: String,
        model: MetaGenModel = .midjourneyV7Draft
    ) async throws -> UIImage {
        try await generateImage(prompt: prompt, model: model, size: .story)
    }

    // MARK: - Private Helpers

    private func validateCredentials() throws {
        if config.apiKey.isEmpty || config.apiKey == "YOUR_METAGEN_API_KEY" {
            throw MetaGenError.missingCredentials(
                "API key not set. Get one at fburl.com/metagen_keys"
            )
        }
        if config.oauthToken.isEmpty || config.oauthToken == "YOUR_OAUTH_TOKEN" {
            throw MetaGenError.missingCredentials(
                "OAuth token not set. Get one at internalfb.com/intern/oauth"
            )
        }
    }

    private func downloadImage(from url: URL) async throws -> UIImage {
        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw MetaGenError.apiError(
                "Failed to download image from \(url.absoluteString)"
            )
        }

        guard let image = UIImage(data: data) else {
            throw MetaGenError.imageDecodeFailed
        }

        return image
    }
}

// MARK: - MetaGen ViewModel

/// View-facing interface for MetaGen image generation.
/// Wraps the `MetaGenImageService` actor with @Published state for SwiftUI views.
@MainActor
class MetaGenViewModel: ObservableObject {
    @Published var generatedImages: [UIImage] = []
    @Published var selectedImage: UIImage?
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var selectedModel: MetaGenModel = .midjourneyV7Draft
    @Published var selectedSize: MetaGenImageSize = .square

    // MARK: - Image Generation

    /// Generate a single image from a text prompt
    func generateImage(prompt: String) {
        isLoading = true
        errorMessage = nil

        Task {
            do {
                let image = try await MetaGenImageService.shared.generateImage(
                    prompt: prompt,
                    model: selectedModel,
                    size: selectedSize
                )
                self.generatedImages = [image]
                self.selectedImage = image
            } catch let error as MetaGenError {
                self.errorMessage = error.errorDescription
            } catch {
                self.errorMessage = error.localizedDescription
            }
            self.isLoading = false
        }
    }

    /// Generate multiple images from a text prompt
    func generateImages(prompt: String, count: Int = 4) {
        isLoading = true
        errorMessage = nil

        Task {
            do {
                let images = try await MetaGenImageService.shared.generateImages(
                    prompt: prompt,
                    model: selectedModel,
                    size: selectedSize,
                    numImages: count
                )
                self.generatedImages = images
                self.selectedImage = images.first
            } catch let error as MetaGenError {
                self.errorMessage = error.errorDescription
            } catch {
                self.errorMessage = error.localizedDescription
            }
            self.isLoading = false
        }
    }

    // MARK: - Instagram Convenience

    /// Generate a feed post image (1080x1080)
    func generateFeedImage(prompt: String) {
        selectedSize = .square
        generateImage(prompt: prompt)
    }

    /// Generate a story image (1080x1920)
    func generateStoryImage(prompt: String) {
        selectedSize = .story
        generateImage(prompt: prompt)
    }

    /// Clear all generated images and errors
    func clearImages() {
        generatedImages.removeAll()
        selectedImage = nil
        errorMessage = nil
    }
}
