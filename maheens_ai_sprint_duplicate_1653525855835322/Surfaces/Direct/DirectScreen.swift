//
//  DirectScreen.swift
//  Project Dolly
//
//  Direct messages with header, stories, and thread list.
//

import SwiftUI

struct DirectScreen: View {
    @EnvironmentObject var app: IGAppState
    @State private var searchText: String = ""
    
    // Sort users by message recency
    private var sortedUsers: [IGUser] {
        let users = Array(IGMock.users.dropFirst().prefix(10))
        return users.sorted { user1, user2 in
            let recency1 = getRecencyMinutes(for: user1)
            let recency2 = getRecencyMinutes(for: user2)
            return recency1 < recency2  // Most recent first
        }
    }
    
    private func getRecencyMinutes(for user: IGUser) -> Int {
        let messages: [(String, String, Int)] = [
            ("Hey! How's it going?", "5m", 5),
            ("Sent a reel by @foodnetwork", "12m", 12),
            ("Just saw this and thought of you", "18m", 18),
            ("That sounds amazing", "25m", 25),
            ("Can't wait to see you", "32m", 32),
            ("Sent a reel by @natgeo", "45m", 45),
            ("Sent a reel by @spotify", "52m", 52),
            ("When are you thinking of going", "1h", 60),
            ("Are you free this weekend", "1h", 75),
            ("Loved the photos you posted", "2h", 120),
            ("Sent a reel by @nike", "2h", 135),
            ("Did you see what happened", "3h", 180),
            ("Let me know when you're ready", "4h", 240),
            ("Sent a reel by @thenewyorker", "5h", 300),
            ("Thanks for the recommendation", "6h", 360),
            ("That was so helpful", "12h", 720),
            ("Sent a reel by @vogue", "1d", 1440),
            ("Looking forward to catching up", "2d", 2880),
            ("Hope you're doing well", "3d", 4320),
            ("Sent a reel by @nasa", "1w", 10080)
        ]
        let hash = abs(user.username.hashValue)
        return messages[hash % messages.count].2
    }
    
    @State private var scrollOffset: CGFloat = 0
    @State private var lastScrollOffset: CGFloat = 0
    @State private var headerOffset: CGFloat = 0
    
