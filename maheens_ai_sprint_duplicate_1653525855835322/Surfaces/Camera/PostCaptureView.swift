//
//  PostCaptureView.swift
//  Project Dolly
//
//  Post-capture experience for Stories creation
//  Shown after taking a photo or selecting from gallery
//  Uses hero expand animation from the source gallery tile
//

import Combine
import SwiftUI

// MARK: - Hero Animation Wrapper

struct PostCaptureHero: View {
    let sourceFrame: CGRect
    let imageName: String?
    @EnvironmentObject var app: IGAppState
    
    @State private var animationProgress: CGFloat = 0
    @State private var showStickersSheet: Bool = false
    @State private var isFullyExpanded: Bool = false
    @State private var showAIDebug: Bool = false
    @State private var creationToolsExpanded: Bool = false
    @State private var showAIEditsMode: Bool = false
    @State private var aiEditSelectedTool: String? = nil
    @State private var demoEdits: [StoryEdit] = []
    @StateObject private var aiEditVM = StoryAIEditViewModel()
    @StateObject private var weatherEditVM = WeatherEditViewModel()
    @StateObject private var reframeVM = ReframeViewModel()
    @StateObject private var focusEditVM = FocusEditViewModel()
    @StateObject private var screenshotEditVM = ScreenshotEditViewModel()
    @State private var screenshotEditedImage: UIImage?
    @State private var showScreenshotLoading: Bool = false
    @State private var screenshotLoadingFadeOut: Bool = false
    @State private var screenshotSelectedTool: ScreenshotTool? = nil
    @State private var weatherEditedImage: UIImage?
    @State private var showWeatherLoading: Bool = false
    @State private var weatherLoadingFadeOut: Bool = false
    @State private var reframeExpandedImage: UIImage?
    @State private var showReframeLoading: Bool = false
    @State private var reframeLoadingFadeOut: Bool = false
    @State private var focusEditedImage: UIImage?
    @State private var showFocusLoading: Bool = false
    @State private var focusLoadingFadeOut: Bool = false
    @State private var resolutionEditedImage: UIImage?
    
    private var resolvedImage: UIImage? {
        app.postCaptureImage ?? imageName.flatMap { UIImage(named: $0) }
    }

    /// The latest image after any AI edits, used as source for subsequent edits.
    private var currentImage: UIImage? {
        reframeExpandedImage
            ?? resolutionEditedImage
            ?? focusEditedImage
            ?? screenshotEditedImage
            ?? weatherEditedImage
            ?? resolvedImage
    }

    // Layout constants
    private let statusBarHeight: CGFloat = 54
    private let ctaBarHeight: CGFloat = 64
    
    var body: some View {
        let screen = UIScreen.main.bounds
        
        // Destination = the story media area (below status bar, above CTA bar)
        let destWidth = screen.width
        let destHeight = screen.height - statusBarHeight - ctaBarHeight
        let destX = screen.midX
        let destY = statusBarHeight + destHeight / 2
        
        // Interpolate from source tile frame → story area frame
        let progress = animationProgress
        let currentWidth = max(sourceFrame.width + (destWidth - sourceFrame.width) * progress, 1)
        let currentHeight = max(sourceFrame.height + (destHeight - sourceFrame.height) * progress, 1)
        let currentX = sourceFrame.midX + (destX - sourceFrame.midX) * progress
        let currentY = sourceFrame.midY + (destY - sourceFrame.midY) * progress
        let currentCornerRadius = 20 * progress // 0 (tile) → 20 (story area)
        
        let chromeOpacity = Double(max(progress - 0.6, 0) / 0.4)
        
        ZStack {
            // Black background dims in
            Color.black
                .ignoresSafeArea()
                .opacity(Double(progress))
            
            // The expanding image
            ZStack {
                if let uiImage = resolvedImage {
                    let displayImage: UIImage = {
                        if let expanded = reframeExpandedImage {
                            return expanded
                        }
                        if let resEdited = resolutionEditedImage {
                            return resEdited
                        }
                        if let focusEdited = focusEditedImage {
                            return focusEdited
                        }
                        if let ssEdited = screenshotEditedImage {
                            return ssEdited
                        }
                        if isFullyExpanded && app.creationToolsEnabled {
                            return weatherEditedImage ?? uiImage
                        }
                        return uiImage
                    }()

                    if app.postCaptureIsScreenshot {
                        Image(uiImage: displayImage)
                            .resizable()
                            .scaledToFit()
                            .frame(width: currentWidth, height: currentHeight)
                            .overlay(EmptyView())
                            .overlay(
                                HighlightInteractionLayer(
                                    viewModel: screenshotEditVM,
                                    enabled: showAIEditsMode
                                )
                            )
                    } else {
                        Image(uiImage: displayImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: currentWidth, height: currentHeight)
                            .clipped()
                            .overlay(
                                Group {
                                    if aiEditSelectedTool == "enhance" && focusEditVM.currentStep == .ready {
                                        FocusTapOverlay(
                                            imageSize: uiImage.size,
                                            viewSize: CGSize(width: currentWidth, height: currentHeight),
                                            isSegmenting: focusEditVM.isSegmenting,
                                            onTap: { normalizedPoint in
                                                focusEditVM.addFocusAtPoint(normalizedPoint)
                                            },
                                            onLongPress: { normalizedPoint in
                                                focusEditVM.replaceFocusAtPoint(normalizedPoint)
                                            }
                                        )
                                    }
                                }
                            )
                    }

                    if isFullyExpanded && !app.creationToolsEnabled {
                        let activeEdits: [StoryEdit] = {
                            if app.aiEditDemoMode && !demoEdits.isEmpty {
                                return demoEdits
                            } else if !aiEditVM.edits.isEmpty {
                                return aiEditVM.edits
                            } else {
                                return StoryEdit.placeholders
                            }
                        }()

                        StoryEditCarousel(
                            originalImage: uiImage,
                            edits: activeEdits
                        )
                    }

                    if showWeatherLoading {
                        WeatherLoadingOverlay(
                            sourceImage: uiImage,
                            isFadingOut: weatherLoadingFadeOut,
                            selectedOption: weatherEditVM.selectedOption
                        )
                    }

                    if showReframeLoading {
                        ReframeLoadingOverlay(
                            sourceImage: uiImage,
                            isFadingOut: reframeLoadingFadeOut,
                            expansionLevel: reframeVM.expansionLevel
                        )
                    }

                    if showFocusLoading {
                        FocusLoadingOverlay(
                            sourceImage: uiImage,
                            isFadingOut: focusLoadingFadeOut,
                            selectedStyle: focusEditVM.selectedStyle
                        )
                    }

                    if showScreenshotLoading {
                        ScreenshotLoadingOverlay(
                            sourceImage: uiImage,
                            isFadingOut: screenshotLoadingFadeOut,
                            tool: screenshotSelectedTool,
                            remixStyle: screenshotEditVM.selectedRemixStyle
                        )
                    }

                
                }
                
                // Chrome overlays on top of image - fades in late (hidden in AI edits mode)
                if progress > 0.5 && !showAIEditsMode {
                    PostCaptureImageChrome(
                        onDismiss: dismiss,
                        showStickersSheet: $showStickersSheet,
                        showAIDebug: $showAIDebug,
                        showCreationTools: $creationToolsExpanded,
                        showAIEditsMode: $showAIEditsMode
                    )
                    .opacity(chromeOpacity)
                }
            }
            .frame(
                width: showAIEditsMode ? screen.width - (36.0 / 390.0 * screen.width) : currentWidth,
                height: showAIEditsMode ? screen.height * (626.0 / 844.0) : currentHeight
            )
            .background(app.postCaptureIsScreenshot ? Color.black : Color.clear)
            .clipShape(RoundedRectangle(cornerRadius: showAIEditsMode ? 20 : currentCornerRadius))
            .position(
                x: showAIEditsMode ? screen.midX : currentX,
                y: showAIEditsMode ? screen.height * (80.0 / 844.0) + screen.height * (626.0 / 844.0) / 2 : currentY
            )
            .animation(.spring(response: 0.4, dampingFraction: 0.85), value: showAIEditsMode)

            // AI Edits Mode overlay — branches for screenshots vs photos
            if showAIEditsMode {
                if app.postCaptureIsScreenshot {
                    ScreenshotRemixPanel(
                        viewModel: screenshotEditVM,
                        sourceImage: currentImage,
                        onBack: {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                                screenshotSelectedTool = nil
                                screenshotEditVM.resetTool()
                                showAIEditsMode = false
                            }
                        },
                        onStyleSelected: { style in
                            if let img = currentImage {
                                if style.id == "cleanUp" {
                                    screenshotEditVM.generateCleanUp(sourceImage: img)
                                } else {
                                    screenshotEditVM.generateRemix(sourceImage: img, style: style)
                                }
                            }
                        }
                    )
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                    .zIndex(997)
                } else if aiEditSelectedTool == "light" {
                    AIEditsDialPanel(
                        sceneType: weatherEditVM.sceneType ?? .outdoor,
                        onBack: {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                                aiEditSelectedTool = nil
                            }
                        },
                        onOptionSelected: { option in
                            if let img = currentImage {
                                weatherEditVM.generateLightEdit(option: option, sourceImage: img)
                            }
                        }
                    )
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                    .zIndex(997)
                } else if aiEditSelectedTool == "reframe" {
                    ReframePanel(
                        viewModel: reframeVM,
                        onGenerate: {
                            if let img = currentImage {
                                reframeVM.generateExpansion(sourceImage: img)
                            }
                        },
                        onRegenerate: {
                            if let img = currentImage {
                                reframeVM.regenerate(sourceImage: img)
                            }
                        }
                    )
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                    .zIndex(997)
                } else if aiEditSelectedTool == "enhance" {
                    FocusPanel(
                        viewModel: focusEditVM,
                        sourceImage: currentImage ?? resolvedImage,
                        resolutionResult: $resolutionEditedImage,
                        onRegenerate: {
                            focusEditVM.resetMask()
                            if let img = resolvedImage {
                                focusEditVM.segmentSubject(image: img)
                            }
                        }
                    )
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                    .zIndex(997)
                } else {
                    AIEditsOverlay(
                        sceneType: weatherEditVM.sceneType ?? .outdoor,
                        onToolSelected: { toolId in
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                                aiEditSelectedTool = toolId
                            }
                        }
                    )
                    .transition(.opacity)
                    .zIndex(997)
                }

