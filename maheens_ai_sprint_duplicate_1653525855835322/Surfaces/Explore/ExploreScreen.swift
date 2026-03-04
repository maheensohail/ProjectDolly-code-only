//
//  ExploreScreen.swift
//  Project Dolly
//
//  Explore/Search with discovery grid.
//

import SwiftUI
import AVFoundation
import AVKit

struct ExploreScreen: View {
    @EnvironmentObject var app: IGAppState
    @State private var searchText: String = ""
    @State private var scrollOffset: CGFloat = 0
    @State private var lastScrollOffset: CGFloat = 0
    @State private var headerOffset: CGFloat = 0
    
    // Determine content type for Explore grid (mostly reels, some carousels)
    private func determineContentType(index: Int) -> ExploreContentType {
        let hash = index % 10
        // ~20% carousels, ~80% reels
        if hash == 2 || hash == 7 {
            return .carousel
        } else {
            return .reels
        }
    }
    
    var body: some View {
        ZStack(alignment: .top) {
            // Main content with scroll tracking
            ScrollViewWithOffsetTracking(scrollOffset: $scrollOffset, scrollToTopTrigger: app.exploreScrollToTopTrigger) {
                ScrollViewReader { proxy in
                    VStack(spacing: 0) {
                        // Anchor for scroll-to-top
                        Color.clear
                            .frame(height: 0)
                            .id("explore_top")
                        
                        // Top padding for search bar: 118pt
                        Color.clear
                            .frame(height: 118)
                
                        LazyVGrid(
                            columns: [
                                GridItem(.flexible(), spacing: 1),
                                GridItem(.flexible(), spacing: 1),
                                GridItem(.flexible(), spacing: 1)
                            ],
                            spacing: 1
                        ) {
                            ForEach(IGMock.explorePosts.indices, id: \.self) { idx in
                                let post = IGMock.explorePosts[idx]
                                let contentType = determineContentType(index: idx)
                                
                                GeometryReader { geo in
                                    if let videoName = post.videoName {
                                        VideoThumbnail(videoName: videoName)
                                            .frame(width: geo.size.width, height: geo.size.height)
                                            .clipped()
                                            .overlay(alignment: .topTrailing) {
                                                // Content type icon overlay
                                                if contentType == .reels {
                                                    IGIcon.icon("reels-new-1", size: 16)
                                                        .foregroundStyle(.white.opacity(0.9))
                                                        .padding(10)
                                                } else if contentType == .carousel {
                                                    IGIcon.icon("carousel-filled", size: 16)
                                                        .foregroundStyle(.white.opacity(0.9))
                                                        .padding(10)
                                                }
                                            }
                                    } else {
                                        Color.black
                                            .frame(width: geo.size.width, height: geo.size.height)
                                    }
                                }
                                .aspectRatio(3/4, contentMode: .fit)
                                .contentShape(Rectangle())
                                .onTapGesture {
                                    print("Tapped explore video")
                                }
                            }
                        }
                    }
                    .onChange(of: app.exploreScrollToTopTrigger) { _, _ in
                        withAnimation(.easeInOut(duration: IGAnimation.fastOut)) {
                            proxy.scrollTo("explore_top", anchor: .top)
                        }
                    }
                }
            }
            .background(IGColor.background)
            .ignoresSafeArea(edges: .top)
            .onChange(of: scrollOffset) { _, value in
                let delta = value - lastScrollOffset
                
                // Near top - always show
                if value <= 10 {
                    if headerOffset != 0 {
                        withAnimation(.easeOut(duration: 0.25)) {
                            headerOffset = 0
                        }
                    }
                }
                // Scrolling down (delta > 0) - gradually hide
                else if delta > 0 {
                    let newOffset = headerOffset - delta
                    let clampedOffset = max(-116, newOffset)
                    
                    if abs(clampedOffset - headerOffset) > 0.1 {
                        headerOffset = clampedOffset
                    }
                }
                // Scrolling up (delta < 0) - gradually show
                else if delta < 0 {
                    let newOffset = headerOffset - delta
                    let clampedOffset = min(0, newOffset)
                    
                    if abs(clampedOffset - headerOffset) > 0.1 {
                        headerOffset = clampedOffset
                    }
                }
                
                lastScrollOffset = value
            }
            
            // Custom header overlay - Search bar
            ZStack(alignment: .bottom) {
                IGColor.background
                
                // Search bar with Meta AI
                HStack(spacing: 8) {
                    // Meta AI icon from assets (original colors)
                    if let url = Bundle.main.url(forResource: "Meta AI@3x", withExtension: "png") ?? 
                                 Bundle.main.url(forResource: "Meta AI@2x", withExtension: "png") ?? 
                                 Bundle.main.url(forResource: "Meta AI", withExtension: "png"),
                       let uiImage = UIImage(contentsOfFile: url.path) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .renderingMode(.original)
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 20, height: 20)
                    } else {
                        // Fallback gradient if asset not found
                        ZStack {
                            Circle()
                                .fill(
                                    LinearGradient(
                                        colors: [Color(hex: "00D9FF"), Color(hex: "A033FF"), Color(hex: "FF5C00")],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 20, height: 20)
                            
                            Circle()
                                .fill(IGColor.background)
                                .frame(width: 16, height: 16)
                        }
                    }
                    
                    TextField("Ask Meta AI or Search", text: $searchText)
                        .font(IGTypography.label)
                        .foregroundStyle(IGColor.textPrimary)
                }
                .padding(.horizontal, 12)
                .frame(height: 44)
                .background(Color(hex: "F3F5F7"))
                .cornerRadius(22)
                .padding(.horizontal, 16)
                .padding(.bottom, 8)
            }
            .frame(height: 116)
            .offset(y: headerOffset)
        }
        .ignoresSafeArea(edges: .top)
    }
}

// MARK: - Video Thumbnail (Thumbnail Only - No Auto-Play)
/// Displays static thumbnail from video's first frame
/// Instagram behavior: Shows thumbnail only, video plays after tap in full-screen
struct VideoThumbnail: View {
    let videoName: String
    @State private var thumbnail: UIImage?
    
    var body: some View {
        ZStack {
            // Background
            Color.black
            
            // Thumbnail image
            if let thumbnail = thumbnail {
                Image(uiImage: thumbnail)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } else {
                // Loading indicator while thumbnail generates
                ProgressView()
                    .tint(.white)
            }
        }
        .onAppear {
            generateThumbnail()
        }
    }
    
    private func generateThumbnail() {
        DispatchQueue.global(qos: .userInitiated).async {
            let baseName = videoName.replacingOccurrences(of: ".mp4", with: "")
            guard let videoURL = Bundle.main.url(forResource: baseName, withExtension: "mp4") else {
                return
            }
            
            let asset = AVAsset(url: videoURL)
            let imageGenerator = AVAssetImageGenerator(asset: asset)
            imageGenerator.appliesPreferredTrackTransform = true
            imageGenerator.maximumSize = CGSize(width: 400, height: 533)
            
            do {
                // Generate thumbnail from 0.5 second mark for better frame
                let time = CMTime(seconds: 0.5, preferredTimescale: 600)
                let cgImage = try imageGenerator.copyCGImage(at: time, actualTime: nil)
                let image = UIImage(cgImage: cgImage)
                
                DispatchQueue.main.async {
                    self.thumbnail = image
                }
            } catch {
                print("❌ Explore: Failed to generate thumbnail for \(videoName): \(error)")
            }
        }
    }
}

// MARK: - Explore Content Type

enum ExploreContentType {
    case reels
    case carousel
}
