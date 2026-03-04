//
//  PostCardView.swift
//  Project Dolly
//
//  Native Content Component - Instagram Post Card
//  
//  Component Hierarchy:
//  ├── Post Header (avatar, username, contextual info, follow button, more)
//  ├── Media Container (photo | carousel | video/RIFU)
//  ├── Ad CTA Button (only for sponsored posts)
//  ├── Social UFI (like, comment, share, send, bookmark)
//  ├── Likes with Facepile
//  ├── Caption (username + text, expandable)
//  └── Timestamp
//

import SwiftUI
import Combine
import AVKit
import AVFoundation

// MARK: - Post Card View
/// Main post component for Home Feed
/// Supports: Photos, Carousels, Videos (RIFU), and Sponsored Posts
struct PostCardView: View, Equatable {
    let post: IGPost
    @EnvironmentObject var app: IGAppState
    @State private var liked: Bool = false
    @State private var saved: Bool = false
    @State private var isPressed: Bool = false
    @State private var captionExpanded: Bool = false
    @State private var captionTruncated: Bool = false
    @State private var showLikeAnimation: Bool = false
    @State private var showComments: Bool = false
    @State private var showShare: Bool = false
    @State private var showUAS: Bool = false
    @State private var isFollowing: Bool = false
    @State private var carouselIndex: Int = 0
    
