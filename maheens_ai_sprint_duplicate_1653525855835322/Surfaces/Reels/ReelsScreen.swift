//
//  ReelsScreen.swift
//  Project Dolly
//
//  Polished Reels implementation with two-lane architecture,
//  refined typography, smooth animations, and proper video lifecycle.
//  Based on reference implementation and Instagram.com specs.
//

import SwiftUI
import AVFoundation
import AVKit
import UIKit
import Combine

struct ReelsScreen: View {
    @EnvironmentObject var app: IGAppState
    @StateObject private var viewModel = ReelsViewModel()
    @StateObject private var friendsViewModel = FriendsReelsViewModel()
    @State private var showFriendsFeed = false
    @State private var animationTime: Double = 0
    @State private var showComments = false
    @State private var showShare = false
    @State private var showMenu = false
    
    var body: some View {
        NavigationStack {
            GeometryReader { geometry in
                // Calculate the proper height:
                // Screen height - tab bar (visible 49pt) - home indicator safe area (~34pt)
                let window = UIApplication.shared.connectedScenes
                    .compactMap { $0 as? UIWindowScene }
                    .first?.windows.first
                let bottomSafeArea = window?.safeAreaInsets.bottom ?? 34
                let pageHeight = UIScreen.main.bounds.height - IGSize.tabBarHeight - bottomSafeArea
                let screenWidth = UIScreen.main.bounds.width
                
                // Debug: Print the calculation
                let _ = print("📐 Screen: \(UIScreen.main.bounds.height), TabBar: \(IGSize.tabBarHeight), BottomSafe: \(bottomSafeArea), Result: \(pageHeight)")
                
                ZStack(alignment: .topLeading) {
                // Dark background
                Color.black
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                
                // Horizontal lanes container (Reels + Friends)
                HStack(spacing: 0) {
                    // Regular Reels lane
                    ScrollViewReader { proxy in
                        ScrollView(.vertical, showsIndicators: false) {
                            LazyVStack(spacing: 0) {
                                ForEach(Array(viewModel.reels.enumerated()), id: \.offset) { index, reel in
                                    ReelView(
                                        reel: reel,
                                        isActive: viewModel.scrollPosition == index && app.selectedTab == .reels && !showFriendsFeed && app.reelsAutoplayEnabled,
                                        screenWidth: screenWidth,
                                        showComments: $showComments,
                                        showShare: $showShare,
                                        showMenu: $showMenu
                                    )
                                    .frame(width: screenWidth, height: pageHeight)
                                    .id(index)
                                    .onAppear {
                                        // Batch load more reels as user scrolls
                                        viewModel.loadMoreReelsIfNeeded(currentIndex: index)
                                    }
                                }
                            }
                            .scrollTargetLayout()
                        }
                        .scrollPosition(id: $viewModel.scrollPosition)
                        .scrollTargetBehavior(.paging)
                        .scrollIndicators(.hidden)
                        .frame(width: screenWidth, height: pageHeight)
                        .onChange(of: app.reelsScrollToTopTrigger) { _, _ in
                            withAnimation {
                                proxy.scrollTo(0, anchor: .top)
                                viewModel.scrollPosition = 0
                            }
                        }
                    }
                    
                    // Friends Reels lane
                    ScrollView(.vertical, showsIndicators: false) {
                        LazyVStack(spacing: 0) {
                            ForEach(Array(friendsViewModel.reels.enumerated()), id: \.offset) { index, reel in
                                ZStack {
                                    ReelView(
                                        reel: reel,
                                        isActive: friendsViewModel.scrollPosition == index && app.selectedTab == .reels && showFriendsFeed && app.reelsAutoplayEnabled,
                                        screenWidth: screenWidth,
                                        showComments: $showComments,
                                        showShare: $showShare,
                                        showMenu: $showMenu
                                    )
                                    .frame(width: screenWidth, height: pageHeight)
                                    
                                    // Floating faces overlay (Friends lane exclusive feature)
                                    if showFriendsFeed {
                                        VStack {
                                            Spacer()
                                            
                                            HStack(spacing: 12) {
                                                // Friend 1 with heart
                                                floatingFace(imageName: getValidAvatarName(for: index, offset: 0), index: index, offset1: 1.2, offset2: 2.3, offset3: 0.9, offset4: 1.7)
                                                
                                                // Friend 2 with heart
                                                floatingFace(imageName: getValidAvatarName(for: index, offset: 7), index: index, offset1: 1.0, offset2: 3.1, offset3: 1.1, offset4: 2.7)
                                                
                                                Spacer()
                                            }
                                            .padding(.leading, 16)
                                            .padding(.bottom, 100)
                                        }
                                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
                                        .zIndex(10)
                                        .allowsHitTesting(false)
                                    }
                                }
                                .id(index)
                            }
                        }
                        .scrollTargetLayout()
                    }
                    .scrollPosition(id: $friendsViewModel.scrollPosition)
                    .scrollTargetBehavior(.paging)
                    .scrollIndicators(.hidden)
                    .frame(width: screenWidth, height: pageHeight)
                }
                .frame(width: screenWidth * 2, height: pageHeight)
                .offset(x: showFriendsFeed ? -screenWidth : 0)
                .animation(.easeInOut(duration: 0.3), value: showFriendsFeed)
                .onAppear {
                    // Start smooth animation timer for floating faces (30fps)
                    Timer.scheduledTimer(withTimeInterval: 0.033, repeats: true) { _ in
                        animationTime += 0.033
                    }
                }
                .onChange(of: showFriendsFeed) { _, newValue in
                    if newValue {
                        friendsViewModel.onAppear()
                    } else {
                        friendsViewModel.onDisappear()
                    }
                }
                
                    // Custom header overlay
                    VStack(spacing: 0) {
                        Spacer()
                            .frame(height: 60)  // Status bar area
                        
                        ZStack {
                            // Centered tabs with 10pts spacing
                            HStack {
                                Spacer()
                                
                                HStack(spacing: 10) {
                                    // Reels tab
                                    Button(action: {
                                        withAnimation(.easeInOut(duration: 0.3)) {
                                            showFriendsFeed = false
                                        }
                                    }) {
                                        Text("Reels")
                                            .font(.system(size: 20, weight: .bold))
                                            .foregroundColor(showFriendsFeed ? .white.opacity(0.5) : .white)
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                    
                                    // Friends tab
                                    Button(action: {
                                        withAnimation(.easeInOut(duration: 0.3)) {
                                            showFriendsFeed = true
                                        }
                                    }) {
                                        Text("Friends")
                                            .font(.system(size: 20, weight: .bold))
                                            .foregroundColor(showFriendsFeed ? .white : .white.opacity(0.5))
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                }
                                
                                Spacer()
                            }
                            
                            // Left button overlay
                            HStack {
                                Button {
                                    // Create action
                                } label: {
                                    Image(systemName: "plus")
                                        .font(.system(size: 22, weight: .regular))
                                        .foregroundStyle(.white)
                                }
                                .padding(.leading, 16)
                                
                                Spacer()
                            }
                        }
                        .frame(width: screenWidth, height: 44)  // Explicit width to match visible screen
                        
                        Spacer()
                    }
                    .frame(width: screenWidth)  // Ensure header spans only visible screen width
                    .allowsHitTesting(true)
                    .zIndex(200)
                }
            }
            .edgesIgnoringSafeArea(.top)
            .onAppear {
                viewModel.onAppear()
            }
            .onDisappear {
                viewModel.onDisappear()
            }
            }  // Close GeometryReader
        .preferredColorScheme(.dark)
        .environment(\.colorScheme, .dark)
        .onChange(of: app.reelsScrollToTopTrigger) { _, _ in
            withAnimation(.easeInOut(duration: IGAnimation.fastOut)) {
                if showFriendsFeed {
                    friendsViewModel.scrollPosition = 0
                } else {
                    viewModel.scrollPosition = 0
                }
            }
        }
        // Comments sheet
        .sheet(isPresented: $showComments) {
            if let currentReelIndex = viewModel.scrollPosition,
               currentReelIndex < viewModel.reels.count {
                IGCommentsSheet(
                    comments: viewModel.getCommentsForReel(index: currentReelIndex),
                    reelAuthor: viewModel.reels[currentReelIndex].user.username
                )
                .presentationDetents([.fraction(0.7), .fraction(1.0)])
                .presentationDragIndicator(.visible)
                .interactiveDismissDisabled(false)
                .presentationCornerRadius(32)
                .presentationBackground(.regularMaterial)
                .presentationContentInteraction(.scrolls)
                .edgesIgnoringSafeArea(.horizontal)
                .preferredColorScheme(.dark)
                .environment(\.colorScheme, .dark)
            }
        }
        // Share sheet
        .sheet(isPresented: $showShare) {
            IGShareSheet(
                contacts: viewModel.shareContacts,
                shareActions: viewModel.shareActions
            )
            .presentationDetents([.fraction(0.7), .fraction(1.0)])
            .presentationDragIndicator(.visible)
            .interactiveDismissDisabled(false)
            .presentationCornerRadius(32)
            .presentationBackground(.regularMaterial)
            .presentationContentInteraction(.scrolls)
            .edgesIgnoringSafeArea(.horizontal)
            .preferredColorScheme(.dark)
            .environment(\.colorScheme, .dark)
        }
        // Menu sheet
        .sheet(isPresented: $showMenu) {
            MenuSheetView()
                .presentationDetents([.height(480)])
                .presentationDragIndicator(.visible)
                .interactiveDismissDisabled(false)
                .presentationCornerRadius(32)
                .presentationBackground(.regularMaterial)
                .preferredColorScheme(.dark)
                .environment(\.colorScheme, .dark)
        }
    }
    
    // MARK: - Helper Views
    
    private func getValidAvatarName(for index: Int, offset: Int) -> String {
        // Available avatars: 1-14, 16-20 (no 15)
        let validAvatars: [Int] = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 16, 17, 18, 19, 20]
        let avatarIndex = validAvatars[(index * 3 + offset) % validAvatars.count]
        return "avatar_\(avatarIndex).png"
    }
    
    @ViewBuilder
    private func floatingFace(imageName: String, index: Int, offset1: Double, offset2: Double, offset3: Double, offset4: Double) -> some View {
        ZStack {
            // Profile picture
            BundleImage(name: imageName)
                .scaledToFill()
                .frame(width: 44, height: 44)
                .clipShape(Circle())
            
            // 3D Heart overlay - positioned at bottom right of avatar
            if let heart3D = load3DHeartImage() {
                Image(uiImage: heart3D)
                    .resizable()
                    .renderingMode(.original)
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 36, height: 36)
                    .offset(x: 16, y: 16)
            }
        }
        .offset(
            x: sin(animationTime * offset1 + Double(index) * offset2) * 2.5,
            y: cos(animationTime * offset3 + Double(index) * offset4) * 2.0
        )
    }
    
