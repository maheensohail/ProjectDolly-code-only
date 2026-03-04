//
//  WeatherEditViewModel.swift
//  Project Dolly
//
//  Orchestrates the scene-adaptive light-editing pipeline for the Creation Tools dial:
//    Step 1 (pre-analysis): Send photo to APE Vision → scene classification + description
//    Step 2 (generation):   Apply selected light edit option → APE editImage → edited image
//
//  Pre-analysis runs when the tools panel opens so the scene type and dial
//  options are ready before the user interacts with the wheel.
//

import Combine
import CoreImage
import Foundation
import os.log
import UIKit

private let weatherLogger = Logger(subsystem: "com.meta.prototypes.orchard", category: "WeatherEdit")

// MARK: - Light Edit Option

struct LightEditOption: Identifiable, Equatable {
    let id: String
    let label: String
    let promptDescription: String
    let loadingMessage: String
    let bundleIcon: String
    let fallbackSFSymbol: String
    var dialText: String? = nil
}

// MARK: - Scene Type

enum SceneType: String, CaseIterable {
    case outdoor = "OUTDOOR"
    case indoor = "INDOOR"

    var displayName: String {
        switch self {
        case .outdoor: return "Weather"
        case .indoor: return "Light"
        }
    }

    var options: [LightEditOption] {
        switch self {
        case .outdoor:
            return [
                LightEditOption(
                    id: "cloudy", label: "Cloudy",
                    promptDescription: "overcast cloudy sky with soft diffused lighting, muted grey clouds covering the sky, flat ambient light with no harsh shadows",
                    loadingMessage: "Adding clouds...",
                    bundleIcon: "app-icloud", fallbackSFSymbol: "cloud"
                ),
                LightEditOption(
                    id: "sunny", label: "Sunny",
                    promptDescription: "bright clear sunny sky with warm golden sunlight, vivid blue sky, strong directional sunlight casting defined shadows, warm color temperature",
                    loadingMessage: "Clearing the skies...",
                    bundleIcon: "coverage-full", fallbackSFSymbol: "sun.max"
                ),
                LightEditOption(
                    id: "snowy", label: "Snowy",
                    promptDescription: "heavy snowfall with snow accumulation on all surfaces, overcast grey sky, cold blue-tinted lighting, visible falling snowflakes, frost and ice on edges",
                    loadingMessage: "Making it snow...",
                    bundleIcon: "snowflake", fallbackSFSymbol: "snowflake"
                ),
                LightEditOption(
                    id: "rainy", label: "Rainy",
                    promptDescription: "heavy rain with visible raindrops and wet reflective surfaces, dark overcast sky, puddles on the ground, everything glistening wet, cool desaturated tones",
                    loadingMessage: "Bringing the rain...",
                    bundleIcon: "water-resistant", fallbackSFSymbol: "humidity"
                ),
            ]
        case .indoor:
            return [
                LightEditOption(
                    id: "midnight", label: "Midnight",
                    promptDescription: "very dark indoor scene, deep shadows with minimal visibility, near-blackout room with faint ambient traces, heavy underexposure",
                    loadingMessage: "Dimming to midnight...",
                    bundleIcon: "", fallbackSFSymbol: "lightbulb.fill"
                ),
                LightEditOption(
                    id: "moody", label: "Moody",
                    promptDescription: "dim moody indoor room lighting, soft shadows, cozy but dramatic low-light atmosphere, warm undertones with reduced visibility",
                    loadingMessage: "Setting the mood...",
                    bundleIcon: "", fallbackSFSymbol: "lightbulb.fill"
                ),
                LightEditOption(
                    id: "cozy", label: "Cozy",
                    promptDescription: "warm cozy indoor lighting with soft golden tungsten glow from table lamps or candles, amber tones, comfortable inviting intimate atmosphere",
                    loadingMessage: "Warming it up...",
                    bundleIcon: "", fallbackSFSymbol: "lightbulb.fill"
                ),
                LightEditOption(
                    id: "natural", label: "Natural",
                    promptDescription: "balanced natural indoor daylight, realistic room lighting from windows, neutral color temperature, even illumination with gentle shadows",
                    loadingMessage: "Balancing the light...",
                    bundleIcon: "", fallbackSFSymbol: "lightbulb.fill"
                ),
                LightEditOption(
                    id: "airy", label: "Airy",
                    promptDescription: "bright window light indoors, soft shadows, open airy feel, slightly elevated exposure, clean whites with gentle natural glow",
                    loadingMessage: "Brightening up...",
                    bundleIcon: "", fallbackSFSymbol: "lightbulb.fill"
                ),
                LightEditOption(
                    id: "glow", label: "Glow",
                    promptDescription: "brightened indoor exposure with clean Instagram aesthetic, lifted shadows, glowing highlights, even luminous illumination throughout the space",
                    loadingMessage: "Adding glow...",
                    bundleIcon: "", fallbackSFSymbol: "lightbulb.fill"
                ),
                LightEditOption(
                    id: "radiant", label: "Radiant",
                    promptDescription: "very bright indoor lighting, high exposure almost studio-lit, blown highlights, maximum brightness with crisp clean white light filling every corner",
                    loadingMessage: "Going radiant...",
                    bundleIcon: "", fallbackSFSymbol: "lightbulb.fill"
                ),
            ]
        }
    }