                // Shared Done button — fades in place across all AI edit panels
                VStack {
                    HStack {
                        Spacer()
                        Button {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                                aiEditSelectedTool = nil
                                screenshotSelectedTool = nil
                                showAIEditsMode = false
                            }
                        } label: {
                            HStack(alignment: .center, spacing: 10) {
                                Text("Done")
                                    .font(IGTypography.body2Bold)
                                    .foregroundStyle(.white)
                            }
                            .padding(.horizontal, 16)
                            .padding(.vertical, 12)
                            .background(Color.white.opacity(0.2))
                            .background(.ultraThinMaterial)
                            .cornerRadius(50)
                            .environment(\.colorScheme, .dark)
                        }
                        .buttonStyle(.igPress)
                        .padding(.trailing, 30 * screen.width / 390)
                    }
                    .padding(.top, 92 * screen.height / 844)
                    Spacer()
                }
                .transition(.opacity)
                .zIndex(998)
            }

            // Debug Overlay
            if showAIDebug {
                if screenshotEditVM.currentStep != .idle {
                    ScreenshotEditDebugOverlay(viewModel: screenshotEditVM, isShowing: $showAIDebug)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .zIndex(999)
                } else if weatherEditVM.currentStep != .idle {
                    WeatherEditDebugOverlay(viewModel: weatherEditVM, isShowing: $showAIDebug)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .zIndex(999)
                } else {
                    AIEditDebugOverlay(viewModel: aiEditVM, isShowing: $showAIDebug)
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .zIndex(999)
                }
            }
            
            // CTA bar at the bottom (hidden in AI edits mode)
            if progress > 0.6 && !showAIEditsMode {
                VStack {
                    Spacer()
                    CreationCTABar()
                }
                .ignoresSafeArea(edges: .bottom)
                .opacity(creationToolsExpanded ? 0 : chromeOpacity)
            }
            
            // Expandable creation tools — shown only when activated
            if app.creationToolsEnabled && creationToolsExpanded && progress > 0.5 {
                ZStack {
                    Color.black.opacity(0.01)
                        .ignoresSafeArea()
                        .onTapGesture {
                            withAnimation(.spring(
                                response: IGAnimation.springResponse,
                                dampingFraction: IGAnimation.springDamping
                            )) {
                                creationToolsExpanded = false
                            }
                        }

                    VStack {
                        Spacer()
                        ExpandableCreationTools(
                            isExpanded: $creationToolsExpanded,
                            showDebug: $showAIDebug,
                            sourceImage: resolvedImage,
                            currentEditedImage: currentImage,
                            weatherEditVM: weatherEditVM
                        )
                        .padding(.horizontal, 8)
                        .padding(.bottom, 8)
                    }
                    .ignoresSafeArea(edges: .bottom)
                }
                .opacity(chromeOpacity)
                .zIndex(998)
            }
        }
        .ignoresSafeArea()
        .preferredColorScheme(.dark)
        .sheet(isPresented: $showStickersSheet) {
            StickersSheet()
        }
        .onAppear {
            DispatchQueue.main.async {
                animationProgress = 0
                isFullyExpanded = false
                
                // Kick off AI edit carousel pipeline only when creation tools are off
                if app.creationToolsEnabled {
                    if let uiImage = resolvedImage {
                        weatherEditVM.preAnalyze(image: uiImage)
                        focusEditVM.segmentSubject(image: uiImage)
                    }
                } else if app.aiEditDemoMode {
                    let editNames = ["ai-edit-demo-edit1", "ai-edit-demo-edit2", "ai-edit-demo-edit3", "ai-edit-demo-edit4"]
                    let loadingMessages = ["Removing chairs...", "Changing colors...", "Removing objects...", "For you"]
                    var edits: [StoryEdit] = [
                        StoryEdit(id: 0, name: "Original", description: "No edits applied", filterType: .original)
                    ]
                    for (i, editName) in editNames.enumerated() {
                        if let path = Bundle.main.path(forResource: editName, ofType: "png"),
                           let img = UIImage(contentsOfFile: path) {
                            edits.append(StoryEdit(
                                id: i + 1,
                                name: "Edit \(i + 1)",
                                description: "AI-suggested edit",
                                loadingMessage: loadingMessages[i],
                                filterType: .aiGenerated,
                                generatedImage: img
                            ))
                        }
                    }
                    demoEdits = edits
                } else if let uiImage = resolvedImage {
                    aiEditVM.analyzeAndGenerateEdits(for: uiImage)
                }
                
                // Expand from tile to story area
                withAnimation(.spring(response: 0.35, dampingFraction: 0.82)) {
                    animationProgress = 1.0
                }
                // Enable filter swiping after hero animation settles
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) {
                    isFullyExpanded = true
                }
            }
        }
        .onChange(of: app.showPostCapture) { _, newValue in
            if !newValue {
                isFullyExpanded = false
                withAnimation(.spring(response: 0.25, dampingFraction: 0.82)) {
                    animationProgress = 0
                }
            }
        }
        .onChange(of: weatherEditVM.isGenerating) { _, generating in
            if generating {
                weatherLoadingFadeOut = false
                withAnimation(.easeIn(duration: 0.3)) {
                    showWeatherLoading = true
                }
            }
        }
        .onChange(of: weatherEditVM.editedImage) { _, newImage in
            guard let newImage else { return }
            weatherLoadingFadeOut = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                withAnimation(.easeOut(duration: 0.4)) {
                    weatherEditedImage = newImage
                    showWeatherLoading = false
                }
            }
        }
        .onChange(of: reframeVM.isGenerating) { _, generating in
            if generating {
                reframeLoadingFadeOut = false
                withAnimation(.easeIn(duration: 0.3)) {
                    showReframeLoading = true
                }
            }
        }
        .onChange(of: reframeVM.expandedImage) { _, newImage in
            guard let newImage else { return }
            reframeLoadingFadeOut = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                withAnimation(.easeOut(duration: 0.4)) {
                    reframeExpandedImage = newImage
                    showReframeLoading = false
                }
            }
        }
        .onChange(of: focusEditVM.isSegmenting) { _, segmenting in
            guard aiEditSelectedTool == "enhance" else { return }
            if segmenting {
                focusLoadingFadeOut = false
                withAnimation(.easeIn(duration: 0.3)) {
                    showFocusLoading = true
                }
            } else {
                focusLoadingFadeOut = true
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    withAnimation(.easeOut(duration: 0.3)) {
                        showFocusLoading = false
                    }
                }
            }
        }
        .onChange(of: focusEditVM.editedImage) { _, newImage in
            guard aiEditSelectedTool == "enhance" else { return }
            withAnimation(.easeOut(duration: 0.3)) {
                focusEditedImage = newImage
            }
        }
        .onChange(of: aiEditSelectedTool) { _, newTool in
            if newTool == "enhance" {
                if focusEditVM.currentStep == .idle {
                    if let img = resolvedImage {
                        focusEditVM.segmentSubject(image: img)
                    }
                } else if focusEditVM.currentStep == .ready {
                    focusEditVM.applyBlur()
                    focusEditedImage = focusEditVM.editedImage
                }
            }
        }
        .onChange(of: screenshotEditVM.isAnalyzing) { _, analyzing in
            if analyzing {
                screenshotLoadingFadeOut = false
                withAnimation(.easeIn(duration: 0.3)) {
                    showScreenshotLoading = true
                }
            }
        }
        .onChange(of: screenshotEditVM.isGenerating) { _, generating in
            if generating {
                screenshotLoadingFadeOut = false
                withAnimation(.easeIn(duration: 0.3)) {
                    showScreenshotLoading = true
                }
            }
        }
        .onChange(of: screenshotEditVM.cleanUpImage) { _, newImage in
            guard let newImage else { return }
            screenshotLoadingFadeOut = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                withAnimation(.easeOut(duration: 0.4)) {
                    screenshotEditedImage = newImage
                    showScreenshotLoading = false
                }
            }
        }
        .onChange(of: screenshotEditVM.remixedImage) { _, newImage in
            guard let newImage else { return }
            screenshotLoadingFadeOut = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                withAnimation(.easeOut(duration: 0.4)) {
                    screenshotEditedImage = newImage
                    showScreenshotLoading = false
                }
            }
        }
        .onChange(of: screenshotEditVM.reimaginedImage) { _, newImage in
            guard let newImage else { return }
            screenshotLoadingFadeOut = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                withAnimation(.easeOut(duration: 0.4)) {
                    screenshotEditedImage = newImage
                    showScreenshotLoading = false
                }
            }
        }
    }
    
    private func dismiss() {
        isFullyExpanded = false
        showAIEditsMode = false
        aiEditSelectedTool = nil
        aiEditVM.reset()
        weatherEditVM.reset()
        reframeVM.reset()
        focusEditVM.reset()
        screenshotEditVM.reset()
        weatherEditedImage = nil
        showWeatherLoading = false
        reframeExpandedImage = nil
        showReframeLoading = false
        focusEditedImage = nil
        showFocusLoading = false
        resolutionEditedImage = nil
        screenshotEditedImage = nil
        showScreenshotLoading = false
        screenshotSelectedTool = nil
        demoEdits = []
        withAnimation(.spring(response: 0.25, dampingFraction: 0.82)) {
            app.showPostCapture = false
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            app.postCaptureImageName = nil
            app.postCaptureImage = nil
            app.postCapturePhotoIndex = nil
            app.postCaptureSourceFrame = .zero
            app.postCaptureIsScreenshot = false
        }
    }
}

// MARK: - Image Chrome (overlays on the photo)

private struct PostCaptureImageChrome: View {
    let onDismiss: () -> Void
    @Binding var showStickersSheet: Bool
    @Binding var showAIDebug: Bool
    @Binding var showCreationTools: Bool
    @Binding var showAIEditsMode: Bool
    
    var body: some View {
        ZStack {
            // Close button - top left
            VStack {
                HStack {
                    Button(action: onDismiss) {
                        BlurredToolButton(
                            bundleIcon: "postcap-x",
                            fallbackSFSymbol: "xmark"
                        )
                    }
                    Spacer()
                }
                .padding(IGSpacing.small)
                Spacer()
            }
            
            // Tools sidebar - top right
            VStack {
                HStack {
                    Spacer()
                    PostCaptureToolsSidebar(
                        showStickersSheet: $showStickersSheet,
                        showAIDebug: $showAIDebug,
                        showCreationTools: $showCreationTools,
                        showAIEditsMode: $showAIEditsMode
                    )
                        .padding(.top, IGSpacing.small)
                        .padding(.trailing, IGSpacing.small)
                }
                Spacer()
            }
        }
    }
}

// MARK: - Tool Definition

private struct ToolItem: Identifiable {
    let id: String
    let bundleIcon: String
    let fallbackSFSymbol: String
    let label: String
}

private let primaryTools: [ToolItem] = [
    ToolItem(id: "text", bundleIcon: "postcap-text", fallbackSFSymbol: "textformat", label: "Text"),
    ToolItem(id: "sticker", bundleIcon: "postcap-sticker", fallbackSFSymbol: "face.smiling", label: "Stickers"),
    ToolItem(id: "music", bundleIcon: "postcap-music", fallbackSFSymbol: "music.note", label: "Audio"),
    ToolItem(id: "sparkles", bundleIcon: "paintbrush-gen-ai", fallbackSFSymbol: "paintbrush.pointed.fill", label: "Effects"),
]

private let expandedTools: [ToolItem] = [
    ToolItem(id: "mention", bundleIcon: "postcap-mention", fallbackSFSymbol: "at", label: "Mention"),
    ToolItem(id: "draw", bundleIcon: "postcap-draw", fallbackSFSymbol: "scribble.variable", label: "Draw"),
    ToolItem(id: "download", bundleIcon: "postcap-download", fallbackSFSymbol: "arrow.down.to.line", label: "Download"),
    ToolItem(id: "more", bundleIcon: "postcap-more", fallbackSFSymbol: "ellipsis", label: "More"),
]

// MARK: - Tools Sidebar (with expand/collapse)

private struct PostCaptureToolsSidebar: View {
    @Binding var showStickersSheet: Bool
    @Binding var showAIDebug: Bool
    @Binding var showCreationTools: Bool
    @Binding var showAIEditsMode: Bool
    @State private var isExpanded: Bool = false
    @State private var labelsVisible: Bool = false
    
    private var visibleTools: [ToolItem] {
        isExpanded ? primaryTools + expandedTools : primaryTools
    }
    
    var body: some View {
        HStack(alignment: .top, spacing: IGSpacing.xsmall) {
            // Labels column — only when expanded, fades in
            if labelsVisible {
                VStack(spacing: IGSpacing.small) {
                    ForEach(visibleTools) { tool in
                        Text(tool.label)
                            .font(IGTypography.body2Bold)
                            .foregroundStyle(.white)
                            .shadow(color: .black.opacity(0.6), radius: 12, x: 0, y: 2)
                            .frame(width: 100, height: IGSpacing.touchTarget, alignment: .trailing)
                    }
                }
                .transition(.opacity)
            }
            
            // Icon buttons column
            VStack(spacing: IGSpacing.small) {
                // Tool buttons
                ForEach(visibleTools) { tool in
                    Button(action: {
                        if tool.id == "sticker" {
                            showStickersSheet = true
                        } else if tool.id == "music" {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                                showAIDebug.toggle()
                            }
                        } else if tool.id == "sparkles" {
                            withAnimation(.spring(response: 0.35, dampingFraction: 0.85)) {
                                showAIEditsMode = true
                            }
                        }
                    }) {
                        BlurredToolButton(
                            bundleIcon: tool.bundleIcon,
                            fallbackSFSymbol: tool.fallbackSFSymbol
                        )
                    }
                    .transition(.opacity.combined(with: .move(edge: .top)))
                }
                
                // Chevron toggle — rotates 180° when expanded
                Button(action: toggleExpand) {
                    ZStack {
                        Capsule()
                            .fill(.ultraThinMaterial)
                            .environment(\.colorScheme, .dark)
                            .frame(width: IGSpacing.touchTarget, height: 28)
                        
                        PostCaptureIcon(
                            bundleIcon: "postcap-chevron-down",
                            fallbackSFSymbol: "chevron.down",
                            size: 12
                        )
                        .rotationEffect(.degrees(isExpanded ? 180 : 0))
                    }
                    .frame(height: IGSpacing.touchTarget)
                }
            }
        }
    }
    
    private func toggleExpand() {
        if isExpanded {
            // Collapse: fade out labels first, then collapse items
            withAnimation(.easeOut(duration: IGAnimation.shortOut)) {
                labelsVisible = false
            }
            withAnimation(.spring(response: IGAnimation.springResponse, dampingFraction: IGAnimation.springDamping)) {
                isExpanded = false
            }
        } else {
            // Expand: expand items first, then fade in labels
            withAnimation(.spring(response: IGAnimation.springResponse, dampingFraction: IGAnimation.springDamping)) {
                isExpanded = true
            }
            withAnimation(.easeIn(duration: IGAnimation.fastIn).delay(0.05)) {
                labelsVisible = true
            }
        }
    }
}