    private func load3DHeartImage() -> UIImage? {
        let scale = Int(UIScreen.main.scale)
        let baseName = "3d-Hearts"
        
        // Try scaled versions first (@3x, @2x)
        if scale == 3, let path = Bundle.main.path(forResource: "\(baseName)@3x", ofType: "png") {
            return UIImage(contentsOfFile: path)
        }
        if scale >= 2, let path = Bundle.main.path(forResource: "\(baseName)@2x", ofType: "png") {
            return UIImage(contentsOfFile: path)
        }
        // Try @1x
        if let path = Bundle.main.path(forResource: baseName, ofType: "png") {
            return UIImage(contentsOfFile: path)
        }
        print("⚠️ Could not load 3D heart icon: \(baseName)")
        return nil
    }
    
    @ViewBuilder
    private func authorInfo(for reel: IGPost) -> some View {
        HStack {
            Button(action: {}) {
                ZStack {
                    // Story ring (40pts) - only if user has story
                    if reel.user.hasStory {
                        if let ringImage = loadRingImage(type: .normal) {
                            ringImage
                                .resizable()
                                .renderingMode(.original)
                                .frame(width: 40, height: 40)
                        }
                    }
                    
                    // Avatar (32pts)
                    if let avatarImage = reel.user.avatarImage {
                        BundleImage(name: avatarImage)
                            .scaledToFill()
                            .frame(width: 32, height: 32)
                            .clipShape(Circle())
                    } else {
                        Circle()
                            .fill(Color.gray)
                            .frame(width: 32, height: 32)
                    }
                }
                .frame(width: 32, height: 32)
            }
            .buttonStyle(PlainButtonStyle())
            
            HStack(spacing: 4) {
                Text(reel.user.username)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white)
                
                if reel.user.isVerified {
                    IGIcon.icon("verified", size: 12)
                        .foregroundStyle(.white)
                }
            }
            
            Button(action: {}) {
                Text("Follow")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(.white.opacity(1))
                    .padding(.horizontal, 12)
                    .padding(.vertical, 4)
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color.white.opacity(0.5), lineWidth: 1)
                    )
            }
            .buttonStyle(PlainButtonStyle())
            .padding(.leading, 8)
        }
    }
    
    // MARK: - Story Ring Helper
    private func loadRingImage(type: StoryRingType) -> Image? {
        let imageName = type == .live ? "ring-live" : "Post story ring"
        
        // Try to load from bundle
        if let path = Bundle.main.path(forResource: imageName, ofType: "png"),
           let uiImage = UIImage(contentsOfFile: path) {
            return Image(uiImage: uiImage)
        }
        
        return nil
    }
    
    enum StoryRingType {
        case normal
        case live
    }
}