    var body: some View {
        ZStack(alignment: .top) {
            // Main content with scroll tracking
            ScrollViewWithOffsetTracking(scrollOffset: $scrollOffset) {
                ScrollViewReader { proxy in
                    VStack(spacing: 0) {
                        // Anchor for scroll-to-top
                        Color.clear
                            .frame(height: 0)
                            .id("direct_top")
                        
                        // Top padding for nav bar
                        Color.clear
                            .frame(height: IGSize.contentTopPadding)
                        
                        // Notes tray
                        ScrollView(.horizontal, showsIndicators: false) {
                        HStack(alignment: .bottom, spacing: 22) {
                            // Your note with thought bubble
                            NotesPog(
                                avatarImage: IGMock.users.first?.avatarImage,
                                username: "Your note",
                                message: "Hot take...",
                                isActive: false,
                                isYourNote: true
                            )
                            
                            // Map
                            MapPog()
                            
                            // Other users with notes
                            NotesPog(
                                avatarImage: IGMock.users[1].avatarImage,
                                username: IGMock.users[1].username,
                                message: "🔥🔥🔥",
                                isActive: true,
                                isYourNote: false
                            )
                            
                            NotesPog(
                                avatarImage: IGMock.users[2].avatarImage,
                                username: IGMock.users[2].username,
                                message: "In NYC\ntonight",
                                isActive: true,
                                isYourNote: false
                            )
                            
                            NotesPog(
                                avatarImage: IGMock.users[3].avatarImage,
                                username: IGMock.users[3].username,
                                message: "I need\nsong recs",
                                isActive: false,
                                isYourNote: false
                            )
                            
                            NotesPog(
                                avatarImage: IGMock.users[4].avatarImage,
                                username: IGMock.users[4].username,
                                message: "Vivian + 2\nnearby",
                                isActive: true,
                                isYourNote: false
                            )
                            
                            NotesPog(
                                avatarImage: IGMock.users[5].avatarImage,
                                username: IGMock.users[5].username,
                                message: "🎵🎧",
                                isActive: true,
                                isYourNote: false
                            )
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 40)  // Space for bubbles above
                    }
                    .frame(height: 160)
                    
                    // Messages header
                    HStack {
                        Text("Messages")
                            .font(IGTypography.heading2)
                            .foregroundStyle(IGColor.textPrimary)
                        
                        Spacer()
                        
                        Button("Requests") {
                            // Requests
                        }
                        .font(IGTypography.body1Bold)
                        .foregroundStyle(Color(hex: "3849DA"))
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 20)
                    .padding(.bottom, 16)
                    
                        // Thread list
                        LazyVStack(spacing: 0) {
                            ForEach(Array(sortedUsers.enumerated()), id: \.element.id) { index, user in
                                DirectThreadRow(user: user, messageIndex: index)
                            }
                        }
                    }
                    .onChange(of: app.directScrollToTopTrigger) { _, _ in
                        withAnimation(.easeInOut(duration: IGAnimation.fastOut)) {
                            proxy.scrollTo("direct_top", anchor: .top)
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
                    let clampedOffset = max(-104, newOffset)
                    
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
            
            // Custom header overlay
            ZStack(alignment: .bottom) {
                IGColor.background
                
                // Title - centered
                HStack(spacing: 4) {
                    Text("aimi.allover")
                        .font(IGTypography.heading1)
                        .foregroundStyle(IGColor.textPrimary)
                    
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(IGColor.textPrimary)
                }
                .frame(maxWidth: .infinity)
                .padding(.bottom, 10)
                
                // Side buttons - bottom-aligned with 16pt padding
                HStack(alignment: .bottom, spacing: 0) {
                    // Left button - AI Studio
                    Button {
                        // AI Studio
                    } label: {
                        IGIcon.icon("AI Studio", size: 24)
                            .foregroundStyle(IGColor.textPrimary)
                    }
                    .padding(.leading, 16)
                    .padding(.bottom, 10)
                    
                    Spacer()
                    
                    // Right button - Compose
                    Button {
                        // Compose
                    } label: {
                        IGIcon.icon("compose", size: 24)
                            .foregroundStyle(IGColor.textPrimary)
                    }
                    .padding(.trailing, 16)
                    .padding(.bottom, 10)
                }
            }
            .frame(height: IGSize.headerHeight)
            .offset(y: headerOffset)
        }
        .ignoresSafeArea(edges: .top)
    }
}

struct DirectThreadRow: View {
    let user: IGUser
    let messageIndex: Int
    @State private var unread: Bool = Bool.random()
    @State private var online: Bool = Bool.random()
    
    // Diverse messages and timestamps with recency minutes
    private var messageData: (message: String, time: String, recencyMinutes: Int) {
        let messages: [(String, String, Int)] = [
            ("Hey! How's it going?", "5m", 5),
            ("Sent a reel by @foodnetwork", "12m", 12),
            ("Just saw this and thought of you", "18m", 18),
            ("That sounds amazing", "25m", 25),
            ("Can't wait to see you", "32m", 32),
            ("Sent a reel by @natgeo", "45m", 45),
            ("Sent a reel by @spotify", "52m", 52),
            ("When are you thinking of going", "1h", 60),
            ("Are you free this weekend", "1h", 75),
            ("Loved the photos you posted", "2h", 120),
            ("Sent a reel by @nike", "2h", 135),
            ("Did you see what happened", "3h", 180),
            ("Let me know when you're ready", "4h", 240),
            ("Sent a reel by @thenewyorker", "5h", 300),
            ("Thanks for the recommendation", "6h", 360),
            ("That was so helpful", "12h", 720),
            ("Sent a reel by @vogue", "1d", 1440),
            ("Looking forward to catching up", "2d", 2880),
            ("Hope you're doing well", "3d", 4320),
            ("Sent a reel by @nasa", "1w", 10080)
        ]
        return messages[messageIndex % messages.count]
    }
    
    var body: some View {
        HStack(spacing: 12) {
            // Avatar
            ZStack(alignment: .bottomTrailing) {
                if let avatarImage = user.avatarImage {
                    BundleImage(name: avatarImage)
                        .scaledToFill()
                        .frame(width: 56, height: 56)
                        .clipShape(Circle())
                } else {
                    Circle()
                        .fill(IGColor.surfaceEmphasized)
                        .frame(width: 56, height: 56)
                        .overlay(
                            Text(String(user.username.prefix(1)).uppercased())
                                .font(.system(size: 20, weight: .medium))
                                .foregroundStyle(IGColor.textSecondary)
                        )
                }
                
                // Online indicator
                if online {
                    Circle()
                        .fill(Color(hex: "1CD164"))
                        .frame(width: 14, height: 14)
                        .overlay(
                            Circle()
                                .stroke(IGColor.background, lineWidth: 3)
                        )
                }
            }
            
            // Content
            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Text(user.username)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(IGColor.textPrimary)
                        .lineLimit(1)
                    
                    if user.isVerified {
                        IGIcon.icon("verified", size: 12)
                            .foregroundStyle(IGColor.textPrimary)
                    }
                }
                
                HStack(spacing: 4) {
                    Text(messageData.message)
                        .font(.system(size: 14, weight: unread ? .medium : .regular))
                        .foregroundStyle(unread ? IGColor.textPrimary : IGColor.textSecondary)
                        .lineLimit(1)
                    
                    Text("· \(messageData.time)")
                        .font(.system(size: 14, weight: unread ? .medium : .regular))
                        .foregroundStyle(IGColor.textSecondary)
                        .fixedSize()
                }
            }
            
            Spacer()
            
            // Unread indicator
            if unread {
                Circle()
                    .fill(Color(hex: "3849DA"))
                    .frame(width: 8, height: 8)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(IGColor.background)
        .contentShape(Rectangle())
    }
}

// MARK: - Notes Pog Component
struct NotesPog: View {
    let avatarImage: String?
    let username: String
    let message: String
    let isActive: Bool
    let isYourNote: Bool
    
    var body: some View {
        ZStack(alignment: .bottom) {
            // Main content - fixed position
            VStack(spacing: 8) {
                // Avatar with active dot
                ZStack(alignment: .bottomTrailing) {
                    Circle()
                        .fill(Color(hex: "F1F1F1"))
                        .frame(width: 74, height: 74)
                    
                    if let avatarImage = avatarImage {
                        BundleImage(name: avatarImage)
                            .scaledToFill()
                            .frame(width: 74, height: 74)
                            .clipShape(Circle())
                    }
                    
                    // Active dot
                    if isActive {
                        Circle()
                            .fill(Color(hex: "1CD164"))
                            .frame(width: 14, height: 14)
                            .overlay(
                                Circle()
                                    .stroke(IGColor.background, lineWidth: 3)
                            )
                            .offset(x: -8, y: -3)
                    }
                }
                
                Text(username)
                    .font(IGTypography.body2)
                    .foregroundStyle(isYourNote ? IGColor.textSecondary : IGColor.textPrimary)
                    .lineLimit(1)
                    .frame(width: 74)
            }
            
            // Thought bubble - absolutely positioned, bottom aligned
            VStack(alignment: .leading, spacing: -4) {
                // Main bubble container with shadow
                ZStack(alignment: .bottomLeading) {
                    // Main text bubble
                    Text(message)
                        .font(IGTypography.body2)
                        .foregroundStyle(isYourNote ? IGColor.textSecondary : IGColor.textPrimary)
                        .multilineTextAlignment(.center)
                        .lineLimit(3)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 14)
                        .padding(.vertical, 12)
                        .background(.white)
                        .cornerRadius(18)
                    
                    // First circle integrated under same shadow
                    Circle()
                        .fill(.white)
                        .frame(width: 12, height: 12)
                        .offset(x: 10, y: 4)
                }
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
                
                // Second smaller circle positioned separately
                Circle()
                    .fill(.white)
                    .frame(width: 6, height: 6)
                    .shadow(color: .black.opacity(0.08), radius: 1, x: 0, y: 1)
                    .offset(x: 18, y: 10)
            }
            .offset(y: -78)  // Position bubble to overlap pog
        }
    }
}

// MARK: - Map Pog Component
struct MapPog: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            // Main content - fixed position
            VStack(spacing: 8) {
                // Map pog with image
                BundleImage(name: "map pog.png")
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 74, height: 74)
                    .clipShape(Circle())
                
                Text("Map")
                    .font(IGTypography.body2)
                    .foregroundStyle(IGColor.textPrimary)
                    .lineLimit(1)
                    .frame(width: 74)
            }
            
            // Thought bubble - absolutely positioned, bottom aligned
            VStack(alignment: .leading, spacing: -4) {
                // Main bubble container with shadow
                ZStack(alignment: .bottomLeading) {
                    // Main text bubble
                    HStack(alignment: .top, spacing: 4) {
                        IGIcon.icon("location-arrow", size: 8)
                            .foregroundStyle(IGColor.textPrimary)
                            .padding(.top, 2)
                        
                        VStack(alignment: .leading, spacing: 0) {
                            Text("Jake + 2")
                                .font(IGTypography.body2Bold)
                                .foregroundStyle(IGColor.textPrimary)
                            Text("nearby")
                                .font(IGTypography.body2)
                                .foregroundStyle(IGColor.textPrimary)
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 12)
                    .background(.white)
                    .cornerRadius(18)
                    
                    // First circle integrated under same shadow
                    Circle()
                        .fill(.white)
                        .frame(width: 12, height: 12)
                        .offset(x: 10, y: 4)
                }
                .shadow(color: .black.opacity(0.1), radius: 8, x: 0, y: 2)
                
                // Second smaller circle positioned separately
                Circle()
                    .fill(.white)
                    .frame(width: 6, height: 6)
                    .shadow(color: .black.opacity(0.08), radius: 1, x: 0, y: 1)
                    .offset(x: 18, y: 10)
            }
            .offset(y: -78)  // Position bubble to overlap pog
        }
    }
}