// MARK: - Blurred Tool Button (circle with icon)

private struct BlurredToolButton: View {
    let bundleIcon: String
    let fallbackSFSymbol: String
    var iconSize: CGFloat = IGSize.iconLarge
    
    var body: some View {
        ZStack {
            Circle()
                .fill(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
                .frame(width: IGSpacing.touchTarget, height: IGSpacing.touchTarget)
            
            PostCaptureIcon(
                bundleIcon: bundleIcon,
                fallbackSFSymbol: fallbackSFSymbol,
                size: iconSize
            )
        }
    }
}

// MARK: - Icon loader (bundle PNG with SF Symbol fallback)

private struct PostCaptureIcon: View {
    let bundleIcon: String
    let fallbackSFSymbol: String
    var size: CGFloat = IGSize.iconLarge
    
    var body: some View {
        if let uiImage = loadBundleIcon(bundleIcon) {
            Image(uiImage: uiImage)
                .resizable()
                .renderingMode(.template)
                .aspectRatio(contentMode: .fit)
                .frame(width: size, height: size)
                .foregroundStyle(Color(hex: "F8F9F9"))
        } else {
            Image(systemName: fallbackSFSymbol)
                .font(.system(size: size * 0.75, weight: .medium))
                .foregroundStyle(Color(hex: "F8F9F9"))
        }
    }
    
    /// Load icon from bundle with @2x/@3x resolution support
    private func loadBundleIcon(_ name: String) -> UIImage? {
        let scale = Int(UIScreen.main.scale)
        let scaledNames = scale == 3
            ? ["\(name)@3x", "\(name)@2x", name]
            : scale == 2
                ? ["\(name)@2x", name]
                : [name]
        
        for scaledName in scaledNames {
            if let path = Bundle.main.path(forResource: scaledName, ofType: "png"),
               let image = UIImage(contentsOfFile: path) {
                return image
            }
        }
        return nil
    }
}

// MARK: - AI Edits Overlay

private struct AIEditsTool: Identifiable {
    let id: String
    let label: String
    let bundleIcon: String
    let fallbackSFSymbol: String
}

private let aiEditsTools: [AIEditsTool] = [
    AIEditsTool(id: "light", label: "Light", bundleIcon: "coverage-full", fallbackSFSymbol: "sun.max"),
    AIEditsTool(id: "reframe", label: "Reframe", bundleIcon: "auto-frame-prism", fallbackSFSymbol: "crop"),
    AIEditsTool(id: "enhance", label: "Enhance", bundleIcon: "water-resistant", fallbackSFSymbol: "drop.fill"),
]

private struct AIEditsOverlay: View {
    var sceneType: SceneType
    var onToolSelected: (String) -> Void

    @State private var labelVisible = false

    private let ref = CGSize(width: 390, height: 844)

    private var tools: [AIEditsTool] {
        var t = aiEditsTools
        if sceneType == .indoor {
            t[0] = AIEditsTool(id: "light", label: "Light", bundleIcon: "coverage-full", fallbackSFSymbol: "sun.max")
        }
        return t
    }

    var body: some View {
        let screen = UIScreen.main.bounds
        let sx = screen.width / ref.width
        let sy = screen.height / ref.height

        VStack(alignment: .center, spacing: 0) {
            Spacer()

            Text("Long press to edit")
                .font(IGTypography.body2Bold)
                .foregroundStyle(.white)
                .shadow(color: .black.opacity(0.3), radius: 3, x: 0, y: 0)
                .padding(.bottom, (706 - 666 - 16) * sy)
                .opacity(labelVisible ? 1 : 0)
                .onAppear {
                    withAnimation(.easeIn(duration: 0.25)) {
                        labelVisible = true
                    }
                }

            HStack(spacing: 0) {
                ForEach(tools) { tool in
                    Button {
                        onToolSelected(tool.id)
                    } label: {
                        VStack(spacing: 8) {
                            ZStack {
                                Circle()
                                    .fill(Color(red: 43/255, green: 48/255, blue: 54/255).opacity(0.5))
                                    .frame(width: 48, height: 48)

                                aiEditsIcon(bundleIcon: tool.bundleIcon, fallback: tool.fallbackSFSymbol)
                            }

                            Text(tool.label)
                                .font(IGTypography.body2Bold)
                                .foregroundStyle(.white)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20 * sx)
            .padding(.top, 20 * sy)
            .padding(.bottom, 12 * sy)

            // Home indicator space
            Spacer()
                .frame(height: 34 * sy)
        }
        .padding(0)
        .frame(width: screen.width, height: screen.height, alignment: .center)
        .ignoresSafeArea()
    }

    private func aiEditsIcon(bundleIcon: String, fallback: String) -> some View {
        Group {
            if let uiImage = loadBundleIcon(bundleIcon) {
                Image(uiImage: uiImage)
                    .resizable()
                    .renderingMode(.template)
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 24, height: 24)
                    .foregroundStyle(.white)
            } else {
                Image(systemName: fallback)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(width: 24, height: 24)
            }
        }
    }

    private func loadBundleIcon(_ name: String) -> UIImage? {
        let scale = Int(UIScreen.main.scale)
        let scaledNames = scale == 3
            ? ["\(name)@3x", "\(name)@2x", name]
            : scale == 2 ? ["\(name)@2x", name] : [name]
        for scaledName in scaledNames {
            if let path = Bundle.main.path(forResource: scaledName, ofType: "png"),
               let image = UIImage(contentsOfFile: path) {
                return image
            }
        }
        return nil
    }
}

// MARK: - AI Edits Dial Panel (Light tool selected)

private struct AIEditsDialPanel: View {
    var sceneType: SceneType
    var onBack: () -> Void
    var onOptionSelected: (LightEditOption) -> Void

    @State private var wheelDragging: Bool = false

    private let ref = CGSize(width: 390, height: 844)

    var body: some View {
        let screen = UIScreen.main.bounds
        let sy = screen.height / ref.height
        let sliderTop = 720.0 * sy

        VStack(spacing: 0) {
            Spacer()
                .frame(height: sliderTop)

            LightingControlWheel(
                sceneType: sceneType,
                onBack: onBack,
                onOptionSelected: { option in
                    onOptionSelected(option)
                },
                isDragging: $wheelDragging
            )

            Spacer()
        }
        .frame(width: screen.width, height: screen.height)
        .ignoresSafeArea()
    }
}

// MARK: - Caption Overlay

private struct CaptionOverlay: View {
    var body: some View {
        ZStack(alignment: .bottomLeading) {
            // Legibility gradient
            LinearGradient(
                colors: [
                    Color(hex: "0C1014").opacity(0),
                    Color(hex: "0C1014").opacity(0.2)
                ],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 96)
            
            // Caption text
            Text("Add a caption...")
                .font(IGTypography.body2Bold)
                .foregroundStyle(Color(hex: "F8F9F9").opacity(0.8))
                .shadow(color: .black.opacity(0.3), radius: 3, x: 0, y: 0)
                .padding(.leading, 20)
                .padding(.bottom, 20)
        }
    }
}

// MARK: - Creation CTA Bar

private struct CreationCTABar: View {
    var body: some View {
        HStack(spacing: IGSpacing.xsmall) {
            // Flexible pill buttons — both expand equally to fill available space
            YourStoryButton()
            CloseFriendsButton()
            
            // Fixed-size send button
            SendButton()
        }
        .padding(IGSpacing.small)
    }
}

// MARK: - Your Story Button

private struct YourStoryButton: View {
    var body: some View {
        Button(action: {}) {
            HStack(spacing: 6) {
                // Profile photo — 24pt image inside 28pt container
                BundleImage(name: "avatar_1.png")
                    .scaledToFill()
                    .frame(width: 24, height: 24)
                    .clipShape(Circle())
                    .frame(width: 28, height: 28)
                
                Text("Your story")
                    .font(IGTypography.body2Bold)
                    .foregroundStyle(.white)
            }
            .padding(.leading, 14)
            .padding(.trailing, 16)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity)
            .background(
                Capsule()
                    .fill(.ultraThinMaterial)
                    .environment(\.colorScheme, .dark)
            )
        }
    }
}

// MARK: - Close Friends Button

private struct CloseFriendsButton: View {
    var body: some View {
        Button(action: {}) {
            HStack(spacing: 6) {
                // Close friends star icon — green circle with white star
                ZStack {
                    Circle()
                        .fill(Color(hex: "1CD164"))
                        .frame(width: 24, height: 24)
                    
                    PostCaptureIcon(
                        bundleIcon: "postcap-star",
                        fallbackSFSymbol: "star.fill",
                        size: 10
                    )
                    .foregroundStyle(.white)
                }
                .frame(width: 28, height: 28)
                
                Text("Close friends")
                    .font(IGTypography.body2Bold)
                    .foregroundStyle(.white)
            }
            .padding(.leading, 6)
            .padding(.trailing, 16)
            .padding(.vertical, 6)
            .frame(maxWidth: .infinity)
            .background(
                Capsule()
                    .fill(.ultraThinMaterial)
                    .environment(\.colorScheme, .dark)
            )
        }
    }
}

// MARK: - Send Button

private struct SendButton: View {
    var body: some View {
        Button(action: {}) {
            ZStack {
                Circle()
                    .fill(.white)
                    .frame(width: IGSpacing.touchTarget, height: IGSpacing.touchTarget)
                    .shadow(color: .black.opacity(0.15), radius: 12, x: 0, y: 4)
                
                PostCaptureIcon(
                    bundleIcon: "postcap-arrow-right",
                    fallbackSFSymbol: "arrow.right",
                    size: IGSize.iconLarge
                )
                .foregroundStyle(IGColor.alwaysDark)
            }
        }
        .fixedSize()
    }
}

// MARK: - Reframe Expansion Panel

private struct ReframePanel: View {
    @ObservedObject var viewModel: ReframeViewModel
    var onGenerate: () -> Void
    var onRegenerate: () -> Void

    @State private var isDragging = false
    @State private var dragNormalized: CGFloat = 0

    private let ref = CGSize(width: 390, height: 844)
    private let trackWidth: CGFloat = 289
    private let trackHeight: CGFloat = 48
    private let iconSize: CGFloat = 24
    private let thumbPadding: CGFloat = 24

    private var currentNormalized: CGFloat {
        isDragging ? dragNormalized : viewModel.normalizedLevel
    }

    private var usableWidth: CGFloat { trackWidth - thumbPadding * 2 }

    private var currentThumbX: CGFloat {
        thumbPadding + usableWidth * max(0, min(1, currentNormalized))
    }

    private var reframeLevelLabel: String {
        let inverted = 1.0 - max(0, min(1, currentNormalized))
        let raw = viewModel.minExpansion + inverted * (viewModel.maxExpansion - viewModel.minExpansion)
        let snapped = (raw / viewModel.stepSize).rounded() * viewModel.stepSize
        return String(format: "%.2gx", snapped)
    }

