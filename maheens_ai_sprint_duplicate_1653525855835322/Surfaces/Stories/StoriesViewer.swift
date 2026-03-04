//
//  StoriesViewer.swift
//  Project Dolly
//
//  Stories Viewer - Leonard Jung's full implementation
//  Integrated with Project Dolly infrastructure
//

import SwiftUI
import AVKit
import UIKit

// MARK: - Hero Animation Wrapper (Project Dolly Infrastructure)

struct StoriesViewerHero: View {
    let userId: String
    let pogFrame: CGRect
    @EnvironmentObject var app: IGAppState
    
    @State private var animationProgress: CGFloat = 0
    @Namespace private var namespace
    @State private var selectedIndex: Int = 0
    @State private var authorProgress: [Int: Int] = [:]
    @State private var dragOffset: CGFloat = 0
    @State private var isDragging: Bool = false
    
    var body: some View {
        let screenWidth = UIScreen.main.bounds.width
        let screenHeight = UIScreen.main.bounds.height
        let pogSize: CGFloat = 78
        
        // Calculate drag effect - reduce animation progress based on drag
        let clampedDragOffset = max(dragOffset, 0) // Only allow positive (downward) drags
        let dragDismissProgress = min(clampedDragOffset / 300, 1.0)
        let effectiveProgress = max(animationProgress * (1.0 - dragDismissProgress), 0) // Prevent negative
        
        // Ensure dimensions are valid and positive
        let currentWidth = max(pogSize + (screenWidth - pogSize) * effectiveProgress, pogSize)
        let currentHeight = max(pogSize + (screenHeight - pogSize) * effectiveProgress, pogSize)
        let currentX = pogFrame.midX + (screenWidth / 2 - pogFrame.midX) * effectiveProgress
        let currentY = pogFrame.midY + (screenHeight / 2 - pogFrame.midY) * effectiveProgress + clampedDragOffset
        let currentCornerRadius = max(500 * (1 - effectiveProgress), 8)
        
        ZStack {
            Color.black
                .ignoresSafeArea()
                .opacity(effectiveProgress * 0.95)
            
            if animationProgress > 0.3 {
                StoriesViewer(
                    isPresented: Binding(
                        get: { app.showStoriesViewer },
                        set: { app.showStoriesViewer = $0 }
                    ),
                    startingUserId: userId,
                    namespace: namespace,
                    selectedIndex: $selectedIndex,
                    authorProgress: $authorProgress,
                    dragOffset: $dragOffset,
                    isDragging: $isDragging
                )
                .environmentObject(app)
                .opacity(effectiveProgress)
            }
        }
        .frame(width: currentWidth, height: currentHeight)
        .clipShape(RoundedRectangle(cornerRadius: currentCornerRadius))
        .position(x: currentX, y: currentY)
        .ignoresSafeArea()
        .statusBarHidden(effectiveProgress < 0.5)
        .onAppear {
            // Reset all state on appear
            DispatchQueue.main.async {
                dragOffset = 0
                isDragging = false
                animationProgress = 0
                
                // Mark story as seen (userId is now username)
                app.seenStoryUserIds.insert(userId)
                
                // Start entrance animation (40% faster with light bounce)
                withAnimation(.spring(response: 0.27, dampingFraction: 0.82)) {
                    animationProgress = 1.0
                }
            }
        }
        .onChange(of: app.showStoriesViewer) { _, newValue in
            if !newValue {
                // When dismissing, animate back to pog (40% faster with light bounce)
                withAnimation(.spring(response: 0.21, dampingFraction: 0.82)) {
                    animationProgress = 0
                    dragOffset = 0
                    isDragging = false
                }
            }
        }
    }
}

// MARK: - Story Author Model (Leonard's Design)

struct StoryAuthor: Identifiable {
    let id = UUID()
    let username: String
    let profileImage: String
    let segments: [String]
    let allowsComments: Bool
    
    func isVideo(_ segment: String) -> Bool {
        // Check if segment is a video file (has .mp4 or .mov extension)
        return segment.hasSuffix(".mp4") || segment.hasSuffix(".mov")
    }
}

// MARK: - Stories Viewer (Leonard's Full Implementation with Safety Checks)

struct StoriesViewer: View {
    @Binding var isPresented: Bool
    let startingUserId: String
    let namespace: Namespace.ID
    @Binding var selectedIndex: Int
    @Binding var authorProgress: [Int: Int]
    @Binding var dragOffset: CGFloat
    @Binding var isDragging: Bool
    @EnvironmentObject var app: IGAppState
    
    @State private var currentAuthorIndex: Int = 0
    @State private var currentSegment: Int = 0
    @State private var segmentProgress: Double = 0
    @State private var isAnimating: Bool = false
    
