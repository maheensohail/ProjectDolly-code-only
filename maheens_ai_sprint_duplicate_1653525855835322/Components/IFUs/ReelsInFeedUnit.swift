//
//  ReelsInFeedUnit.swift
//  Project Dolly
//
//  Reels In Feed Unit (RIFU) - In-Feed Unit
//  Horizontal scrolling video cards promoting Reels content
//

import SwiftUI
import Combine
import AVFoundation

// MARK: - Reels In Feed Unit (RIFU)

/// Reels In Feed Unit
/// Horizontal scrolling video cards promoting Reels content
/// Shows 2 full cards + peek of 3rd card
/// Cards: 9:16 aspect ratio, thumbnail-first, 4-second loop
struct ReelsInFeedUnit: View {
    let reels: [IGPost]
    
    var visibleReels: [IGPost] {
        Array(reels.prefix(6))
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack(alignment: .center) {
                Text("Suggested Reels")
                    .font(IGTypography.body1Bold)
                    .foregroundStyle(IGColor.textPrimary)
                
                Spacer()
                
                Button {
                    // Navigate to Reels tab
                } label: {
                    Text("See all")
                        .font(IGTypography.body1Bold)
                        .foregroundStyle(IGColor.accentPrimary)
                }
            }
            .padding(.horizontal, IGSpacing.medium)  // 16pt Instagram standard
            .padding(.bottom, 16)
            
            // Horizontal scrolling cards
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    // Leading spacer
                    Color.clear.frame(width: IGSpacing.medium - 12)  // 4pt to align with feed edge
                    
                    ForEach(visibleReels) { reel in
                        ReelInFeedCard(reel: reel)
                    }
                    
                    // Trailing spacer
                    Color.clear.frame(width: IGSpacing.medium - 12)  // 4pt to align with feed edge
                }
            }
        }
        .padding(.top, IGSpacing.medium)
        .padding(.bottom, IGSpacing.medium + 12)
    }
}

// MARK: - Reel In Feed Card

/// Individual reel card within RIFU
/// Lifecycle:
/// 1. Show thumbnail immediately (generated from first frame)
/// 2. Load video player async
/// 3. Crossfade to video when ready
/// 4. Loop video every 4 seconds
/// 5. Cleanup on disappear
struct ReelInFeedCard: View {
    let reel: IGPost
    @StateObject private var viewModel = ReelInFeedViewModel()
    
    // Calculate card dimensions (9:16 aspect ratio)
    private var cardWidth: CGFloat {
        let screenWidth = UIScreen.main.bounds.width
        let peekAmount: CGFloat = 10
        let cardSpacing: CGFloat = 12
        let horizontalPadding: CGFloat = IGSpacing.medium * 2  // 32pt total (16pt each side)
        
        // 2 full cards + 10pt peek of 3rd card
        let availableWidth = screenWidth - horizontalPadding - (cardSpacing * 2) - peekAmount
        return availableWidth / 2
    }
    
    private var cardHeight: CGFloat {
        return cardWidth * 16/9  // 9:16 aspect ratio
    }
    
    var body: some View {
        ZStack {
            // Background
            Color(hex: "F3F5F7")
                .frame(width: cardWidth, height: cardHeight)
            
            // Thumbnail (shows immediately)
            if let thumbnail = viewModel.thumbnail {
                Image(uiImage: thumbnail)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: cardWidth, height: cardHeight)
                    .clipped()
            }
            
            // Video player (crossfades in when ready)
            if let player = viewModel.player {
                InFeedVideoPlayer(player: player)
                    .frame(width: cardWidth, height: cardHeight)
                    .clipped()
                    .transition(.opacity)
            }
        }
        .frame(width: cardWidth, height: cardHeight)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(IGColor.mediaDivider, lineWidth: 1)
        )
        .onAppear {
            viewModel.loadVideo(named: reel.videoName ?? "")
        }
        .onDisappear {
            viewModel.cleanup()
        }
    }
}

// MARK: - Reel In Feed Video Player

/// Video player view model for RIFU cards
/// Handles:
/// - Thumbnail generation (instant display)
/// - Video loading (async, deferred)
/// - Player setup with AVPlayerLooper
/// - 4-second loop duration
/// - Cleanup on view disappear
class ReelInFeedViewModel: ObservableObject {
    @Published var player: AVPlayer?
    @Published var thumbnail: UIImage?
    private var looper: AVPlayerLooper?
    private var playerLayer: AVPlayerLayer?
    
    func loadVideo(named videoName: String) {
        guard !videoName.isEmpty else { return }
        
        var videoURL: URL?
        
        let nameWithoutExt = videoName
            .replacingOccurrences(of: ".mp4", with: "")
            .replacingOccurrences(of: ".mov", with: "")
        
        let attempts: [(String, String?)] = [
            (videoName, nil),
            (nameWithoutExt, "mp4"),
            (nameWithoutExt, "mov"),
        ]
        
        for (name, ext) in attempts {
            if let ext = ext {
                if let url = Bundle.main.url(forResource: name, withExtension: ext) {
                    videoURL = url
                    break
                }
            } else {
                if let url = Bundle.main.url(forResource: name, withExtension: nil) {
                    videoURL = url
                    break
                }
            }
        }
        
        guard let url = videoURL else { return }
        
        // Generate thumbnail first for instant display
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let asset = AVAsset(url: url)
            let imageGenerator = AVAssetImageGenerator(asset: asset)
            imageGenerator.appliesPreferredTrackTransform = true
            imageGenerator.maximumSize = CGSize(width: 400, height: 600)
            
            if let cgImage = try? imageGenerator.copyCGImage(at: .zero, actualTime: nil) {
                let thumbnail = UIImage(cgImage: cgImage)
                DispatchQueue.main.async {
                    self?.thumbnail = thumbnail
                }
            }
            
            // Set up player with slight delay to prioritize thumbnails
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) { [weak self] in
                guard let self = self else { return }
                
                let playerItem = AVPlayerItem(asset: asset)
                let queuePlayer = AVQueuePlayer(playerItem: playerItem)
                
                // Loop every 4 seconds
                self.looper = AVPlayerLooper(player: queuePlayer, templateItem: playerItem, timeRange: CMTimeRange(start: .zero, duration: CMTime(seconds: 4.0, preferredTimescale: 600)))
                
                queuePlayer.isMuted = true
                queuePlayer.play()
                
                self.player = queuePlayer
            }
        }
    }
    
    func cleanup() {
        player?.pause()
        player = nil
        looper = nil
        thumbnail = nil
    }
}

// MARK: - In-Feed Video Player View

/// UIViewRepresentable wrapper for AVPlayerLayer
/// Ensures proper video aspect fill and frame management
struct InFeedVideoPlayer: UIViewRepresentable {
    let player: AVPlayer
    
    func makeUIView(context: Context) -> PlayerView {
        let view = PlayerView()
        view.player = player
        view.playerLayer.videoGravity = .resizeAspectFill
        return view
    }
    
    func updateUIView(_ uiView: PlayerView, context: Context) {
        uiView.player = player
    }
    
    // Custom UIView that properly manages AVPlayerLayer
    class PlayerView: UIView {
        var player: AVPlayer? {
            get { playerLayer.player }
            set { playerLayer.player = newValue }
        }
        
        override class var layerClass: AnyClass {
            return AVPlayerLayer.self
        }
        
        var playerLayer: AVPlayerLayer {
            return layer as! AVPlayerLayer
        }
        
        override func layoutSubviews() {
            super.layoutSubviews()
            playerLayer.frame = bounds
        }
    }
}