    var body: some View {
        let screen = UIScreen.main.bounds
        let sy = screen.height / ref.height
        let sliderTop = 720.0 * sy

        VStack(spacing: 0) {
            Spacer()
                .frame(height: sliderTop)

            reframeSliderView

            Spacer()
        }
        .frame(width: screen.width, height: screen.height)
        .ignoresSafeArea()
    }

    private var reframeSliderView: some View {
        let fillWidth = max(trackHeight, currentThumbX + trackHeight / 2)

        return ZStack(alignment: .leading) {
            Capsule()
                .fill(Color(red: 0x2b/255, green: 0x30/255, blue: 0x36/255).opacity(0.5))
                .background(.ultraThinMaterial, in: Capsule())
                .environment(\.colorScheme, .dark)

            Capsule()
                .fill(Color.white.opacity(0.06))
                .frame(width: min(fillWidth + 24, trackWidth), height: trackHeight)
                .blur(radius: 16)

            Capsule()
                .fill(
                    LinearGradient(
                        stops: [
                            .init(color: .white.opacity(0.32), location: 0),
                            .init(color: .white.opacity(0.20), location: 0.6),
                            .init(color: .white.opacity(0.14), location: 1.0),
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .overlay(
                    RadialGradient(
                        colors: [.white.opacity(0.12), .clear],
                        center: .trailing,
                        startRadius: 0,
                        endRadius: fillWidth * 0.5
                    )
                    .clipShape(Capsule())
                )
                .shadow(
                    color: Color(red: 12/255, green: 16/255, blue: 20/255).opacity(0.16),
                    radius: 16, x: 0, y: 8
                )
                .frame(width: min(fillWidth, trackWidth), height: trackHeight)

            Text(reframeLevelLabel)
                .font(IGTypography.body2Bold)
                .foregroundStyle(.white)
                .contentTransition(.numericText())
                .fixedSize()
                .frame(width: 0)
                .offset(x: currentThumbX)
        }
        .frame(width: trackWidth, height: trackHeight)
        .clipShape(Capsule())
        .contentShape(Capsule())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    let progress = (value.location.x - thumbPadding) / usableWidth
                    withAnimation(.interactiveSpring(response: 0.08, dampingFraction: 0.9)) {
                        isDragging = true
                        dragNormalized = max(0, min(1, progress))
                    }
                }
                .onEnded { _ in
                    let value = dragNormalized
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                        isDragging = false
                        viewModel.setNormalized(value)
                    }
                    onGenerate()
                }
        )
    }
}

// MARK: - Reframe Slider (capsule track with glass fill indicator)

private struct ReframeSlider: View {
    let normalizedValue: CGFloat
    var onDrag: (CGFloat) -> Void
    var onDragEnd: (CGFloat) -> Void

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height
            let fillWidth = max(normalizedValue * w, 0)

            ZStack(alignment: .leading) {
                // Track background — dark blurred capsule
                Capsule()
                    .fill(Color.black.opacity(0.3))
                    .background(
                        Capsule()
                            .fill(.ultraThinMaterial)
                            .environment(\.colorScheme, .dark)
                    )
                    .clipShape(Capsule())

                // Fill indicator — glass pill with glow
                if fillWidth > 2 {
                    let isFullWidth = fillWidth >= w - 2
                    UnevenRoundedRectangle(
                        topLeadingRadius: h / 2,
                        bottomLeadingRadius: h / 2,
                        bottomTrailingRadius: isFullWidth ? h / 2 : 6,
                        topTrailingRadius: isFullWidth ? h / 2 : 6
                    )
                    .fill(
                        LinearGradient(
                            stops: [
                                .init(color: .white.opacity(0.4), location: 0),
                                .init(color: .white.opacity(0.25), location: 0.5),
                                .init(color: .white.opacity(0.15), location: 1.0)
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .overlay(
                        RadialGradient(
                            colors: [.white.opacity(0.2), .clear],
                            center: .trailing,
                            startRadius: 0,
                            endRadius: fillWidth * 0.6
                        )
                        .clipShape(
                            UnevenRoundedRectangle(
                                topLeadingRadius: h / 2,
                                bottomLeadingRadius: h / 2,
                                bottomTrailingRadius: isFullWidth ? h / 2 : 6,
                                topTrailingRadius: isFullWidth ? h / 2 : 6
                            )
                        )
                    )
                    .shadow(
                        color: Color(red: 12/255, green: 16/255, blue: 20/255).opacity(0.16),
                        radius: 16, x: 0, y: 8
                    )
                    .frame(width: fillWidth, height: h)
                }
            }
            .contentShape(Capsule())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        let normalized = min(max(value.location.x / w, 0), 1)
                        onDrag(normalized)
                    }
                    .onEnded { value in
                        let normalized = min(max(value.location.x / w, 0), 1)
                        onDragEnd(normalized)
                    }
            )
        }
    }
}

// MARK: - Reframe Loading Overlay

private struct ReframeLoadingOverlay: View {
    let sourceImage: UIImage
    var isFadingOut: Bool
    var expansionLevel: CGFloat

    var body: some View {
        ZStack {
            KineticSandLoadingView(
                isDarkMode: true,
                sourceImage: sourceImage,
                isFadingOut: isFadingOut
            )

            if !isFadingOut {
                VStack {
                    Spacer()
                    Text("Expanding image \(String(format: "%.2gx", expansionLevel))...")
                        .font(IGTypography.body2Bold)
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.5), radius: 8, x: 0, y: 2)
                        .padding(.bottom, 120)
                }
            }
        }
    }
}

// MARK: - Focus Tap-to-Select Overlay

private struct FocusTapOverlay: View {
    let imageSize: CGSize
    let viewSize: CGSize
    var isSegmenting: Bool
    var onTap: (CGPoint) -> Void
    var onLongPress: (CGPoint) -> Void

    @State private var tapRipple: CGPoint? = nil
    @State private var showRipple = false

    var body: some View {
        GeometryReader { geo in
            Color.clear
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onEnded { value in
                            guard !isSegmenting else { return }
                            let location = value.location
                            let normalized = normalizePoint(location, in: geo.size)

                            tapRipple = location
                            withAnimation(.easeOut(duration: 0.3)) {
                                showRipple = true
                            }
                            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                                withAnimation(.easeOut(duration: 0.3)) {
                                    showRipple = false
                                }
                            }

                            onTap(normalized)
                        }
                )
                .simultaneousGesture(
                    LongPressGesture(minimumDuration: 0.5)
                        .sequenced(before: DragGesture(minimumDistance: 0))
                        .onEnded { value in
                            guard !isSegmenting else { return }
                            if case .second(true, let drag) = value, let loc = drag?.location {
                                let normalized = normalizePoint(loc, in: geo.size)
                                onLongPress(normalized)
                            }
                        }
                )
                .overlay(
                    Group {
                        if showRipple, let point = tapRipple {
                            Circle()
                                .stroke(Color.white.opacity(0.6), lineWidth: 2)
                                .frame(width: 44, height: 44)
                                .scaleEffect(showRipple ? 1.5 : 0.5)
                                .opacity(showRipple ? 0 : 1)
                                .position(point)
                                .allowsHitTesting(false)
                        }
                    }
                )
        }
    }

    private func normalizePoint(_ point: CGPoint, in viewSize: CGSize) -> CGPoint {
        let imgAspect = imageSize.width / imageSize.height
        let viewAspect = viewSize.width / viewSize.height

        var normX: CGFloat
        var normY: CGFloat

        if imgAspect > viewAspect {
            let visibleHeight = viewSize.height
            let scaledWidth = visibleHeight * imgAspect
            let offsetX = (scaledWidth - viewSize.width) / 2.0
            normX = (point.x + offsetX) / scaledWidth
            normY = point.y / visibleHeight
        } else {
            let visibleWidth = viewSize.width
            let scaledHeight = visibleWidth / imgAspect
            let offsetY = (scaledHeight - viewSize.height) / 2.0
            normX = point.x / visibleWidth
            normY = (point.y + offsetY) / scaledHeight
        }

        return CGPoint(
            x: min(max(normX, 0), 1),
            y: min(max(normY, 0), 1)
        )
    }
}

// MARK: - Focus / Depth-of-Field Panel

private enum EnhanceMode {
    case depth
    case resolution
}

private struct FocusPanel: View {
    @ObservedObject var viewModel: FocusEditViewModel
    var sourceImage: UIImage?
    @Binding var resolutionResult: UIImage?
    var onRegenerate: () -> Void

    @StateObject private var resolutionVM = ResolutionEditViewModel()
    @State private var mode: EnhanceMode = .depth
    @State private var isDragging = false
    @State private var dragNormalized: CGFloat = 0
    @State private var resolutionDragging = false
    @State private var resolutionDragNormalized: CGFloat = 0.5
    @State private var showResLoading = false
    @State private var resLoadingFadeOut = false

    private let ref = CGSize(width: 390, height: 844)
    private let trackWidth: CGFloat = 289
    private let trackHeight: CGFloat = 48
    private let iconSize: CGFloat = 24
    private let thumbPadding: CGFloat = 24

    private var currentNormalized: CGFloat {
        isDragging ? dragNormalized : viewModel.normalizedIntensity
    }

    private var resolutionNormalized: CGFloat {
        resolutionDragging ? resolutionDragNormalized : resolutionVM.normalizedScale
    }

    private var usableWidth: CGFloat { trackWidth - thumbPadding * 2 }

    private var currentThumbX: CGFloat {
        thumbPadding + usableWidth * max(0, min(1, currentNormalized))
    }

    private var resolutionThumbX: CGFloat {
        thumbPadding + usableWidth * max(0, min(1, resolutionNormalized))
    }

    private var enhancePercentLabel: String {
        "\(Int((max(0, min(1, currentNormalized)) * 100).rounded()))%"
    }

    private var resolutionLabel: String {
        if resolutionDragging {
            let scales = ["1x", "1.5x", "2x", "3x", "4x"]
            let idx = Int((max(0, min(1, resolutionDragNormalized)) * CGFloat(scales.count - 1)).rounded())
            return scales[min(idx, scales.count - 1)]
        }
        return resolutionVM.scaleLabel
    }