    // Story authors mapped to actual IGUser data (users with stories from IGMock)
    // Using Leonard's story content with Project Dolly users and unique video files for stories
    let authors: [StoryAuthor] = [
        // goldenhourvibes (user index 1)
        StoryAuthor(username: "goldenhourvibes", profileImage: "avatar_2.png",
                   segments: ["DATA-IGtoolkit-image2", "baloon.mp4", "DATA-IGtoolkit-image111", "DATA-IGtoolkit-image171", "raccon.mp4"],
                   allowsComments: true),
        // urbanexplorer (user index 2)
        StoryAuthor(username: "urbanexplorer", profileImage: "avatar_3.png",
                   segments: ["DATA-IGtoolkit-image214", "DATA-IGtoolkit-image218", "wings.mov", "DATA-IGtoolkit-image248"],
                   allowsComments: false),
        // wildandwondrous (user index 3)
        StoryAuthor(username: "wildandwondrous", profileImage: "avatar_4.png",
                   segments: ["podcast.mp4", "DATA-IGtoolkit-image258", "DATA-IGtoolkit-image272", "red.mp4", "DATA-IGtoolkit-image274"],
                   allowsComments: true),
        // jess.wandering (user index 6)
        StoryAuthor(username: "jess.wandering", profileImage: "avatar_7.png",
                   segments: ["DATA-IGtoolkit-image306", "charmas_youtube_video.mp4", "DATA-IGtoolkit-image333", "DATA-IGtoolkit-image362"],
                   allowsComments: false),
        // mike_chen (user index 7)
        StoryAuthor(username: "mike_chen", profileImage: "avatar_8.png",
                   segments: ["DATA-IGtoolkit-image39", "DATA-IGtoolkit-image409", "kidsroom_design.mp4", "DATA-IGtoolkit-image478", "DATA-IGtoolkit-image501"],
                   allowsComments: false),
        // sarah.explores (user index 9)
        StoryAuthor(username: "sarah.explores", profileImage: "avatar_10.png",
                   segments: ["cariuma_skatergirl.mp4", "DATA-IGtoolkit-image529", "DATA-IGtoolkit-image542", "skatergirl_part4.mp4"],
                   allowsComments: true),
        // emma.lately (user index 11)
        StoryAuthor(username: "emma.lately", profileImage: "avatar_12.png",
                   segments: ["DATA-IGtoolkit-image571", "121402248_700129328221390_55282362582787038_n.mp4", "DATA-IGtoolkit-image572", "DATA-IGtoolkit-image595"],
                   allowsComments: false),
        // mia.visuals (user index 14)
        StoryAuthor(username: "mia.visuals", profileImage: "avatar_3.png",
                   segments: ["DATA-IGtoolkit-image6", "DATA-IGtoolkit-image606", "10000000_607397827492947_1529175116088903213_n (1).mp4", "DATA-IGtoolkit-image61", "DATA-IGtoolkit-image645"],
                   allowsComments: false),
        // maya.creates (user index 16)
        StoryAuthor(username: "maya.creates", profileImage: "avatar_17.png",
                   segments: ["10000000_541936494568013_922900229778973585_n.mp4", "DATA-IGtoolkit-image654", "DATA-IGtoolkit-image660", "DATA-IGtoolkit-image68"],
                   allowsComments: true),
        // noah.captures (user index 17)
        StoryAuthor(username: "noah.captures", profileImage: "avatar_18.png",
                   segments: ["DATA-IGtoolkit-image681", "10000000_525877243077643_3758836742167052861_n (1).mp4", "DATA-IGtoolkit-image695", "DATA-IGtoolkit-image704"],
                   allowsComments: false)
    ]
    
    private var currentAuthor: StoryAuthor {
        guard currentAuthorIndex >= 0 && currentAuthorIndex < authors.count else {
            return authors[0]
        }
        return authors[currentAuthorIndex]
    }
    
