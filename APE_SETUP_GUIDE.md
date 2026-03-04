# APE API Integration Guide

A comprehensive guide for integrating APE (AI Prototyping Environment) into your mobile prototype. Supports **image generation**, **image editing**, and **multi-model chat/text generation** (Claude, GPT, Llama, Gemini, and more).

---

## 🚀 Quick Start (for AI Assistants like Cursor)

> **AI Assistant Instructions**: Follow these steps to integrate APE. This guide covers three capabilities:
> 1. **Image Generation** - Generate images from text prompts
> 2. **Image Editing** - Modify existing images with text prompts
> 3. **Chat/Text Generation** - Route LLM requests through multiple model providers

### Before You Begin

1. **Get an API key** from your team or the APE platform
2. **Choose your platform**: [Android](#android-setup) or [iOS](#ios-setup)
3. **Choose your capability**: [Image Generation](#image-generation) or [Chat Generation](#chat-text-generation)

---

## Table of Contents

- [API Reference](#api-reference)
- [Available Models](#available-models)
- [Android Setup](#android-setup)
- [iOS Setup](#ios-setup)
- [Image Generation](#image-generation)
- [Image Editing](#image-editing)
- [Chat/Text Generation](#chat-text-generation)
- [Prompt Tips](#prompt-tips)
- [Troubleshooting](#troubleshooting)
- [AI Assistant Implementation Guide](#ai-assistant-implementation-guide)

---

## API Reference

Both platforms use the same API endpoint for all tasks.

### Endpoint
```
POST https://api.wearables-ape.io/conversations/sync
```

### Authentication
```
Authorization: Bearer YOUR_API_KEY
Content-Type: application/json
```

### Task Types

| Task | Purpose | Key Model |
|------|---------|-----------|
| `llm-text-gen` | Chat/text completion | Any LLM (Claude, GPT, Llama, etc.) |
| `llm-image-gen` | Image generation | `nano-banana` |
| `llm-image-gen` | Image editing | `nano-banana` (with `attachment` + `output_type: file_id`) |

---

## Available Models

> **Last Updated:** January 2026  
> **API Endpoint:** `GET https://api.wearables-ape.io/models?format=natetron`  
> **Android Registry:** `com.example.chatapp.ai.model.ModelRegistry`

### Quick Reference - Recommended Models

| Use Case | Model ID | Why |
|----------|----------|-----|
| **Fast prototyping** | `llama4-maverick` | Best balance of speed & quality |
| **High quality** | `claude-sonnet-4.5` or `gpt-5` | Latest flagship models |
| **Vision/Image input** | `llama-3.2-90b` or `gemini-2.5-pro` | Strong multimodal |
| **Reasoning tasks** | `o3` or `deepseek-r1` | Specialized for reasoning |
| **Ultra-fast** | `gemini-2.5-flash-lite` or `gpt-5-nano` | Minimal latency |
| **Meta internal** | `mg-llama-agentic-yonder` | Wearables-optimized Llama 4 |

---

### Claude (Anthropic)

| Model ID | Description | Features |
|----------|-------------|----------|
| `claude` | Claude 3 Haiku | Text, Image, Functions, Streaming |
| `claude-haiku` | Claude 3 Haiku | Text, Image, Functions, Streaming |
| `claude-haiku-3.5` | Claude 3.5 Haiku | Text, Image, Functions, Streaming |
| `claude-haiku-4.5` | Claude 4.5 Haiku | Text, Image, Functions, Streaming |
| `claude-opus` | Claude 3 Opus | Text, Image, Functions, Streaming |
| `claude-opus-4` | Claude 4 Opus | Text, Image, Functions, Streaming |
| `claude-opus-4.1` | Claude 4.1 Opus | Text, Image, Functions, Streaming |
| `claude-sonnet` | Claude 3.5 Sonnet | Text, Image, Functions, Streaming |
| `claude-sonnet-3` | Claude 3 Sonnet | Text, Image, Functions, Streaming |
| `claude-sonnet-3.5` | Claude 3.5 Sonnet | Text, Image, Functions, Streaming |
| `claude-sonnet-3.7` | Claude 3.7 Sonnet | Text, Image, Functions, Streaming |
| `claude-sonnet-4` | Claude 4 Sonnet | Text, Image, Functions, Streaming |
| `claude-sonnet-4.5` | Claude 4.5 Sonnet ⭐ | Text, Image, Functions, Streaming |

### GPT (OpenAI)

| Model ID | Description | Features |
|----------|-------------|----------|
| `gpt-4o` | GPT-4o | Text, Image, Functions, Streaming |
| `gpt-4o-mini` | GPT-4o Mini | Text, Image, Functions, Streaming |
| `gpt-4.1` | GPT-4.1 | Text, Image, Functions, Streaming |
| `gpt-4.1-mini` | GPT-4.1 Mini | Text, Image, Functions, Streaming |
| `gpt-4.1-nano` | GPT-4.1 Nano | Text, Image, Functions, Streaming |
| `gpt-5` | GPT-5 ⭐ | Text, Image, Functions, Streaming |
| `gpt-5-chat` | GPT-5 Chat | Text, Image, Functions, Streaming |
| `gpt-5-mini` | GPT-5 Mini | Text, Image, Functions, Streaming |
| `gpt-5-nano` | GPT-5 Nano | Text, Image, Functions, Streaming |
| `gpt-5.1` | GPT-5.1 | Text, Image, Functions, Streaming |
| `gpt-5.2` | GPT-5.2 | Text, Image, Functions, Streaming |
| `gpt-5.2-chat` | GPT-5.2 Chat | Text, Image, Functions, Streaming |
| `gpt-o1-mini` | GPT-o1 Mini | Text, Image, Functions, Streaming |
| `o3` | GPT o3 (Reasoning) ⭐ | Text, Image, Functions, Streaming |
| `gpt-oss-20b` | GPT OSS 20B | Text, Image, Functions, Streaming |
| `gpt-oss-120b` | GPT OSS 120B | Text, Image, Functions, Streaming |

### Gemini (Google)

| Model ID | Description | Features |
|----------|-------------|----------|
| `gemini-1.5-flash` | Gemini 1.5 Flash | Text, Image, Functions, Streaming |
| `gemini-2.0-flash` | Gemini 2.0 Flash | Text, Image, Functions, Streaming |
| `gemini-2.0-flash-lite` | Gemini 2.0 Flash Lite | Text, Image, Functions, Streaming |
| `gemini-2.5-flash` | Gemini 2.5 Flash ⭐ | Text, Image, Functions, Streaming |
| `gemini-2.5-flash-lite` | Gemini 2.5 Flash Lite | Text, Image, Functions, Streaming |
| `gemini-2.5-flash-image` | Gemini 2.5 Flash Image (Nano Banana) | Text, Image, Functions, Streaming |
| `gemini-2.5-pro` | Gemini 2.5 Pro | Text, Image, Functions, Streaming |
| `gemini-3-flash-preview` | Gemini 3 Flash (Preview) | Text, Image, Functions, Streaming |
| `gemini-3-pro-preview` | Gemini 3 Pro (Preview) | Text, Image, Functions, Streaming |

### Llama (Meta)

| Model ID | Description | Features |
|----------|-------------|----------|
| `llama` | Llama 3.1 8B Instruct | Text, Streaming |
| `llama-8b` | Llama 3.1 8B Instruct | Text, Streaming |
| `llama-70b` | Llama 3.1 70B Instruct | Text, Streaming |
| `llama-405b` | Llama 3.1 405B Instruct | Text, Streaming |
| `llama-3.2-1b` | Llama 3.2 1B Instruct | Text, Streaming |
| `llama-3.2-3b` | Llama 3.2 3B Instruct | Text, Streaming |
| `llama-3.2-11b` | Llama 3.2 11B Instruct | Text, Image, Functions, Streaming |
| `llama-3.2-90b` | Llama 3.2 90B Instruct | Text, Image, Functions, Streaming |
| `llama-3.3-70b` | Llama 3.3 70B Instruct | Text, Image, Functions, Streaming |
| `llama4-maverick` | Llama 4 Maverick 17B ⭐ | Text, Image, Functions, Streaming |
| `llama4-scout` | Llama 4 Scout 17B | Text, Image, Functions, Streaming |
| `meta-llama4-maverick` | Llama 4 Maverick (Llama API) | Text, Image, Functions, Streaming |

### MetaGen (Meta Internal)

| Model ID | Description | Features |
|----------|-------------|----------|
| `mg-llama-agentic-yonder` | Llama 4 Wearables Agentic Yonder 17B ⭐ | Text, Image, Functions |
| `mg-llama-agentic-yonder-demo` | Llama 4 Wearables Agentic Yonder 17B Demo | Text, Image, Functions |
| `mg-llama-scout-17b` | Llama 4 Scout 17B (Metagen) | Text, Image, Functions |

### Accelerated / Specialized

| Model ID | Description | Features | Gated |
|----------|-------------|----------|-------|
| `deepseek-r1` | DeepSeek R1 (Reasoning) | Text, Streaming | ❌ |
| `groq-llama3.3-70b` | Llama 3.3 70B (Groq) | Text, Image, Functions, Streaming | ⚠️ Yes |
| `groq-llama4-scout` | Llama 4 Scout (Groq) | Text, Image, Functions, Streaming | ⚠️ Yes |
| `groq-deepseek-r1-distill-llama-70b` | DeepSeek R1 Distill Llama 70B (Groq) | Text, Image, Functions, Streaming | ⚠️ Yes |
| `cerebras-llama3.3-70b` | Llama 3.3 70B (Cerebras) | Text, Functions, Streaming | ⚠️ Yes |

> **Note:** Gated models (⚠️) may require additional permissions or have rate limits.

---

### Image Generation Models

| Model | Task | Status | Notes |
|-------|------|--------|-------|
| `nano-banana` | `llm-image-gen` | ✅ Working | Returns base64, best for prototypes |
| `gemini-2.5-flash-image` | `llm-image-gen` | ✅ Working | Alternative image model |

---

## Android Setup

### Step 1: Add Your API Key

In `local.properties` (don't commit this file!):
```properties
APE_API_KEY=your-api-key-here
```

### Step 2: Add Dependencies

In `app/build.gradle.kts`:
```kotlin
dependencies {
    // HTTP Client
    implementation("com.squareup.retrofit2:retrofit:2.9.0")
    implementation("com.squareup.retrofit2:converter-gson:2.9.0")
    implementation("com.squareup.okhttp3:okhttp:4.12.0")
    implementation("com.squareup.okhttp3:logging-interceptor:4.12.0")
    implementation("com.google.code.gson:gson:2.10.1")
    
    // Image loading (for displaying generated images)
    implementation("io.coil-kt:coil-compose:2.5.0")
}
```

### Step 3: Expose API Key to Code

In `app/build.gradle.kts` android block:
```kotlin
android {
    defaultConfig {
        val properties = java.util.Properties()
        val localPropertiesFile = rootProject.file("local.properties")
        if (localPropertiesFile.exists()) {
            localPropertiesFile.inputStream().use { properties.load(it) }
        }
        buildConfigField("String", "APE_API_KEY", "\"${properties.getProperty("APE_API_KEY", "")}\"")
    }
    
    buildFeatures {
        buildConfig = true
    }
}
```

### Step 4: Create API Models

Create these files in your project:

#### `ApeRequest.kt` - For text generation
```kotlin
package com.yourapp.api.model

import com.google.gson.annotations.SerializedName

/**
 * Request model for APE text/chat generation.
 * Uses the llm-text-gen task to route to various LLM providers.
 */
data class ApeRequest(
    @SerializedName("name")
    val name: String = "llm-text-gen",
    
    @SerializedName("user")
    val user: String,
    
    @SerializedName("model_api_name")
    val modelApiName: String,
    
    @SerializedName("stream")
    val stream: Boolean = false,
    
    @SerializedName("outputVariableName")
    val outputVariableName: String = "last_output",
)
```

#### `ApeImageRequest.kt` - For image generation
```kotlin
package com.yourapp.api.model

import com.google.gson.annotations.SerializedName

/**
 * Request model for APE image generation.
 * Uses nano-banana model for best results.
 */
data class ApeImageRequest(
    @SerializedName("name")
    val name: String = "llm-image-gen",
    
    @SerializedName("model_api_name")
    val modelApiName: String = "nano-banana",
    
    @SerializedName("user")
    val user: String,
    
    @SerializedName("output_type")
    val outputType: String = "base64",
)
```

#### `ApeResponse.kt` - Unified response model
```kotlin
package com.yourapp.api.model

import com.google.gson.annotations.SerializedName

/**
 * Response model for APE API.
 * Handles both text and image responses.
 */
data class ApeResponse(
    @SerializedName("cid")
    val conversationId: String? = null,
    
    @SerializedName("result")
    val result: Any? = null,
    
    @SerializedName("last_output")
    val lastOutput: String? = null,
    
    @SerializedName("error")
    val error: String? = null,
) {
    /**
     * Get text output (for llm-text-gen).
     */
    fun getOutputValue(): String? {
        return when (result) {
            is String -> result
            is List<*> -> (result as? List<*>)?.firstOrNull()?.toString()
            else -> lastOutput
        }
    }

    /**
     * Get base64 image data (for llm-image-gen).
     * Response format: { "result": { "base64": ["image_data_here"] } }
     */
    @Suppress("UNCHECKED_CAST")
    fun getBase64ImageData(): String? {
        if (result is Map<*, *>) {
            val resultMap = result as Map<String, Any?>
            val base64Value = resultMap["base64"]
            if (base64Value is List<*> && base64Value.isNotEmpty()) {
                return base64Value.first() as? String
            }
        }
        return null
    }
    
    fun hasError(): Boolean = !error.isNullOrBlank()
}
```

### Step 5: Create API Service

```kotlin
package com.yourapp.api

import com.yourapp.api.model.ApeImageRequest
import com.yourapp.api.model.ApeRequest
import com.yourapp.api.model.ApeResponse
import retrofit2.http.Body
import retrofit2.http.POST

interface ApeApiService {
    /**
     * Generate text/chat completion via LLM.
     */
    @POST("conversations/sync")
    suspend fun generateContent(@Body request: ApeRequest): ApeResponse

    /**
     * Generate an image.
     */
    @POST("conversations/sync")
    suspend fun generateImage(@Body request: ApeImageRequest): ApeResponse
}
```

### Step 6: Create API Client

```kotlin
package com.yourapp.api

import com.yourapp.BuildConfig
import okhttp3.OkHttpClient
import okhttp3.logging.HttpLoggingInterceptor
import retrofit2.Retrofit
import retrofit2.converter.gson.GsonConverterFactory
import java.util.concurrent.TimeUnit

object ApeApiClient {
    
    private const val BASE_URL = "https://api.wearables-ape.io/"
    
    private val okHttpClient: OkHttpClient by lazy {
        OkHttpClient.Builder()
            .addInterceptor { chain ->
                val request = chain.request().newBuilder()
                    .addHeader("Authorization", "Bearer ${BuildConfig.APE_API_KEY}")
                    .addHeader("Content-Type", "application/json")
                    .build()
                chain.proceed(request)
            }
            .addInterceptor(
                HttpLoggingInterceptor().apply {
                    level = if (BuildConfig.DEBUG) {
                        HttpLoggingInterceptor.Level.BODY
                    } else {
                        HttpLoggingInterceptor.Level.NONE
                    }
                }
            )
            // LLM and image generation can be slow
            .connectTimeout(60, TimeUnit.SECONDS)
            .readTimeout(60, TimeUnit.SECONDS)
            .writeTimeout(60, TimeUnit.SECONDS)
            .build()
    }
    
    val service: ApeApiService by lazy {
        Retrofit.Builder()
            .baseUrl(BASE_URL)
            .client(okHttpClient)
            .addConverterFactory(GsonConverterFactory.create())
            .build()
            .create(ApeApiService::class.java)
    }
}
```

### Step 7: Use in Your Code

#### Chat/Text Generation
```kotlin
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext

suspend fun chat(prompt: String, model: String = "llama4-maverick"): String? {
    return withContext(Dispatchers.IO) {
        try {
            val request = ApeRequest(
                user = prompt,
                modelApiName = model,
            )
            val response = ApeApiClient.service.generateContent(request)
            
            if (response.hasError()) {
                Log.e("APE", "Error: ${response.error}")
                return@withContext null
            }
            
            response.getOutputValue()
        } catch (e: Exception) {
            Log.e("APE", "Chat failed", e)
            null
        }
    }
}

// Usage examples:
val response1 = chat("What is the capital of France?")
val response2 = chat("Explain quantum computing", model = "claude-sonnet-4")
val response3 = chat("Write a haiku about coding", model = "gpt-4o")
```

### Using ModelRegistry (This Codebase)

This codebase includes a `ModelRegistry` singleton that provides centralized access to all 60+ models with search, filtering, and categorization:

```kotlin
import com.example.chatapp.ai.model.ModelRegistry
import com.example.chatapp.ai.model.ModelProvider

// Inject the registry
@Inject lateinit var modelRegistry: ModelRegistry

// Get all models
val allModels = modelRegistry.allModels

// Get curated recommended models
val recommended = modelRegistry.recommendedModels

// Get Llama-only models (for Meta AI)
val llamaModels = modelRegistry.llamaModels

// Get models for diversity mode (persona assignment)
val diversityModels = modelRegistry.diversityModels

// Look up a specific model
val model = modelRegistry.getModelById("claude-sonnet-4.5")

// Search models
val results = modelRegistry.searchModels("claude")
```

**Key Data Classes:**
- `AiModel` - Model with id, displayName, description, provider, features, flags
- `ImageGenModel` - Simpler model for image generation (id, displayName, description, isRecommended)
- `ModelProvider` - Enum: LLAMA, CLAUDE, GPT, GEMINI, METAGEN, ACCELERATED, IMAGE_GEN, OTHER
- `ModelFeature` - Enum: TEXT, IMAGE_INPUT, FUNCTIONS, STREAMING

**Registry Methods:**
- `modelRegistry.allModels` - All 60+ chat models
- `modelRegistry.imageGenModels` - Image generation models (Nano Banana, Gemini 2.5 Flash Image)
- `modelRegistry.getImageGenModelById(id)` - Get image model by ID

#### Image Generation
```kotlin
suspend fun generateImage(prompt: String): String? {
    return withContext(Dispatchers.IO) {
        try {
            val request = ApeImageRequest(user = prompt)
            val response = ApeApiClient.service.generateImage(request)
            
            if (response.hasError()) {
                Log.e("APE", "Error: ${response.error}")
                return@withContext null
            }
            
            response.getBase64ImageData()
        } catch (e: Exception) {
            Log.e("APE", "Image generation failed", e)
            null
        }
    }
}
```

---

## iOS Setup

### Step 1: Store Your API Key

Create `Secrets.swift` (add to `.gitignore`!):
```swift
// Secrets.swift - DO NOT COMMIT
enum Secrets {
    static let apeApiKey = "your-api-key-here"
}
```

### Step 2: Create Data Models

```swift
// ApeModels.swift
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

// Helper for dynamic JSON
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
        } else {
            value = ""
        }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        if let str = value as? String {
            try container.encode(str)
        }
    }
}
```

### Step 3: Create API Service

```swift
// ApeAPIService.swift
import Foundation

enum ApeAPIError: Error {
    case invalidURL
    case invalidResponse
    case networkError(Error)
    case apiError(String)
}

actor ApeAPIService {
    static let shared = ApeAPIService()
    
    private let baseURL = "https://api.wearables-ape.io/"
    private let apiKey: String
    
    private init() {
        self.apiKey = Secrets.apeApiKey
    }
    
    // MARK: - Chat/Text Generation
    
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
    
    // MARK: - Image Generation
    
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
    
    // MARK: - Private
    
    private func post<T: Encodable, R: Decodable>(body: T) async throws -> R {
        guard let url = URL(string: "\(baseURL)conversations/sync") else {
            throw ApeAPIError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = 60
        request.httpBody = try JSONEncoder().encode(body)
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw ApeAPIError.invalidResponse
        }
        
        return try JSONDecoder().decode(R.self, from: data)
    }
}
```

### Step 4: Create ViewModel

```swift
// ApeViewModel.swift
import SwiftUI

@MainActor
class ApeViewModel: ObservableObject {
    @Published var chatResponse: String?
    @Published var generatedImage: UIImage?
    @Published var isLoading = false
    @Published var errorMessage: String?
    
    // Recommended models for easy selection
    // See "Available Models" section above for full list of 60+ models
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
            case .llamaMaverick: return "Llama 4 Maverick ⭐"
            case .llamaScout: return "Llama 4 Scout"
            case .llama70b: return "Llama 70B"
            case .claudeHaiku: return "Claude 3.5 Haiku"
            case .claudeSonnet: return "Claude 4 Sonnet"
            case .claudeSonnet45: return "Claude 4.5 Sonnet ⭐"
            case .gpt4o: return "GPT-4o"
            case .gpt5: return "GPT-5 ⭐"
            case .o3: return "o3 (Reasoning)"
            case .geminiFlash: return "Gemini 2.5 Flash ⭐"
            case .geminiPro: return "Gemini 2.5 Pro"
            case .deepseekR1: return "DeepSeek R1"
            }
        }
    }
    
    // For full model list, pass any model ID string directly:
    // viewModel.chat(prompt: "Hello", modelId: "claude-opus-4")
    
    // Use enum for common models
    func chat(prompt: String, model: Model = .llamaMaverick) {
        chat(prompt: prompt, modelId: model.rawValue)
    }
    
    // Use raw model ID for any of the 60+ available models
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
                self.errorMessage = String(describing: error)
            } catch {
                self.errorMessage = error.localizedDescription
            }
            self.isLoading = false
        }
    }
    
    func generateImage(prompt: String) {
        isLoading = true
        errorMessage = nil
        generatedImage = nil
        
        Task {
            do {
                let data = try await ApeAPIService.shared.generateImage(prompt: prompt)
                self.generatedImage = UIImage(data: data)
            } catch let error as ApeAPIError {
                self.errorMessage = String(describing: error)
            } catch {
                self.errorMessage = error.localizedDescription
            }
            self.isLoading = false
        }
    }
}
```

> **💡 Tip: Full Model Registry for iOS**
> 
> If you need access to all 60+ models with search and filtering (like the Android `ModelRegistry`), 
> consider creating a similar `ModelRegistry` struct in Swift:
> ```swift
> struct AiModel: Identifiable {
>     let id: String
>     let displayName: String
>     let description: String
>     let provider: ModelProvider
>     let isRecommended: Bool
> }
> 
> enum ModelProvider: String, CaseIterable {
>     case llama, claude, gpt, gemini, metagen, accelerated, other
> }
> 
> struct ModelRegistry {
>     static let allModels: [AiModel] = [/* ... 60+ models ... */]
>     static var recommendedModels: [AiModel] { allModels.filter { $0.isRecommended } }
>     static var llamaModels: [AiModel] { allModels.filter { $0.provider == .llama } }
> }
> ```
> See the Android implementation in `ModelRegistry.kt` for the complete model list.

### Step 5: Create SwiftUI View

```swift
// ApePlaygroundView.swift
import SwiftUI

struct ApePlaygroundView: View {
    @StateObject private var viewModel = ApeViewModel()
    @State private var prompt = ""
    @State private var selectedModel: ApeViewModel.Model = .llamaMaverick
    @State private var mode: Mode = .chat
    
    enum Mode: String, CaseIterable {
        case chat = "Chat"
        case image = "Image"
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Mode Picker
                Picker("Mode", selection: $mode) {
                    ForEach(Mode.allCases, id: \.self) { mode in
                        Text(mode.rawValue).tag(mode)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)
                
                // Model Picker (only for chat)
                if mode == .chat {
                    Picker("Model", selection: $selectedModel) {
                        ForEach(ApeViewModel.Model.allCases, id: \.self) { model in
                            Text(model.displayName).tag(model)
                        }
                    }
                    .padding(.horizontal)
                }
                
                // Prompt Input
                TextField("Enter prompt...", text: $prompt, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(3...6)
                    .padding(.horizontal)
                
                // Generate Button
                Button(action: generate) {
                    HStack {
                        if viewModel.isLoading {
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        }
                        Text(viewModel.isLoading ? "Generating..." : "Generate")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(prompt.isEmpty || viewModel.isLoading ? Color.gray : Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                .disabled(prompt.isEmpty || viewModel.isLoading)
                .padding(.horizontal)
                
                // Error
                if let error = viewModel.errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .font(.caption)
                }
                
                // Chat Response
                if let response = viewModel.chatResponse {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Response:")
                            .font(.headline)
                        Text(response)
                            .padding()
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(8)
                    }
                    .padding(.horizontal)
                }
                
                // Generated Image
                if let image = viewModel.generatedImage {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(maxWidth: 300)
                        .cornerRadius(16)
                }
            }
            .padding(.vertical)
        }
        .navigationTitle("APE Playground")
    }
    
    private func generate() {
        switch mode {
        case .chat:
            viewModel.chat(prompt: prompt, model: selectedModel)
        case .image:
            viewModel.generateImage(prompt: prompt)
        }
    }
}
```

---

## Image Editing

Image editing allows you to modify existing images using text prompts. Unlike generation which returns base64 directly, editing uses a **3-step flow**.

### Overview: Generate vs Edit

| Feature | Generate Image | Edit Image |
|---------|---------------|------------|
| **Task Name** | `llm-image-gen` | `llm-image-gen` (same!) |
| **Model** | `nano-banana` | `nano-banana` (same!) |
| **Output Type** | `"base64"` | `"file_id"` |
| **Input Image** | None | Via `attachment` array |
| **Prompt Field** | `user` | `user` (edit instructions) |
| **Response Format** | Base64 string in result | File ID array in result |
| **Download Step** | No (base64 ready to use) | Yes (required) |
| **Typical Time** | 3-8 seconds | 5-10 seconds (edit + download) |

### The 3-Step Edit Flow

```
Step 1: Convert Image → Data URI
  Image → JPEG Data → Base64 → "data:image/jpeg;base64,..."

Step 2: Edit Request → File ID
  POST /conversations/sync with attachment → Response contains file_id

Step 3: Download Image
  GET /files/{file_id}?file_type=web_generated → Image bytes
```

### Step 1: Convert Image to Data URI

**Data URI Format:**
```
data:image/jpeg;base64,{base64-encoded-image-data}
```

**Important:**
- Must use JPEG format (not PNG)
- Include full data URI prefix
- Base64 string should not contain newlines
- Recommended JPEG compression quality: 0.8

### Step 2: Edit Request

**Endpoint:**
```
POST https://api.wearables-ape.io/conversations/sync
```

**Request Body:**
```json
{
  "name": "llm-image-gen",
  "model_api_name": "nano-banana",
  "user": "Add a worm",
  "output_type": "file_id",
  "attachment": [
    "data:image/jpeg;base64,/9j/4AAQSkZJRg..."
  ]
}
```

**Key differences from Generate:**
- `output_type`: `"file_id"` (NOT `"base64"`)
- `attachment`: Array of data URIs (even for single image)
- `user`: Edit instructions (e.g., "Add a worm", "Make it red")

**Response:**
```json
{
  "cid": "conv:xxx-xxx-xxx",
  "result": {
    "file_id": ["58c4a1fa-23f4-4b56-acc3-72f77e67ef77.png"],
    "base64": null
  }
}
```

### Step 3: Download Edited Image

**Endpoint:**
```
GET https://api.wearables-ape.io/files/{file_id}?file_type=web_generated
```

**⚠️ Required:** The `file_type=web_generated` query parameter is mandatory!

**Response:** Raw image bytes (PNG or JPEG)

---

### Android Edit Implementation

#### Add Edit Request Model

```kotlin
// ApeEditRequest.kt
package com.yourapp.api.model

import com.google.gson.annotations.SerializedName

data class ApeEditRequest(
    @SerializedName("name")
    val name: String = "llm-image-gen",
    
    @SerializedName("model_api_name")
    val modelApiName: String = "nano-banana",
    
    @SerializedName("user")
    val prompt: String,
    
    @SerializedName("output_type")
    val outputType: String = "file_id",
    
    @SerializedName("attachment")
    val attachment: List<String>,
)
```

#### Add Edit Response Model

```kotlin
// ApeEditResponse.kt
package com.yourapp.api.model

import com.google.gson.annotations.SerializedName

data class ApeEditResponse(
    @SerializedName("cid")
    val conversationId: String? = null,
    
    @SerializedName("result")
    val result: EditResult? = null,
    
    @SerializedName("error")
    val error: String? = null,
) {
    data class EditResult(
        @SerializedName("file_id")
        val fileId: List<String>? = null,
    )
    
    fun getFirstFileId(): String? = result?.fileId?.firstOrNull()
    
    fun hasError(): Boolean = !error.isNullOrBlank()
}
```

#### Add API Service Methods

```kotlin
// Add to ApeApiService.kt
@POST("conversations/sync")
suspend fun editImage(@Body request: ApeEditRequest): ApeEditResponse

@GET("files/{fileId}")
suspend fun downloadImage(
    @Path("fileId") fileId: String,
    @Query("file_type") fileType: String = "web_generated"
): ResponseBody
```

#### Helper Function: Bitmap to Data URI

```kotlin
import android.graphics.Bitmap
import android.util.Base64
import java.io.ByteArrayOutputStream

fun bitmapToDataUri(bitmap: Bitmap, quality: Int = 80): String {
    val outputStream = ByteArrayOutputStream()
    bitmap.compress(Bitmap.CompressFormat.JPEG, quality, outputStream)
    val base64 = Base64.encodeToString(outputStream.toByteArray(), Base64.NO_WRAP)
    return "data:image/jpeg;base64,$base64"
}
```

#### Complete Edit Flow in ViewModel

```kotlin
suspend fun editImage(bitmap: Bitmap, prompt: String): Bitmap? {
    return withContext(Dispatchers.IO) {
        try {
            // Step 1: Convert to data URI
            val dataUri = bitmapToDataUri(bitmap)
            
            // Step 2: Send edit request
            val request = ApeEditRequest(
                prompt = prompt,
                attachment = listOf(dataUri),
            )
            val editResponse = ApeApiClient.service.editImage(request)
            
            if (editResponse.hasError()) {
                Log.e("APE", "Edit error: ${editResponse.error}")
                return@withContext null
            }
            
            val fileId = editResponse.getFirstFileId() ?: return@withContext null
            
            // Step 3: Download edited image
            val responseBody = ApeApiClient.service.downloadImage(fileId)
            val bytes = responseBody.bytes()
            
            BitmapFactory.decodeByteArray(bytes, 0, bytes.size)
        } catch (e: Exception) {
            Log.e("APE", "Edit failed", e)
            null
        }
    }
}
```

---

### iOS Edit Implementation

#### Add Edit Request Model

```swift
// Add to ApeModels.swift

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
```

#### Add API Service Methods

```swift
// Add to ApeAPIService.swift

/// Convert UIImage to data URI format
private func imageToDataURI(_ image: UIImage) -> String? {
    guard let jpegData = image.jpegData(compressionQuality: 0.8) else {
        return nil
    }
    let base64String = jpegData.base64EncodedString()
    return "data:image/jpeg;base64,\(base64String)"
}

/// Edit an existing image with a text prompt
func editImage(image: UIImage, prompt: String) async throws -> String {
    guard let url = URL(string: "\(baseURL)conversations/sync") else {
        throw ApeAPIError.invalidURL
    }
    
    guard let dataURI = imageToDataURI(image) else {
        throw ApeAPIError.invalidResponse
    }
    
    var request = URLRequest(url: url)
    request.httpMethod = "POST"
    request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
    request.timeoutInterval = 60
    
    let requestBody = ApeEditRequest(prompt: prompt, imageDataURI: dataURI)
    request.httpBody = try JSONEncoder().encode(requestBody)
    
    let (data, response) = try await URLSession.shared.data(for: request)
    
    guard let httpResponse = response as? HTTPURLResponse,
          (200...299).contains(httpResponse.statusCode) else {
        throw ApeAPIError.invalidResponse
    }
    
    let apiResponse = try JSONDecoder().decode(ApeEditResponse.self, from: data)
    
    if apiResponse.hasError, let error = apiResponse.error {
        throw ApeAPIError.apiError(error)
    }
    
    guard let fileId = apiResponse.firstFileId else {
        throw ApeAPIError.invalidResponse
    }
    
    return fileId
}

/// Download an image by file ID
func downloadImage(fileId: String) async throws -> Data {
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
```

#### ViewModel with Edit Support

```swift
// Add to your ViewModel

@Published var isEditing = false

func editImage(prompt: String) {
    guard let currentImage = generatedImage else {
        errorMessage = "No image to edit"
        return
    }
    
    isEditing = true
    errorMessage = nil
    
    Task {
        do {
            // Step 1 & 2: Send image with edit prompt, get file_id
            let fileId = try await ApeAPIService.shared.editImage(
                image: currentImage,
                prompt: prompt
            )
            
            // Step 3: Download the edited image
            let imageData = try await ApeAPIService.shared.downloadImage(fileId: fileId)
            
            if let editedImage = UIImage(data: imageData) {
                self.generatedImage = editedImage
            } else {
                self.errorMessage = "Failed to decode edited image"
            }
        } catch let error as ApeAPIError {
            self.errorMessage = String(describing: error)
        } catch {
            self.errorMessage = error.localizedDescription
        }
        
        self.isEditing = false
    }
}
```

#### SwiftUI View with Edit Button

```swift
// Add edit section to your view

// Edit Section (only visible if image exists)
if viewModel.generatedImage != nil {
    VStack(spacing: 12) {
        TextField("Edit prompt (e.g., 'Add a worm')", text: $editPrompt)
            .textFieldStyle(.roundedBorder)
        
        Button("Edit Image") {
            viewModel.editImage(prompt: editPrompt)
        }
        .disabled(editPrompt.isEmpty || viewModel.isEditing)
    }
    .padding()
}

// Update loading indicator
if viewModel.isLoading {
    ProgressView("Generating...")
} else if viewModel.isEditing {
    ProgressView("Editing...")
}
```

---

### Common Edit Patterns

**Chaining Generate → Edit:**
```swift
// 1. Generate base image
viewModel.generateImage(prompt: "a red apple on white background")

// 2. Wait for completion, then edit
viewModel.editImage(prompt: "Add a worm")
```

**Multiple Sequential Edits:**
```swift
// Edit 1
viewModel.editImage(prompt: "Add a worm")
// Wait...

// Edit 2 (operates on previous result)
viewModel.editImage(prompt: "Make it shiny")
```

---

## Prompt Tips

### For Chat/Text
- Be specific about the desired output format
- Include context when needed
- For conversations, format as: `"User: message\nAssistant: response\nUser: follow-up"`

### For Images

**Image Generation Principles:**
1. **Simple** - Clean, uncluttered, not distracting to the experience
2. **Universal** - Find the extraordinary in relatable, ordinary subjects
3. **Diverse** - Creative perspectives for a wide spectrum of use cases
4. **Authentic** - Embrace realness, avoid overly artificial or generic
5. **Fresh** - Warm, joyful vibes

**Best practices:**
- Be descriptive but concise
- Specify style (illustration, 3D, flat design, etc.)
- Mention what to avoid (text, faces, etc.)
- Include mood/atmosphere (warm, cozy, bright, peaceful)

**Example image prompt:**
```
A beautiful sunset over mountains, 
style: digital illustration with soft gradients,
warm orange and purple colors,
mood: peaceful and serene,
avoid: text, words, human figures
```

### For Image Editing
- Be specific about what to change: "Add a red worm" not just "Add worm"
- Describe placement if needed: "Add a butterfly in the top right corner"
- For style changes: "Make it look like watercolor" or "Add a vintage filter"
- For additions: "Add", "Include", "Place"
- For removals: "Remove", "Delete", "Take away"
- For modifications: "Change to", "Make it", "Transform into"

**Example edit prompts:**
- `"Add a small worm on the apple"`
- `"Make the background blue"`
- `"Add soft lighting from the left"`
- `"Make it look more realistic"`

---

## Troubleshooting

### "Error" or empty response
- Check your API key is correct
- Verify the model ID is spelled correctly
- Check network connectivity

### Slow responses
- LLM responses: 2-10 seconds typical
- Image generation: 5-15 seconds typical
- Image editing: 5-10 seconds (edit + download)
- Ensure 60-second timeout is configured

### Rate Limiting

APE routes to different backend providers, each with their own limits:

| Provider | Example Models | Backend |
|----------|----------------|---------|
| Claude | `claude-haiku-3.5`, `claude-sonnet-4.5`, `claude-opus-4` | AWS Bedrock |
| GPT | `gpt-4o`, `gpt-5`, `o3` | OpenAI |
| Gemini | `gemini-2.5-flash`, `gemini-2.5-pro`, `gemini-3-pro-preview` | Google |
| Llama | `llama4-maverick`, `llama4-scout`, `llama-70b` | Meta API / Bedrock |
| Accelerated | `groq-llama4-scout`, `cerebras-llama3.3-70b` | Groq / Cerebras |

> **Tip:** With 60+ models available, you can easily switch providers if one is rate-limited.

**Common rate limit errors:**
- HTTP 429: Direct API rate limit
- HTTP 400 with `ServiceUnavailableError`: Backend provider limit
- `"Too many connections"`: Infrastructure saturation

**Solutions:**
1. **Try a different model family** - If Claude (Bedrock) is limited, try GPT or Gemini
2. **Wait** - Limits typically reset within minutes to an hour
3. **Reduce request frequency** - Space out testing
4. **Add exponential backoff** - For production use

### Image Editing Issues

**"No image to edit"**
- Ensure an image was generated first before calling edit

**"Failed to convert image"**
- JPEG compression may have failed
- Check that the source image is valid

**Timeout errors on edit**
- Editing takes 5-10 seconds total
- Ensure both edit and download timeouts are sufficient

**"Invalid response" on download**
- Verify `file_type=web_generated` query parameter is included
- Check that file_id is not null/empty

**Edits not applying correctly**
- Be specific with edit prompts: "Add a red worm" vs just "Add worm"
- Some edits may be subtle - compare before/after carefully

### Android: Network Permission
```xml
<uses-permission android:name="android.permission.INTERNET" />
```

### iOS: App Transport Security
HTTPS should work by default. If issues persist, check your `Info.plist`.

---

## ✅ Integration Checklist

### Android - Core Setup
- [ ] API key in `local.properties`
- [ ] Dependencies added (Retrofit, OkHttp, Gson)
- [ ] BuildConfig set up for API key
- [ ] `ApeRequest.kt` created
- [ ] `ApeImageRequest.kt` created
- [ ] `ApeResponse.kt` created
- [ ] `ApeApiService.kt` created
- [ ] `ApeApiClient.kt` created
- [ ] Test: `chat("Hello")` returns response
- [ ] Test: `generateImage("a red apple")` returns base64

### Android - Image Editing (Optional)
- [ ] `ApeEditRequest.kt` created
- [ ] `ApeEditResponse.kt` created
- [ ] `bitmapToDataUri()` helper function added
- [ ] `editImage()` API method added
- [ ] `downloadImage()` API method added
- [ ] Test: Generate image, then edit with "Add a worm"
- [ ] Test: Chained edits work (generate → edit → edit)

### iOS - Core Setup
- [ ] `Secrets.swift` created (and in .gitignore)
- [ ] `ApeModels.swift` created
- [ ] `ApeAPIService.swift` created
- [ ] `ApeViewModel.swift` created
- [ ] Test: `chat(prompt:)` returns response
- [ ] Test: `generateImage(prompt:)` returns image data

### iOS - Image Editing (Optional)
- [ ] `ApeEditRequest` model added
- [ ] `ApeEditResponse` model added
- [ ] `imageToDataURI()` helper function added
- [ ] `editImage()` API method added
- [ ] `downloadImage()` API method added
- [ ] ViewModel has `isEditing` state
- [ ] UI has edit button (disabled until image exists)
- [ ] Test: Generate image, then edit with "Add a worm"
- [ ] Test: Chained edits work (generate → edit → edit)

---

## 🤖 AI Assistant Implementation Guide

> **For Cursor, Claude, Copilot, or other AI coding assistants**

When asked to "integrate APE" or "add AI chat/image generation", follow this checklist:

### Quick Commands

**"Add APE chat to my Android app"**
1. Check `local.properties` for `APE_API_KEY`
2. Add Retrofit/OkHttp dependencies
3. Create `ApeRequest.kt`, `ApeResponse.kt`, `ApeApiService.kt`, `ApeApiClient.kt`
4. Add `chat()` function to ViewModel

**"Add APE image generation to my iOS app"**
1. Create `Secrets.swift` with API key
2. Create `ApeModels.swift` and `ApeAPIService.swift`
3. Add `generateImage()` to ViewModel
4. Display with `Image(uiImage:)`

**"Add APE image editing to my app"**
1. Add `ApeEditRequest` and `ApeEditResponse` models
2. Add `imageToDataURI()` / `bitmapToDataUri()` helper
3. Add `editImage()` method (POST with attachment, returns file_id)
4. Add `downloadImage()` method (GET /files/{id}?file_type=web_generated)
5. Add `isEditing` state and edit button to UI

**"Switch to a different model"**
- Change `modelApiName` parameter
- Recommended: `llama4-maverick` ⭐, `claude-sonnet-4.5` ⭐, `gpt-5` ⭐, `gemini-2.5-flash` ⭐
- Fast: `gpt-5-nano`, `gemini-2.5-flash-lite`, `claude-haiku-3.5`
- Reasoning: `o3`, `deepseek-r1`
- See "Available Models" section for full list of 60+ models

### Test Prompts

After implementation, verify with:
- Chat: `"What is 2+2?"` → Should return `"4"` or similar
- Chat: `"Write a haiku about coding"` → Should return 3-line poem
- Image Generate: `"a red apple on white background"` → Should return base64 image
- Image Edit: Generate apple, then edit with `"Add a worm"` → Should show modified image
- Chained Edit: Edit again with `"Make it shiny"` → Should apply to previous result

### File Structure

**Android:**
```
app/src/main/java/{package}/
├── ai/
│   ├── model/
│   │   ├── AiModel.kt           # Model data class (optional, for registry)
│   │   ├── ModelRegistry.kt     # 60+ models with search/filter (optional)
│   │   ├── ApeRequest.kt
│   │   ├── ApeImageRequest.kt
│   │   └── ApeResponse.kt
│   ├── ApeApiService.kt
│   └── ApeApiClient.kt
└── viewmodel/
    └── YourViewModel.kt (add chat/generateImage functions)
```

> **Note:** `AiModel.kt` and `ModelRegistry.kt` are optional but recommended for apps 
> that need model selection UI with search, filtering, and categorization.

**iOS:**
```
{Project}/
├── Secrets.swift (gitignored)
├── ApeModels.swift
├── ApeAPIService.swift
└── ApeViewModel.swift
```

---

## Security Notes

1. **Never commit API keys** - Use `local.properties` (Android) or `Secrets.swift` (iOS)
2. **Add to `.gitignore`**:
   ```
   local.properties
   Secrets.swift
   *.xcconfig
   ```
3. **Rate limiting** - Be mindful of API usage
4. **Error handling** - Always handle failures gracefully

---

## Resources

- APE API Docs: `https://api.wearables-ape.io/docs`
- Test with curl:

```bash
# Test chat
curl -X POST https://api.wearables-ape.io/conversations/sync \
  -H "Authorization: Bearer YOUR_KEY" \
  -H "Content-Type: application/json" \
  -d '{"name":"llm-text-gen","model_api_name":"llama4-maverick","user":"Hello!"}'

# Test image
curl -X POST https://api.wearables-ape.io/conversations/sync \
  -H "Authorization: Bearer YOUR_KEY" \
  -H "Content-Type: application/json" \
  -d '{"name":"llm-image-gen","model_api_name":"nano-banana","user":"a red apple"}'
```