// MARK: - Self-Contained Reel View

struct ReelView: View {
    let reel: IGPost
    let isActive: Bool
    let screenWidth: CGFloat
    @Binding var showComments: Bool
    @Binding var showShare: Bool
    @Binding var showMenu: Bool
    @State private var isLiked = false
    @State private var isFollowing = false
    
    var body: some View {
        ZStack(alignment: .top) {
            // Background video fills entire view
            ReelVideoPlayer(post: reel, isActive: isActive)
                .ignoresSafeArea(edges: .top)
            
            // Top gradient for nav visibility
            VStack(spacing: 0) {
                LinearGradient(
                    gradient: Gradient(stops: [
                        .init(color: Color.black.opacity(0.5), location: 0.0),
                        .init(color: Color.black.opacity(0.3), location: 0.4),
                        .init(color: Color.clear, location: 1.0)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 200)
                
                Spacer()
            }
            .allowsHitTesting(false)
            
            // Bottom gradient for meta info visibility
            VStack(spacing: 0) {
                Spacer()
                
                LinearGradient(
                    gradient: Gradient(stops: [
                        .init(color: Color.clear, location: 0.0),
                        .init(color: Color.black.opacity(0.3), location: 0.6),
                        .init(color: Color.black.opacity(0.6), location: 1.0)
                    ]),
                    startPoint: .top,
                    endPoint: .bottom
                )
                .frame(height: 300)
            }
            .allowsHitTesting(false)
            
            // All UI overlays - Use explicit screenWidth instead of GeometryReader
            let horizontalMargin: CGFloat = 12  // Equal margins on both sides for centered layout
            let ufiWidth: CGFloat = 44  // Vertical UFI lane width
            let gapBetween: CGFloat = 20
            let contentWidth = screenWidth - (horizontalMargin * 2) - ufiWidth - gapBetween
            
            VStack(spacing: 0) {
                Spacer()
                
                // Bottom content - Centered with equal margins
                HStack(alignment: .bottom, spacing: 0) {
                    Spacer()
                        .frame(width: horizontalMargin)
                    
                    // User info - takes calculated content width
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(alignment: .top, spacing: 10) {
                            // Avatar
                            Button(action: {}) {
                                ZStack {
                                    // Story ring (40pts) - only if user has story
                                    if reel.user.hasStory {
                                        if let ringImage = loadRingImage(type: .normal) {
                                            ringImage
                                                .resizable()
                                                .renderingMode(.original)
                                                .frame(width: 40, height: 40)
                                        }
                                    }
                                    
                                    // Avatar (32pts)
                                    if let avatarImage = reel.user.avatarImage {
                                        BundleImage(name: avatarImage)
                                            .scaledToFill()
                                            .frame(width: 32, height: 32)
                                            .clipShape(Circle())
                                    } else {
                                        Circle()
                                            .fill(Color.gray)
                                            .frame(width: 32, height: 32)
                                    }
                                }
                                .frame(width: 32, height: 32)
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            // Username and contextual info (stacked) - flows naturally
                            VStack(alignment: .leading, spacing: 2) {
                                HStack(spacing: 4) {
                                    Text(reel.user.username)
                                        .font(IGTypography.body1Bold)
                                        .foregroundStyle(.white)
                                        .lineLimit(1)
                                    
                                    if reel.user.isVerified {
                                        IGIcon.icon("verified", size: 12)
                                            .foregroundStyle(.white)
                                    }
                                }
                                
                                // Music attribution (contextual sub-line)
                                if let audioName = reel.audioName, let audioArtist = reel.audioArtist {
                                    HStack(spacing: 4) {
                                        IGIcon.icon("music-pano", size: 12)
                                            .foregroundStyle(.white.opacity(0.7))
                                        
                                        let marqueeWidth = contentWidth - 32 - 10 - 12 - 4  // avatar - spacing - icon - icon spacing
                                        
                                        MarqueeText(
                                            text: "\(audioArtist) · \(audioName)",
                                            maxWidth: max(100, marqueeWidth)
                                        )
                                    }
                                }
                            }
                            
                            // Follow button - flows naturally after content
                            Button(action: {
                                withAnimation(.easeInOut(duration: 0.2)) {
                                    isFollowing.toggle()
                                }
                            }) {
                                Text(isFollowing ? "Following" : "Follow")
                                    .font(IGTypography.body1Bold)
                                    .foregroundStyle(.white)
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 6)
                                    .background(
                                        RoundedRectangle(cornerRadius: 8)
                                            .stroke(Color.white, lineWidth: 1.5)
                                    )
                                    .fixedSize(horizontal: true, vertical: false)
                                    .animation(.easeInOut(duration: 0.2), value: isFollowing)
                            }
                            .buttonStyle(PlainButtonStyle())
                            .fixedSize()
                            .padding(.leading, 2)
                        }
                        
                        Text(reel.caption)
                            .font(.system(size: 14))
                            .foregroundStyle(.white)
                            .lineLimit(2)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: contentWidth, alignment: .leading)
                            .padding(.top, 8)
                    }
                    .frame(width: contentWidth, alignment: .leading)
                    .padding(.bottom, 4)
                    
                    Spacer()
                        .frame(width: gapBetween)
                    
                    // Side actions
                    VStack(spacing: 14) {
                        // Like
                        VStack(spacing: 3) {
                            Button(action: { 
                                withAnimation(.spring(response: 0.3)) {
                                    isLiked.toggle()
                                }
                            }) {
                                IGIcon.icon(IGIcon.reelsHeart, size: 44)
                                    .foregroundStyle(isLiked ? .red : .white)
                                    .scaleEffect(isLiked ? 1.2 : 1.0)
                                    .animation(.spring(response: 0.3), value: isLiked)
                                    .colorScheme(.dark)
                                    .frame(width: 44, height: 44)
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            Text(IGSize.abbreviateNumber(reel.likes))
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(.white)
                        }
                        
                        // Comment
                        VStack(spacing: 3) {
                            Button(action: { 
                                showComments = true
                            }) {
                                IGIcon.icon(IGIcon.reelsComment, size: 44)
                                    .foregroundStyle(.white)
                                    .colorScheme(.dark)
                                    .frame(width: 44, height: 44)
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            Text(IGSize.abbreviateNumber(reel.comments))
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(.white)
                        }
                        
                        // Repost/Reshare
                        VStack(spacing: 3) {
                            Button(action: {
                                // Repost action
                            }) {
                                IGIcon.icon(IGIcon.reelsReshare, size: 44)
                                    .foregroundStyle(.white)
                                    .colorScheme(.dark)
                                    .frame(width: 44, height: 44)
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            Text(IGSize.abbreviateNumber(reel.shares))
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(.white)
                        }
                        
                        // Share/Direct
                        VStack(spacing: 3) {
                            Button(action: {
                                showShare = true
                            }) {
                                IGIcon.icon(IGIcon.reelsDirect, size: 44)
                                    .foregroundStyle(.white)
                                    .colorScheme(.dark)
                                    .frame(width: 44, height: 44)
                            }
                            .buttonStyle(PlainButtonStyle())
                            
                            Text(IGSize.abbreviateNumber(reel.shares))
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(.white)
                        }
                        
                        // More
                        Button(action: {
                            showMenu = true
                        }) {
                            Image(systemName: "ellipsis")
                                .font(.system(size: 24, weight: .regular))
                                .foregroundStyle(.white)
                                .colorScheme(.dark)
                                .frame(width: 44, height: 44)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .padding(.top, 4)
                        .padding(.bottom, 2)
                        
                        // Album art
                        Button(action: {}) {
                            if let albumArt = reel.albumArt,
                               let uiImage = loadAlbumArtImage(albumArt) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .aspectRatio(contentMode: .fill)
                                    .frame(width: 28, height: 28)
                                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                                            .stroke(.white, lineWidth: 1.6)
                                    )
                            } else {
                                RoundedRectangle(cornerRadius: 6, style: .continuous)
                                    .fill(Color.green)
                                    .frame(width: 28, height: 28)
                                    .overlay(
                                        Image(systemName: "music.note")
                                            .font(.system(size: 12))
                                            .foregroundStyle(.white)
                                    )
                                    .overlay(
                                        RoundedRectangle(cornerRadius: 6, style: .continuous)
                                            .stroke(.white, lineWidth: 1.6)
                                    )
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                        .padding(.top, 8)
                    }
                    .frame(width: ufiWidth)
                    .padding(.bottom, 4)
                    
                    Spacer()
                        .frame(width: horizontalMargin)
                }
                .padding(.bottom, 18)
            }
            .frame(width: screenWidth)  // Force VStack to span full width for proper centering
        }
    }
    
    // MARK: - Story Ring Helper
    private func loadRingImage(type: StoryRingType) -> Image? {
        let imageName = type == .live ? "ring-live" : "Post story ring"
        
        // Try to load from bundle
        if let path = Bundle.main.path(forResource: imageName, ofType: "png"),
           let uiImage = UIImage(contentsOfFile: path) {
            return Image(uiImage: uiImage)
        }
        
        return nil
    }
    
    enum StoryRingType {
        case normal
        case live
    }
}

// MARK: - Video Player

struct ReelVideoPlayer: View {
    let post: IGPost
    let isActive: Bool
    @State private var player: AVPlayer?
    @State private var isPlayerReady = false
    @State private var currentTime: Double = 0
    @State private var duration: Double = 1
    @State private var isDragging: Bool = false
    @State private var timeObserver: Any?
    @State private var thumbnail: UIImage?
    
    var body: some View {
        ZStack {
            // Show thumbnail as background
            if let thumbnail = thumbnail {
                Image(uiImage: thumbnail)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .clipped()
            } else {
                // Background fallback
                Color.black
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            
            if let player = player, isPlayerReady {
                PlayerLayerView(player: player)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .onChange(of: isActive) { _, active in
                        if active {
                            player.isMuted = false
                            player.play()
                        } else {
                            player.pause()
                        }
                    }
                    .onAppear {
                        if isActive {
                            player.isMuted = false
                            player.play()
                        }
                    }
                    .onDisappear {
                        player.pause()
                    }
            } else {
                // Loading placeholder
                VStack {
                    Image(systemName: "video.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(.white.opacity(0.6))
                    
                    Text("Loading...")
                        .font(.caption)
                        .foregroundStyle(.white.opacity(0.8))
                        .padding(.top, 8)
                }
            }
            
            // Scrubber at the very bottom
            VStack(spacing: 0) {
                Spacer()
                
                VStack(spacing: 0) {
                    GeometryReader { geo in
                        let progress = duration > 0 ? currentTime / duration : 0
                        
                        ZStack(alignment: .bottomLeading) {
                            // Touch area (44pt for iOS guidelines, extends upward)
                            Rectangle()
                                .fill(Color.clear)
                                .frame(height: 44)
                                .contentShape(Rectangle())
                                .gesture(
                                    DragGesture(minimumDistance: 0)
                                        .onChanged { value in
                                            if !isDragging {
                                                // Haptic feedback on start
                                                UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                            }
                                            isDragging = true
                                            let newProgress = max(0, min(1, value.location.x / geo.size.width))
                                            let newTime = newProgress * duration
                                            currentTime = newTime
                                            player?.seek(to: CMTime(seconds: newTime, preferredTimescale: 600))
                                        }
                                        .onEnded { _ in
                                            // Haptic feedback on end
                                            UIImpactFeedbackGenerator(style: .light).impactOccurred()
                                            isDragging = false
                                        }
                                )
                            
                            // Progress bar background (at bottom, full width)
                            Rectangle()
                                .fill(Color.white.opacity(0.3))
                                .frame(width: geo.size.width, height: isDragging ? 4 : 2)
                                .frame(maxHeight: .infinity, alignment: .bottom)
                            
                            // Progress bar foreground (at bottom, grows from left)
                            Rectangle()
                                .fill(Color.white)
                                .frame(width: geo.size.width * progress, height: isDragging ? 4 : 2)
                                .frame(maxHeight: .infinity, alignment: .bottom)
                        }
                        .frame(height: 44, alignment: .bottom)
                    }
                    .frame(height: 44)
                }
            }
        }
        .onAppear {
            loadThumbnail()
            setupPlayer()
        }
        .onDisappear {
            if let observer = timeObserver {
                player?.removeTimeObserver(observer)
            }
            player?.pause()
        }
    }
    
    private func loadThumbnail() {
        guard let videoName = post.videoName else { return }
        
        let baseName = videoName.replacingOccurrences(of: ".mp4", with: "")
        guard let videoURL = Bundle.main.url(forResource: baseName, withExtension: "mp4") else {
            return
        }
        
        DispatchQueue.global(qos: .userInitiated).async {
            let asset = AVAsset(url: videoURL)
            let imageGenerator = AVAssetImageGenerator(asset: asset)
            imageGenerator.appliesPreferredTrackTransform = true
            imageGenerator.requestedTimeToleranceAfter = .zero
            imageGenerator.requestedTimeToleranceBefore = .zero
            
            do {
                let cgImage = try imageGenerator.copyCGImage(at: .zero, actualTime: nil)
                let uiImage = UIImage(cgImage: cgImage)
                
                DispatchQueue.main.async {
                    self.thumbnail = uiImage
                }
            } catch {
                // Silently fail
            }
        }
    }
    
    private func setupPlayer() {
        guard let videoName = post.videoName else {
            isPlayerReady = false
            return
        }
        
        // Configure audio session for exclusive playback (Instagram behavior)
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [])
            try AVAudioSession.sharedInstance().setActive(true)
        } catch {
            print("🎬 [Reels] Failed to set audio session: \(error)")
        }
        
        // Load video from bundle
        let baseName = videoName.replacingOccurrences(of: ".mp4", with: "")
        if let videoURL = Bundle.main.url(forResource: baseName, withExtension: "mp4") {
            let asset = AVAsset(url: videoURL)
            let playerItem = AVPlayerItem(asset: asset)
            player = AVPlayer(playerItem: playerItem)
            
            // Mute initially
            player?.isMuted = false
            
            // Configure player for smooth playback
            player?.automaticallyWaitsToMinimizeStalling = false  // Play immediately
            player?.preventsDisplaySleepDuringVideoPlayback = true
            
            // Minimal buffering for immediate playback
            playerItem.preferredForwardBufferDuration = 0.5  // Minimal buffer for fast start
            
            // Set up looping
            NotificationCenter.default.addObserver(
                forName: .AVPlayerItemDidPlayToEndTime,
                object: player?.currentItem,
                queue: .main
            ) { _ in
                player?.seek(to: .zero)
                player?.isMuted = false
                player?.play()
            }
            
            // Get duration
            if let item = player?.currentItem {
                Task {
                    do {
                        let loadedDuration = try await item.asset.load(.duration)
                        await MainActor.run {
                            duration = loadedDuration.seconds
                        }
                    } catch {
                        // Fallback to 0 if loading fails
                        await MainActor.run {
                            duration = 0
                        }
                    }
                }
            }
            
            // Add time observer for scrubber
            let interval = CMTime(seconds: 0.1, preferredTimescale: 600)
            timeObserver = player?.addPeriodicTimeObserver(forInterval: interval, queue: .main) { time in
                if !isDragging {
                    currentTime = time.seconds
                }
            }
            
            isPlayerReady = true
        } else {
            print("🎬 [Reels] Video file not found: \(videoName)")
            isPlayerReady = false
        }
    }
}

// MARK: - PlayerLayerView (aspect fill)

struct PlayerLayerView: UIViewRepresentable {
    let player: AVPlayer?
    
    func makeUIView(context: Context) -> VideoPlayerUIView {
        return VideoPlayerUIView(player: player)
    }
    
    func updateUIView(_ uiView: VideoPlayerUIView, context: Context) {
        uiView.player = player
    }
}

class VideoPlayerUIView: UIView {
    var player: AVPlayer? {
        didSet {
            playerLayer.player = player
        }
    }
    
    private var playerLayer: AVPlayerLayer {
        return layer as! AVPlayerLayer
    }
    
    override class var layerClass: AnyClass {
        return AVPlayerLayer.self
    }
    
    init(player: AVPlayer?) {
        self.player = player
        super.init(frame: .zero)
        
        playerLayer.player = player
        playerLayer.videoGravity = .resizeAspectFill
        playerLayer.backgroundColor = UIColor.clear.cgColor
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}

// MARK: - Menu Sheet

struct MenuSheetView: View {
    var body: some View {
        VStack(spacing: 0) {
            // Action buttons at top
            HStack(spacing: 10) {
                MenuActionButton(icon: "save-icon", title: "Save")
                MenuActionButton(icon: "remix-icon", title: "Remix")
                MenuActionButton(icon: "remix-sequential-icon", title: "Sequence")
            }
            .padding(.horizontal, 16)
            .padding(.top, 40)
            .padding(.bottom, 32)
            
            // Menu options list
            VStack(spacing: 12) {
                // First row
                MenuOptionRow(icon: "cc-icon", title: "Closed captions")
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray5))
                    )
                
                // Second group
                VStack(spacing: 0) {
                    MenuOptionRow(icon: "eye-icon", title: "Interested")
                    
                    Divider()
                        .background(Color(.systemGray6))
                        .frame(height: 1)
                    
                    MenuOptionRow(icon: "eye-off-icon", title: "Not interested")
                    
                    Divider()
                        .background(Color(.systemGray6))
                        .frame(height: 1)
                    
                    MenuOptionRow(icon: "report-icon", title: "Report", isDestructive: true)
                }
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color(.systemGray5))
                )
                
                // Third row
                MenuOptionRow(icon: "sliders-icon", title: "Manage content preferences")
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(Color(.systemGray5))
                    )
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 44)
        }
        .background(Color(.systemBackground))
    }
}