    var body: some View {
        ZStack {
            // Leonard's TabView with 3D rotation
            TabView(selection: $currentAuthorIndex) {
                ForEach(Array(authors.enumerated()), id: \.offset) { authorIndex, author in
                    GeometryReader { proxy in
                        StoryPageView(
                            author: author,
                            authorIndex: authorIndex,
                            currentSegment: Binding(
                                get: {
                                    if authorIndex == currentAuthorIndex {
                                        return currentSegment
                                    }
                                    return authorProgress[authorIndex] ?? 0
                                },
                                set: { newValue in
                                    if authorIndex == currentAuthorIndex {
                                        currentSegment = newValue
                                    }
                                }
                            ),
                            segmentProgress: authorIndex == currentAuthorIndex ? $segmentProgress : .constant(0),
                            isPresented: $isPresented,
                            namespace: namespace,
                            selectedIndex: selectedIndex,
                            currentAuthorIndex: currentAuthorIndex,
                            goToNextSegment: goToNextSegment,
                            goToPreviousSegment: goToPreviousSegment,
                            geometry: proxy,
                            dragOffset: $dragOffset,
                            isDragging: $isDragging
                        )
                        .environmentObject(app)
                        .rotation3DEffect(
                            angle(proxy),
                            axis: (x: 0, y: 1, z: 0),
                            anchor: proxy.frame(in: .global).minX > 0 ? .leading : .trailing,
                            perspective: 2.5
                        )
                    }
                    .tag(authorIndex)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(.black)
            .ignoresSafeArea()
            .disabled(isAnimating)
        }
        .onAppear {
            // Find starting author - with safety check
            if let index = authors.firstIndex(where: { $0.username == startingUserId }) {
                currentAuthorIndex = min(index, authors.count - 1)
            }
            currentSegment = authorProgress[currentAuthorIndex] ?? 0
        }
        .onChange(of: currentAuthorIndex) { _, newIndex in
            // Safety check
            guard newIndex >= 0 && newIndex < authors.count else { return }
            
            currentSegment = authorProgress[newIndex] ?? 0
            segmentProgress = 0
            
            if isPresented {
                selectedIndex = newIndex
            }
        }
    }
    
    /// Leonard's 3D rotation angle
    func angle(_ proxy: GeometryProxy) -> Angle {
        let progress = proxy.frame(in: .global).minX / proxy.size.width
        let rotationAngle: CGFloat = 45
        let degrees = rotationAngle * progress
        return Angle(degrees: Double(degrees))
    }
    
    func goToNextSegment() {
        // Safety checks
        guard currentAuthorIndex >= 0 && currentAuthorIndex < authors.count else { return }
        let author = authors[currentAuthorIndex]
        
        if currentSegment < author.segments.count - 1 {
            currentSegment += 1
            segmentProgress = 0
            authorProgress[currentAuthorIndex] = currentSegment
        } else if currentAuthorIndex < authors.count - 1 {
            authorProgress[currentAuthorIndex] = currentSegment
            
            isAnimating = true
            withAnimation(.easeInOut(duration: 0.3)) {
                currentAuthorIndex += 1
            }
            
            Task {
                try? await Task.sleep(for: .seconds(0.3))
                isAnimating = false
            }
        } else {
            authorProgress[currentAuthorIndex] = currentSegment
            withAnimation(.easeInOut) {
                isPresented = false
            }
        }
    }
    
    func goToPreviousSegment() {
        // Safety checks
        guard currentAuthorIndex >= 0 && currentAuthorIndex < authors.count else { return }
        
        if currentSegment > 0 {
            currentSegment -= 1
            segmentProgress = 0
            authorProgress[currentAuthorIndex] = currentSegment
        } else if currentAuthorIndex > 0 {
            authorProgress[currentAuthorIndex] = currentSegment
            
            isAnimating = true
            withAnimation(.easeInOut(duration: 0.3)) {
                currentAuthorIndex -= 1
            }
            
            Task {
                try? await Task.sleep(for: .seconds(0.3))
                isAnimating = false
            }
        } else {
            authorProgress[currentAuthorIndex] = currentSegment
            withAnimation(.easeInOut) {
                isPresented = false
            }
        }
    }
}

// MARK: - Placed Sticker Model

struct PlacedSticker: Identifiable {
    let id = UUID()
    let image: UIImage
    var position: CGPoint   // normalized 0-1 within the media frame
    var scale: CGFloat = 0.25
    var rotation: Angle = .zero
    var opacity: Double = 1.0
    var dropScale: CGFloat = 1.4  // starts big, bounces down to 1.0
}

// MARK: - Story Page View (Leonard's Design)

struct StoryPageView: View {
    let author: StoryAuthor
    let authorIndex: Int
    @Binding var currentSegment: Int
    @Binding var segmentProgress: Double
    @Binding var isPresented: Bool
    let namespace: Namespace.ID
    let selectedIndex: Int
    let currentAuthorIndex: Int
    let goToNextSegment: () -> Void
    let goToPreviousSegment: () -> Void
    let geometry: GeometryProxy
    @Binding var dragOffset: CGFloat
    @Binding var isDragging: Bool
    
    @EnvironmentObject var app: IGAppState
    @State private var isReplyMode: Bool = false
    @FocusState private var isReplyFieldFocused: Bool
    @State private var replyText: String = ""
    @State private var swipeUpOffset: CGFloat = 0
    @StateObject private var stickerVM = StickerPackViewModel()
    @State private var lastGeneratedSegment: String?

    // Placed stickers on the story
    @State private var placedStickers: [PlacedSticker] = []
    // Drag state for sticker being dragged from tray
    @State private var draggingStickerImage: UIImage?
    @State private var draggingStickerPosition: CGPoint = .zero
    @State private var isDraggingSticker: Bool = false
    
    private var isActive: Bool {
        authorIndex == currentAuthorIndex
    }
    
    var body: some View {
        let viewWidth = geometry.size.width
        let viewHeight = geometry.size.height
        let safeAreaTop = geometry.safeAreaInsets.top
        let safeAreaBottom = geometry.safeAreaInsets.bottom
        
        let fullScreenHeight = viewHeight + safeAreaTop + safeAreaBottom
        let topInset: CGFloat = 54
        let bottomInset: CGFloat = 101
        let mediaHeight = fullScreenHeight - topInset - bottomInset
        
        let mediaTopInView = topInset - safeAreaTop
        let mediaCenterY = mediaTopInView + (mediaHeight / 2)
        
        ZStack {
            Color.black
                .ignoresSafeArea()
            
            // Media Layer with drag gesture
            ZStack(alignment: .top) {
                // Safety check before accessing segment
                if currentSegment >= 0 && currentSegment < author.segments.count {
                    let segment = author.segments[currentSegment]
                    
                    ZStack {
                        if author.isVideo(segment) {
                            StoryVideoPlayer(
                                videoName: segment,
                                width: viewWidth,
                                height: mediaHeight,
                                isPaused: isReplyMode
                            )
                        } else {
                            // Use BundleImage for Leonard's assets
                            BundleImage(name: segment)
                                .scaledToFill()
                                .frame(width: viewWidth, height: mediaHeight)
                                .clipped()
                        }
                    }
                    .highPriorityGesture(
                        DragGesture(minimumDistance: 20)
                            .onChanged { value in
                                // Only allow downward drags with strong vertical bias
                                // Ignore drags that start near the top (where buttons are)
                                let startY = value.startLocation.y
                                if startY > 150 && value.translation.height > 0 && abs(value.translation.height) > abs(value.translation.width) * 1.5 {
                                    // Use interactiveSpring for smooth, continuous feedback during drag
                                    withAnimation(.interactiveSpring(response: 0.3, dampingFraction: 0.98, blendDuration: 0)) {
                                        isDragging = true
                                        dragOffset = value.translation.height
                                    }
                                }
                            }
                            .onEnded { value in
                                let finalY = value.translation.height
                                let velocity = value.predictedEndTranslation.height - value.translation.height
                                
                                // If dragged down more than 120pts or has strong downward velocity, dismiss
                                if finalY > 120 || (finalY > 60 && velocity > 200) {
                                    withAnimation(.spring(response: 0.21, dampingFraction: 0.82)) {
                                        app.showStoriesViewer = false
                                    }
                                } else {
                                    // Spring back with bounce
                                    withAnimation(.spring(response: 0.24, dampingFraction: 0.75)) {
                                        dragOffset = 0
                                        isDragging = false
                                    }
                                }
                            }
                    )
                }
                
                // Story Header
                StoryViewerHeader(
                    segmentCount: author.segments.count,
                    currentSegment: $currentSegment,
                    progress: $segmentProgress,
                    username: author.username,
                    profileImage: author.profileImage,
                    onSegmentComplete: goToNextSegment,
                    isPresented: $isPresented,
                    namespace: namespace,
                    selectedIndex: selectedIndex,
                    currentAuthorIndex: currentAuthorIndex,
                    segments: author.segments,
                    isActive: isActive,
                    isReplyMode: isReplyMode
                )
                
                // Tap gesture areas - excluding top header area for X button
                GeometryReader { tapGeo in
                    HStack(spacing: 0) {
                        Color.clear
                            .contentShape(Rectangle())
                            .onTapGesture {
                                goToPreviousSegment()
                            }
                        
                        Color.clear
                            .contentShape(Rectangle())
                            .onTapGesture {
                                goToNextSegment()
                            }
                    }
                    .padding(.top, 103)  // Exclude header area where X button is
                    .frame(height: mediaHeight)
                    // Swipe-up gesture to open reply sheet
                    // Placed here because the tap zones are the topmost hit-testable views,
                    // so their gesture recognizer fires first and can claim the touch
                    // before the TabView's page gesture steals it.
                    .simultaneousGesture(
                        DragGesture(minimumDistance: 30)
                            .onChanged { value in
                                if !isReplyMode
                                    && value.translation.height < 0
                                    && abs(value.translation.height) > abs(value.translation.width) {
                                    swipeUpOffset = value.translation.height
                                }
                            }
                            .onEnded { value in
                                if !isReplyMode && swipeUpOffset < -40 {
                                    swipeUpOffset = 0
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                        isReplyMode = true
                                    }
                                } else {
                                    swipeUpOffset = 0
                                }
                            }
                    )
                }
                .frame(height: mediaHeight)
                .allowsHitTesting(isPresented)
            }
            // Placed stickers overlay on the media
            .overlay {
                ForEach(Array(placedStickers.enumerated()), id: \.element.id) { index, sticker in
                    Image(uiImage: sticker.image)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: viewWidth * sticker.scale)
                        .scaleEffect(sticker.dropScale)
                        .rotationEffect(sticker.rotation)
                        .opacity(sticker.opacity)
                        .position(
                            x: sticker.position.x * viewWidth,
                            y: sticker.position.y * mediaHeight
                        )
                        .shadow(color: .black.opacity(0.2 * sticker.opacity), radius: 4, y: 2)
                        .allowsHitTesting(sticker.opacity > 0.5)
                        .gesture(
                            DragGesture()
                                .onChanged { value in
                                    placedStickers[index].position = CGPoint(
                                        x: value.location.x / viewWidth,
                                        y: value.location.y / mediaHeight
                                    )
                                }
                        )
                        .gesture(
                            MagnifyGesture()
                                .onChanged { value in
                                    let newScale = sticker.scale * value.magnification
                                    placedStickers[index].scale = min(max(newScale, 0.1), 0.6)
                                }
                        )
                }
            }
            .clipShape(RoundedRectangle(cornerRadius: 8))
            .position(x: viewWidth / 2, y: mediaCenterY)
            
            // Floating sticker drag preview
            if isDraggingSticker, let dragImage = draggingStickerImage {
                Image(uiImage: dragImage)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 100, height: 100)
                    .shadow(color: .black.opacity(0.3), radius: 8, y: 4)
                    .position(draggingStickerPosition)
                    .allowsHitTesting(false)
                    .zIndex(9999)
            }

            // Dimming overlay when in reply mode
            if isReplyMode {
                Color.black.opacity(0.001)
                    .ignoresSafeArea()
                    .contentShape(Rectangle())
                    .onTapGesture {
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            isReplyMode = false
                        }
                    }
            }
            
