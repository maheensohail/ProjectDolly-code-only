//
//  RootTabView.swift
//  Project Dolly
//

import SwiftUI

struct RootTabView: View {
    @EnvironmentObject var app: IGAppState

    @State private var pageIndex: Int = IGTab.home.rawValue
    @State private var cameraSwipeOffset: CGFloat = 0 // Track interactive drag

    var body: some View {
        ZStack {
            // Black background for smooth camera transitions
            Color.black
                .ignoresSafeArea()
            
            // Full Camera - Behind everything (revealed by sliding from "+")
            if app.showStoriesCamera {
                StoriesCamera()
                    .environmentObject(app)
                    .ignoresSafeArea()
            }
            
            // Stories Live Camera - Behind everything (revealed from self pog)
            if app.showStoriesLiveCamera {
                StoriesLiveCamera()
                    .environmentObject(app)
                    .ignoresSafeArea()
            }
            
            // Main app content - Slides to reveal camera
            VStack(spacing: 0) {
                IGPageScrollView(
                    pageCount: 5,
                    pageSpacing: 10,
                    cornerRadius: 16,
                    content: { index in
                        tabContent(for: index)
                    },
                    currentPage: $pageIndex,
                    onOverscrollLeft: {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                            app.showStoriesCamera = true
                        }
                    }
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                
                if app.selectedTab == .reels {
                    IGTabBar(selected: Binding(
                        get: { app.selectedTab },
                        set: { app.reselect($0) }
                    ))
                    .environment(\.colorScheme, .dark)
                } else {
                    IGTabBar(selected: Binding(
                        get: { app.selectedTab },
                        set: { app.reselect($0) }
                    ))
                }
            }
            .ignoresSafeArea(edges: .top)
            .background(Color.black.ignoresSafeArea(edges: .top))
            .offset(x: (app.showStoriesCamera || app.showStoriesLiveCamera) ? (UIScreen.main.bounds.width + cameraSwipeOffset) : 0)
            .animation(cameraSwipeOffset == 0 ? .spring(response: 0.4, dampingFraction: 0.85) : nil, value: app.showStoriesCamera || app.showStoriesLiveCamera)
            .gesture(
                DragGesture()
                    .onChanged { value in
                        // Only allow swipe left when camera is open
                        if (app.showStoriesCamera || app.showStoriesLiveCamera) && value.translation.width < 0 {
                            cameraSwipeOffset = value.translation.width
                        }
                    }
                    .onEnded { value in
                        if (app.showStoriesCamera || app.showStoriesLiveCamera) && value.translation.width < -100 {
                            // Close camera if swiped left 100pts+
                            app.showStoriesCamera = false
                            app.showStoriesLiveCamera = false
                        }
                        
                        // Reset offset
                        withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                            cameraSwipeOffset = 0
                        }
                    }
            )
        }
        // Post-capture experience - hero expand from gallery tile
        .overlay {
            if app.showPostCapture, (app.postCaptureImageName != nil || app.postCaptureImage != nil) {
                PostCaptureHero(
                    sourceFrame: app.postCaptureSourceFrame,
                    imageName: app.postCaptureImageName
                )
                .environmentObject(app)
                .zIndex(998)
            }
        }
        // Stories Viewer - Hero animation from pog
        .overlay {
            if app.showStoriesViewer, let userId = app.selectedStoryUserId {
                StoriesViewerHero(userId: userId, pogFrame: app.selectedStoryPogFrame)
                    .environmentObject(app)
                    .zIndex(999)
            }
        }
        // Notifications Push View - Slides from right
        .overlay {
            GeometryReader { geometry in
                if app.showNotifications {
                    NotificationsScreen()
                        .environmentObject(app)
                        .transition(.move(edge: .trailing))
                        .zIndex(1000)
                        .gesture(
                            DragGesture()
                                .onEnded { value in
                                    // Left edge swipe to dismiss
                                    if value.translation.width > 100 {
                                        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                                            app.showNotifications = false
                                        }
                                    }
                                }
                        )
                }
            }
        }
        // SAM3 Sandbox - Full screen overlay from wordmark tap
        .overlay {
            if app.showSAM3Sandbox {
                SAM3SandboxView()
                    .environmentObject(app)
                    .transition(.move(edge: .bottom))
                    .zIndex(1001)
            }
        }
        // Sticker Pack Sandbox - Full screen overlay
        .overlay {
            if app.showStickerPackSandbox {
                StickerPackSandboxView()
                    .environmentObject(app)
                    .transition(.move(edge: .bottom))
                    .zIndex(1002)
            }
        }
        // Vision Sandbox - Full screen overlay
        .overlay {
            if app.showVisionSandbox {
                VisionSandboxView()
                    .environmentObject(app)
                    .transition(.move(edge: .bottom))
                    .zIndex(1003)
            }
        }
        .onChange(of: pageIndex) { _, newValue in
            if let newTab = IGTab(rawValue: newValue) {
                app.selectedTab = newTab
                
                // Trigger Reels playback when on Reels tab (index 1)
                if newValue == 1 {
                    print("▶️ Enabling Reels playback (pageIndex changed to 1)")
                    app.reelsAutoplayEnabled = true
                } else {
                    print("⏸️ Disabling Reels playback (pageIndex changed to \(newValue))")
                    app.reelsAutoplayEnabled = false
                }
            }
        }
        .onChange(of: app.selectedTab) { _, newTab in
            if pageIndex != newTab.rawValue {
                pageIndex = newTab.rawValue
            }
        }
        .preferredColorScheme(nil)  // Allow system dark/light mode
        .statusBar(hidden: false)
    }
    
    @ViewBuilder
    private func tabContent(for index: Int) -> some View {
        switch index {
        case 0:
            HomeFeedScreen()
                .onAppear {
                    print("🏠 Home appeared - pageIndex: \(pageIndex)")
                }
        case 1:
            ReelsScreen()
                .onAppear {
                    print("🎬 Reels appeared - pageIndex: \(pageIndex), isReelsTab: \(pageIndex == 1)")
                }
                .onDisappear {
                    print("🎬 Reels disappeared - pageIndex: \(pageIndex)")
                }
        case 2:
            DirectScreen()
                .onAppear {
                    print("✉️ Direct appeared - pageIndex: \(pageIndex)")
                }
        case 3:
            ExploreScreen()
                .onAppear {
                    print("🔍 Explore appeared - pageIndex: \(pageIndex)")
                }
        case 4:
            ProfileScreen()
                .onAppear {
                    print("👤 Profile appeared - pageIndex: \(pageIndex)")
                }
        default:
            EmptyView()
        }
    }
}
