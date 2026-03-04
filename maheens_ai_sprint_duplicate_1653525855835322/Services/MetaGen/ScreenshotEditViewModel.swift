//
//  ScreenshotEditViewModel.swift
//  Project Dolly
//
//  AI-powered editing pipeline for screenshots.
//  Screenshots need fundamentally different tools than photos — they contain
//  digital content (conversations, UIs, articles) rather than photographic scenes.
//
//  Tools:
//    Remix       — Re-renders the screenshot in a creative format (comic, notebook, etc.)
//    Animate     — Adds motion for Stories (typing text, slow pan)
//    Text Magic  — Detects content type and generates a smart card (recipe, quote, etc.)
//    Describe    — Open-ended AI description of the screenshot
//
//  Inline feature (always-on, no tool selection required):
//    Markup      — Drag-to-highlight with yellow marker + native UIEditMenuInteraction
//

import Combine
import Foundation
import os.log
import UIKit
import SwiftUI

private let ssLogger = Logger(subsystem: "com.meta.prototypes.orchard", category: "ScreenshotEdit")

// MARK: - Screenshot Tool Type

enum ScreenshotTool: String, CaseIterable, Identifiable {
    case cleanUp = "cleanUp"
    case remix = "remix"
    case reimagine = "reimagine"

    var id: String { rawValue }

    var label: String {
        switch self {
        case .cleanUp: return "Clean Up"
        case .remix: return "Remix"
        case .reimagine: return "Reimagine"
        }
    }

    var sfSymbol: String {
        switch self {
        case .cleanUp: return "sparkles.rectangle.stack.fill"
        case .remix: return "paintpalette.fill"
        case .reimagine: return "sparkle.magnifyingglass"
        }
    }

    var bundleIcon: String {
        switch self {
        case .cleanUp: return "sparkles"
        case .remix: return "face2-gen-ai"
        case .reimagine: return "search-gen-ai"
        }
    }

    var isImplemented: Bool { true }

    static var primaryTools: [ScreenshotTool] {
        [.cleanUp, .remix, .reimagine]
    }

    static var upcomingTools: [ScreenshotTool] {
        []
    }
}

// MARK: - Remix Style

struct RemixStyle: Identifiable, Equatable {
    let id: String
    let label: String
    let category: String
    let prompt: String
    let loadingMessage: String
    let sfSymbol: String
    let thumbnailAsset: String?

    init(id: String, label: String, category: String = "Style", prompt: String, loadingMessage: String, sfSymbol: String, thumbnailAsset: String? = nil) {
        self.id = id
        self.label = label
        self.category = category
        self.prompt = prompt
        self.loadingMessage = loadingMessage
        self.sfSymbol = sfSymbol
        self.thumbnailAsset = thumbnailAsset
    }
}

// MARK: - Highlight Stroke (drag-to-highlight)

struct HighlightStroke: Identifiable {
    let id = UUID()
    var rect: CGRect
}