    static func from(_ rawValue: String) -> SceneType {
        let cleaned = rawValue.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if cleaned.contains("INDOOR") { return .indoor }
        return .outdoor
    }
}

// MARK: - Weather Edit ViewModel

@MainActor
class WeatherEditViewModel: ObservableObject {

    // MARK: - Pipeline Steps

    enum PipelineStep: String {
        case idle = "Idle"
        case analyzing = "Step 1: Scene Analysis"
        case analysisReady = "Step 1: Ready"
        case generating = "Step 2: Weather Generation"
        case done = "Done"
        case failed = "Failed"
    }

    // MARK: - Scene Analysis Cache

    private struct CachedAnalysis {
        let text: String
        let sceneType: SceneType
        let weatherOptionIndex: Int
    }

    private static var analysisCache: [Int: CachedAnalysis] = [:]
    private static var preloadInFlightKeys: Set<Int> = []

    private static let persistenceKey = "com.orchard.sceneTypeCache"

    private static func cacheKey(for image: UIImage) -> Int {
        guard let data = image.jpegData(compressionQuality: 0.1) else { return 0 }
        return data.hashValue
    }

    /// Load persisted scene types from UserDefaults into the in-memory cache.
    private static func loadPersistedCache(for imageNames: [String]) -> [String: String] {
        let persisted = UserDefaults.standard.dictionary(forKey: persistenceKey) as? [String: String] ?? [:]
        for name in imageNames {
            guard let sceneRaw = persisted[name],
                  let image = UIImage(named: name) else { continue }
            let key = cacheKey(for: image)
            if analysisCache[key] == nil {
                let scene = SceneType.from(sceneRaw)
                analysisCache[key] = CachedAnalysis(text: sceneRaw, sceneType: scene, weatherOptionIndex: 0)
            }
        }
        return persisted
    }

    private static func persistSceneType(_ sceneType: SceneType, forImageName name: String) {
        var persisted = UserDefaults.standard.dictionary(forKey: persistenceKey) as? [String: String] ?? [:]
        persisted[name] = sceneType.rawValue
        UserDefaults.standard.set(persisted, forKey: persistenceKey)
    }

    // MARK: - Batch Preload