    var body: some View {
        let screen = UIScreen.main.bounds
        let sy = screen.height / ref.height
        let sliderTop = 720.0 * sy

        ZStack {
            VStack(spacing: 0) {
                Spacer()
                    .frame(height: sliderTop)

                VStack(spacing: 12) {
                    if mode == .depth {
                        depthSliderView
                    } else {
                        resolutionSliderView
                    }
                    formatBar
                }

                Spacer()
            }
            .frame(width: screen.width, height: screen.height)
            .ignoresSafeArea()

            if showResLoading, let img = sourceImage {
                ResolutionLoadingOverlay(
                    sourceImage: img,
                    isFadingOut: resLoadingFadeOut,
                    viewModel: resolutionVM
                )
            }
        }
        .onAppear {
            if let img = sourceImage {
                resolutionVM.preAnalyze(image: img)
            }
        }
        .onChange(of: resolutionVM.isGenerating) { _, generating in
            if generating {
                resLoadingFadeOut = false
                withAnimation(.easeIn(duration: 0.3)) { showResLoading = true }
            }
        }
        .onChange(of: resolutionVM.enhancedImage) { _, newImage in
            guard let newImage else { return }
            resLoadingFadeOut = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.8) {
                withAnimation(.easeOut(duration: 0.4)) {
                    resolutionResult = newImage
                    showResLoading = false
                }
            }
        }
    }

    // MARK: - Depth Slider

    private var depthSliderView: some View {
        let fillWidth = max(trackHeight, currentThumbX + trackHeight / 2)

        return ZStack(alignment: .leading) {
            Capsule()
                .fill(Color(red: 0x2b/255, green: 0x30/255, blue: 0x36/255).opacity(0.5))
                .background(.ultraThinMaterial, in: Capsule())
                .environment(\.colorScheme, .dark)

            Capsule()
                .fill(Color.white.opacity(0.06))
                .frame(width: min(fillWidth + 24, trackWidth), height: trackHeight)
                .blur(radius: 16)

            Capsule()
                .fill(
                    LinearGradient(
                        stops: [
                            .init(color: .white.opacity(0.32), location: 0),
                            .init(color: .white.opacity(0.20), location: 0.6),
                            .init(color: .white.opacity(0.14), location: 1.0),
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .overlay(
                    RadialGradient(
                        colors: [.white.opacity(0.12), .clear],
                        center: .trailing,
                        startRadius: 0,
                        endRadius: fillWidth * 0.5
                    )
                    .clipShape(Capsule())
                )
                .shadow(
                    color: Color(red: 12/255, green: 16/255, blue: 20/255).opacity(0.16),
                    radius: 16, x: 0, y: 8
                )
                .frame(width: min(fillWidth, trackWidth), height: trackHeight)

            Text(enhancePercentLabel)
                .font(IGTypography.body2Bold)
                .foregroundStyle(.white)
                .contentTransition(.numericText())
                .fixedSize()
                .frame(width: 0)
                .offset(x: currentThumbX)
        }
        .frame(width: trackWidth, height: trackHeight)
        .clipShape(Capsule())
        .contentShape(Capsule())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    let progress = (value.location.x - thumbPadding) / usableWidth
                    withAnimation(.interactiveSpring(response: 0.08, dampingFraction: 0.9)) {
                        isDragging = true
                        dragNormalized = max(0, min(1, progress))
                    }
                }
                .onEnded { _ in
                    let value = dragNormalized
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                        isDragging = false
                        viewModel.setNormalized(value)
                    }
                }
        )
    }

    // MARK: - Resolution Slider

    private var resolutionSliderView: some View {
        let fillWidth = max(trackHeight, resolutionThumbX + trackHeight / 2)

        return ZStack(alignment: .leading) {
            Capsule()
                .fill(Color(red: 0x2b/255, green: 0x30/255, blue: 0x36/255).opacity(0.5))
                .background(.ultraThinMaterial, in: Capsule())
                .environment(\.colorScheme, .dark)

            Capsule()
                .fill(Color.white.opacity(0.06))
                .frame(width: min(fillWidth + 24, trackWidth), height: trackHeight)
                .blur(radius: 16)

            Capsule()
                .fill(
                    LinearGradient(
                        stops: [
                            .init(color: .white.opacity(0.32), location: 0),
                            .init(color: .white.opacity(0.20), location: 0.6),
                            .init(color: .white.opacity(0.14), location: 1.0),
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .overlay(
                    RadialGradient(
                        colors: [.white.opacity(0.12), .clear],
                        center: .trailing,
                        startRadius: 0,
                        endRadius: fillWidth * 0.5
                    )
                    .clipShape(Capsule())
                )
                .shadow(
                    color: Color(red: 12/255, green: 16/255, blue: 20/255).opacity(0.16),
                    radius: 16, x: 0, y: 8
                )
                .frame(width: min(fillWidth, trackWidth), height: trackHeight)

            Text(resolutionLabel)
                .font(IGTypography.body2Bold)
                .foregroundStyle(.white)
                .contentTransition(.numericText())
                .fixedSize()
                .frame(width: 0)
                .offset(x: resolutionThumbX)
        }
        .frame(width: trackWidth, height: trackHeight)
        .clipShape(Capsule())
        .contentShape(Capsule())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    let progress = (value.location.x - thumbPadding) / usableWidth
                    withAnimation(.interactiveSpring(response: 0.08, dampingFraction: 0.9)) {
                        resolutionDragging = true
                        resolutionDragNormalized = max(0, min(1, progress))
                    }
                }
                .onEnded { _ in
                    let snappedValue = resolutionDragNormalized
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                        resolutionDragging = false
                        resolutionVM.setNormalized(snappedValue)
                        resolutionDragNormalized = resolutionVM.normalizedScale
                    }
                    if let img = sourceImage {
                        resolutionVM.generateEnhancement(sourceImage: img)
                    }
                }
        )
    }

    // MARK: - Format Bar

    private var formatBar: some View {
        HStack(alignment: .center, spacing: 16) {
            Button {
                withAnimation(.spring(
                    response: IGAnimation.springResponse,
                    dampingFraction: IGAnimation.springDamping
                )) {
                    mode = .depth
                }
            } label: {
                Text("DEPTH")
                    .font(mode == .depth ? IGTypography.body2Bold : IGTypography.body2)
                    .foregroundStyle(.white.opacity(mode == .depth ? 1.0 : 0.7))
                    .frame(width: 72)
            }

            Button {
                withAnimation(.spring(
                    response: IGAnimation.springResponse,
                    dampingFraction: IGAnimation.springDamping
                )) {
                    mode = .resolution
                }
            } label: {
                Text("RESOLUTION")
                    .font(mode == .resolution ? IGTypography.body2Bold : IGTypography.body2)
                    .foregroundStyle(.white.opacity(mode == .resolution ? 1.0 : 0.7))
                    .frame(width: 100)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 11)
        .frame(width: 390, alignment: .center)
        .contentShape(RoundedRectangle(cornerRadius: 50))
    }
}

// MARK: - Resolution Loading Overlay

private struct ResolutionLoadingOverlay: View {
    let sourceImage: UIImage
    var isFadingOut: Bool
    @ObservedObject var viewModel: ResolutionEditViewModel

    var body: some View {
        ZStack {
            KineticSandLoadingView(
                isDarkMode: true,
                sourceImage: sourceImage,
                isFadingOut: isFadingOut
            )

            if !isFadingOut {
                VStack {
                    Spacer()
                    Text(viewModel.loadingMessage)
                        .font(IGTypography.body2Bold)
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.5), radius: 8, x: 0, y: 2)
                        .padding(.bottom, 120)
                }
            }
        }
    }
}

// MARK: - Focus Loading Overlay

private struct FocusLoadingOverlay: View {
    let sourceImage: UIImage
    var isFadingOut: Bool
    var selectedStyle: FocusStyle

    var body: some View {
        ZStack {
            KineticSandLoadingView(
                isDarkMode: true,
                sourceImage: sourceImage,
                isFadingOut: isFadingOut
            )

            if !isFadingOut {
                VStack {
                    Spacer()
                    Text(selectedStyle.loadingMessage)
                        .font(IGTypography.body2Bold)
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.5), radius: 8, x: 0, y: 2)
                        .padding(.bottom, 120)
                }
            }
        }
    }
}

// MARK: - Demo Edit Pager

/// Simple full-screen pager for demo mode. Takes raw UIImages, no model dependencies.
private struct DemoEditPager: View {
    let images: [UIImage]
    @State private var page: Int = 0

    var body: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            ZStack {
                Color.black

                TabView(selection: $page) {
                    ForEach(0..<images.count, id: \.self) { i in
                        Image(uiImage: images[i])
                            .resizable()
                            .scaledToFill()
                            .frame(width: w, height: h)
                            .clipped()
                            .tag(i)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
            }
            .frame(width: w, height: h)
        }
    }
}

// MARK: - Weather Loading Overlay

private struct WeatherLoadingOverlay: View {
    let sourceImage: UIImage
    var isFadingOut: Bool
    var selectedOption: LightEditOption?

    var body: some View {
        ZStack {
            KineticSandLoadingView(
                isDarkMode: true,
                sourceImage: sourceImage,
                isFadingOut: isFadingOut
            )

            if !isFadingOut {
                VStack {
                    Spacer()
                    Text(selectedOption?.loadingMessage ?? "Applying effect...")
                        .font(IGTypography.body2Bold)
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.5), radius: 8, x: 0, y: 2)
                        .padding(.bottom, 120)
                }
            }
        }
    }
}

// MARK: - Weather Edit Debug Overlay

struct WeatherEditDebugOverlay: View {
    @ObservedObject var viewModel: WeatherEditViewModel
    @Binding var isShowing: Bool

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 0) {
                HStack {
                    Text("Weather Edit Pipeline")
                        .font(IGTypography.body1Bold)
                        .foregroundStyle(.black)

                    Spacer()

                    weatherStatusBadge

                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                            isShowing = false
                        }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundStyle(.black.opacity(0.3))
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)

                Divider().background(.black.opacity(0.1))

                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 12) {
                            weatherPipelineStep(
                                number: 1,
                                title: "Scene Analysis",
                                subtitle: "Llama 3.2 11B \u{2192} describe scene for weather edit",
                                status: weatherVisionStatus
                            )

                            weatherPipelineStep(
                                number: 2,
                                title: "Light Edit Generation",
                                subtitle: "APE nano-banana \u{2192} apply light edit",
                                status: weatherGenStatus
                            )

                            if let option = viewModel.selectedOption {
                                HStack(spacing: 8) {
                                    Image(systemName: option.fallbackSFSymbol)
                                        .font(.system(size: 14))
                                        .foregroundStyle(.blue)
                                    Text("Target: \(option.label)")
                                        .font(IGTypography.body2Bold)
                                        .foregroundStyle(.black.opacity(0.7))
                                }
                                .padding(10)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(.blue.opacity(0.06))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }

                            if let scene = viewModel.sceneType {
                                HStack(spacing: 8) {
                                    Image(systemName: "eye.fill")
                                        .font(.system(size: 14))
                                        .foregroundStyle(.purple)
                                    Text("Scene: \(scene.displayName)")
                                        .font(IGTypography.body2Bold)
                                        .foregroundStyle(.black.opacity(0.7))
                                }
                                .padding(10)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(.purple.opacity(0.06))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }

                            if let error = viewModel.errorMessage {
                                VStack(alignment: .leading, spacing: 6) {
                                    Label("Error", systemImage: "exclamationmark.triangle.fill")
                                        .font(IGTypography.body2Bold)
                                        .foregroundStyle(Color(red: 0.8, green: 0.1, blue: 0.1))
                                    Text(error)
                                        .font(.system(size: 12, design: .monospaced))
                                        .foregroundStyle(Color(red: 0.6, green: 0.05, blue: 0.05))
                                        .textSelection(.enabled)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                .padding(12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color(red: 1, green: 0.92, blue: 0.92))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }

                            Divider().background(.black.opacity(0.1))

                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text("Live Log")
                                        .font(IGTypography.body2Bold)
                                        .foregroundStyle(.black.opacity(0.6))
                                    Spacer()
                                    Text("\(viewModel.debugLog.count) entries")
                                        .font(.system(size: 10, design: .monospaced))
                                        .foregroundStyle(.black.opacity(0.3))
                                }

                                VStack(alignment: .leading, spacing: 3) {
                                    ForEach(Array(viewModel.debugLog.enumerated()), id: \.offset) { idx, entry in
                                        Text(entry)
                                            .font(.system(size: 11, design: .monospaced))
                                            .foregroundStyle(weatherLogColor(for: entry))
                                            .textSelection(.enabled)
                                            .fixedSize(horizontal: false, vertical: true)
                                            .id(idx)
                                    }
                                }
                                .padding(10)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color(red: 0.96, green: 0.96, blue: 0.97))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            .id("logBottom")
                        }
                        .padding(16)
                    }
                    .onChange(of: viewModel.debugLog.count) { _, _ in
                        withAnimation(.easeOut(duration: 0.15)) {
                            proxy.scrollTo("logBottom", anchor: .bottom)
                        }
                    }
                }
                .frame(maxHeight: 420)
            }
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(color: .black.opacity(0.25), radius: 20, y: -4)
            .padding(.horizontal, 8)
            .padding(.bottom, 80)
        }
        .ignoresSafeArea()
    }

    // MARK: - Status

    private var weatherStatusBadge: some View {
        let (text, color) = weatherStatusInfo
        return Text(text)
            .font(.system(size: 10, weight: .bold, design: .monospaced))
            .foregroundStyle(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color)
            .clipShape(Capsule())
    }

    private var weatherStatusInfo: (String, Color) {
        switch viewModel.currentStep {
        case .idle: return ("IDLE", .gray)
        case .analyzing: return ("ANALYZING", .blue)
        case .analysisReady: return ("READY", .cyan)
        case .generating: return ("GENERATING", .orange)
        case .done: return ("DONE", .green)
        case .failed: return ("FAILED", .red)
        }
    }

    private enum StepStatus {
        case pending, running, done, failed
    }

    private var weatherVisionStatus: StepStatus {
        switch viewModel.currentStep {
        case .idle: return .pending
        case .analyzing: return .running
        case .analysisReady, .generating, .done: return .done
        case .failed:
            return viewModel.sceneAnalysis != nil ? .done : .failed
        }
    }

    private var weatherGenStatus: StepStatus {
        switch viewModel.currentStep {
        case .idle, .analyzing, .analysisReady: return .pending
        case .generating: return .running
        case .done: return .done
        case .failed:
            return viewModel.editedImage != nil ? .done : .failed
        }
    }

    private func weatherPipelineStep(number: Int, title: String, subtitle: String, status: StepStatus) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(stepColor(status).opacity(0.12))
                    .frame(width: 28, height: 28)
                stepIcon(status)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(stepColor(status))
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("Step \(number): \(title)")
                    .font(IGTypography.body2Bold)
                    .foregroundStyle(.black.opacity(0.85))
                Text(subtitle)
                    .font(.system(size: 10))
                    .foregroundStyle(.black.opacity(0.4))
            }

            Spacer()

            Text(stepLabel(status))
                .font(.system(size: 10, weight: .medium, design: .monospaced))
                .foregroundStyle(stepColor(status))
        }
    }

    private func stepColor(_ status: StepStatus) -> Color {
        switch status {
        case .pending: return .gray
        case .running: return .blue
        case .done: return .green
        case .failed: return .red
        }
    }

    @ViewBuilder
    private func stepIcon(_ status: StepStatus) -> some View {
        switch status {
        case .pending:
            Image(systemName: "circle")
        case .running:
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                .scaleEffect(0.6)
        case .done:
            Image(systemName: "checkmark")
        case .failed:
            Image(systemName: "xmark")
        }
    }

    private func stepLabel(_ status: StepStatus) -> String {
        switch status {
        case .pending: return "PENDING"
        case .running: return "RUNNING"
        case .done: return "DONE"
        case .failed: return "FAILED"
        }
    }

    private func weatherLogColor(for entry: String) -> Color {
        if entry.contains("FAILED") || entry.contains("Error") { return Color(red: 0.75, green: 0.05, blue: 0.05) }
        if entry.contains("SUCCESS") || entry.contains("COMPLETE") { return Color(red: 0.05, green: 0.55, blue: 0.15) }
        if entry.contains("Step") || entry.contains("target:") { return Color(red: 0.05, green: 0.35, blue: 0.7) }
        return .black.opacity(0.7)
    }
}