            // Reply content
            VStack(spacing: 0) {
                Spacer()
                if isReplyMode {
                    StoryReplySheet(
                        replyText: $replyText,
                        isReplyFieldFocused: $isReplyFieldFocused,
                        isReplyMode: $isReplyMode,
                        storySegmentName: (currentSegment >= 0 && currentSegment < author.segments.count) ? author.segments[currentSegment] : nil,
                        stickerVM: stickerVM,
                        lastGeneratedSegment: $lastGeneratedSegment,
                        onStickerDrag: { image, position in
                            draggingStickerImage = image
                            draggingStickerPosition = position
                            isDraggingSticker = true
                        },
                        onStickerDragEnd: { image, position in
                            isDraggingSticker = false
                            draggingStickerImage = nil
                            // Place if dragged above the reply sheet area (top ~60% of screen)
                            if position.y < viewHeight * 0.65 {
                                let mediaTop = mediaTopInView
                                let normalizedX = position.x / viewWidth
                                let normalizedY = (position.y - mediaTop) / mediaHeight
                                let clampedY = min(max(normalizedY, 0.05), 0.95)
                                let clampedX = min(max(normalizedX, 0.05), 0.95)
                                let placed = PlacedSticker(
                                    image: image,
                                    position: CGPoint(x: clampedX, y: clampedY),
                                    dropScale: 1.4
                                )
                                placedStickers.append(placed)
                                let stickerIndex = placedStickers.count - 1

                                // Phase 1: Bounce drop (scale from 1.4 → 1.0)
                                withAnimation(.spring(response: 0.35, dampingFraction: 0.5)) {
                                    placedStickers[stickerIndex].dropScale = 1.0
                                }

                                // Auto-dismiss reply sheet
                                withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                    isReplyMode = false
                                }

                                // Phase 2: Fade out after a pause
                                Task { @MainActor in
                                    try? await Task.sleep(nanoseconds: 1_500_000_000) // visible for 1.5s
                                    withAnimation(.easeOut(duration: 0.8)) {
                                        if stickerIndex < placedStickers.count {
                                            placedStickers[stickerIndex].opacity = 0
                                        }
                                    }
                                    // Clean up after fade
                                    try? await Task.sleep(nanoseconds: 900_000_000)
                                    if stickerIndex < placedStickers.count {
                                        placedStickers.remove(at: stickerIndex)
                                    }
                                }
                            }
                        }
                    )
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                } else {
                    ReplyBar(
                        allowsComments: author.allowsComments,
                        isReplyMode: $isReplyMode,
                        isReplyFieldFocused: $isReplyFieldFocused,
                        replyText: $replyText
                    )
                    .id("replyBar-\(authorIndex)")
                    .simultaneousGesture(
                        DragGesture(minimumDistance: 20)
                            .onEnded { value in
                                if value.translation.height < -30
                                    && abs(value.translation.height) > abs(value.translation.width) {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                        isReplyMode = true
                                    }
                                }
                            }
                    )
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
        .onChange(of: isReplyMode) { _, newValue in
            if !newValue {
                isReplyFieldFocused = false
                replyText = ""
            }
        }
    }
}