    /// Pre-analyzes all given image names so scene types are cached before the
    /// user taps into any photo. Results are persisted to disk so the API is
    /// only called once per image across app launches.
    static func preloadSceneDetection(for imageNames: [String]) {
        let persisted = loadPersistedCache(for: imageNames)

        let uncached = imageNames.filter { persisted[$0] == nil }
        guard !uncached.isEmpty else {
            print("🌦️ [Preload] All \(imageNames.count) images already cached on disk")
            return
        }

        print("🌦️ [Preload] \(uncached.count) images need classification")

        let classificationPrompt = """
        Classify this photo as exactly one of: OUTDOOR, INDOOR.
        Use OUTDOOR for landscapes, streets, nature, any scene with visible sky, \
        portraits taken outside, or objects/art photographed outdoors.
        Use INDOOR for rooms, interiors, restaurants, enclosed spaces, or any scene \
        that is clearly inside a building.
        Respond with ONLY that single word, nothing else.
        """

        Task {
            for name in uncached {
                guard let image = UIImage(named: name) else { continue }

                let key = cacheKey(for: image)
                if analysisCache[key] != nil || preloadInFlightKeys.contains(key) { continue }
                preloadInFlightKeys.insert(key)

                do {
                    let response = try await ApeAPIService.shared.visionChat(
                        image: image,
                        prompt: classificationPrompt,
                        model: "gemini-2.5-flash",
                        maxDimension: 512
                    )
                    let detected = SceneType.from(response)
                    analysisCache[key] = CachedAnalysis(text: response, sceneType: detected, weatherOptionIndex: 0)
                    persistSceneType(detected, forImageName: name)
                    print("🌦️ [Preload] \(name) → \(detected.rawValue)")
                } catch {
                    print("🌦️ [Preload] \(name) failed: \(error)")
                }

                preloadInFlightKeys.remove(key)
            }
            print("🌦️ [Preload] Batch complete — \(analysisCache.count) images cached")
        }
    }

    // MARK: - Published State

    @Published var currentStep: PipelineStep = .idle
    @Published var debugLog: [String] = []
    @Published var errorMessage: String?

    @Published var isAnalyzing = false
    @Published var isGenerating = false
    @Published var sceneAnalysis: String?
    @Published var sceneType: SceneType?
    @Published var selectedOption: LightEditOption?
    @Published var editedImage: UIImage?
    @Published var detectedLightLevel: CGFloat = 50
    @Published var detectedWeatherIndex: Int = 0

    var isProcessing: Bool { isAnalyzing || isGenerating }

    // MARK: - Image Brightness Analysis

    /// Computes perceived brightness of an image as a 0–100 value using CIAreaAverage.
    /// Used to set the default indoor light dial position.
    static func computeImageBrightness(of image: UIImage) -> CGFloat {
        guard let cgImage = image.cgImage else { return 50 }
        let ciImage = CIImage(cgImage: cgImage)
        let context = CIContext(options: [.workingColorSpace: NSNull()])

        guard let avgFilter = CIFilter(name: "CIAreaAverage", parameters: [
            kCIInputImageKey: ciImage,
            kCIInputExtentKey: CIVector(cgRect: ciImage.extent)
        ]),
        let outputImage = avgFilter.outputImage else { return 50 }

        var bitmap = [UInt8](repeating: 0, count: 4)
        context.render(
            outputImage,
            toBitmap: &bitmap,
            rowBytes: 4,
            bounds: CGRect(x: 0, y: 0, width: 1, height: 1),
            format: .RGBA8,
            colorSpace: nil
        )

        let r = CGFloat(bitmap[0]) / 255.0
        let g = CGFloat(bitmap[1]) / 255.0
        let b = CGFloat(bitmap[2]) / 255.0

        let luminance = 0.299 * r + 0.587 * g + 0.114 * b
        return luminance * 100
    }

    // MARK: - Prompts

