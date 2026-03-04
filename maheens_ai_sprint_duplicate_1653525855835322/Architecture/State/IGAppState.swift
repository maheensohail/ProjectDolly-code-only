//
//  IGAppState.swift
//  Project Dolly
//

import SwiftUI
import Combine
import UIKit

enum IGTab: Int, CaseIterable {
    case home = 0
    case reels = 1
    case direct = 2
    case explore = 3
    case profile = 4

    var title: String {
        switch self {
        case .home: return "Home"
        case .reels: return "Reels"
        case .direct: return "Direct"
        case .explore: return "Explore"
        case .profile: return "Profile"
        }
    }
}

final class IGAppState: ObservableObject {
    @Published var selectedTab: IGTab = .home
    @Published var feedScrollToTopTrigger: Int = 0
    @Published var reelsScrollToTopTrigger: Int = 0
    @Published var directScrollToTopTrigger: Int = 0
    @Published var exploreScrollToTopTrigger: Int = 0
    @Published var profileScrollToTopTrigger: Int = 0
    @Published var reelsAutoplayEnabled: Bool = false  // Start disabled, only enable when on Reels tab
    @Published var feedAudioMuted: Bool = true  // Global audio state for feed
    
    // Stories
    @Published var showStoriesCamera: Bool = false  // "+" button (top left) → Full Camera
    @Published var showStoriesLiveCamera: Bool = false  // Self-pog tap → Stories Live Camera
    @Published var showStoriesViewer: Bool = false  // Other pog tap → Viewer
    @Published var selectedStoryUserId: String? = nil  // Which user's story to view
    @Published var selectedStoryPogFrame: CGRect = .zero  // For expand animation
    @Published var seenStoryUserIds: Set<String> = []  // Track which users' stories have been seen
    
    // Post-capture
    @Published var showPostCapture: Bool = false  // After photo capture or gallery image selection
    @Published var postCaptureImageName: String? = nil  // Bundle image name for selected/captured photo
    @Published var postCaptureImage: UIImage? = nil  // Real camera roll photo (takes priority over imageName)
    @Published var postCapturePhotoIndex: Int? = nil  // Index in camera roll for full-res fetch
    @Published var postCaptureSourceFrame: CGRect = .zero  // Source frame for hero expand animation
    
    // Notifications (Push View)
    @Published var showNotifications: Bool = false  // Heart icon tap → Push Notifications view
    
    // Experiments
    @Published var showExperimentsSheet: Bool = false  // Wordmark tap → Experiments management sheet
    
    // SAM3 Sandbox
    @Published var showSAM3Sandbox: Bool = false  // Experiments sheet → SAM3 Segmentation Sandbox
    
    // Sticker Pack Sandbox
    @Published var showStickerPackSandbox: Bool = false  // Profile action → Sticker Pack Generator

    // Vision Sandbox
    @Published var showVisionSandbox: Bool = false  // MetaGen Vision (Llama 3.2) image analysis

    // AI Edit Demo Mode — uses pre-baked images instead of live API calls
    @Published var aiEditDemoMode: Bool = true

    // Creation Tools — inline AI editing tools panel in post-capture
    @Published var creationToolsEnabled: Bool = true
    @Published var glassFadeOnScrub: Bool = true

    // Screenshot Tools — specialized AI tools for screenshot media types
    @Published var postCaptureIsScreenshot: Bool = false

    func reselect(_ tab: IGTab) {
        if tab == selectedTab {
            // Scroll to top when tapping current tab
            switch tab {
            case .home:
                feedScrollToTopTrigger += 1
            case .reels:
                reelsScrollToTopTrigger += 1
            case .direct:
                directScrollToTopTrigger += 1
            case .explore:
                exploreScrollToTopTrigger += 1
            case .profile:
                profileScrollToTopTrigger += 1
            }
        } else {
            selectedTab = tab
        }
    }
}