// MARK: - Story Viewer Header (Leonard's Design)

struct StoryViewerHeader: View {
    let segmentCount: Int
    @Binding var currentSegment: Int
    @Binding var progress: Double
    let username: String
    let profileImage: String
    let onSegmentComplete: () -> Void
    @Binding var isPresented: Bool
    var namespace: Namespace.ID?
    var selectedIndex: Int?
    var currentAuthorIndex: Int?
    let segments: [String]
    var isActive: Bool = true
    var isReplyMode: Bool = false
    
    func isVideo(_ index: Int) -> Bool {
        guard index >= 0 && index < segments.count else { return false }
        let videoNames = ["A", "B", "C", "D", "E", "F", "G", "H"]
        return videoNames.contains(segments[index])
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Progress Bar
            StoriesProgressBar(
                segmentCount: segmentCount,
                currentSegment: $currentSegment,
                progress: $progress,
                onSegmentComplete: onSegmentComplete,
                isCurrentSegmentVideo: isVideo(currentSegment),
                isReplyMode: isReplyMode
            )
            .id("\(currentAuthorIndex ?? 0)-\(isActive)")
            .padding(.top, 8)
            .padding(.horizontal, 8)
            .opacity(isPresented ? 1 : 0)
            
            Spacer()
                .frame(height: 5)
            
            // Story Header Info
            StoryHeaderInfo(
                username: username,
                profileImage: profileImage,
                currentSegment: currentSegment,
                isPresented: $isPresented,
                namespace: namespace,
                selectedIndex: selectedIndex,
                currentAuthorIndex: currentAuthorIndex
            )
            .padding(.horizontal, 8)
            
            Spacer()
        }
        .frame(height: 103)
        .background(
            LinearGradient(
                gradient: Gradient(stops: [
                    .init(color: Color.black.opacity(0.70), location: 0.0),
                    .init(color: Color.black.opacity(0.48), location: 0.43),
                    .init(color: Color.black.opacity(0.0), location: 1.0)
                ]),
                startPoint: .top,
                endPoint: .bottom
            )
        )
    }
}

// MARK: - Story Header Info (Leonard's Design)

struct StoryHeaderInfo: View {
    let username: String
    let profileImage: String
    let currentSegment: Int
    @Binding var isPresented: Bool
    var namespace: Namespace.ID?
    var selectedIndex: Int?
    var currentAuthorIndex: Int?
    
    var body: some View {
        HStack(spacing: 0) {
            // Use BundleImage for Leonard's assets
            BundleImage(name: profileImage)
                .scaledToFill()
                .frame(width: 32, height: 32)
                .clipShape(Circle())
                .padding(.leading, 4)
                .padding(.top, 4)
                .padding(.bottom, 4)
            
            Spacer()
                .frame(width: 12)
            
            Text(username)
                .font(.body1Emphasized)
                .foregroundColor(.white)
                .opacity(isPresented ? 1 : 0)
            
            Spacer()
                .frame(width: 8)
            
            Text(getTimestamp())
                .font(.body1)
                .foregroundColor(.white.opacity(0.75))
                .opacity(isPresented ? 1 : 0)
            
            Spacer()
            
            Button(action: {}) {
                Image(systemName: "ellipsis")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                    .foregroundColor(.white)
            }
            .opacity(isPresented ? 1 : 0)
            
            Spacer()
                .frame(width: 16)
            
            // Close button - with high priority tap zone
            ZStack {
                // Larger tap target for better touch detection
                Color.clear
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
                    .onTapGesture {
                        withAnimation(.spring(response: 0.21, dampingFraction: 0.82)) {
                            isPresented = false
                        }
                    }
                
                // Visual button
                if let image = UIImage(named: "close") {
                    Image(uiImage: image)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                        .foregroundColor(.white)
                } else {
                    Image(systemName: "xmark")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                        .foregroundColor(.white)
                }
            }
            .opacity(isPresented ? 1 : 0)
        }
    }
    
