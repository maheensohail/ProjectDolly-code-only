//
//  HomeFeedScreen.swift
//  Project Dolly
//

import SwiftUI

struct HomeFeedScreen: View {
    @EnvironmentObject var app: IGAppState
    @State private var scrollOffset: CGFloat = 0
    @State private var lastScrollOffset: CGFloat = 0
    @State private var headerOffset: CGFloat = 0
    
    // Pagination state - Instagram-style batch loading
    @State private var loadedPostsCount: Int = 5  // Start with only 5 posts
    @State private var isLoadingMore: Bool = false
    private let postsPerPage: Int = 5  // Load 5 more posts each time
    private var visiblePosts: [IGPost] {
        Array(IGMock.feedPosts.prefix(loadedPostsCount))
    }
    private var hasMorePosts: Bool {
        loadedPostsCount < IGMock.feedPosts.count
    }

    var body: some View {
        ZStack(alignment: .top) {
            // Main content with UIKit scroll tracking
            ScrollViewWithOffsetTracking(scrollOffset: $scrollOffset, scrollToTopTrigger: app.feedScrollToTopTrigger) {
                LazyVStack(alignment: .leading, spacing: 0, pinnedViews: []) {
                    // Top spacer for header
                    Color.clear
                        .frame(height: IGSize.contentTopPadding)
                    
                    StoryTrayView(users: IGMock.users)

                    ForEach(Array(visiblePosts.enumerated()), id: \.element.id) { index, post in
                        PostCardView(post: post)
                            .equatable() // Prevent unnecessary redraws
                            .padding(.top, post.videoName != nil ? 8 : 0)  // 8pt padding above Reels posts
                            .onAppear {
                                // Load more when approaching the end (2 posts before)
                                if index == visiblePosts.count - 2 && hasMorePosts && !isLoadingMore {
                                    loadMorePosts()
                                }
                            }
                        
                        // Sprinkle IFUs throughout feed
                        // SU #1 after 3rd post
                        if index == 2 {
                            SuggestedUsersUnit(users: IGMock.suggestedUsers)
                                .padding(.top, 6)  // 6pt padding above IFU
                        }
                        // RIFU #1 after 7th post
                        else if index == 6 {
                            ReelsInFeedUnit(reels: IGMock.suggestedReels)
                                .padding(.top, 6)  // 6pt padding above IFU
                        }
                        // SU #2 after 11th post
                        else if index == 10 {
                            SuggestedUsersUnit(users: IGMock.suggestedUsers)
                                .padding(.top, 6)  // 6pt padding above IFU
                        }
                        // RIFU #2 after 15th post
                        else if index == 14 {
                            ReelsInFeedUnit(reels: IGMock.suggestedReels)
                                .padding(.top, 6)  // 6pt padding above IFU
                        }
                    }
                    
                    // Loading indicator
                    if hasMorePosts {
                        HStack {
                            Spacer()
                            ProgressView()
                                .padding(.vertical, 20)
                            Spacer()
                        }
                    }
                    
                    // Bottom padding to ensure last post is visible
                    Color.clear
                        .frame(height: 100)
                }
                .frame(maxWidth: .infinity, alignment: .topLeading)
            }
            .background(IGColor.background)
            .ignoresSafeArea(edges: .top)
            .onChange(of: scrollOffset) { _, value in
                // Throttle header updates to reduce redraws (only update every 5pts of scroll)
                let roundedValue = round(value / 5) * 5
                let roundedLast = round(lastScrollOffset / 5) * 5
                
                guard roundedValue != roundedLast else { return }
                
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
                    let clampedOffset = max(-104, newOffset)
                    
                    // Only update if changed significantly (reduce CPU)
                    if abs(clampedOffset - headerOffset) > 2 {
                        headerOffset = clampedOffset
                    }
                }
                // Scrolling up (delta < 0) - gradually show
                else if delta < 0 {
                    let newOffset = headerOffset - delta
                    let clampedOffset = min(0, newOffset)
                    
                    // Only update if changed significantly (reduce CPU)
                    if abs(clampedOffset - headerOffset) > 2 {
                        headerOffset = clampedOffset
                    }
                }
                
                lastScrollOffset = value
            }
            
            // Custom header overlay
            ZStack(alignment: .bottom) {
                IGColor.background
                
                // Wordmark - centered with 9pt bottom padding (tap to open Experiments sheet)
                VStack(spacing: 0) {
                    Button {
                        app.showExperimentsSheet = true
                    } label: {
                        Group {
                            let scale = Int(UIScreen.main.scale)
                            let filename = scale == 3 ? "Wordmark@3x" : (scale == 2 ? "Wordmark@2x" : "Wordmark")
                            
                            if let path = Bundle.main.path(forResource: filename, ofType: "png"),
                               let uiImage = UIImage(contentsOfFile: path) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .renderingMode(.original)
                                    .aspectRatio(contentMode: .fit)
                                    .frame(height: 28)
                            } else {
                                Text("Instagram")
                                    .font(.custom("", size: 22).weight(.bold))
                                    .foregroundStyle(IGColor.textPrimary)
                            }
                        }
                    }
                    .buttonStyle(.igPress)
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 9)
                }
                
                // Side buttons - bottom-aligned with 16pt padding
                HStack(alignment: .bottom, spacing: 0) {
                    // Left button - 24x24pts (Open Camera)
                    Button {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                            app.showStoriesCamera = true
                        }
                    } label: {
                        IGIcon.icon(IGIcon.create, size: 24)
                            .foregroundStyle(IGColor.textPrimary)
                    }
                    .buttonStyle(.igPress)
                    .padding(.leading, 16)
                    .padding(.bottom, 16)
                    
                    Spacer()
                    
                    // Right button - 24x24pts (Notifications)
                    Button {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                            app.showNotifications = true
                        }
                    } label: {
                        IGIcon.icon(IGIcon.heartOutline, size: 24)
                            .foregroundStyle(IGColor.textPrimary)
                    }
                    .buttonStyle(.igPress)
                    .padding(.trailing, 16)
                    .padding(.bottom, 16)
                }
            }
            .frame(height: IGSize.headerHeight, alignment: .bottom)
            .frame(maxWidth: .infinity)
            .offset(y: headerOffset)
            .ignoresSafeArea(edges: .top)
        }
        .sheet(isPresented: $app.showExperimentsSheet) {
            ExperimentsSheet()
                .environmentObject(app)
                .presentationDetents([.medium])
                .presentationDragIndicator(.visible)
                .presentationCornerRadius(32)
        }
    }
    
    // MARK: - Pagination
    private func loadMorePosts() {
        guard !isLoadingMore else { return }
        
        isLoadingMore = true
        
        // Simulate network delay for smooth loading experience
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            let newCount = min(loadedPostsCount + postsPerPage, IGMock.feedPosts.count)
            loadedPostsCount = newCount
            isLoadingMore = false
        }
    }
}