// MARK: - Screenshot Edit Debug Overlay

struct ScreenshotEditDebugOverlay: View {
    @ObservedObject var viewModel: ScreenshotEditViewModel
    @Binding var isShowing: Bool

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 0) {
                HStack {
                    Text("Screenshot Edit Pipeline")
                        .font(IGTypography.body1Bold)
                        .foregroundStyle(.black)

                    Spacer()

                    ssStatusBadge

                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                            isShowing = false
                        }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundStyle(.black.opacity(0.3))
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)

                Divider().background(.black.opacity(0.1))

                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 12) {
                            if let style = viewModel.selectedRemixStyle {
                                HStack(spacing: 8) {
                                    Image(systemName: style.sfSymbol)
                                        .font(.system(size: 14))
                                        .foregroundStyle(.purple)
                                    Text("Remix: \(style.label)")
                                        .font(IGTypography.body2Bold)
                                        .foregroundStyle(.black.opacity(0.7))
                                }
                                .padding(10)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(.purple.opacity(0.06))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }

                            if let error = viewModel.errorMessage {
                                VStack(alignment: .leading, spacing: 6) {
                                    Label("Error", systemImage: "exclamationmark.triangle.fill")
                                        .font(IGTypography.body2Bold)
                                        .foregroundStyle(Color(red: 0.8, green: 0.1, blue: 0.1))
                                    Text(error)
                                        .font(.system(size: 12, design: .monospaced))
                                        .foregroundStyle(Color(red: 0.6, green: 0.05, blue: 0.05))
                                        .textSelection(.enabled)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                .padding(12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color(red: 1, green: 0.92, blue: 0.92))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }

                            Divider().background(.black.opacity(0.1))

                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text("Live Log")
                                        .font(IGTypography.body2Bold)
                                        .foregroundStyle(.black.opacity(0.6))
                                    Spacer()
                                    Text("\(viewModel.debugLog.count) entries")
                                        .font(.system(size: 10, design: .monospaced))
                                        .foregroundStyle(.black.opacity(0.3))
                                }

                                VStack(alignment: .leading, spacing: 3) {
                                    ForEach(Array(viewModel.debugLog.enumerated()), id: \.offset) { idx, entry in
                                        Text(entry)
                                            .font(.system(size: 11, design: .monospaced))
                                            .foregroundStyle(ssLogColor(for: entry))
                                            .textSelection(.enabled)
                                            .fixedSize(horizontal: false, vertical: true)
                                            .id(idx)
                                    }
                                }
                                .padding(10)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color(red: 0.96, green: 0.96, blue: 0.97))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            .id("logBottom")
                        }
                        .padding(16)
                    }
                    .onChange(of: viewModel.debugLog.count) { _, _ in
                        withAnimation(.easeOut(duration: 0.15)) {
                            proxy.scrollTo("logBottom", anchor: .bottom)
                        }
                    }
                }
                .frame(maxHeight: 420)
            }
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(color: .black.opacity(0.25), radius: 20, y: -4)
            .padding(.horizontal, 8)
            .padding(.bottom, 80)
        }
        .ignoresSafeArea()
    }

    private var ssStatusBadge: some View {
        let (text, color) = ssStatusInfo
        return Text(text)
            .font(.system(size: 10, weight: .bold, design: .monospaced))
            .foregroundStyle(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color)
            .clipShape(Capsule())
    }

    private var ssStatusInfo: (String, Color) {
        switch viewModel.currentStep {
        case .idle: return ("IDLE", .gray)
        case .analyzing: return ("ANALYZING", .blue)
        case .generating: return ("GENERATING", .orange)
        case .done: return ("DONE", .green)
        case .failed: return ("FAILED", .red)
        }
    }

    private func ssLogColor(for entry: String) -> Color {
        if entry.contains("FAILED") || entry.contains("Error") { return Color(red: 0.75, green: 0.05, blue: 0.05) }
        if entry.contains("SUCCESS") || entry.contains("COMPLETE") { return Color(red: 0.05, green: 0.55, blue: 0.15) }
        if entry.contains("Step") || entry.contains("style:") { return Color(red: 0.05, green: 0.35, blue: 0.7) }
        return .black.opacity(0.7)
    }
}

// MARK: - AI Edit Debug Overlay

private struct AIEditDebugOverlay: View {
    @ObservedObject var viewModel: StoryAIEditViewModel
    @Binding var isShowing: Bool

    var body: some View {
        VStack(spacing: 0) {
            Spacer()

            VStack(spacing: 0) {
                // Handle + title bar
                HStack {
                    Text("AI Edit Pipeline")
                        .font(IGTypography.body1Bold)
                        .foregroundStyle(.black)

                    Spacer()

                    statusBadge

                    Button {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                            isShowing = false
                        }
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundStyle(.black.opacity(0.3))
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)

                Divider().background(.black.opacity(0.1))

                // Pipeline steps + live log
                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(alignment: .leading, spacing: 12) {
                            // Step indicators
                            pipelineStep(
                                number: 1,
                                title: "Vision Analysis",
                                subtitle: "Llama 3.2 11B \u{2192} analyze image, suggest 3 edits",
                                status: visionStatus
                            )

                            pipelineStep(
                                number: 2,
                                title: "FLUX.2 Klein Generation",
                                subtitle: "3 parallel image generations from edit prompts",
                                status: generationStatus
                            )

                            // Error display
                            if let error = viewModel.errorMessage {
                                VStack(alignment: .leading, spacing: 6) {
                                    Label("Error", systemImage: "exclamationmark.triangle.fill")
                                        .font(IGTypography.body2Bold)
                                        .foregroundStyle(Color(red: 0.8, green: 0.1, blue: 0.1))
                                    Text(error)
                                        .font(.system(size: 12, design: .monospaced))
                                        .foregroundStyle(Color(red: 0.6, green: 0.05, blue: 0.05))
                                        .textSelection(.enabled)
                                        .fixedSize(horizontal: false, vertical: true)
                                }
                                .padding(12)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color(red: 1, green: 0.92, blue: 0.92))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }

                            Divider().background(.black.opacity(0.1))

                            // Live log feed
                            VStack(alignment: .leading, spacing: 4) {
                                HStack {
                                    Text("Live Log")
                                        .font(IGTypography.body2Bold)
                                        .foregroundStyle(.black.opacity(0.6))
                                    Spacer()
                                    Text("\(viewModel.debugLog.count) entries")
                                        .font(.system(size: 10, design: .monospaced))
                                        .foregroundStyle(.black.opacity(0.3))
                                }

                                VStack(alignment: .leading, spacing: 3) {
                                    ForEach(Array(viewModel.debugLog.enumerated()), id: \.offset) { idx, entry in
                                        Text(entry)
                                            .font(.system(size: 11, design: .monospaced))
                                            .foregroundStyle(logColorLight(for: entry))
                                            .textSelection(.enabled)
                                            .fixedSize(horizontal: false, vertical: true)
                                            .id(idx)
                                    }
                                }
                                .padding(10)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(Color(red: 0.96, green: 0.96, blue: 0.97))
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                            }
                            .id("logBottom")
                        }
                        .padding(16)
                    }
                    .onChange(of: viewModel.debugLog.count) { _, _ in
                        withAnimation(.easeOut(duration: 0.15)) {
                            proxy.scrollTo("logBottom", anchor: .bottom)
                        }
                    }
                }
                .frame(maxHeight: 420)
            }
            .background(.white)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(color: .black.opacity(0.25), radius: 20, y: -4)
            .padding(.horizontal, 8)
            .padding(.bottom, 80)
        }
        .ignoresSafeArea()
    }

    // MARK: - Status Badge

    private var statusBadge: some View {
        let (text, color) = statusInfo
        return Text(text)
            .font(.system(size: 10, weight: .bold, design: .monospaced))
            .foregroundStyle(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 3)
            .background(color)
            .clipShape(Capsule())
    }

    private var statusInfo: (String, Color) {
        switch viewModel.currentStep {
        case .idle: return ("IDLE", .gray)
        case .vision: return ("ANALYZING", .blue)
        case .visionDone: return ("VISION DONE", .cyan)
        case .generating:
            let done = viewModel.edits.filter { $0.generatedImage != nil }.count
            return ("GENERATING \(done)/3", .orange)
        case .done:
            let done = viewModel.edits.filter { $0.generatedImage != nil }.count
            return ("DONE \(done)/3", .green)
        case .failed: return ("FAILED", .red)
        }
    }

    // MARK: - Step Status

    private var visionStatus: StepStatus {
        switch viewModel.currentStep {
        case .idle: return .pending
        case .vision: return .running
        case .visionDone, .generating, .done: return .done
        case .failed:
            let hasDescriptions = viewModel.edits.contains {
                $0.filterType == .aiGenerated && $0.description != "Analyzing image..."
            }
            return hasDescriptions ? .done : .failed
        }
    }

    private var generationStatus: StepStatus {
        switch viewModel.currentStep {
        case .idle, .vision, .visionDone: return .pending
        case .generating: return .running
        case .done: return .done
        case .failed:
            let anyGenerated = viewModel.edits.contains { $0.generatedImage != nil }
            return anyGenerated ? .done : .failed
        }
    }

    // MARK: - Pipeline Step Row

    private enum StepStatus {
        case pending, running, done, failed
    }

    private func pipelineStep(number: Int, title: String, subtitle: String, status: StepStatus) -> some View {
        HStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(stepColor(status).opacity(0.12))
                    .frame(width: 28, height: 28)
                stepIcon(status)
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(stepColor(status))
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("Step \(number): \(title)")
                    .font(IGTypography.body2Bold)
                    .foregroundStyle(.black.opacity(0.85))
                Text(subtitle)
                    .font(.system(size: 10))
                    .foregroundStyle(.black.opacity(0.4))
            }

            Spacer()

            Text(stepLabel(status))
                .font(.system(size: 10, weight: .medium, design: .monospaced))
                .foregroundStyle(stepColor(status))
        }
    }

    private func stepColor(_ status: StepStatus) -> Color {
        switch status {
        case .pending: return .gray
        case .running: return .blue
        case .done: return .green
        case .failed: return .red
        }
    }

    @ViewBuilder
    private func stepIcon(_ status: StepStatus) -> some View {
        switch status {
        case .pending:
            Image(systemName: "circle")
        case .running:
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .blue))
                .scaleEffect(0.6)
        case .done:
            Image(systemName: "checkmark")
        case .failed:
            Image(systemName: "xmark")
        }
    }

    private func stepLabel(_ status: StepStatus) -> String {
        switch status {
        case .pending: return "PENDING"
        case .running: return "RUNNING"
        case .done: return "DONE"
        case .failed: return "FAILED"
        }
    }

    // MARK: - Log Color (light background)

    private func logColorLight(for entry: String) -> Color {
        if entry.contains("FAILED") || entry.contains("Error") { return Color(red: 0.75, green: 0.05, blue: 0.05) }
        if entry.contains("SUCCESS") || entry.contains("COMPLETE") { return Color(red: 0.05, green: 0.55, blue: 0.15) }
        if entry.contains("Step") { return Color(red: 0.05, green: 0.35, blue: 0.7) }
        return .black.opacity(0.7)
    }

    // MARK: - Edit Row

    private func editRow(_ edit: StoryEdit) -> some View {
        HStack(spacing: 10) {
            if let img = edit.generatedImage {
                Image(uiImage: img)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 36, height: 36)
                    .clipShape(RoundedRectangle(cornerRadius: 6))
            } else {
                RoundedRectangle(cornerRadius: 6)
                    .fill(.black.opacity(0.06))
                    .frame(width: 36, height: 36)
                    .overlay {
                        if edit.isLoading {
                            ProgressView()
                                .scaleEffect(0.5)
                                .tint(.black.opacity(0.4))
                        } else if edit.filterType == .original {
                            Image(systemName: "photo")
                                .font(.system(size: 14))
                                .foregroundStyle(.black.opacity(0.3))
                        } else {
                            Image(systemName: "circle.dashed")
                                .font(.system(size: 14))
                                .foregroundStyle(.black.opacity(0.2))
                        }
                    }
            }

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(edit.name)
                        .font(IGTypography.body2Bold)
                        .foregroundStyle(.black.opacity(0.85))
                        .lineLimit(1)

                    if edit.isLoading {
                        Text("LOADING")
                            .font(.system(size: 8, weight: .bold, design: .monospaced))
                            .foregroundStyle(.orange)
                            .padding(.horizontal, 4)
                            .padding(.vertical, 1)
                            .background(.orange.opacity(0.15))
                            .clipShape(Capsule())
                    } else if edit.generatedImage != nil {
                        Text("READY")
                            .font(.system(size: 8, weight: .bold, design: .monospaced))
                            .foregroundStyle(Color(red: 0.1, green: 0.6, blue: 0.2))
                            .padding(.horizontal, 4)
                            .padding(.vertical, 1)
                            .background(Color(red: 0.1, green: 0.6, blue: 0.2).opacity(0.12))
                            .clipShape(Capsule())
                    }
                }

                Text(edit.description)
                    .font(.system(size: 10))
                    .foregroundStyle(.black.opacity(0.45))
                    .lineLimit(2)
                    .textSelection(.enabled)
            }

            Spacer()
        }
        .padding(8)
        .background(.black.opacity(0.03))
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }
}