    func getTimestamp() -> String {
        let hoursAgo = currentSegment + 1
        return "\(hoursAgo)h"
    }
}

// MARK: - Reply Bar (Leonard's Design)

struct ReplyBar: View {
    let allowsComments: Bool
    @Binding var isReplyMode: Bool
    @FocusState.Binding var isReplyFieldFocused: Bool
    @Binding var replyText: String
    
    var body: some View {
        GeometryReader { geometry in
            let screenWidth = geometry.size.width
            let iconSize: CGFloat = 24
            
            let leftMargin: CGFloat = isReplyMode ? 16 : (allowsComments ? 16 : 12)
            let leftIconSpacing: CGFloat = 20
            let rightMargin: CGFloat = 16
            let rightIconSpacing: CGFloat = 20
            
            let fixedLeftWidth = (allowsComments && !isReplyMode) ? (leftMargin + iconSize + leftIconSpacing) : leftMargin
            let fixedRightWidth = isReplyMode ? rightMargin : (rightMargin + iconSize + rightIconSpacing + iconSize + rightIconSpacing)
            let rectangleWidth = screenWidth - fixedLeftWidth - fixedRightWidth
            
            VStack(spacing: 0) {
                Spacer()
                    .frame(height: 16)
                
                HStack(spacing: 0) {
                    Spacer()
                        .frame(width: leftMargin)
                    
                    if allowsComments && !isReplyMode {
                        if let image = UIImage(named: "comment-light") {
                            Image(uiImage: image)
                                .renderingMode(.template)
                                .resizable()
                                .scaledToFit()
                                .frame(width: iconSize, height: iconSize)
                                .foregroundColor(.white)
                                .transition(.opacity.combined(with: .scale))
                        }
                        
                        Spacer()
                            .frame(width: leftIconSpacing)
                    }
                    
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 22)
                            .stroke(Color.white.opacity(0.7), lineWidth: 0.5)
                            .frame(width: rectangleWidth, height: 44)
                        
                        ExpandedReplyTextField(
                            text: $replyText,
                            placeholder: "Send message",
                            isReplyFieldFocused: $isReplyFieldFocused,
                            isReplyMode: $isReplyMode,
                            isEnabled: isReplyMode
                        )
                        .id("replyTextField")
                        
                        if !isReplyMode {
                            Color.clear
                                .frame(width: rectangleWidth, height: 44)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                                        isReplyMode = true
                                    }
                                }
                        }
                    }
                    .frame(width: rectangleWidth, height: 44)
                    
                    if !isReplyMode {
                        Spacer()
                            .frame(width: rightIconSpacing)
                        
                        if let image = UIImage(named: "heart-white") {
                            Image(uiImage: image)
                                .renderingMode(.template)
                                .resizable()
                                .scaledToFit()
                                .frame(width: iconSize, height: iconSize)
                                .foregroundColor(.white)
                                .transition(.opacity.combined(with: .scale))
                        }
                        
                        Spacer()
                            .frame(width: rightIconSpacing)
                        
                        if let image = UIImage(named: "Share") {
                            Image(uiImage: image)
                                .renderingMode(.template)
                                .resizable()
                                .scaledToFit()
                                .frame(width: iconSize, height: iconSize)
                                .foregroundColor(.white)
                                .transition(.opacity.combined(with: .scale))
                        }
                    }
                    
                    Spacer()
                        .frame(width: rightMargin)
                }
            }
        }
        .frame(height: 60)
    }
}

// MARK: - Expanded Reply Text Field (Leonard's Design)

struct ExpandedReplyTextField: View {
    @Binding var text: String
    let placeholder: String
    @FocusState.Binding var isReplyFieldFocused: Bool
    @Binding var isReplyMode: Bool
    let isEnabled: Bool
    
    var body: some View {
        ZStack(alignment: .leading) {
            if text.isEmpty {
                Text(placeholder)
                    .foregroundColor(.white.opacity(0.7))
                    .font(.system(size: 16))
                    .padding(.leading, 16)
                    .allowsHitTesting(false)
            }
            
            TextField("", text: $text, axis: .vertical)
                .focused($isReplyFieldFocused)
                .disabled(!isEnabled)
                .foregroundColor(.white)
                .tint(.white)
                .font(.system(size: 16))
                .autocorrectionDisabled(false)
                .textInputAutocapitalization(.sentences)
                .keyboardType(.default)
                .submitLabel(.send)
                .scrollContentBackground(.hidden)
                .colorScheme(.dark)
                .onSubmit {
                    isReplyFieldFocused = false
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                        isReplyMode = false
                    }
                    text = ""
                }
                .padding(.leading, 16)
                .padding(.trailing, text.isEmpty ? 16 : 64)
            
            HStack(alignment: .center) {
                Spacer()
                if !text.isEmpty {
                    ReplyBarCTA(onSend: {
                        text = ""
                        isReplyFieldFocused = false
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
                            isReplyMode = false
                        }
                    })
                    .padding(.top, 7)
                    .padding(.bottom, 7)
                    .padding(.trailing, 8)
                    .transition(.scale.combined(with: .opacity))
                }
            }
        }
        .frame(height: 44)
        .animation(.spring(response: 0.3, dampingFraction: 0.6), value: text.isEmpty)
    }
}

// MARK: - Reply Bar CTA (Leonard's Design)

struct ReplyBarCTA: View {
    var onSend: () -> Void
    
