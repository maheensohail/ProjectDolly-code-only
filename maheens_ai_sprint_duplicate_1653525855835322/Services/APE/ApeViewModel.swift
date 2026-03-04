//
//  ApeViewModel.swift
//  Project Dolly
//
//  ViewModel for APE AI capabilities: chat, image generation,
//  and image editing. Provides a simple interface for views.
//

import Combine
import SwiftUI

@MainActor
class ApeViewModel: ObservableObject {
    @Published var chatResponse: String?
    @Published var generatedImage: UIImage?
    @Published var isLoading = false
    @Published var isEditing = false
    @Published var errorMessage: String?

    // MARK: - Recommended Models

    /// Curated list of recommended models for easy selection.
    /// For the full list of 60+ models, pass any model ID string directly
    /// to `chat(prompt:modelId:)`.
    enum Model: String, CaseIterable {
        // Llama (Meta)
        case llamaMaverick = "llama4-maverick"
        case llamaScout = "llama4-scout"
        case llama70b = "llama-70b"

        // Claude (Anthropic)
        case claudeHaiku = "claude-haiku-3.5"
        case claudeSonnet = "claude-sonnet-4"
        case claudeSonnet45 = "claude-sonnet-4.5"

        // GPT (OpenAI)
        case gpt4o = "gpt-4o"
        case gpt5 = "gpt-5"
        case o3 = "o3"

        // Gemini (Google)
        case geminiFlash = "gemini-2.5-flash"
        case geminiPro = "gemini-2.5-pro"

        // Other
        case deepseekR1 = "deepseek-r1"

        var displayName: String {
            switch self {
            case .llamaMaverick: return "Llama 4 Maverick"
            case .llamaScout: return "Llama 4 Scout"
            case .llama70b: return "Llama 70B"
            case .claudeHaiku: return "Claude 3.5 Haiku"
            case .claudeSonnet: return "Claude 4 Sonnet"
            case .claudeSonnet45: return "Claude 4.5 Sonnet"
            case .gpt4o: return "GPT-4o"
            case .gpt5: return "GPT-5"
            case .o3: return "o3 (Reasoning)"
            case .geminiFlash: return "Gemini 2.5 Flash"
            case .geminiPro: return "Gemini 2.5 Pro"
            case .deepseekR1: return "DeepSeek R1"
            }
        }
    }

    // MARK: - Chat / Text Generation

    /// Chat using a recommended model enum value
    func chat(prompt: String, model: Model = .llamaMaverick) {
        chat(prompt: prompt, modelId: model.rawValue)
    }

    /// Chat using any model ID string (supports all 60+ models)
    func chat(prompt: String, modelId: String) {
        isLoading = true
        errorMessage = nil
        chatResponse = nil

        Task {
            do {
                let response = try await ApeAPIService.shared.chat(
                    prompt: prompt,
                    model: modelId
                )
                self.chatResponse = response
            } catch let error as ApeAPIError {
                self.errorMessage = error.errorDescription
            } catch {
                self.errorMessage = error.localizedDescription
            }
            self.isLoading = false
        }
    }

    // MARK: - Image Generation

    /// Generate an image from a text prompt
    func generateImage(prompt: String) {
        isLoading = true
        errorMessage = nil
        generatedImage = nil

        Task {
            do {
                let data = try await ApeAPIService.shared.generateImage(prompt: prompt)
                self.generatedImage = UIImage(data: data)
            } catch let error as ApeAPIError {
                self.errorMessage = error.errorDescription
            } catch {
                self.errorMessage = error.localizedDescription
            }
            self.isLoading = false
        }
    }

    // MARK: - Image Editing

    /// Edit the currently generated image with a text prompt
    func editImage(prompt: String) {
        guard let currentImage = generatedImage else {
            errorMessage = "No image to edit"
            return
        }

        isEditing = true
        errorMessage = nil

        Task {
            do {
                let imageData = try await ApeAPIService.shared.editImage(
                    image: currentImage,
                    prompt: prompt
                )
                if let editedImage = UIImage(data: imageData) {
                    self.generatedImage = editedImage
                } else {
                    self.errorMessage = "Failed to decode edited image"
                }
            } catch let error as ApeAPIError {
                self.errorMessage = error.errorDescription
            } catch {
                self.errorMessage = error.localizedDescription
            }
            self.isEditing = false
        }
    }

    /// Edit a specific image with a text prompt
    func editImage(image: UIImage, prompt: String) {
        isEditing = true
        errorMessage = nil

        Task {
            do {
                let imageData = try await ApeAPIService.shared.editImage(
                    image: image,
                    prompt: prompt
                )
                if let editedImage = UIImage(data: imageData) {
                    self.generatedImage = editedImage
                } else {
                    self.errorMessage = "Failed to decode edited image"
                }
            } catch let error as ApeAPIError {
                self.errorMessage = error.errorDescription
            } catch {
                self.errorMessage = error.localizedDescription
            }
            self.isEditing = false
        }
    }
}
