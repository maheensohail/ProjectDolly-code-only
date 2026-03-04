//
//  VideoPlayerView.swift
//  Project Dolly
//
//  Feed Video Player Components
//  Viewport-aware video playback for in-feed videos
//

import SwiftUI
import Combine
import AVKit
import AVFoundation

// MARK: - Feed Video View

/// Feed Video View (9:16 Reels in feed)
/// Supports viewport detection, lazy loading, and thumbnail-first display
struct FeedVideoView: View {
    let videoName: String
    @Binding var isMuted: Bool
    @StateObject private var viewModel = FeedVideoViewModel()
    @State private var isInViewport = false
    @State private var lastCheckTime: Date = .distantPast
    @State private var thumbnail: UIImage?
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Show thumbnail as placeholder
                if let thumbnail = thumbnail {
                    Image(uiImage: thumbnail)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .clipped()
                } else {
                    Color.black.opacity(0.1)
                }
                
                // Video player - only render if in viewport and playing
                if isInViewport, let player = viewModel.player, viewModel.isPlaying {
                    FeedPlayerView(player: player)
                        .transition(.opacity)
                }
            }
            .onAppear {
                loadThumbnail()
                checkViewportVisibility(geometry: geometry)
            }
            .onChange(of: geometry.frame(in: .global).minY) {
                let now = Date()
                guard now.timeIntervalSince(lastCheckTime) > 0.05 else { return }
                lastCheckTime = now
                checkViewportVisibility(geometry: geometry)
            }
            .onDisappear {
                isInViewport = false
                viewModel.stop()
            }
        }
        .animation(.none, value: viewModel.player)
        .onChange(of: isMuted) { _, newValue in
            viewModel.setMuted(newValue)
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
            isInViewport = false
            viewModel.stop()
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            if isInViewport {
                viewModel.loadVideo(named: videoName)
                viewModel.setMuted(isMuted)
            }
        }
    }
    
    private func checkViewportVisibility(geometry: GeometryProxy) {
        let frame = geometry.frame(in: .global)
        let screenHeight = UIScreen.main.bounds.height
        
        let visibleHeight = min(frame.maxY, screenHeight) - max(frame.minY, 0)
        let videoHeight = frame.height
        let visibilityRatio = visibleHeight / videoHeight
        
        let shouldBeVisible = visibilityRatio > 0.5
        
        if shouldBeVisible && !isInViewport {
            isInViewport = true
            viewModel.loadVideo(named: videoName)
            viewModel.setMuted(isMuted)
        } else if !shouldBeVisible && isInViewport {
            isInViewport = false
            viewModel.stop()
        }
    }
    
    private func loadThumbnail() {
        let fileName = (videoName as NSString).deletingPathExtension
        let fileExtension = (videoName as NSString).pathExtension
        
        guard let videoURL = Bundle.main.url(forResource: fileName, withExtension: fileExtension.isEmpty ? "mp4" : fileExtension) else {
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
}

// MARK: - Video View Model

/// Video View Model for Feed Videos
/// Handles player lifecycle, looping, and viewport-based playback
class FeedVideoViewModel: ObservableObject {
    @Published var player: AVPlayer?
    @Published var isPlaying: Bool = false
    private var loopObserver: NSObjectProtocol?
    private var statusObserver: NSKeyValueObservation?
    
    func loadVideo(named videoName: String) {
        let fileName = (videoName as NSString).deletingPathExtension
        let fileExtension = (videoName as NSString).pathExtension
        
        var url: URL?
        
        if !fileExtension.isEmpty {
            url = Bundle.main.url(forResource: fileName, withExtension: fileExtension)
        }
        
        if url == nil {
            url = Bundle.main.url(forResource: videoName, withExtension: nil)
        }
        
        if url == nil && !fileExtension.isEmpty {
            url = Bundle.main.url(forResource: fileName, withExtension: fileExtension, subdirectory: "Resources/Videos")
        }
        
        if url == nil {
            url = Bundle.main.url(forResource: videoName, withExtension: nil, subdirectory: "Resources/Videos")
        }
        
        guard let videoURL = url else {
            return
        }
        
        setupPlayer(with: videoURL)
    }
    
    private func setupPlayer(with url: URL) {
        let asset = AVAsset(url: url)
        let playerItem = AVPlayerItem(asset: asset)
        
        playerItem.preferredForwardBufferDuration = 0.5
        
        player = AVPlayer(playerItem: playerItem)
        player?.isMuted = true
        player?.automaticallyWaitsToMinimizeStalling = false
        
        statusObserver = playerItem.observe(\.status, options: [.new]) { [weak self] item, _ in
            if item.status == .readyToPlay, self?.isPlaying == false {
                self?.play()
            }
        }
        
        loopObserver = NotificationCenter.default.addObserver(
            forName: .AVPlayerItemDidPlayToEndTime,
            object: player?.currentItem,
            queue: .main
        ) { [weak self] _ in
            self?.player?.seek(to: .zero)
            self?.player?.play()
        }
    }
    
    func play() {
        player?.play()
        isPlaying = true
    }
    
    func pause() {
        player?.pause()
        isPlaying = false
    }
    
    func setMuted(_ muted: Bool) {
        player?.isMuted = muted
    }
    
    func stop() {
        isPlaying = false
        player?.pause()
        statusObserver?.invalidate()
        statusObserver = nil
        if let observer = loopObserver {
            NotificationCenter.default.removeObserver(observer)
            loopObserver = nil
        }
        player?.replaceCurrentItem(with: nil)
        player = nil
    }
    
    deinit {
        stop()
    }
}

// MARK: - Player View

struct FeedPlayerView: UIViewRepresentable {
    let player: AVPlayer
    
    func makeUIView(context: Context) -> PlayerView {
        let view = PlayerView()
        view.backgroundColor = .clear
        
        let playerLayer = AVPlayerLayer(player: player)
        playerLayer.videoGravity = .resizeAspectFill
        view.layer.addSublayer(playerLayer)
        view.playerLayer = playerLayer
        
        return view
    }
    
    func updateUIView(_ uiView: PlayerView, context: Context) {
        if let playerLayer = uiView.playerLayer {
            playerLayer.frame = uiView.bounds
        }
    }
    
    class PlayerView: UIView {
        var playerLayer: AVPlayerLayer?
        
        override func layoutSubviews() {
            super.layoutSubviews()
            playerLayer?.frame = bounds
        }
    }
}

