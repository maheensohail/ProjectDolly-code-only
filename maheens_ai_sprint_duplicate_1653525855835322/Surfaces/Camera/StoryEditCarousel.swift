//
//  StoryEditCarousel.swift
//  Project Dolly
//
//  Swipeable carousel for AI-suggested photo edits in Stories creation.
//  After selecting or capturing a photo, users swipe left/right to preview
//  different edit suggestions applied to their photo. Placeholder CIFilter
//  edits stand in for the eventual AI-generated edit pipeline.
//

import SwiftUI
import CoreImage
import CoreImage.CIFilterBuiltins

// MARK: - Story Edit Model

struct StoryEdit: Identifiable {
    let id: Int
    var name: String
    var description: String
    var loadingMessage: String
    var filterType: StoryEditFilterType
    var generatedImage: UIImage?
    var isLoading: Bool

    init(
        id: Int,
        name: String,
        description: String,
        loadingMessage: String = "Generating edit...",
        filterType: StoryEditFilterType,
        generatedImage: UIImage? = nil,
        isLoading: Bool = false
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.loadingMessage = loadingMessage
        self.filterType = filterType
        self.generatedImage = generatedImage
        self.isLoading = isLoading
    }

    /// Placeholder edits using CIFilters (fallback when AI pipeline is unavailable)
    static let placeholders: [StoryEdit] = [
        StoryEdit(id: 0, name: "Original", description: "No edits applied", filterType: .original),
        StoryEdit(id: 1, name: "Edit 1", description: "AI-suggested edit", loadingMessage: "Removing chairs...", filterType: .warmTone),
        StoryEdit(id: 2, name: "Edit 2", description: "AI-suggested edit", loadingMessage: "Changing colors...", filterType: .coolTone),
        StoryEdit(id: 3, name: "Edit 3", description: "AI-suggested edit", loadingMessage: "Removing objects...", filterType: .highContrast),
        StoryEdit(id: 4, name: "Edit 4", description: "AI-suggested edit", loadingMessage: "Adjusting mood...", filterType: .vintage),
        StoryEdit(id: 5, name: "Edit 5", description: "AI-suggested edit", loadingMessage: "For you", filterType: .dramatic),
    ]
}

// MARK: - Filter Types

enum StoryEditFilterType {
    case original
    case warmTone
    case coolTone
    case highContrast
    case vintage
    case dramatic
    case aiGenerated
}

// MARK: - Story Edit Carousel

struct StoryEditCarousel: View {
    let originalImage: UIImage
    let edits: [StoryEdit]

    @State private var selectedIndex: Int = 0
    @State private var filteredImages: [Int: UIImage] = [:]
    @State private var hasPrecomputed: Bool = false
    @State private var revealedEdits: Set<Int> = [0]
    @State private var fadingEdits: Set<Int> = []

    private let particleFadeDuration: Double = 0.6
    private let unblurFadeDuration: Double = 0.4

    var body: some View {
        GeometryReader { geometry in
            TabView(selection: $selectedIndex) {
                ForEach(Array(edits.enumerated()), id: \.element.id) { index, edit in
                    editPageView(for: edit, size: geometry.size)
                        .offset(y: -5)
                        .tag(index)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
        }
        .task {
            await precomputeFilters()
        }
        .onChange(of: selectedIndex) { _, newIndex in
            scheduleReveal(for: edits[newIndex])
        }
    }

    // MARK: - Simulated AI Loading → Sand Dissolve → Reveal

    private func scheduleReveal(for edit: StoryEdit) {
        guard !revealedEdits.contains(edit.id),
              edit.filterType != .original else { return }

        let loadingDelay = Double.random(in: 1.0...1.8)

        DispatchQueue.main.asyncAfter(deadline: .now() + loadingDelay) {
            _ = fadingEdits.insert(edit.id)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + loadingDelay + particleFadeDuration) {
            withAnimation(.easeOut(duration: unblurFadeDuration)) {
                _ = revealedEdits.insert(edit.id)
                fadingEdits.remove(edit.id)
            }
        }
    }

    // MARK: - Page Content

    @ViewBuilder
    private func editPageView(for edit: StoryEdit, size: CGSize) -> some View {
        ZStack {
            if edit.filterType == .aiGenerated {
                if let generated = edit.generatedImage {
                    Image(uiImage: generated)
                        .resizable()
                        .scaledToFill()
                        .frame(width: size.width, height: size.height)
                        .clipped()
                } else {
                    Image(uiImage: originalImage)
                        .resizable()
                        .scaledToFill()
                        .frame(width: size.width, height: size.height)
                        .clipped()
                }
            } else {
                let image = filteredImages[edit.id] ?? originalImage
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: size.width, height: size.height)
                    .clipped()
            }

            if !revealedEdits.contains(edit.id) || edit.isLoading {
                AIEditLoadingOverlay(
                    message: edit.loadingMessage,
                    sourceImage: originalImage,
                    isFadingOut: fadingEdits.contains(edit.id)
                )
                .transition(.opacity)
            }
        }
    }

    // MARK: - Filter Precomputation

    private func precomputeFilters() async {
        guard !hasPrecomputed else { return }
        hasPrecomputed = true

        let image = originalImage
        let editList = edits

        let results = await Task.detached(priority: .userInitiated) {
            var computed: [Int: UIImage] = [:]
            for edit in editList {
                computed[edit.id] = StoryEditFilterProcessor.shared.applyFilter(
                    edit.filterType, to: image
                )
            }
            return computed
        }.value

        filteredImages = results
    }

}

// MARK: - AI Edit Loading Overlay

private struct AIEditLoadingOverlay: View {
    @Environment(\.colorScheme) private var colorScheme
    let message: String
    var sourceImage: UIImage?
    var isFadingOut: Bool