    // Equatable conformance - only re-render if post ID changes
    static func == (lhs: PostCardView, rhs: PostCardView) -> Bool {
        lhs.post.id == rhs.post.id
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // MARK: - Post Header
            // Header (only for photos and carousels - videos have overlay header)
            if post.videoName == nil {
                postHeader(darkMode: false)
            }

            // MARK: - Media Container
            ZStack(alignment: .top) {
                // Carousel (h-scroll) - 3:4 aspect ratio, height reduced by 54pts
                if let carouselImages = post.carouselImages {
                    GeometryReader { geo in
                        // Calculate target height: full width * 4/3 (normal 3:4) - 54pt
                        let targetHeight = geo.size.width * 4/3 - 54
                        ZStack {
                            TabView(selection: $carouselIndex) {
                                ForEach(Array(carouselImages.enumerated()), id: \.offset) { index, imageName in
                                    BundleImage(name: imageName)
                                        .scaledToFill()
                                        .frame(width: geo.size.width, height: targetHeight)
                                        .clipped()
                                        .tag(index)
                                }
                            }
                            .tabViewStyle(.page(indexDisplayMode: .never))
                            .frame(width: geo.size.width, height: targetHeight)
                            
                            // UAS: Tagged accounts indicator (bottom-left)
                            if let attribution = post.uasAttribution, !attribution.isEmpty {
                                VStack {
                                    Spacer()
                                    HStack {
                                        UASIndicator(attribution: attribution) {
                                            showUAS = true
                                        }
                                        .padding(.leading, 14)
                                        .padding(.bottom, 14)
                                        
                                        Spacer()
                                    }
                                }
                            }
                        }
                        .frame(width: geo.size.width, height: targetHeight)
                    }
                    .frame(height: UIScreen.main.bounds.width * 4/3 - 54)
                }
                // Video (9:16 aspect ratio - Reel in feed) - height reduced by 54pts
                else if let videoName = post.videoName {
                    GeometryReader { geo in
                        // Calculate target height: full width * 16/9 (normal 9:16) - 54pt
                        let targetHeight = geo.size.width * 16/9 - 54
                        ZStack {
                            // Video content
                            ZStack(alignment: .top) {
                                FeedVideoView(videoName: videoName, isMuted: $app.feedAudioMuted)
                                    .frame(width: geo.size.width, height: targetHeight)
                                    .clipped()
                            
                                // Gradient scrim for video header readability
                                LinearGradient(
                                    colors: [
                                        Color.black.opacity(0.6),
                                        Color.black.opacity(0.4),
                                        Color.black.opacity(0.0)
                                    ],
                                    startPoint: .top,
                                    endPoint: .bottom
                                )
                                .frame(width: geo.size.width, height: 120)
                                
                                // Overlay header for videos (dark mode colors)
                                postHeader(darkMode: true)
                            }
                            
                            // Bottom controls row
                            VStack {
                                Spacer()
                                HStack {
                                    // UAS: Tagged accounts indicator (bottom-left)
                                    if let attribution = post.uasAttribution, !attribution.isEmpty {
                                        UASIndicator(attribution: attribution) {
                                            showUAS = true
                                        }
                                        .padding(.leading, 14)
                                        .padding(.bottom, 14)
                                    }
                                    
                                    Spacer()
                                    
                                    // Mute/Unmute button (bottom-right)
                                    Button {
                                        app.feedAudioMuted.toggle()
                                    } label: {
                                        ZStack {
                                            Circle()
                                                .fill(Color(hex: "262626").opacity(0.9))
                                                .frame(width: 26, height: 26)
                                            
                                            IGIcon.icon(app.feedAudioMuted ? "volume-off" : "volume", size: 12)
                                                .foregroundStyle(.white)
                                        }
                                    }
                                    .buttonStyle(PlainButtonStyle())
                                    .padding(.trailing, 14)
                                    .padding(.bottom, 14)
                                }
                            }
                        }
                        .frame(width: geo.size.width, height: targetHeight)
                    }
                    .frame(height: UIScreen.main.bounds.width * 16/9 - 54)
                }
                // Single photo (3:4 aspect ratio - masked, not stretched) - height reduced by 54pts
                else if let imageName = post.image {
                    GeometryReader { geo in
                        // Calculate target height: full width * 4/3 (normal 3:4) - 54pt
                        let targetHeight = geo.size.width * 4/3 - 54
                        ZStack {
                            BundleImage(name: imageName)
                                .scaledToFill()
                                .frame(width: geo.size.width, height: targetHeight)
                                .clipped()
                        
                            // UAS: Tagged accounts indicator (bottom-left)
                            if let attribution = post.uasAttribution, !attribution.isEmpty {
                                VStack {
                                    Spacer()
                                    HStack {
                                        UASIndicator(attribution: attribution) {
                                            showUAS = true
                                        }
                                        .padding(.leading, 14)
                                        .padding(.bottom, 14)
                                        
                                        Spacer()
                                    }
                                }
                            }
                        }
                        .frame(width: geo.size.width, height: targetHeight)
                    }
                    .frame(height: UIScreen.main.bounds.width * 4/3 - 54)
                } else {
                    Rectangle()
                        .fill(IGColor.surfaceEmphasized)
                        .aspectRatio(1, contentMode: .fit)
                }
                
                // Like animation overlay
                if showLikeAnimation {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 100, weight: .thin))
                        .foregroundStyle(.white)
                        .shadow(color: .black.opacity(0.3), radius: 10)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .contentShape(Rectangle())
            .onTapGesture(count: 2) {
                liked = true
                withAnimation(.spring(response: IGAnimation.springResponse, dampingFraction: IGAnimation.springDamping)) {
                    showLikeAnimation = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    withAnimation(.easeOut(duration: IGAnimation.fastOut)) {
                        showLikeAnimation = false
                    }
                }
            }
            
            // MARK: - Ad CTA Button
            // CTA Button (for ads only) - 40pts tall with hairline below
            // Positioned directly below media, before pagination dots
            if let ctaText = post.ctaText, post.isSponsored {
                AdCTAButton(text: ctaText, post: post)
            }
            
            // MARK: - Carousel Pagination
            // Pagination dots (only for carousels) - 18pt container
            // For ads, appears below CTA; for regular posts, appears below media
            if let carouselImages = post.carouselImages {
                HStack(spacing: 4) {
                    ForEach(0..<carouselImages.count, id: \.self) { index in
                        Circle()
                            .fill(index == carouselIndex ? IGColor.accentPrimary : IGColor.inactiveColor)
                            .frame(width: 6, height: 6)
                    }
                }
                .frame(height: 18, alignment: .bottom)
                .frame(maxWidth: .infinity)
            }
            
            // MARK: - Social UFI (User Facing Interface)
            // Social UFI - 52pts tall container, centered vertically
            HStack(alignment: .center, spacing: 16) {  // 16pts between icon groups
                // Like button with counter
                Button {
                    liked.toggle()
                } label: {
                    HStack(spacing: 4) {  // 4pts between icon and counter
                        IGIcon.icon(liked ? IGIcon.heartFilled : IGIcon.heartOutline, size: IGSize.iconLarge)
                            .foregroundStyle(liked ? IGColor.like : IGColor.textPrimary)
                        Text(IGSize.abbreviateNumber(post.likes).uppercased())
                            .font(IGTypography.body1Bold)
                            .foregroundStyle(IGColor.textPrimary)
                    }
                }
                .buttonStyle(.igPress)
                
                // Comment button with counter
                Button {
                    showComments = true
                } label: {
                    HStack(spacing: 4) {  // 4pts between icon and counter
                        IGIcon.icon(IGIcon.commentOutline, size: IGSize.iconLarge)
                            .foregroundStyle(IGColor.textPrimary)
                        Text(IGSize.abbreviateNumber(post.comments).uppercased())
                            .font(IGTypography.body1Bold)
                            .foregroundStyle(IGColor.textPrimary)
                    }
                }
                .buttonStyle(.igPress)
                
                // Repost/Reshare button with counter
                Button {} label: {
                    HStack(spacing: 4) {  // 4pts between icon and counter
                        IGIcon.icon(IGIcon.shareOutline, size: IGSize.iconLarge)
                            .foregroundStyle(IGColor.textPrimary)
                        Text(IGSize.abbreviateNumber(post.shares).uppercased())
                            .font(IGTypography.body1Bold)
                            .foregroundStyle(IGColor.textPrimary)
                    }
                }
                .buttonStyle(.igPress)
                
                // Direct/Send button with counter
                Button {
                    showShare = true
                } label: {
                    HStack(spacing: 4) {  // 4pts between icon and counter
                        IGIcon.icon(IGIcon.directOutline, size: IGSize.iconLarge)
                            .foregroundStyle(IGColor.textPrimary)
                        Text(IGSize.abbreviateNumber(post.shares).uppercased())
                            .font(IGTypography.body1Bold)
                            .foregroundStyle(IGColor.textPrimary)
                    }
                }
                .buttonStyle(.igPress)
                
                Spacer()
                
                // Bookmark button (no counter)
                Button {
                    saved.toggle()
                } label: {
                    IGIcon.icon(saved ? "save-filled" : IGIcon.bookmarkOutline, size: IGSize.iconLarge)
                        .foregroundStyle(IGColor.textPrimary)
                }
                .buttonStyle(.igPress)
            }
            .padding(0)
            .frame(maxWidth: .infinity, minHeight: 52, maxHeight: 52, alignment: .center)
            .padding(.horizontal, IGSpacing.medium)  // 16pt Instagram standard

            // MARK: - Likes with Facepile
            // Likes with facepile (14pt regular with semibold names from scraped specs)
            if !post.likedBy.isEmpty {
                HStack(alignment: .top, spacing: 6) {
                    // Facepile (1-3 stacked avatars) - fixed width, top-aligned
                    HStack(spacing: 0) {
                        ForEach(Array(post.facePileAvatars.enumerated()), id: \.offset) { index, avatarName in
                            Circle()
                                .fill(IGColor.background)
                                .frame(width: 18, height: 18)
                                .overlay(
                                    BundleImage(name: avatarName)
                                        .scaledToFill()
                                        .clipShape(Circle())
                                )
                                .overlay(
                                    Circle()
                                        .stroke(IGColor.background, lineWidth: 1)
                                )
                                .offset(x: CGFloat(-index) * 8)  // slightly tighter overlap
                                .zIndex(Double(post.facePileAvatars.count - index))
                        }
                    }
                    .padding(.leading, CGFloat(post.facePileAvatars.count - 1) * 8)
                    .frame(width: 18 + CGFloat(post.facePileAvatars.count - 1) * 10)  // Fixed width for facepile
                    
                    // Likes text - flexible width, wraps to multiple lines if needed
                    let othersCount = post.likes - 1
                    let likesText: Text = {
                        if post.likedBy.count > 1 {
                            return Text("Liked by ")
                                .font(IGFont.body())
                                + Text(post.likedBy[0])
                                .font(IGFont.body(weight: .semibold))
                                + Text(" and ")
                                .font(IGFont.body())
                                + Text("\(othersCount.formatted()) others")
                                .font(IGFont.body(weight: .semibold))
                        } else {
                            return Text("Liked by ")
                                .font(IGFont.body())
                                + Text(post.likedBy[0])
                                .font(IGFont.body(weight: .semibold))
                        }
                    }()
                    
                    likesText
                        .foregroundStyle(IGColor.textPrimary)
                        .lineSpacing(4)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
                .padding(.horizontal, IGSpacing.medium)  // 16pt Instagram standard
                .padding(.bottom, 8)
            }
            
            // MARK: - Caption
            // Caption with expand/collapse (8pt top padding, 16pt horizontal, 14pt font - from scraped specs)
            // Simple heuristic: show ...more if caption is longer than ~50 characters
            let needsExpansion = (post.user.username.count + post.caption.count) > 50
            
            Button {
                if needsExpansion {
                    captionExpanded.toggle()
                }
            } label: {
                VStack(alignment: .leading, spacing: 0) {
                    if needsExpansion {
                        if captionExpanded {
                            // Show full caption
                            let fullText = Text(post.user.username)
                                .font(IGFont.body(weight: .semibold))
                                + Text(" ")
                                .font(IGFont.body())
                                + Text(post.caption)
                                .font(IGFont.body())
                            
                            fullText
                                .foregroundStyle(IGColor.textPrimary)
                                .lineSpacing(4)
                                .fixedSize(horizontal: false, vertical: true)
                                .multilineTextAlignment(.leading)
                                .frame(maxWidth: .infinity, alignment: .leading)
                        } else {
                            // Show truncated caption with "more"
                            HStack(alignment: .top, spacing: 0) {
                                let truncatedText = Text(post.user.username)
                                    .font(IGFont.body(weight: .semibold))
                                    + Text(" ")
                                    .font(IGFont.body())
                                    + Text(post.caption)
                                    .font(IGFont.body())
                                
                                truncatedText
                                    .foregroundStyle(IGColor.textPrimary)
                                    .lineSpacing(4)
                                    .lineLimit(1)
                                
                                Text(" more")
                                    .font(IGFont.body())
                                    .foregroundStyle(IGColor.textSecondary)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                    } else {
                        // Short caption - show as-is without expansion
                        let captionText = Text(post.user.username)
                            .font(IGFont.body(weight: .semibold))
                            + Text(" ")
                            .font(IGFont.body())
                            + Text(post.caption)
                            .font(IGFont.body())
                        
                        captionText
                            .foregroundStyle(IGColor.textPrimary)
                            .lineSpacing(4)
                            .fixedSize(horizontal: false, vertical: true)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .topLeading)
            }
            .buttonStyle(.plain)
            .contentShape(Rectangle())
            .padding(.horizontal, IGSpacing.medium)  // 16pt Instagram standard
            .padding(.bottom, 8)
            
            // MARK: - Comment Previews
            // Show comment previews - only for non-sponsored posts
            // Distribution: 35% of posts have previews, 10% of those show 2 comments (rest show 1)
            if !post.isSponsored {
                let hashValue = abs(post.id.hashValue)
                let shouldShowPreviews = (hashValue % 100) < 35  // 35% chance
                let showTwoComments = (hashValue % 10) == 0  // 10% chance
                
                if shouldShowPreviews {
                    let commentCount = showTwoComments ? 2 : 1
                    let previewComments = getCommentsForPost().prefix(commentCount)
                    
                    if !previewComments.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(Array(previewComments.enumerated()), id: \.offset) { _, comment in
                                Button {
                                    showComments = true
                                } label: {
                                    HStack(alignment: .center, spacing: 0) {
                                        // Username + Comment text (single line, truncated)
                                        let commentText = Text(comment.username)
                                            .font(IGFont.body(weight: .semibold))
                                            + Text(" ")
                                            .font(IGFont.body())
                                            + Text(comment.text)
                                            .font(IGFont.body())
                                        
                                        commentText
                                            .foregroundStyle(IGColor.textPrimary)
                                            .lineLimit(1)
                                            .frame(maxWidth: .infinity, alignment: .leading)
                                        
                                        // Like heart icon
                                        IGIcon.icon(IGIcon.heartOutline, size: 12)
                                            .foregroundStyle(IGColor.textSecondary)
                                            .padding(.leading, 8)
                                    }
                                }
                                .buttonStyle(.plain)
                                .contentShape(Rectangle())
                            }
                        }
                        .padding(.horizontal, IGSpacing.medium)  // 16pt Instagram standard
                        .padding(.bottom, 8)
                    }
                }
            }
            
            // MARK: - Timestamp
            // Timestamp (4pt top, 16pt horizontal, 16pt bottom, 11pt font - from scraped specs)
            Text("2 hours ago")
                .font(IGFont.captionSmall())  // 11pt from scraped specs
                .foregroundStyle(IGColor.textSecondary)
                .padding(.horizontal, IGSpacing.medium)  // 16pt Instagram standard
                .padding(.bottom, 16)
        }
        .sheet(isPresented: $showComments) {
            IGCommentsSheet(comments: getCommentsForPost(), reelAuthor: post.user.username)
                .presentationDetents([.fraction(0.7), .fraction(1.0)])
                .presentationDragIndicator(.visible)
                .interactiveDismissDisabled(false)
                .presentationCornerRadius(32)
                .presentationBackground(.regularMaterial)
                .presentationContentInteraction(.scrolls)
                .edgesIgnoringSafeArea(.horizontal)
        }
        .sheet(isPresented: $showShare) {
            IGShareSheet(contacts: getShareContacts(), shareActions: getShareActions())
                .presentationDetents([.fraction(0.7), .fraction(1.0)])
                .presentationDragIndicator(.visible)
                .interactiveDismissDisabled(false)
                .presentationCornerRadius(32)
                .presentationBackground(.regularMaterial)
                .presentationContentInteraction(.scrolls)
                .edgesIgnoringSafeArea(.horizontal)
        }
        .sheet(isPresented: $showUAS) {
            if let attribution = post.uasAttribution {
                UASSheet(attribution: attribution)
                    .presentationDetents([.medium, .large])
                    .presentationDragIndicator(.visible)
                    .interactiveDismissDisabled(false)
                    .presentationCornerRadius(32)
                    .presentationBackground(.regularMaterial)
                    .presentationContentInteraction(.scrolls)
                    .edgesIgnoringSafeArea(.horizontal)
            }
        }
    }
    
    // MARK: - Helper Methods
    
    private func getShareContacts() -> [IGShareContact] {
        // Return 12 contacts for sharing
        return IGMock.users.prefix(12).map { user in
            IGShareContact(name: user.username, profileImageUrl: user.avatarImage ?? "avatar_1.png")
        }
    }
    
    private func getShareActions() -> [IGShareAction] {
        return [
            IGShareAction(title: "Add story", iconName: "new-story-pano"),
            IGShareAction(title: "Share", iconName: "Share"),
            IGShareAction(title: "Copy link", iconName: "link"),
            IGShareAction(title: "WhatsApp", iconName: "whats-app"),
            IGShareAction(title: "QR code", iconName: "qr-code"),
            IGShareAction(title: "More", iconName: "ellipsis")
        ]
    }
    
    private func getCommentsForPost() -> [IGComment] {
        // Generate comments based on post ID for consistency
        let commentCount = (abs(post.id.hashValue) % 5) + 3  // 3-7 comments
        
        return (0..<commentCount).map { index in
            let userIndex = abs(post.id.hashValue + index) % IGMock.users.count
            let user = IGMock.users[userIndex]
            
            let commentTexts = [
                "This is amazing! 🔥",
                "Love this so much",
                "Wow, incredible shot!",
                "Goals 😍",
                "This is exactly what I needed to see today",
                "Can't stop looking at this",
                "Pure perfection",
                "Absolutely stunning",
                "You're killing it!",
                "This deserves more attention"
            ]
            
            let textIndex = abs(post.id.hashValue + index * 3) % commentTexts.count
            let text = commentTexts[textIndex]
            
            let timeValues = ["2m", "5m", "10m", "1h", "3h", "1d", "2d"]
            let timeIndex = abs(post.id.hashValue + index * 2) % timeValues.count
            let timeAgo = timeValues[timeIndex]
            
            let likesValues = ["", "", "", "\((index + 1) * 5)", "\((index + 1) * 12)"]
            let likesIndex = abs(post.id.hashValue + index) % likesValues.count
            let likes = likesValues[likesIndex]
            
            let hasReplies = index == 0  // First comment has replies
            let replyCount = hasReplies ? (abs(post.id.hashValue) % 3) + 1 : 0
            
            return IGComment(
                username: user.username,
                profileImageUrl: user.avatarImage ?? "avatar_1.png",
                text: text,
                timeAgo: timeAgo,
                likes: likes,
                replies: [],
                hasReplies: hasReplies,
                replyCount: replyCount
            )
        }
    }
    
    // MARK: - Overflow Menu
    @ViewBuilder
    private func overflowMenuContent() -> some View {
        if post.isSponsored {
            // AD MENU
            Section {
                Button {
                    // Action
                } label: {
                    Label {
                        Text("Show more like this")
                    } icon: {
                        IGIcon.icon("check-pano", size: 20)
                            .foregroundStyle(Color.primary)
                    }
                }
                
                Button {
                    // Action
                } label: {
                    Label {
                        Text("Show less like this")
                    } icon: {
                        IGIcon.icon("x-pano", size: 20)
                            .foregroundStyle(Color.primary)
                    }
                }
            }
            
            Section {
                Button {
                    // Action
                } label: {
                    Label {
                        Text("About this account")
                    } icon: {
                        IGIcon.icon("user-circle-pano", size: 20)
                            .foregroundStyle(Color.primary)
                    }
                }
                
                Button {
                    // Action
                } label: {
                    Label {
                        Text("About Instagram ads")
                    } icon: {
                        IGIcon.icon("ads-pano", size: 20)
                            .foregroundStyle(Color.primary)
                    }
                }
                
                Button {
                    // Action
                } label: {
                    Label {
                        Text("Why you're seeing this?")
                    } icon: {
                        IGIcon.icon("info-pano", size: 20)
                            .foregroundStyle(Color.primary)
                    }
                }
            }
            
            Section {
                Button {
                    // Action
                } label: {
                    Label {
                        Text("Hide ad")
                            .foregroundColor(.red)
                    } icon: {
                        IGIcon.icon("eye-off-pano", size: 20)
                            .foregroundColor(.red)
                    }
                }
                
                Button {
                    // Action
                } label: {
                    Label {
                        Text("Report ad")
                            .foregroundColor(.red)
                    } icon: {
                        Image(systemName: "exclamationmark.bubble")
                            .foregroundColor(.red)
                    }
                }
            }
        } else if post.isSuggested {
            // UNCONNECTED (Not Following) MENU
            Section {
                Button {
                    // Action
                } label: {
                    Label {
                        Text("QR Code")
                    } icon: {
                        IGIcon.icon("qr-code", size: 20)
                            .foregroundStyle(Color.primary)
                    }
                }
                
                Button {
                    // Action
                } label: {
                    Label {
                        Text("About this account")
                    } icon: {
                        IGIcon.icon("user-circle-pano", size: 20)
                            .foregroundStyle(Color.primary)
                    }
                }
                
                Button {
                    // Action
                } label: {
                    Label {
                        Text("Why you're seeing this?")
                    } icon: {
                        IGIcon.icon("info-pano", size: 20)
                            .foregroundStyle(Color.primary)
                    }
                }
            }
            
            Section {
                Button {
                    // Action
                } label: {
                    Label {
                        Text("Interested")
                    } icon: {
                        IGIcon.icon("eye-pano", size: 20)
                            .foregroundStyle(Color.primary)
                    }
                }
                
                Button {
                    // Action
                } label: {
                    Label {
                        Text("Not interested")
                    } icon: {
                        IGIcon.icon("eye-off-pano", size: 20)
                            .foregroundStyle(Color.primary)
                    }
                }
                
                Button {
                    // Action
                } label: {
                    Label {
                        Text("Manage suggestions")
                    } icon: {
                        IGIcon.icon("sliders-pano", size: 20)
                            .foregroundStyle(Color.primary)
                    }
                }
            }
            
            Section {
                Button {
                    // Action
                } label: {
                    Label {
                        Text("Report")
                            .foregroundColor(.red)
                    } icon: {
                        Image(systemName: "exclamationmark.bubble")
                            .foregroundColor(.red)
                    }
                }
            }
        } else {
            // CONNECTED (Following) MENU
            Section {
                Button {
                    // Action
                } label: {
                    Label {
                        Text("QR Code")
                    } icon: {
                        IGIcon.icon("qr-code", size: 20)
                            .foregroundStyle(Color.primary)
                    }
                }
                
                Button {
                    // Action
                } label: {
                    Label {
                        Text("Add to favorites")
                    } icon: {
                        IGIcon.icon("star-pano", size: 20)
                            .foregroundStyle(Color.primary)
                    }
                }
                
                Button {
                    // Action
                } label: {
                    Label {
                        Text("Unfollow")
                    } icon: {
                        IGIcon.icon("user-unfollow-pano", size: 20)
                            .foregroundStyle(Color.primary)
                    }
                }
            }
            
            Section {
                Button {
                    // Action
                } label: {
                    Label {
                        Text("About this account")
                    } icon: {
                        IGIcon.icon("user-circle-pano", size: 20)
                            .foregroundStyle(Color.primary)
                    }
                }
                
                Button {
                    // Action
                } label: {
                    Label {
                        Text("Why you're seeing this?")
                    } icon: {
                        IGIcon.icon("info-pano", size: 20)
                            .foregroundStyle(Color.primary)
                    }
                }
            }
            
            Section {
                Button {
                    // Action
                } label: {
                    Label {
                        Text("Hide")
                            .foregroundColor(.red)
                    } icon: {
                        IGIcon.icon("eye-off-pano", size: 20)
                            .foregroundColor(.red)
                    }
                }
                
                Button {
                    // Action
                } label: {
                    Label {
                        Text("Report")
                            .foregroundColor(.red)
                    } icon: {
                        Image(systemName: "exclamationmark.bubble")
                            .foregroundColor(.red)
                    }
                }
            }
        }
    }
}

// MARK: - Post Header Component
extension PostCardView {
    @ViewBuilder
    func postHeader(darkMode: Bool) -> some View {
        HStack(alignment: .center, spacing: IGSpacing.medium) {
            // Avatar with optional story ring (vertically centered)
            ZStack {
                // Story ring (40pts) - only if user has story
                if post.user.hasStory {
                    if let ringImage = loadRingImage(type: .normal) {
                        ringImage
                            .resizable()
                            .renderingMode(.original)
                            .frame(width: 40, height: 40)
                    }
                }
                
                // Avatar (32pts)
                Circle()
                    .fill(darkMode ? Color.white.opacity(0.2) : IGColor.surfaceEmphasized)
                    .frame(width: 32, height: 32)
                    .overlay(
                        Group {
                            if let avatarImage = post.user.avatarImage {
                                BundleImage(name: avatarImage)
                                    .scaledToFill()
                            } else {
                                Text(String(post.user.username.prefix(1)).uppercased())
                                    .font(IGFont.caption(weight: .medium))
                                    .foregroundStyle(darkMode ? .white : IGColor.textSecondary)
                            }
                        }
                    )
                    .clipShape(Circle())
            }
            .frame(width: 32, height: 32)
            
            // Two-line text block (username + substring) - vertically centered with avatar
            VStack(alignment: .leading, spacing: 2) {
                // Line 1: Username(s) - no verified badges when there's a co-creator
                HStack(spacing: 4) {
                    // Primary user
                    Text(post.user.username)
                        .font(IGTypography.body1Bold)
                        .foregroundStyle(darkMode ? .white : IGColor.textPrimary)
                    
                    // Show verified badge only if no co-creator
                    if post.user.isVerified && post.coCreator == nil {
                        IGIcon.icon("verified", size: 12)
                            .foregroundStyle(darkMode ? .white : IGColor.textPrimary)
                    }
                    
                    // Co-creator (if present)
                    if let coCreator = post.coCreator {
                        Text("and")
                            .font(IGTypography.body2)
                            .foregroundStyle(darkMode ? .white.opacity(0.7) : IGColor.textSecondary)
                        
                        Text(coCreator.username)
                            .font(IGTypography.body1Bold)
                            .foregroundStyle(darkMode ? .white : IGColor.textPrimary)
                    }
                }
                .lineLimit(1)
                
                // Line 2: Contextual substring (if any)
                if !post.contextualSubstrings.isEmpty {
                    ContextualSubstringView(
                        substrings: post.contextualSubstrings,
                        darkMode: darkMode
                    )
                }
            }
            
            Spacer()
            
            // Follow button (only for suggested posts)
            if post.isSuggested {
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isFollowing.toggle()
                    }
                } label: {
                    // Video posts: outline style like Reels tab
                    // Photo posts: filled background style
                    let isVideo = post.videoName != nil
                    
                    Text(isFollowing ? "Following" : "Follow")
                        .font(IGTypography.body1Bold)
                        .foregroundStyle(darkMode ? .white : IGColor.textPrimary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 6)
                        .background(isVideo ? Color.clear : (darkMode ? Color.white.opacity(0.15) : IGColor.surfaceEmphasized))
                        .overlay(
                            RoundedRectangle(cornerRadius: 8)
                                .stroke(isVideo ? (darkMode ? .white : IGColor.textPrimary) : Color.clear, lineWidth: isVideo ? 1 : 0)
                        )
                        .cornerRadius(8)
                        .fixedSize(horizontal: true, vertical: false)
                        .animation(.easeInOut(duration: 0.2), value: isFollowing)
                }
                .buttonStyle(.igPress)
                .padding(.trailing, 10)
            }
            
            // More button
            Menu {
                overflowMenuContent()
            } label: {
                Image(systemName: "ellipsis")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundStyle(darkMode ? .white : IGColor.textPrimary)
            }
            .menuStyle(.borderlessButton)
        }
        .padding(.horizontal, IGSpacing.medium)  // 16pt Instagram standard
        .padding(.top, IGSpacing.medium)
        .padding(.bottom, IGSpacing.small)
    }
}

// MARK: - Story Ring Helper
extension PostCardView {
    func loadRingImage(type: StoryRingType) -> Image? {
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