    var body: some View {
        Button(action: onSend) {
            ZStack {
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color.white)
                    .frame(width: 48, height: 28)
                
                if let image = UIImage(named: "direct-dark") {
                    Image(uiImage: image)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                        .foregroundColor(.black)
                }
            }
        }
    }
}

// MARK: - Story Reply Sheet

struct StoryReplySheet: View {
    @Binding var replyText: String
    @FocusState.Binding var isReplyFieldFocused: Bool
    @Binding var isReplyMode: Bool
    var storySegmentName: String?

    @ObservedObject var stickerVM: StickerPackViewModel
    @Binding var lastGeneratedSegment: String?

    // Drag callbacks
    var onStickerDrag: ((UIImage, CGPoint) -> Void)?
    var onStickerDragEnd: ((UIImage, CGPoint) -> Void)?

    var body: some View {
        VStack(spacing: 12) {
            // AI Sticker reaction row
            HStack(spacing: 8) {
                ForEach(0..<6, id: \.self) { index in
                    storyStickerSlot(index: index)
                }
            }
            .padding(.top, 17)
            
            // Message Composer
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 22)
                    .stroke(Color.white.opacity(0.5), lineWidth: 0.5)
                
                if replyText.isEmpty {
                    Text("Send message...")
                        .font(.system(size: 16, weight: .regular))
                        .tracking(-0.32)
                        .foregroundColor(.white)
                        .padding(.leading, 18)
                        .allowsHitTesting(false)
                }
                
                TextField("", text: $replyText, axis: .vertical)
                    .focused($isReplyFieldFocused)
                    .foregroundColor(.white)
                    .tint(.white)
                    .font(.system(size: 16, weight: .regular))
                    .autocorrectionDisabled(false)
                    .textInputAutocapitalization(.sentences)
                    .submitLabel(.send)
                    .scrollContentBackground(.hidden)
                    .colorScheme(.dark)
                    .padding(.leading, 18)
                    .padding(.trailing, replyText.isEmpty ? 18 : 64)
                    .padding(.vertical, 12)
                    .onSubmit {
                        dismissReplySheet()
                    }
                
                HStack {
                    Spacer()
                    if !replyText.isEmpty {
                        ReplyBarCTA(onSend: {
                            dismissReplySheet()
                        })
                        .padding(.top, 7)
                        .padding(.bottom, 7)
                        .padding(.trailing, 8)
                        .transition(.scale.combined(with: .opacity))
                    }
                }
            }
            .frame(height: 44)
            .animation(.spring(response: 0.3, dampingFraction: 0.6), value: replyText.isEmpty)
        }
        .padding(.horizontal, 12)
        .padding(.bottom, 12)
        .background(
            ZStack {
                Rectangle()
                    .fill(.ultraThinMaterial)
                    .environment(\.colorScheme, .dark)
                
                Color(red: 12/255, green: 16/255, blue: 20/255)
                    .opacity(0.5)
            }
        )
        .clipShape(
            UnevenRoundedRectangle(
                topLeadingRadius: 30,
                bottomLeadingRadius: 0,
                bottomTrailingRadius: 0,
                topTrailingRadius: 30
            )
        )
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) {
                isReplyFieldFocused = true
            }
            // Only generate stickers if this is a new segment we haven't generated for
            if let segmentName = storySegmentName, segmentName != lastGeneratedSegment {
                lastGeneratedSegment = segmentName
                startStickerGeneration(segmentName: segmentName)
            }
        }
    }

    // MARK: - Sticker Slot

    @ViewBuilder
    private func storyStickerSlot(index: Int) -> some View {
        let hasStickerImage = index < stickerVM.stickers.count && stickerVM.stickers[index].image != nil

        ZStack {
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.white.opacity(0.1))
                .aspectRatio(1, contentMode: .fit)

            if index < stickerVM.stickers.count {
                let sticker = stickerVM.stickers[index]
                if let image = sticker.image {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .clipShape(RoundedRectangle(cornerRadius: 6))
                        .padding(2)
                } else if sticker.isLoading {
                    ProgressView()
                        .scaleEffect(0.5)
                        .tint(.white.opacity(0.6))
                } else {
                    // Error or waiting — tap to generate
                    Image(systemName: sticker.error != nil ? "arrow.clockwise" : "plus.circle")
                        .font(.system(size: 16))
                        .foregroundStyle(.white.opacity(0.4))
                        .onTapGesture {
                            stickerVM.regenerateSticker(at: index)
                        }
                }
            } else if stickerVM.isRunning {
                // Pipeline still working (scene analysis / rewriter) — show spinner
                ProgressView()
                    .scaleEffect(0.5)
                    .tint(.white.opacity(0.6))
            } else {
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.white.opacity(0.08))
            }
        }
        .frame(height: 51)
        .gesture(
            hasStickerImage ?
            DragGesture(coordinateSpace: .global)
                .onChanged { value in
                    if let image = stickerVM.stickers[index].image {
                        onStickerDrag?(image, value.location)
                    }
                }
                .onEnded { value in
                    if let image = stickerVM.stickers[index].image {
                        onStickerDragEnd?(image, value.location)
                    }
                }
            : nil
        )
    }

    // MARK: - Start Generation

    private func startStickerGeneration(segmentName: String) {
        // Load the story image as UIImage from the bundle
        guard let sceneImage = BundleImage.loadUIImage(named: segmentName) else {
            print("🎨 Stories: Could not load segment image: \(segmentName)")
            return
        }

        // Reset and generate for this new segment
        stickerVM.reset()
        stickerVM.sceneImage = sceneImage
        stickerVM.runPipeline()
    }

    private func dismissReplySheet() {
        replyText = ""
        isReplyFieldFocused = false
        withAnimation(.spring(response: 0.3, dampingFraction: 0.8)) {
            isReplyMode = false
        }
    }
}