    init(message: String, sourceImage: UIImage? = nil, isFadingOut: Bool = false) {
        self.message = message
        self.sourceImage = sourceImage
        self.isFadingOut = isFadingOut
    }

    var body: some View {
        ZStack {
            KineticSandLoadingView(
                isDarkMode: colorScheme == .dark,
                sourceImage: sourceImage,
                isFadingOut: isFadingOut
            )

            if !isFadingOut {
                VStack(spacing: 12) {
                    Text(message)
                        .font(IGTypography.body2Bold)
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.6), radius: 8)
                }
            }
        }
    }
}

// MARK: - Filter Processor

final class StoryEditFilterProcessor {
    static let shared = StoryEditFilterProcessor()

    private let context = CIContext(options: [.useSoftwareRenderer: false])
    private let cache = NSCache<NSString, UIImage>()

    private init() {
        cache.countLimit = 20
    }

    func applyFilter(_ filterType: StoryEditFilterType, to image: UIImage) -> UIImage {
        if filterType == .original { return image }

        let cacheKey = NSString(string: "\(ObjectIdentifier(image).hashValue)_\(filterType)")
        if let cached = cache.object(forKey: cacheKey) {
            return cached
        }

        guard let ciImage = CIImage(image: image) else { return image }

        let filtered: CIImage?
        switch filterType {
        case .original:
            return image
        case .warmTone:
            filtered = applyWarmTone(to: ciImage)
        case .coolTone:
            filtered = applyCoolTone(to: ciImage)
        case .highContrast:
            filtered = applyHighContrast(to: ciImage)
        case .vintage:
            filtered = applyVintage(to: ciImage)
        case .dramatic:
            filtered = applyDramatic(to: ciImage)
        case .aiGenerated:
            return image
        }

        guard let output = filtered,
              let cgImage = context.createCGImage(output, from: output.extent) else {
            return image
        }

        let result = UIImage(
            cgImage: cgImage,
            scale: image.scale,
            orientation: image.imageOrientation
        )
        cache.setObject(result, forKey: cacheKey)
        return result
    }

    // MARK: - CIFilter Implementations

    private func applyWarmTone(to image: CIImage) -> CIImage? {
        let temp = CIFilter.temperatureAndTint()
        temp.inputImage = image
        temp.neutral = CIVector(x: 6500, y: 0)
        temp.targetNeutral = CIVector(x: 4500, y: 0)
        guard let warmed = temp.outputImage else { return nil }

        let vibrance = CIFilter.vibrance()
        vibrance.inputImage = warmed
        vibrance.amount = 0.3
        return vibrance.outputImage
    }

    private func applyCoolTone(to image: CIImage) -> CIImage? {
        let temp = CIFilter.temperatureAndTint()
        temp.inputImage = image
        temp.neutral = CIVector(x: 6500, y: 0)
        temp.targetNeutral = CIVector(x: 9000, y: 0)
        guard let cooled = temp.outputImage else { return nil }

        let vibrance = CIFilter.vibrance()
        vibrance.inputImage = cooled
        vibrance.amount = -0.1
        return vibrance.outputImage
    }

    private func applyHighContrast(to image: CIImage) -> CIImage? {
        let controls = CIFilter.colorControls()
        controls.inputImage = image
        controls.contrast = 1.4
        controls.saturation = 1.2
        controls.brightness = 0.02
        return controls.outputImage
    }

    private func applyVintage(to image: CIImage) -> CIImage? {
        let chrome = CIFilter.photoEffectChrome()
        chrome.inputImage = image
        guard let chromed = chrome.outputImage else { return nil }

        let fade = CIFilter.colorControls()
        fade.inputImage = chromed
        fade.saturation = 0.85
        fade.contrast = 0.95
        return fade.outputImage
    }

    private func applyDramatic(to image: CIImage) -> CIImage? {
        let controls = CIFilter.colorControls()
        controls.inputImage = image
        controls.saturation = 0.3
        controls.contrast = 1.5
        controls.brightness = -0.05
        return controls.outputImage
    }
}

// MARK: - Preview

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()
        if let image = UIImage(named: "bubble-gum") {
            StoryEditCarousel(
                originalImage: image,
                edits: StoryEdit.placeholders
            )
        }
    }
    .preferredColorScheme(.dark)
}