struct MenuActionButton: View {
    let icon: String
    let title: String
    
    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12)
                .fill(Color(.systemGray5))
                .frame(height: 74)
            
            VStack(spacing: 8) {
                if let iconImage = UIImage(named: icon) {
                    Image(uiImage: iconImage)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 24, height: 24)
                        .foregroundColor(.primary)
                } else {
                    Image(systemName: "square.and.arrow.up")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 24, height: 24)
                        .foregroundColor(.primary)
                }
                
                Text(title)
                    .font(.system(size: 12, weight: .medium))
                    .foregroundColor(.primary)
            }
        }
        .frame(maxWidth: .infinity)
    }
}

struct MenuOptionRow: View {
    let icon: String
    let title: String
    let isDestructive: Bool
    
    init(icon: String, title: String, isDestructive: Bool = false) {
        self.icon = icon
        self.title = title
        self.isDestructive = isDestructive
    }
    
    var body: some View {
        Button(action: {}) {
            HStack(spacing: 16) {
                if let iconImage = UIImage(named: icon) {
                    Image(uiImage: iconImage)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 24, height: 24)
                        .foregroundColor(isDestructive ? .red : .primary)
                } else {
                    Image(systemName: "square")
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .frame(width: 24, height: 24)
                        .foregroundColor(isDestructive ? .red : .primary)
                }
                
                Text(title)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundColor(isDestructive ? .red : .primary)
                
                Spacer()
            }
            .padding(.vertical, 16)
            .padding(.horizontal, 16)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - ViewModels

@MainActor
class ReelsViewModel: ObservableObject {
    @Published var scrollPosition: Int? = 0
    @Published var isTabActive = true
    @Published var reels: [IGPost] = []
    @Published var shareContacts: [IGShareContact] = []
    @Published var shareActions: [IGShareAction] = []
    
    // Store comments for each reel
    private var reelComments: [Int: [IGComment]] = [:]
    
    // Batch loading state
    @Published var loadedReelsCount: Int = 5  // Start with only 5 reels
    private var isLoadingMore = false
    private let reelsPerBatch = 5
    
    init() {
        loadInitialReels()
        loadShareData()
    }
    
    private func loadInitialReels() {
        // Load only the first batch initially
        reels = Array(IGMock.reelPosts.prefix(loadedReelsCount))
    }
    
    func loadMoreReelsIfNeeded(currentIndex: Int) {
        // Load more when user is 1 reel away from the end
        guard currentIndex >= reels.count - 1,
              loadedReelsCount < IGMock.reelPosts.count,
              !isLoadingMore else { return }
        
        isLoadingMore = true
        
        // Load immediately for smooth experience
        let newCount = min(self.loadedReelsCount + self.reelsPerBatch, IGMock.reelPosts.count)
        self.loadedReelsCount = newCount
        self.reels = Array(IGMock.reelPosts.prefix(newCount))
        self.isLoadingMore = false
    }
    
    private func loadShareData() {
        // Load share contacts from our avatars
        shareContacts = IGMock.users.prefix(12).map { user in
            IGShareContact(name: user.username, profileImageUrl: user.avatarImage ?? "avatar_1.png")
        }
        
        shareActions = [
            IGShareAction(title: "Add story", iconName: "new-story-pano"),
            IGShareAction(title: "Share", iconName: "Share"),
            IGShareAction(title: "Copy link", iconName: "link"),
            IGShareAction(title: "WhatsApp", iconName: "whats-app"),
            IGShareAction(title: "QR code", iconName: "qr-code"),
            IGShareAction(title: "More", iconName: "ellipsis")
        ]
    }
    
    func getCommentsForReel(index: Int) -> [IGComment] {
        if let existingComments = reelComments[index] {
            return existingComments
        } else {
            let newComments = generateCommentsForReel(index: index)
            reelComments[index] = newComments
            return newComments
        }
    }
    
    private func generateCommentsForReel(index: Int) -> [IGComment] {
        let commentTexts = [
            "Wow!", "Love it!", "So cool!", "Amazing!", "Hilarious!", "Nice!", "Awesome!", "So good!", "Epic!", "Perfect!",
            "Can't stop watching 😍", "This made my day!", "So creative, keep it up!", "I needed this laugh today 😂",
            "How did you come up with this idea?", "The editing is on point!", "This deserves way more views!",
            "I'm definitely sharing this with my friends.", "You always post the best content!", "This is so relatable!"
        ]
        
        let timeAgoOptions = ["2h", "5h", "1d", "2d", "3d", "1w", "2w", "3w"]
        let commentCount = Int.random(in: 4...8)
        
        var comments: [IGComment] = []
        for i in 0..<commentCount {
            let user = IGMock.users[(index * 3 + i) % IGMock.users.count]
            let text = commentTexts[(index * 5 + i) % commentTexts.count]
            let timeAgo = timeAgoOptions[i % timeAgoOptions.count]
            let likes = String(Int.random(in: 12...999))
            let hasReplies = i < 2 // First 2 comments have replies
            let replyCount = hasReplies ? Int.random(in: 1...4) : 0
            
            var replies: [IGComment] = []
            if hasReplies {
                for j in 0..<replyCount {
                    let replyUser = IGMock.users[(index * 7 + i * 3 + j) % IGMock.users.count]
                    let replyText = commentTexts[(index * 11 + i * 5 + j) % commentTexts.count]
                    let replyTimeAgo = timeAgoOptions[(j + 1) % timeAgoOptions.count]
                    let replyLikes = String(Int.random(in: 5...500))
                    
                    replies.append(IGComment(
                        username: replyUser.username,
                        profileImageUrl: replyUser.avatarImage ?? "avatar_1.png",
                        text: replyText,
                        timeAgo: replyTimeAgo,
                        likes: replyLikes
                    ))
                }
            }
            
            comments.append(IGComment(
                username: user.username,
                profileImageUrl: user.avatarImage ?? "avatar_1.png",
                text: text,
                timeAgo: timeAgo,
                likes: likes,
                replies: replies,
                hasReplies: hasReplies,
                replyCount: replyCount
            ))
        }
        
        return comments
    }
    
    func onAppear() {
        isTabActive = true
    }
    
    func onDisappear() {
        isTabActive = false
    }
}

@MainActor
class FriendsReelsViewModel: ObservableObject {
    @Published var scrollPosition: Int? = 0
    @Published var isTabActive = false
    @Published var reels: [IGPost] = []
    
    init() {
        loadInitialReels()
    }
    
    private func loadInitialReels() {
        // Use a smaller subset of reels for friends feed
        reels = Array(IGMock.reelPosts.suffix(5))
    }
    
    func onAppear() {
        isTabActive = true
    }
    
    func onDisappear() {
        isTabActive = false
    }
}

// MARK: - Album art loader

private func loadAlbumArtImage(_ filename: String) -> UIImage? {
    // Try loading with full path first (for files with extensions in the name)
    if let p = Bundle.main.path(forResource: filename, ofType: nil, inDirectory: "Resources/AlbumArt") {
        return UIImage(contentsOfFile: p)
    }
    
    // Extract the base name without extension
    let base = filename
        .replacingOccurrences(of: ".jpg", with: "")
        .replacingOccurrences(of: ".jpeg", with: "")
        .replacingOccurrences(of: ".png", with: "")
        .replacingOccurrences(of: ".webp", with: "")
        .replacingOccurrences(of: ".avif", with: "")
    
    // Try different extensions
    let extensions = ["png", "jpg", "jpeg", "webp", "avif"]
    for ext in extensions {
        if let p = Bundle.main.path(forResource: base, ofType: ext, inDirectory: "Resources/AlbumArt") {
            return UIImage(contentsOfFile: p)
        }
    }
    
    // Try without subdirectory (in case bundle structure is different)
    for ext in extensions {
        if let p = Bundle.main.path(forResource: base, ofType: ext) {
            return UIImage(contentsOfFile: p)
        }
    }
    
    // Debug: Print what we're looking for
    print("⚠️ Could not load album art: \(filename)")
    return nil
}

// MARK: - Marquee Text Component

struct MarqueeText: View {
    let text: String
    let maxWidth: CGFloat
    
    @State private var textWidth: CGFloat = 0
    @State private var offset: CGFloat = 0
    
    var body: some View {
        let needsMarquee = textWidth > maxWidth * 0.8
        
        Group {
            if needsMarquee {
                // Marquee with rotation and fade
                ZStack {
                    HStack(spacing: 20) {
                        Text(text)
                            .font(IGTypography.body2)
                            .foregroundStyle(.white.opacity(0.7))
                            .lineLimit(1)
                            .fixedSize()
                        
                        Text(text)
                            .font(IGTypography.body2)
                            .foregroundStyle(.white.opacity(0.7))
                            .lineLimit(1)
                            .fixedSize()
                    }
                    .offset(x: offset)
                    .onAppear {
                        withAnimation(
                            Animation.linear(duration: Double(textWidth) / 30)
                                .repeatForever(autoreverses: false)
                        ) {
                            offset = -(textWidth + 20)
                        }
                    }
                }
                .frame(width: maxWidth, alignment: .leading)
                .clipped()
                .mask(
                    LinearGradient(
                        stops: [
                            .init(color: .clear, location: 0.0),
                            .init(color: .white, location: 0.05),
                            .init(color: .white, location: 0.95),
                            .init(color: .clear, location: 1.0)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
            } else {
                // Normal text, no marquee
                Text(text)
                    .font(IGTypography.body2)
                    .foregroundStyle(.white.opacity(0.7))
                    .lineLimit(1)
                    .fixedSize()
            }
        }
        .background(
            Text(text)
                .font(IGTypography.body2)
                .fixedSize()
                .hidden()
                .background(GeometryReader { geo in
                    Color.clear.onAppear {
                        textWidth = geo.size.width
                    }
                })
        )
    }
}