// MARK: - Stories Progress Bar (Leonard's Design)

struct StoriesProgressBar: View {
    let segmentCount: Int
    @Binding var currentSegment: Int
    @Binding var progress: Double
    let onSegmentComplete: () -> Void
    let isCurrentSegmentVideo: Bool
    let isReplyMode: Bool
    
    @State private var timer: Timer?
    @State private var segmentDuration: Double = 0
    
    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 2) {
                ForEach(0..<segmentCount, id: \.self) { index in
                    ZStack(alignment: .leading) {
                        Capsule()
                            .fill(Color.white.opacity(0.3))
                            .shadow(color: Color.black.opacity(0.1), radius: 1, x: 0, y: 0)
                        
                        if index < currentSegment {
                            Capsule()
                                .fill(Color.white.opacity(0.75))
                        } else if index == currentSegment {
                            GeometryReader { segmentGeometry in
                                Capsule()
                                    .fill(Color.white.opacity(0.75))
                                    .frame(width: segmentGeometry.size.width * progress)
                            }
                        }
                    }
                    .frame(height: 2)
                }
            }
        }
        .frame(height: 2)
        .onAppear {
            startSegmentTimer()
        }
        .onChange(of: currentSegment) { _, _ in
            progress = 0
            startSegmentTimer()
        }
        .onChange(of: isCurrentSegmentVideo) { _, _ in
            progress = 0
            startSegmentTimer()
        }
        .onChange(of: isReplyMode) { _, newValue in
            if newValue {
                timer?.invalidate()
            } else {
                startSegmentTimer()
            }
        }
        .onDisappear {
            timer?.invalidate()
        }
    }
    
    func startSegmentTimer() {
        timer?.invalidate()
        
        guard !isReplyMode else { return }
        
        segmentDuration = 8.0
        progress = 0
        
        timer = Timer.scheduledTimer(withTimeInterval: 0.016, repeats: true) { _ in
            progress += 0.016 / segmentDuration
            
            if progress >= 1.0 {
                timer?.invalidate()
                progress = 1.0
                onSegmentComplete()
            }
        }
    }
}

// MARK: - Story Video Player (Leonard's Design with Project Dolly assets)

struct StoryVideoPlayer: View {
    let videoName: String
    let width: CGFloat
    let height: CGFloat
    let isPaused: Bool
    
    @State private var player: AVPlayer?
    
    var body: some View {
        ZStack {
            if let player = player {
                CustomVideoPlayerView(player: player)
                    .frame(width: width, height: height)
                    .clipped()
            } else {
                Color.black
                    .frame(width: width, height: height)
            }
        }
        .onAppear {
            setupPlayer()
        }
        .onChange(of: isPaused) { _, paused in
            if paused {
                player?.pause()
            } else {
                player?.play()
            }
        }
        .onDisappear {
            player?.pause()
            player = nil
        }
    }
    
    private func setupPlayer() {
        // Load video from Project Dolly bundle
        let baseName: String
        let ext: String
        
        // Determine file extension
        if videoName.hasSuffix(".mov") {
            baseName = videoName.replacingOccurrences(of: ".mov", with: "")
            ext = "mov"
        } else {
            baseName = videoName.replacingOccurrences(of: ".mp4", with: "")
            ext = "mp4"
        }
        
        // Try to find the video in the bundle
        // First try direct bundle lookup
        if let videoURL = Bundle.main.url(forResource: baseName, withExtension: ext) {
            setupPlayerWithURL(videoURL)
        }
        // Try NSDataAsset as fallback
        else if let dataAsset = NSDataAsset(name: baseName), let url = dataAsset.url {
            setupPlayerWithURL(url)
        }
    }
    
    private func setupPlayerWithURL(_ url: URL) {
        let playerItem = AVPlayerItem(url: url)
        let newPlayer = AVPlayer(playerItem: playerItem)
        
        // Loop video
        NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: playerItem,
            queue: .main
        ) { _ in
            newPlayer.seek(to: .zero)
            newPlayer.play()
        }
        
        newPlayer.isMuted = true
        newPlayer.play()
        
        self.player = newPlayer
    }
}

// MARK: - Custom Video Player (Leonard's Design)

struct CustomVideoPlayerView: UIViewRepresentable {
    let player: AVPlayer
    
    func makeUIView(context: Context) -> UIView {
        let view = StoryVideoPlayerUIView()
        view.player = player
        return view
    }
    
    func updateUIView(_ uiView: UIView, context: Context) {
        if let videoView = uiView as? StoryVideoPlayerUIView {
            videoView.player = player
        }
    }
}

class StoryVideoPlayerUIView: UIView {
    var player: AVPlayer? {
        didSet {
            playerLayer.player = player
        }
    }
    
    override class var layerClass: AnyClass {
        return AVPlayerLayer.self
    }
    
    var playerLayer: AVPlayerLayer {
        return layer as! AVPlayerLayer
    }
    
    override init(frame: CGRect) {
        super.init(frame: frame)
        playerLayer.videoGravity = .resizeAspectFill
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        playerLayer.videoGravity = .resizeAspectFill
    }
}

// Extension to get URL from NSDataAsset (Leonard's video format)
extension NSDataAsset {
    var url: URL? {
        let tempURL = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathExtension("mov")
        
        do {
            try data.write(to: tempURL)
            return tempURL
        } catch {
            return nil
        }
    }
}
