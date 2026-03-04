//
//  ApeModels.swift
//  Project Dolly
//
//  APE API request and response models for text generation,
//  image generation, and image editing.
//

import Foundation

// MARK: - Text Generation Request

struct ApeTextRequest: Codable {
    let name: String
    let user: String
    let modelApiName: String
    let stream: Bool

    enum CodingKeys: String, CodingKey {
        case name, user, stream
        case modelApiName = "model_api_name"
    }

    init(prompt: String, model: String = "llama4-maverick") {
        self.name = "llm-text-gen"
        self.user = prompt
        self.modelApiName = model
        self.stream = false
    }
}

// MARK: - Image Generation Request

struct ApeImageRequest: Codable {
    let name: String
    let modelApiName: String
    let user: String
    let outputType: String

    enum CodingKeys: String, CodingKey {
        case name, user
        case modelApiName = "model_api_name"
        case outputType = "output_type"
    }

    init(prompt: String) {
        self.name = "llm-image-gen"
        self.modelApiName = "nano-banana"
        self.user = prompt
        self.outputType = "base64"
    }
}

// MARK: - Image Edit Request

struct ApeEditRequest: Codable {
    let name: String
    let modelApiName: String
    let user: String
    let outputType: String
    let attachment: [String]

    enum CodingKeys: String, CodingKey {
        case name, user, attachment
        case modelApiName = "model_api_name"
        case outputType = "output_type"
    }

    init(prompt: String, imageDataURI: String) {
        self.name = "llm-image-gen"
        self.modelApiName = "nano-banana"
        self.user = prompt
        self.outputType = "file_id"
        self.attachment = [imageDataURI]
    }
}

// MARK: - Image Edit Response

struct ApeEditResponse: Codable {
    let cid: String?
    let result: EditResult?
    let error: String?

    struct EditResult: Codable {
        let fileId: [String]?

        enum CodingKeys: String, CodingKey {
            case fileId = "file_id"
        }
    }

    var firstFileId: String? {
        result?.fileId?.first
    }

    var hasError: Bool {
        error != nil && !error!.isEmpty
    }
}

// MARK: - Unified Response

struct ApeResponse: Codable {
    let cid: String?
    let result: AnyCodable?
    let lastOutput: String?
    let error: String?

    enum CodingKeys: String, CodingKey {
        case cid, result, error
        case lastOutput = "last_output"
    }

    /// Get text output for chat responses
    var textOutput: String? {
        if let str = result?.value as? String {
            return str
        }
        return lastOutput
    }

    /// Get base64 image data for image responses
    var base64ImageData: String? {
        if let dict = result?.value as? [String: Any],
           let base64Array = dict["base64"] as? [String],
           let first = base64Array.first {
            return first
        }
        return nil
    }

    var hasError: Bool {
        error != nil && !error!.isEmpty
    }
}

// MARK: - Vision Chat Request (OpenAI-compatible /models/v1/chat/completions)

struct ApeVisionChatRequest: Encodable {
    let model: String
    let messages: [VisionMessage]
    let maxTokens: Int

    enum CodingKeys: String, CodingKey {
        case model, messages
        case maxTokens = "max_tokens"
    }

    struct VisionMessage: Encodable {
        let role: String
        let content: [ContentPart]
    }

    /// A content part: either text or an image_url
    enum ContentPart: Encodable {
        case text(String)
        case imageURL(url: String, detail: String)

        func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            switch self {
            case .text(let text):
                try container.encode("text", forKey: .type)
                try container.encode(text, forKey: .text)
            case .imageURL(let url, let detail):
                try container.encode("image_url", forKey: .type)
                let imageObj = ImageURLObject(url: url, detail: detail)
                try container.encode(imageObj, forKey: .imageURL)
            }
        }

        enum CodingKeys: String, CodingKey {
            case type, text
            case imageURL = "image_url"
        }

        struct ImageURLObject: Encodable {
            let url: String
            let detail: String
        }
    }

    init(prompt: String, imageDataURI: String, model: String = "gemini-2.5-flash", maxTokens: Int = 4096) {
        self.model = model
        self.maxTokens = maxTokens
        self.messages = [
            VisionMessage(role: "user", content: [
                .text(prompt),
                .imageURL(url: imageDataURI, detail: "high")
            ])
        ]
    }
}

// MARK: - Vision Chat Response (OpenAI-compatible)

struct ApeVisionChatResponse: Decodable {
    let id: String?
    let choices: [Choice]?
    let error: String?

    struct Choice: Decodable {
        let index: Int?
        let message: Message?
        let finishReason: String?

        enum CodingKeys: String, CodingKey {
            case index, message
            case finishReason = "finish_reason"
        }
    }

    struct Message: Decodable {
        let role: String?
        let content: String?
    }

    /// Extract the assistant's text response
    var textOutput: String? {
        choices?.first?.message?.content
    }

    var hasError: Bool {
        error != nil && !error!.isEmpty
    }
}

// MARK: - Helper for Dynamic JSON

struct AnyCodable: Codable {
    let value: Any

    init(_ value: Any) {
        self.value = value
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if let str = try? container.decode(String.self) {
            value = str
        } else if let dict = try? container.decode([String: AnyCodable].self) {
            value = dict.mapValues { $0.value }
        } else if let arr = try? container.decode([AnyCodable].self) {
            value = arr.map { $0.value }
        } else if let num = try? container.decode(Double.self) {
            value = num
        } else if let bool = try? container.decode(Bool.self) {
            value = bool
        } else {
            value = ""
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        if let str = value as? String {
            try container.encode(str)
        } else if let num = value as? Double {
            try container.encode(num)
        } else if let bool = value as? Bool {
            try container.encode(bool)
        }
    }
}