// MARK: - Screenshot Clean Up Panel (capsule slider: basics → extra clean)

private struct ScreenshotCleanUpPanel: View {
    @ObservedObject var viewModel: ScreenshotEditViewModel
    var onBack: () -> Void
    var onGenerate: () -> Void
    var onRegenerate: () -> Void

    @State private var isDragging = false
    @State private var dragNormalized: CGFloat = 0.5

    private let ref = CGSize(width: 390, height: 844)
    private let trackWidth: CGFloat = 289
    private let trackHeight: CGFloat = 48
    private let iconSize: CGFloat = 24
    private let thumbPadding: CGFloat = 24

    private var currentNormalized: CGFloat {
        isDragging ? dragNormalized : viewModel.cleanUpIntensity
    }

    private var usableWidth: CGFloat { trackWidth - thumbPadding * 2 }

    private var currentThumbX: CGFloat {
        thumbPadding + usableWidth * max(0, min(1, currentNormalized))
    }

    var body: some View {
        let screen = UIScreen.main.bounds
        let sy = screen.height / ref.height
        let sliderTop = 720.0 * sy

        VStack(spacing: 0) {
            Spacer()
                .frame(height: sliderTop)

            cleanUpSliderView

            Spacer()
        }
        .frame(width: screen.width, height: screen.height)
        .ignoresSafeArea()
    }

    private var cleanUpSliderView: some View {
        let fillWidth = max(trackHeight, currentThumbX + trackHeight / 2)

        return ZStack(alignment: .leading) {
            Capsule()
                .fill(Color(red: 0x2b/255, green: 0x30/255, blue: 0x36/255).opacity(0.5))
                .background(.ultraThinMaterial, in: Capsule())
                .environment(\.colorScheme, .dark)

            Capsule()
                .fill(Color.white.opacity(0.06))
                .frame(width: min(fillWidth + 24, trackWidth), height: trackHeight)
                .blur(radius: 16)

            Capsule()
                .fill(
                    LinearGradient(
                        stops: [
                            .init(color: .white.opacity(0.32), location: 0),
                            .init(color: .white.opacity(0.20), location: 0.6),
                            .init(color: .white.opacity(0.14), location: 1.0),
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .overlay(
                    RadialGradient(
                        colors: [.white.opacity(0.12), .clear],
                        center: .trailing,
                        startRadius: 0,
                        endRadius: fillWidth * 0.5
                    )
                    .clipShape(Capsule())
                )
                .shadow(
                    color: Color(red: 12/255, green: 16/255, blue: 20/255).opacity(0.16),
                    radius: 16, x: 0, y: 8
                )
                .frame(width: min(fillWidth, trackWidth), height: trackHeight)

            PostCaptureIcon(
                bundleIcon: "sparkles",
                fallbackSFSymbol: "sparkles.rectangle.stack.fill",
                size: iconSize
            )
            .foregroundStyle(.white)
            .offset(x: currentThumbX - iconSize / 2)
        }
        .frame(width: trackWidth, height: trackHeight)
        .clipShape(Capsule())
        .contentShape(Capsule())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    isDragging = true
                    let progress = (value.location.x - thumbPadding) / usableWidth
                    dragNormalized = max(0, min(1, progress))
                }
                .onEnded { _ in
                    let value = dragNormalized
                    isDragging = false
                    viewModel.cleanUpIntensity = value
                    onGenerate()
                }
        )
    }
}

// MARK: - Screenshot Reimagine Panel (capsule slider: accurate → creative)

private struct ScreenshotReimaginePanel: View {
    @ObservedObject var viewModel: ScreenshotEditViewModel
    var onBack: () -> Void
    var onGenerate: () -> Void

    @State private var isDragging = false
    @State private var dragNormalized: CGFloat = 0.5

    private let ref = CGSize(width: 390, height: 844)
    private let trackWidth: CGFloat = 289
    private let trackHeight: CGFloat = 48
    private let iconSize: CGFloat = 24
    private let thumbPadding: CGFloat = 24

    private var currentNormalized: CGFloat {
        isDragging ? dragNormalized : viewModel.creativityLevel
    }

    private var usableWidth: CGFloat { trackWidth - thumbPadding * 2 }

    private var currentThumbX: CGFloat {
        thumbPadding + usableWidth * max(0, min(1, currentNormalized))
    }

    var body: some View {
        let screen = UIScreen.main.bounds
        let sy = screen.height / ref.height
        let sliderTop = 720.0 * sy

        VStack(spacing: 0) {
            Spacer()
                .frame(height: sliderTop)

            reimagineSliderView

            Spacer()
        }
        .frame(width: screen.width, height: screen.height)
        .ignoresSafeArea()
    }

    private var reimagineSliderView: some View {
        let fillWidth = max(trackHeight, currentThumbX + trackHeight / 2)

        return ZStack(alignment: .leading) {
            Capsule()
                .fill(Color(red: 0x2b/255, green: 0x30/255, blue: 0x36/255).opacity(0.5))
                .background(.ultraThinMaterial, in: Capsule())
                .environment(\.colorScheme, .dark)

            Capsule()
                .fill(Color.white.opacity(0.06))
                .frame(width: min(fillWidth + 24, trackWidth), height: trackHeight)
                .blur(radius: 16)

            Capsule()
                .fill(
                    LinearGradient(
                        stops: [
                            .init(color: .white.opacity(0.32), location: 0),
                            .init(color: .white.opacity(0.20), location: 0.6),
                            .init(color: .white.opacity(0.14), location: 1.0),
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .overlay(
                    RadialGradient(
                        colors: [.white.opacity(0.12), .clear],
                        center: .trailing,
                        startRadius: 0,
                        endRadius: fillWidth * 0.5
                    )
                    .clipShape(Capsule())
                )
                .shadow(
                    color: Color(red: 12/255, green: 16/255, blue: 20/255).opacity(0.16),
                    radius: 16, x: 0, y: 8
                )
                .frame(width: min(fillWidth, trackWidth), height: trackHeight)

            PostCaptureIcon(
                bundleIcon: "search-gen-ai",
                fallbackSFSymbol: "sparkle.magnifyingglass",
                size: iconSize
            )
            .foregroundStyle(.white)
            .offset(x: currentThumbX - iconSize / 2)
        }
        .frame(width: trackWidth, height: trackHeight)
        .clipShape(Capsule())
        .contentShape(Capsule())
        .gesture(
            DragGesture(minimumDistance: 0)
                .onChanged { value in
                    isDragging = true
                    let progress = (value.location.x - thumbPadding) / usableWidth
                    dragNormalized = max(0, min(1, progress))
                }
                .onEnded { _ in
                    let value = dragNormalized
                    isDragging = false
                    viewModel.creativityLevel = value
                    onGenerate()
                }
        )
    }
}

// MARK: - Screenshot Remix Panel

private struct ScreenshotRemixPanel: View {
    @ObservedObject var viewModel: ScreenshotEditViewModel
    var sourceImage: UIImage?
    var onBack: () -> Void
    var onStyleSelected: (RemixStyle) -> Void

    private let ref = CGSize(width: 390, height: 844)
    private let pillBg = Color(red: 33/255, green: 35/255, blue: 38/255).opacity(0.5)
    private let thumbSize: CGFloat = 32

    private var displayStyles: [RemixStyle] {
        var styles = remixStyles
        if let smart = viewModel.smartCardStyle,
           let idx = styles.firstIndex(where: { $0.id == "smartCard" }) {
            styles[idx] = smart
        }
        return styles
    }

    var body: some View {
        let screen = UIScreen.main.bounds
        let sy = screen.height / ref.height

        VStack {
            Spacer()

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .bottom, spacing: 8) {
                    ForEach(displayStyles) { style in
                        Button {
                            if style.id == "smartCard", let smart = viewModel.smartCardStyle {
                                onStyleSelected(smart)
                            } else {
                                onStyleSelected(style)
                            }
                        } label: {
                            stylePill(style: style)
                        }
                        .buttonStyle(.igPress)
                    }
                }
                .padding(.leading, 16)
            }
            .padding(.bottom, 64 * sy)
        }
        .frame(width: screen.width, height: screen.height)
        .ignoresSafeArea()
        .onAppear {
            if let img = sourceImage {
                viewModel.detectSmartCard(sourceImage: img)
            }
        }
    }

    private func stylePill(style: RemixStyle) -> some View {
        HStack(spacing: 6) {
            pillThumbnail(style: style)
            VStack(alignment: .leading, spacing: 2) {
                Text(style.label)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(Color(hex: "F8F9F9"))
                    .lineLimit(1)
                Text(style.category)
                    .font(.system(size: 10, weight: .medium))
                    .foregroundStyle(Color(hex: "A2AAB4"))
                    .lineLimit(1)
            }
        }
        .padding(.leading, 6)
        .padding(.trailing, 12)
        .frame(height: 44)
        .background(
            Capsule()
                .fill(pillBg)
                .background(.ultraThinMaterial, in: Capsule())
                .environment(\.colorScheme, .dark)
        )
        .clipShape(Capsule())
        .overlay(
            Capsule()
                .strokeBorder(Color.white.opacity(0.15), lineWidth: 0.5)
        )
    }

    @ViewBuilder
    private func pillThumbnail(style: RemixStyle) -> some View {
        if style.id == "smartCard" {
            smartCardThumb
        } else if let asset = style.thumbnailAsset, let _ = UIImage(named: asset) {
            Image(asset)
                .resizable()
                .aspectRatio(contentMode: .fill)
                .frame(width: thumbSize, height: thumbSize)
                .clipShape(Circle())
        } else {
            ZStack {
                Circle()
                    .fill(Color.black.opacity(0.3))
                    .frame(width: thumbSize, height: thumbSize)
                Image(systemName: style.sfSymbol)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.white)
            }
        }
    }