let remixStyles: [RemixStyle] = [
    RemixStyle(
        id: "cleanUp",
        label: "Cleanup",
        category: "Utility",
        prompt: "",
        loadingMessage: "Cleaning up...",
        sfSymbol: "sparkles.rectangle.stack.fill"
    ),
    RemixStyle(
        id: "smartCard",
        label: "Smart Card",
        category: "For you",
        prompt: "",
        loadingMessage: "Creating your card...",
        sfSymbol: "wand.and.stars"
    ),
    RemixStyle(
        id: "handwritten",
        label: "Notebook",
        prompt: "Transform this screenshot into a hand-drawn notebook page. Render all content as if written and sketched by hand on lined notebook paper with blue ink. Convert UI elements into doodles, convert text into handwriting, add margin notes, small sketches, and paper texture. Include coffee stain rings and eraser marks for authenticity. Keep the information readable but in a warm, personal, hand-drawn style.",
        loadingMessage: "Sketching it out...",
        sfSymbol: "pencil.line",
        thumbnailAsset: "remix-notebook"
    ),
    RemixStyle(
        id: "whiteboard",
        label: "Whiteboard",
        prompt: "Transform this screenshot into a whiteboard brainstorming session. Render all content as if drawn on a large whiteboard with colorful dry-erase markers (blue, red, green, black). Convert text into casual handwriting, add arrows connecting ideas, sticky notes in yellow and pink, bullet points, underlines, and rough boxes around key sections. Include whiteboard reflections, slightly smudged eraser marks, and a marker tray at the bottom edge.",
        loadingMessage: "Grabbing the markers...",
        sfSymbol: "rectangle.3.group",
        thumbnailAsset: "remix-whiteboard"
    ),
    RemixStyle(
        id: "comic",
        label: "Comic",
        prompt: "Re-render this screenshot as a vibrant comic book page. Convert all UI elements, text bubbles, and content into bold comic book panels with thick black outlines, Ben-Day dots, dynamic action lines, and speech/thought balloons. Use saturated primary colors (red, blue, yellow). Preserve all readable text content but render it in a comic book font style. Add dramatic shading and halftone patterns.",
        loadingMessage: "Drawing comic panels...",
        sfSymbol: "book.fill",
        thumbnailAsset: "remix-comic"
    ),
    RemixStyle(
        id: "news",
        label: "News",
        prompt: "Transform this screenshot into a breaking news broadcast graphic. Layout the content as a cable news lower-third with a bold headline chyron, a scrolling ticker bar at the bottom, and a 'BREAKING NEWS' banner. Use the dramatic red/white/blue color palette of CNN or BBC. Add a news anchor desk background behind the content, network logo watermark, and 'LIVE' indicator. Preserve all text content but reformat it as news copy with urgent typography.",
        loadingMessage: "Going live in 3... 2...",
        sfSymbol: "newspaper.fill",
        thumbnailAsset: "remix-news"
    ),
    RemixStyle(
        id: "watercolor",
        label: "Watercolor",
        prompt: "Transform this screenshot into a beautiful watercolor painting on textured paper. Convert all digital UI elements into soft, flowing watercolor washes with visible brush strokes, wet-on-wet blending, and gentle color bleeds at the edges. Text should appear as elegant hand-lettered calligraphy. Use a soft pastel palette with occasional vivid color accents. Add subtle paper grain texture and paint splatter details.",
        loadingMessage: "Painting with watercolors...",
        sfSymbol: "paintbrush.fill",
        thumbnailAsset: "remix-watercolor"
    ),
    RemixStyle(
        id: "billboard",
        label: "Billboard",
        prompt: "Transform this screenshot into a massive Times Square billboard at night. Render the content as a glowing digital billboard on the side of a New York City skyscraper, surrounded by other neon signs and city lights. The billboard should be bright and high-contrast with the screenshot content displayed large and bold. Add realistic nighttime city atmosphere — light reflections on wet streets, crowds below, other illuminated buildings. The content should feel larger than life.",
        loadingMessage: "Lighting up Times Square...",
        sfSymbol: "building.2.fill",
        thumbnailAsset: "remix-billboard"
    ),
]

// MARK: - Screenshot Edit ViewModel

@MainActor
class ScreenshotEditViewModel: ObservableObject {

    // MARK: - Pipeline Steps

    enum PipelineStep: String {
        case idle = "Idle"
        case analyzing = "Analyzing"
        case generating = "Generating"
        case done = "Done"
        case failed = "Failed"
    }

    // MARK: - Published State

    @Published var currentStep: PipelineStep = .idle
    @Published var debugLog: [String] = []
    @Published var errorMessage: String?

    @Published var isAnalyzing = false
    @Published var isGenerating = false

    // Clean Up
    @Published var cleanUpImage: UIImage?

    // Remix
    @Published var remixedImage: UIImage?
    @Published var selectedRemixStyle: RemixStyle?

    // Reimagine
    @Published var reimaginedImage: UIImage?
    @Published var creativityLevel: CGFloat = 0.5