    private let sceneAnalysisPrompt = """
    On the FIRST line, classify this photo as exactly one of: OUTDOOR, INDOOR.
    Use OUTDOOR for landscapes, streets, nature, any scene with visible sky, \
    portraits taken outside, or objects/art photographed outdoors.
    Use INDOOR for rooms, interiors, restaurants, enclosed spaces, or any scene \
    that is clearly inside a building.

    On the SECOND line, classify the current weather/lighting as exactly one of: \
    CLOUDY, SUNNY, SNOWY, RAINY.
    Use CLOUDY for overcast skies, diffused flat light, grey clouds, or hazy conditions.
    Use SUNNY for clear blue skies, bright direct sunlight, warm golden light, or strong shadows.
    Use SNOWY for visible snow on surfaces, snowfall, or cold wintery white scenes.
    Use RAINY for wet surfaces, visible rain, dark storm clouds, or puddles.
    For indoor photos just write SUNNY as a placeholder.

    Then on subsequent lines, describe the photo in precise detail so it can be \
    faithfully recreated by an image generation model with different lighting.

    Include:
    - Every subject and their exact position, pose, clothing, and appearance
    - The setting/location type
    - Current lighting conditions
    - Color palette and overall mood
    - Camera angle and framing

    Be extremely specific and visual. Do NOT include any suggestions or opinions.
    """

    // MARK: - Weather Index Mapping

    /// Maps a weather classification string to the corresponding outdoor option index.
    private static func weatherIndex(from line: String) -> Int {
        let cleaned = line.trimmingCharacters(in: .whitespacesAndNewlines).uppercased()
        if cleaned.contains("SUNNY") { return 1 }
        if cleaned.contains("SNOWY") || cleaned.contains("SNOW") { return 2 }
        if cleaned.contains("RAINY") || cleaned.contains("RAIN") { return 3 }
        return 0 // CLOUDY is default
    }

    // MARK: - Debug Log

    private func log(_ message: String) {
        let timestamp = Self.timestampFormatter.string(from: Date())
        let entry = "[\(timestamp)] \(message)"
        debugLog.append(entry)
        print("🌦️ [WeatherEdit] \(entry)")
        weatherLogger.info("\(message)")
    }