    @ViewBuilder
    private var smartCardThumb: some View {
        ZStack {
            if let preview = viewModel.smartCardPreviewImage {
                Image(uiImage: preview)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: thumbSize, height: thumbSize)
                    .clipShape(Circle())
            } else if let src = sourceImage {
                Image(uiImage: src)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: thumbSize, height: thumbSize)
                    .clipShape(Circle())
                Circle()
                    .fill(Color.black.opacity(0.5))
                    .frame(width: thumbSize, height: thumbSize)
            } else {
                Circle()
                    .fill(Color.black.opacity(0.3))
                    .frame(width: thumbSize, height: thumbSize)
            }
            if viewModel.smartCardPreviewImage == nil {
                Image(systemName: viewModel.smartCardStyle?.sfSymbol ?? "wand.and.stars")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(.white)
            }
        }
    }
}

// MARK: - Screenshot Tools Overlay (tool picker)

private struct ScreenshotToolsOverlay: View {
    var onToolSelected: (ScreenshotTool) -> Void

    private let ref = CGSize(width: 390, height: 844)
    private let tools: [ScreenshotTool] = ScreenshotTool.primaryTools

    var body: some View {
        let screen = UIScreen.main.bounds
        let sx = screen.width / ref.width
        let sy = screen.height / ref.height

        VStack(alignment: .center, spacing: 0) {
            Spacer()

            // Screenshot badge
            HStack(spacing: 6) {
                Image(systemName: "rectangle.on.rectangle")
                    .font(.system(size: 11, weight: .medium))
                Text("Screenshot Tools")
                    .font(IGTypography.body2Bold)
            }
            .foregroundStyle(.white.opacity(0.7))
            .shadow(color: .black.opacity(0.3), radius: 3, x: 0, y: 0)
            .padding(.bottom, 20 * sy)

            HStack(spacing: 0) {
                ForEach(tools) { tool in
                    Button {
                        onToolSelected(tool)
                    } label: {
                        VStack(spacing: 8) {
                            ZStack {
                                Circle()
                                    .fill(Color(red: 43/255, green: 48/255, blue: 54/255).opacity(0.5))
                                    .frame(width: 48, height: 48)

                                screenshotToolIcon(tool)
                            }

                            Text(tool.label)
                                .font(IGTypography.body2Bold)
                                .foregroundStyle(.white)
                        }
                        .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.plain)
                }
            }
            .padding(.horizontal, 20 * sx)
            .padding(.top, 20 * sy)
            .padding(.bottom, 12 * sy)

            Spacer()
                .frame(height: 34 * sy)
        }
        .padding(0)
        .frame(width: screen.width, height: screen.height, alignment: .center)
        .ignoresSafeArea()
    }

    private func screenshotToolIcon(_ tool: ScreenshotTool) -> some View {
        Group {
            if let uiImage = loadBundleIcon(tool.bundleIcon) {
                Image(uiImage: uiImage)
                    .resizable()
                    .renderingMode(.template)
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 24, height: 24)
                    .foregroundStyle(.white)
            } else {
                Image(systemName: tool.sfSymbol)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(width: 24, height: 24)
            }
        }
    }

    private func loadBundleIcon(_ name: String) -> UIImage? {
        let scale = Int(UIScreen.main.scale)
        let scaledNames = scale == 3
            ? ["\(name)@3x", "\(name)@2x", name]
            : scale == 2 ? ["\(name)@2x", name] : [name]
        for scaledName in scaledNames {
            if let path = Bundle.main.path(forResource: scaledName, ofType: "png"),
               let image = UIImage(contentsOfFile: path) {
                return image
            }
        }
        return nil
    }
}

// MARK: - Highlight Interaction Layer (transparent UIView with pan + UIEditMenuInteraction)

struct HighlightInteractionLayer: UIViewRepresentable {
    let viewModel: ScreenshotEditViewModel
    let enabled: Bool

    func makeUIView(context: Context) -> HighlightOverlayView {
        let view = HighlightOverlayView(frame: .zero)
        view.backgroundColor = .clear
        view.viewModel = viewModel
        return view
    }

    func updateUIView(_ uiView: HighlightOverlayView, context: Context) {
        uiView.viewModel = viewModel
        uiView.panRecognizer.isEnabled = enabled
        uiView.syncCommittedHighlights()
    }
}

class HighlightOverlayView: UIView, UIEditMenuInteractionDelegate {
    weak var viewModel: ScreenshotEditViewModel?

    private(set) var panRecognizer: UIPanGestureRecognizer!
    private var editMenuInteraction: UIEditMenuInteraction!

    private var dragOrigin: CGPoint?
    private let activeLayer = CAShapeLayer()
    private var pendingRect: CGRect?
    private var committedLayers: [CAShapeLayer] = []

    override init(frame: CGRect) {
        super.init(frame: frame)
        commonInit()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        commonInit()
    }

    private func commonInit() {
        activeLayer.fillColor = UIColor.yellow.withAlphaComponent(0.45).cgColor
        activeLayer.isHidden = true
        layer.addSublayer(activeLayer)

        panRecognizer = UIPanGestureRecognizer(target: self, action: #selector(handlePan(_:)))
        panRecognizer.minimumNumberOfTouches = 1
        panRecognizer.maximumNumberOfTouches = 1
        addGestureRecognizer(panRecognizer)

        editMenuInteraction = UIEditMenuInteraction(delegate: self)
        addInteraction(editMenuInteraction)
    }

    // MARK: - Pan Gesture

    @objc private func handlePan(_ gesture: UIPanGestureRecognizer) {
        let location = gesture.location(in: self)

        switch gesture.state {
        case .began:
            editMenuInteraction.dismissMenu()
            dragOrigin = location
            activeLayer.isHidden = false

        case .changed:
            guard let origin = dragOrigin else { return }
            let rect = CGRect(
                x: min(origin.x, location.x),
                y: min(origin.y, location.y),
                width: abs(location.x - origin.x),
                height: abs(location.y - origin.y)
            )
            CATransaction.begin()
            CATransaction.setDisableActions(true)
            activeLayer.path = UIBezierPath(roundedRect: rect, cornerRadius: 2).cgPath
            CATransaction.commit()

        case .ended, .cancelled:
            guard let origin = dragOrigin else { return }
            let rect = CGRect(
                x: min(origin.x, location.x),
                y: min(origin.y, location.y),
                width: abs(location.x - origin.x),
                height: abs(location.y - origin.y)
            )
            dragOrigin = nil

            guard rect.width > 10, rect.height > 4 else {
                activeLayer.isHidden = true
                return
            }

            pendingRect = rect
            let config = UIEditMenuConfiguration(identifier: nil, sourcePoint: CGPoint(x: rect.midX, y: rect.minY))
            editMenuInteraction.presentEditMenu(with: config)

        default:
            break
        }
    }

    // MARK: - UIEditMenuInteractionDelegate

    func editMenuInteraction(_ interaction: UIEditMenuInteraction, menuFor configuration: UIEditMenuConfiguration, suggestedActions: [UIMenuElement]) -> UIMenu? {
        let markup = UIAction(
            title: "Markup",
            image: UIImage(systemName: "highlighter")
        ) { [weak self] _ in
            self?.commitHighlight()
        }
        return UIMenu(children: [markup])
    }

    func editMenuInteraction(_ interaction: UIEditMenuInteraction, targetRectFor configuration: UIEditMenuConfiguration) -> CGRect {
        pendingRect ?? .zero
    }

    func editMenuInteraction(_ interaction: UIEditMenuInteraction, willDismissMenuFor configuration: UIEditMenuConfiguration, animator: any UIEditMenuInteractionAnimating) {
        animator.addCompletion { [weak self] in
            guard let self else { return }
            if self.pendingRect != nil {
                self.pendingRect = nil
                self.activeLayer.isHidden = true
            }
        }
    }

    // MARK: - Highlight Management

    private func commitHighlight() {
        guard let rect = pendingRect else { return }
        pendingRect = nil
        activeLayer.isHidden = true

        let committed = CAShapeLayer()
        committed.path = UIBezierPath(roundedRect: rect, cornerRadius: 2).cgPath
        committed.fillColor = UIColor.yellow.withAlphaComponent(0.4).cgColor
        layer.insertSublayer(committed, below: activeLayer)
        committedLayers.append(committed)

        Task { @MainActor in
            viewModel?.highlightStrokes.append(HighlightStroke(rect: rect))
        }
    }

    func syncCommittedHighlights() {
        let vmCount = viewModel?.highlightStrokes.count ?? 0
        let layerCount = committedLayers.count

        if vmCount < layerCount {
            for l in committedLayers[vmCount...] { l.removeFromSuperlayer() }
            committedLayers = Array(committedLayers.prefix(vmCount))
        } else if vmCount == 0 && layerCount > 0 {
            committedLayers.forEach { $0.removeFromSuperlayer() }
            committedLayers.removeAll()
        }
    }
}

// MARK: - Screenshot Loading Overlay

private struct ScreenshotLoadingOverlay: View {
    let sourceImage: UIImage
    var isFadingOut: Bool
    var tool: ScreenshotTool?
    var remixStyle: RemixStyle?

    private var loadingMessage: String {
        guard let tool else { return "Processing..." }
        switch tool {
        case .cleanUp: return "Cleaning up..."
        case .remix: return remixStyle?.loadingMessage ?? "Remixing..."
        case .reimagine: return "Reimagining..."
        }
    }

    var body: some View {
        ZStack {
            KineticSandLoadingView(
                isDarkMode: true,
                sourceImage: sourceImage,
                isFadingOut: isFadingOut
            )

            if !isFadingOut {
                VStack {
                    Spacer()
                    Text(loadingMessage)
                        .font(IGTypography.body2Bold)
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.5), radius: 8, x: 0, y: 2)
                        .padding(.bottom, 120)
                }
            }
        }
    }
}

// MARK: - Preview

#Preview {
    let app = IGAppState()
    app.postCaptureImageName = "bubble-gum"
    app.postCaptureSourceFrame = CGRect(x: 50, y: 400, width: 129.5, height: 230.22)
    return PostCaptureHero(
        sourceFrame: app.postCaptureSourceFrame,
        imageName: app.postCaptureImageName
    )
    .environmentObject(app)
}

#Preview("Screenshot Tools") {
    let app = IGAppState()
    app.postCaptureImageName = "bubble-gum"
    app.postCaptureIsScreenshot = true
    app.postCaptureSourceFrame = CGRect(x: 50, y: 400, width: 129.5, height: 230.22)
    return PostCaptureHero(
        sourceFrame: app.postCaptureSourceFrame,
        imageName: app.postCaptureImageName
    )
    .environmentObject(app)
}