    // Clean Up intensity (0 = basics, 1 = extra clean)
    @Published var cleanUpIntensity: CGFloat = 0.5

    // Smart Card (personalized to screenshot content)
    @Published var smartCardStyle: RemixStyle?
    @Published var smartCardPreviewImage: UIImage?
    private var isLoadingSmartCard = false

    // Inline highlight (drag-to-highlight with native UIEditMenuInteraction)
    @Published var highlightStrokes: [HighlightStroke] = []

    var isProcessing: Bool { isAnalyzing || isGenerating }

    // MARK: - Debug Log

    private func log(_ message: String) {
        let timestamp = Self.timestampFormatter.string(from: Date())
        let entry = "[\(timestamp)] \(message)"
        debugLog.append(entry)
        print("📸 [ScreenshotEdit] \(entry)")
        ssLogger.info("\(message)")
    }

    private static let timestampFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss.SSS"
        return f
    }()

    // MARK: - Clean Up

    /// Uses vision analysis to identify UI chrome (status bars, nav bars, keyboards,
    /// notifications, etc.) then regenerates the image with those elements removed,
    /// leaving only the meaningful content.
    func generateCleanUp(sourceImage: UIImage) {
        guard !isProcessing else { return }

        isAnalyzing = true
        errorMessage = nil
        cleanUpImage = nil
        currentStep = .analyzing
        debugLog = []

        log("Clean Up started")
        log("Image size: \(Int(sourceImage.size.width))x\(Int(sourceImage.size.height))")

        Task {
            do {
                log("Step 1: Analyzing screenshot for UI chrome (Gemini 2.5 Flash)...")

                let analysisPrompt = """
                You are analyzing a screenshot to identify UI chrome and clutter that should be \
                removed to clean it up. Look for: status bars, navigation bars, tab bars, \
                toolbars, keyboards, notification banners, home indicators, battery/signal \
                indicators, and any other system UI elements that are not part of the core content.

                Respond in this exact format:
                ELEMENTS: [comma-separated list of UI elements found, e.g. "status bar, navigation bar, tab bar"]
                CORE_CONTENT: [brief description of the main content the user cares about]
                CROP_SUGGESTION: [top,left,bottom,right inset percentages to crop to core content, e.g. "5,0,8,0"]
                """

                let analysis = try await ApeAPIService.shared.visionChat(
                    image: sourceImage,
                    prompt: analysisPrompt,
                    model: "gemini-2.5-flash",
                    maxDimension: 1024
                )

                log("Analysis: \(String(analysis.prefix(300)))")

                isAnalyzing = false
                isGenerating = true
                currentStep = .generating

                log("Step 2: Cleaning up screenshot (nano-banana)...")

                let editPrompt = """
                Clean up this screenshot by removing all system UI chrome and clutter. \
                Based on this analysis:\n\n\(analysis)\n\n\
                Remove status bars, navigation bars, tab bars, toolbars, keyboards, \
                notification banners, home indicators, and any system overlays. \
                Fill in the removed areas naturally to match the surrounding content. \
                Keep only the core content and make it look clean and polished, \
                as if it were a designed graphic rather than a raw screenshot. \
                Preserve all meaningful content exactly as-is.
                """

                let editedData = try await ApeAPIService.shared.editImage(
                    image: sourceImage,
                    prompt: editPrompt
                )

                guard let generated = UIImage(data: editedData) else {
                    throw ApeAPIError.imageConversionFailed
                }

                cleanUpImage = generated
                currentStep = .done
                log("Clean Up SUCCESS — \(Int(generated.size.width))x\(Int(generated.size.height))")

            } catch {
                let errMsg = "\(error)"
                log("Clean Up FAILED: \(errMsg)")
                errorMessage = errMsg
                currentStep = .failed
            }

            isAnalyzing = false
            isGenerating = false
        }
    }

    // MARK: - Remix

    /// Two-step pipeline:
    ///   1. Vision analysis to understand the screenshot content
    ///   2. Image generation in the target style, preserving the information
    func generateRemix(sourceImage: UIImage, style: RemixStyle) {
        guard !isProcessing else { return }

        selectedRemixStyle = style
        isGenerating = true
        errorMessage = nil
        remixedImage = nil
        currentStep = .generating
        debugLog = []

        log("Remix started — style: \(style.label)")
        log("Image size: \(Int(sourceImage.size.width))x\(Int(sourceImage.size.height))")

        Task {
            do {
                log("Generating remix in \(style.label) style (nano-banana)...")

                let editedData = try await ApeAPIService.shared.editImage(
                    image: sourceImage,
                    prompt: style.prompt
                )

                guard let generated = UIImage(data: editedData) else {
                    throw ApeAPIError.imageConversionFailed
                }

                remixedImage = generated
                currentStep = .done
                log("Remix SUCCESS — \(Int(generated.size.width))x\(Int(generated.size.height))")

            } catch {
                let errMsg = "\(error)"
                log("Remix FAILED: \(errMsg)")
                errorMessage = errMsg
                currentStep = .failed
            }

            isGenerating = false
        }
    }

    // MARK: - Inline Highlight

    func undoLastHighlight() {
        guard !highlightStrokes.isEmpty else { return }
        highlightStrokes.removeLast()
    }

    func clearHighlights() {
        highlightStrokes.removeAll()
    }

    /// Render yellow highlights onto the source image.
    func renderHighlightedImage(source: UIImage, containerSize: CGSize) -> UIImage? {
        guard !highlightStrokes.isEmpty else { return nil }
        let size = source.size
        let displayRect = Self.imageDisplayRect(imageSize: size, containerSize: containerSize)
        guard displayRect.width > 0, displayRect.height > 0 else { return nil }

        UIGraphicsBeginImageContextWithOptions(size, false, source.scale)
        defer { UIGraphicsEndImageContext() }
        source.draw(at: .zero)

        let highlightColor = UIColor.yellow.withAlphaComponent(0.4)
        highlightColor.setFill()

        for stroke in highlightStrokes {
            let normalizedX = (stroke.rect.origin.x - displayRect.origin.x) / displayRect.width
            let normalizedY = (stroke.rect.origin.y - displayRect.origin.y) / displayRect.height
            let normalizedW = stroke.rect.width / displayRect.width
            let normalizedH = stroke.rect.height / displayRect.height

            let imgRect = CGRect(
                x: normalizedX * size.width,
                y: normalizedY * size.height,
                width: normalizedW * size.width,
                height: normalizedH * size.height
            )
            UIBezierPath(roundedRect: imgRect, cornerRadius: 2).fill()
        }

        return UIGraphicsGetImageFromCurrentImageContext()
    }

    /// Calculate where the image actually renders inside the container with scaledToFit.
    static func imageDisplayRect(imageSize: CGSize, containerSize: CGSize) -> CGRect {
        guard imageSize.width > 0, imageSize.height > 0 else {
            return CGRect(origin: .zero, size: containerSize)
        }
        let imageAspect = imageSize.width / imageSize.height
        let containerAspect = containerSize.width / containerSize.height
        let displayW: CGFloat
        let displayH: CGFloat
        if imageAspect > containerAspect {
            displayW = containerSize.width
            displayH = containerSize.width / imageAspect
        } else {
            displayH = containerSize.height
            displayW = containerSize.height * imageAspect
        }
        return CGRect(
            x: (containerSize.width - displayW) / 2,
            y: (containerSize.height - displayH) / 2,
            width: displayW,
            height: displayH
        )
    }

    // MARK: - Reset

    func reset() {
        currentStep = .idle
        debugLog = []
        errorMessage = nil
        isAnalyzing = false
        isGenerating = false
        cleanUpImage = nil
        remixedImage = nil
        selectedRemixStyle = nil
        reimaginedImage = nil
        creativityLevel = 0.5
        cleanUpIntensity = 0.5
        smartCardStyle = nil
        smartCardPreviewImage = nil
        isLoadingSmartCard = false
        highlightStrokes = []
    }

    func resetTool() {
        currentStep = .idle
        errorMessage = nil
        isAnalyzing = false
        isGenerating = false
        cleanUpImage = nil
        remixedImage = nil
        selectedRemixStyle = nil
        reimaginedImage = nil
        smartCardPreviewImage = nil
        highlightStrokes = []
    }

    // MARK: - Smart Card Detection

    func detectSmartCard(sourceImage: UIImage) {
        guard !isLoadingSmartCard, smartCardStyle == nil else { return }

        isLoadingSmartCard = true
        log("Smart card detection started")

        Task {
            do {
                let classifyPrompt = """
                Classify this screenshot in ONE word. Pick the best fit: \
                recipe, conversation, score, price, article, list, music, travel, workout, meme. \
                Respond with ONLY the single word, nothing else.
                """

                let contentType = try await ApeAPIService.shared.visionChat(
                    image: sourceImage,
                    prompt: classifyPrompt,
                    model: "gemini-2.5-flash",
                    maxDimension: 512
                ).trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

                let detected = Self.smartCardConfig(for: contentType)
                smartCardStyle = detected.style
                log("Smart card detected: \(detected.style.label) (type: \(contentType))")

                let previewData = try await ApeAPIService.shared.editImage(
                    image: sourceImage,
                    prompt: detected.style.prompt
                )

                if let preview = UIImage(data: previewData) {
                    smartCardPreviewImage = preview
                    log("Smart card preview generated")
                }

            } catch {
                log("Smart card detection FAILED: \(error)")
                smartCardStyle = RemixStyle(
                    id: "smartCard",
                    label: "Smart Card",
                    category: "For you",
                    prompt: "Transform this screenshot into a clean, shareable summary card with bold typography and a visually appealing layout.",
                    loadingMessage: "Creating your card...",
                    sfSymbol: "wand.and.stars"
                )
            }

            isLoadingSmartCard = false
        }
    }

    private static func smartCardConfig(for contentType: String) -> (style: RemixStyle, emoji: String) {
        switch contentType {
        case "recipe":
            return (RemixStyle(
                id: "smartCard", label: "Recipe Card", category: "For you",
                prompt: "Transform this into a beautiful styled recipe card with warm food photography aesthetic, elegant serif title, clean ingredient layout, decorative food illustrations, and subtle paper texture. Make it look like a premium cookbook page.",
                loadingMessage: "Plating up...", sfSymbol: "fork.knife"
            ), "🍳")
        case "conversation":
            return (RemixStyle(
                id: "smartCard", label: "Quote Card", category: "For you",
                prompt: "Transform the key quote into a bold, shareable quote graphic. Large stylish typography on a gradient background with decorative quotation marks. Clean, bold, immediately readable — like an Instagram quote post.",
                loadingMessage: "Designing quote...", sfSymbol: "quote.bubble.fill"
            ), "💬")
        case "score":
            return (RemixStyle(
                id: "smartCard", label: "Score Card", category: "For you",
                prompt: "Transform this into an energetic hype graphic with bold sports typography, dramatic lighting, speed lines, and dynamic gradients. The score should be the dominant visual element. Make it feel like a victory celebration.",
                loadingMessage: "Building hype...", sfSymbol: "sportscourt.fill"
            ), "🏆")
        case "price":
            return (RemixStyle(
                id: "smartCard", label: "Deal Card", category: "For you",
                prompt: "Transform this into a clean price alert card. Product and price prominent, modern e-commerce aesthetic, large bold price, 'DEAL ALERT' badge. Minimal, premium shopping look.",
                loadingMessage: "Spotting deals...", sfSymbol: "tag.fill"
            ), "💰")
        case "article":
            return (RemixStyle(
                id: "smartCard", label: "Article Card", category: "For you",
                prompt: "Transform this into a magazine-style article card with editorial typography, strong headline, pull quote, subtle gradient backdrop. Premium digital magazine cover feel.",
                loadingMessage: "Going to print...", sfSymbol: "doc.richtext.fill"
            ), "📰")
        case "list":
            return (RemixStyle(
                id: "smartCard", label: "Checklist", category: "For you",
                prompt: "Transform this into a stylish checklist graphic with modern typography, checkbox icons, clear hierarchy, color coding. Beautifully designed planner page aesthetic.",
                loadingMessage: "Organizing...", sfSymbol: "checklist"
            ), "✅")
        case "music":
            return (RemixStyle(
                id: "smartCard", label: "Now Playing", category: "For you",
                prompt: "Transform this into a stylish now-playing card with album art prominence, sleek dark gradient, bold song title, artist name, playback visualizer wave. Premium music player aesthetic.",
                loadingMessage: "Dropping the beat...", sfSymbol: "music.note"
            ), "🎵")
        case "travel":
            return (RemixStyle(
                id: "smartCard", label: "Travel Card", category: "For you",
                prompt: "Transform this into a dreamy travel postcard with cinematic photo treatment, elegant destination typography, subtle map elements, passport stamp details. Wanderlust aesthetic.",
                loadingMessage: "Booking it...", sfSymbol: "airplane"
            ), "✈️")
        case "workout":
            return (RemixStyle(
                id: "smartCard", label: "Workout Card", category: "For you",
                prompt: "Transform this into an energetic fitness summary card with bold stats, dynamic typography, motivational tone, dark gradient with accent colors. Premium fitness tracker aesthetic.",
                loadingMessage: "Pumping iron...", sfSymbol: "figure.run"
            ), "💪")
        case "meme":
            return (RemixStyle(
                id: "smartCard", label: "Meme Card", category: "For you",
                prompt: "Transform this into a shareable meme format with impact font, bold outlines, high contrast, punchy layout. Optimized for maximum humor and shareability.",
                loadingMessage: "Maximum funny...", sfSymbol: "face.smiling.fill"
            ), "😂")
        default:
            return (RemixStyle(
                id: "smartCard", label: "Smart Card", category: "For you",
                prompt: "Transform this screenshot into a clean, shareable summary card. Extract key information, present with bold typography, clean layout, visually appealing background. Professional and immediately understandable.",
                loadingMessage: "Creating your card...", sfSymbol: "wand.and.stars"
            ), "✨")
        }
    }

    // MARK: - Clean Up with Intensity

    func generateCleanUpWithIntensity(sourceImage: UIImage) {
        guard !isProcessing else { return }

        isAnalyzing = true
        errorMessage = nil
        cleanUpImage = nil
        currentStep = .analyzing
        debugLog = []

        let intensity = cleanUpIntensity
        let intensityLabel = intensity < 0.33 ? "basics" : intensity < 0.66 ? "moderate" : "extra clean"
        log("Clean Up started — intensity: \(intensityLabel) (\(String(format: "%.2f", intensity)))")
        log("Image size: \(Int(sourceImage.size.width))x\(Int(sourceImage.size.height))")

        Task {
            do {
                log("Step 1: Analyzing screenshot for UI chrome...")

                let analysisPrompt = """
                You are analyzing a screenshot to identify UI chrome and clutter that should be \
                removed to clean it up. Look for: status bars, navigation bars, tab bars, \
                toolbars, keyboards, notification banners, home indicators, battery/signal \
                indicators, and any other system UI elements that are not part of the core content.

                Respond in this exact format:
                ELEMENTS: [comma-separated list of UI elements found]
                CORE_CONTENT: [brief description of the main content the user cares about]
                CROP_SUGGESTION: [top,left,bottom,right inset percentages to crop to core content, e.g. "5,0,8,0"]
                """

                let analysis = try await ApeAPIService.shared.visionChat(
                    image: sourceImage,
                    prompt: analysisPrompt,
                    model: "gemini-2.5-flash",
                    maxDimension: 1024
                )

                log("Analysis: \(String(analysis.prefix(300)))")

                isAnalyzing = false
                isGenerating = true
                currentStep = .generating

                let scopeDescription: String
                if intensity < 0.33 {
                    scopeDescription = "Only remove the status bar and home indicator. Leave navigation bars, tab bars, and other UI elements intact. Make minimal changes."
                } else if intensity < 0.66 {
                    scopeDescription = "Remove status bars, home indicators, and navigation bars. Leave tab bars and content toolbars intact."
                } else {
                    scopeDescription = "Remove ALL system UI chrome aggressively: status bars, navigation bars, tab bars, toolbars, keyboards, notification banners, home indicators, and any system overlays."
                }

                log("Step 2: Cleaning up screenshot (\(intensityLabel))...")

                let editPrompt = """
                Clean up this screenshot. Based on this analysis:\n\n\(analysis)\n\n\
                \(scopeDescription) \
                Fill in the removed areas naturally to match the surrounding content. \
                Keep only the core content and make it look clean and polished. \
                Preserve all meaningful content exactly as-is.
                """

                let editedData = try await ApeAPIService.shared.editImage(
                    image: sourceImage,
                    prompt: editPrompt
                )

                guard let generated = UIImage(data: editedData) else {
                    throw ApeAPIError.imageConversionFailed
                }

                cleanUpImage = generated
                currentStep = .done
                log("Clean Up SUCCESS — \(Int(generated.size.width))x\(Int(generated.size.height))")

            } catch {
                let errMsg = "\(error)"
                log("Clean Up FAILED: \(errMsg)")
                errorMessage = errMsg
                currentStep = .failed
            }

            isAnalyzing = false
            isGenerating = false
        }
    }

    // MARK: - Reimagine

    func generateReimagine(sourceImage: UIImage) {
        guard !isProcessing else { return }

        isGenerating = true
        errorMessage = nil
        reimaginedImage = nil
        currentStep = .generating
        debugLog = []

        let creativity = creativityLevel
        let creativityLabel = creativity < 0.33 ? "accurate" : creativity < 0.66 ? "balanced" : "creative"
        log("Reimagine started — creativity: \(creativityLabel) (\(String(format: "%.2f", creativity)))")
        log("Image size: \(Int(sourceImage.size.width))x\(Int(sourceImage.size.height))")

        Task {
            do {
                let styleGuidance: String
                if creativity < 0.2 {
                    styleGuidance = "Faithfully reproduce this screenshot with only minor visual polish. Keep all elements, layout, colors, and content virtually identical. Just clean up any imperfections."
                } else if creativity < 0.4 {
                    styleGuidance = "Subtly enhance this screenshot. Keep the same layout and content but improve the visual design — better typography, refined spacing, cleaner colors. Small tasteful improvements only."
                } else if creativity < 0.6 {
                    styleGuidance = "Redesign this screenshot with a fresh perspective. Keep the same information and general structure but reimagine the visual style — new color palette, modern layout, improved hierarchy. Make it look professionally designed."
                } else if creativity < 0.8 {
                    styleGuidance = "Creatively reinterpret this screenshot. Transform the visual style dramatically — bold new aesthetic, artistic layout, expressive typography, unexpected color choices. The content should still be recognizable but the presentation should be strikingly different."
                } else {
                    styleGuidance = "Wildly reimagine this screenshot as an artistic creation. Take extreme creative liberties — abstract the content, use avant-garde design, mix media styles, break conventions. The result should be visually stunning and only loosely connected to the original."
                }

                log("Generating reimagined version...")

                let editedData = try await ApeAPIService.shared.editImage(
                    image: sourceImage,
                    prompt: styleGuidance
                )

                guard let generated = UIImage(data: editedData) else {
                    throw ApeAPIError.imageConversionFailed
                }

                reimaginedImage = generated
                currentStep = .done
                log("Reimagine SUCCESS — \(Int(generated.size.width))x\(Int(generated.size.height))")

            } catch {
                let errMsg = "\(error)"
                log("Reimagine FAILED: \(errMsg)")
                errorMessage = errMsg
                currentStep = .failed
            }

            isGenerating = false
        }
    }
}