    private static let timestampFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss.SSS"
        return f
    }()

    // MARK: - Step 1: Pre-Analysis

    /// Sends the photo to Llama 3.2 Vision to get a detailed scene description.
    /// Call this when the "Light" tool opens so the result is ready before dial release.
    func preAnalyze(image: UIImage) {
        print("🌦️ [WeatherEdit] preAnalyze called — isAnalyzing=\(isAnalyzing), hasAnalysis=\(sceneAnalysis != nil)")
        guard !isAnalyzing, sceneAnalysis == nil else { return }

        let key = Self.cacheKey(for: image)

        if let cached = Self.analysisCache[key] {
            sceneAnalysis = cached.text
            sceneType = cached.sceneType
            detectedWeatherIndex = cached.weatherOptionIndex
            if cached.sceneType == .indoor {
                detectedLightLevel = Self.computeImageBrightness(of: image)
                log("Indoor brightness: \(Int(detectedLightLevel))/100")
            }
            currentStep = .analysisReady
            log("Cache HIT — reusing previous analysis (\(cached.text.count) chars, scene: \(cached.sceneType.rawValue), weather index: \(cached.weatherOptionIndex))")
            return
        }

        isAnalyzing = true
        errorMessage = nil
        currentStep = .analyzing
        debugLog = []

        log("Pre-analysis started (cache miss)")
        log("Image size: \(Int(image.size.width))x\(Int(image.size.height))")

        Task {
            log("Sending image to APE Vision (Gemini 2.5 Flash)...")
            log("Endpoint: api.wearables-ape.io/models/v1/chat/completions")
            log("Model: gemini-2.5-flash")

            do {
                let analysis = try await ApeAPIService.shared.visionChat(
                    image: image,
                    prompt: sceneAnalysisPrompt,
                    model: "gemini-2.5-flash",
                    maxDimension: 1024
                )
                sceneAnalysis = analysis

                let lines = analysis.components(separatedBy: .newlines).filter { !$0.trimmingCharacters(in: .whitespaces).isEmpty }
                let firstLine = lines.first ?? ""
                let detected = SceneType.from(firstLine)
                sceneType = detected

                let weatherLine = lines.count > 1 ? lines[1] : ""
                let weatherIdx = Self.weatherIndex(from: weatherLine)
                detectedWeatherIndex = weatherIdx

                if detected == .indoor {
                    detectedLightLevel = Self.computeImageBrightness(of: image)
                    log("Indoor brightness: \(Int(detectedLightLevel))/100")
                }

                Self.analysisCache[key] = CachedAnalysis(text: analysis, sceneType: detected, weatherOptionIndex: weatherIdx)
                currentStep = .analysisReady
                log("Vision SUCCESS (\(analysis.count) chars)")
                log("Scene type: \(detected.rawValue) (\(detected.displayName)), weather: \(weatherLine) → index \(weatherIdx)")
                log("Description: \(String(analysis.prefix(300)))...")
            } catch {
                let errMsg = "\(error)"
                log("Vision FAILED: \(errMsg)")
                errorMessage = errMsg
                sceneType = .outdoor
                currentStep = .failed
            }

            isAnalyzing = false
        }
    }

    // MARK: - Step 2: Light Edit Generation

    /// Uses the selected light edit option to generate a new image via APE (nano-banana).
    func generateLightEdit(option: LightEditOption, sourceImage: UIImage) {
        print("🌦️ [WeatherEdit] generateLightEdit called — option=\(option.label), isGenerating=\(isGenerating)")
        guard !isGenerating else { return }

        selectedOption = option
        isGenerating = true
        errorMessage = nil
        editedImage = nil
        currentStep = .generating

        log("Light edit started — target: \(option.label)")

        Task {
            if isAnalyzing {
                log("Vision analysis still in progress — waiting...")
                while isAnalyzing {
                    try? await Task.sleep(for: .milliseconds(200))
                }
                log("Vision analysis finished — continuing")
            }

            let prompt = option.promptDescription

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
                editedImage = generated
                currentStep = .done
                log("Edit SUCCESS — \(Int(generated.size.width))x\(Int(generated.size.height))")
            } catch {
                let errMsg = "\(error)"
                log("Generation FAILED: \(errMsg)")
                errorMessage = errMsg
                currentStep = .failed
            }

            isGenerating = false
            log("Pipeline finished — \(editedImage != nil ? "image ready" : "no image")")
        }
    }

    /// Crop a UIImage to fill a target aspect ratio (same as SwiftUI's .scaledToFill + .clipped).
    private static func cropToFill(_ image: UIImage, targetAspect: CGFloat) -> UIImage {
        let imgW = image.size.width
        let imgH = image.size.height
        let imgAspect = imgW / imgH

        let cropRect: CGRect
        if imgAspect > targetAspect {
            let newW = imgH * targetAspect
            let xOffset = (imgW - newW) / 2
            cropRect = CGRect(x: xOffset, y: 0, width: newW, height: imgH)
        } else {
            let newH = imgW / targetAspect
            let yOffset = (imgH - newH) / 2
            cropRect = CGRect(x: 0, y: yOffset, width: imgW, height: newH)
        }

        let scale = image.scale
        let pixelRect = CGRect(
            x: cropRect.origin.x * scale,
            y: cropRect.origin.y * scale,
            width: cropRect.width * scale,
            height: cropRect.height * scale
        )

        guard let cgCropped = image.cgImage?.cropping(to: pixelRect) else { return image }
        return UIImage(cgImage: cgCropped, scale: scale, orientation: image.imageOrientation)
    }

    /// Grab the first N sentences from a string.
    private static func truncateToSentences(_ text: String, max: Int) -> String {
        var count = 0
        var endIndex = text.startIndex
        for i in text.indices {
            if text[i] == "." || text[i] == "!" || text[i] == "?" {
                count += 1
                endIndex = text.index(after: i)
                if count >= max { break }
            }
        }
        if count == 0 { return String(text.prefix(200)) }
        return String(text[text.startIndex..<endIndex]).trimmingCharacters(in: .whitespaces)
    }

    // MARK: - Reset

    func reset() {
        currentStep = .idle
        debugLog = []
        errorMessage = nil
        isAnalyzing = false
        isGenerating = false
        sceneAnalysis = nil
        sceneType = nil
        selectedOption = nil
        editedImage = nil
        detectedLightLevel = 50
        detectedWeatherIndex = 0
    }
}
