//
//  StoryTrayView.swift
//  Project Dolly
//

import SwiftUI

struct StoryTrayView: View {
    let users: [IGUser]
    @EnvironmentObject var app: IGAppState

    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(alignment: .top, spacing: 12) {
                // Your Story (self-pog) - with + button and hidden ring
                StoryPogView(
                    avatarImage: users.first?.avatarImage,
                    username: "Your story",
                    ringType: .hidden,
                    isYourStory: true,
                    userId: users.first?.id.uuidString ?? "self"
                )
                .environmentObject(app)
                
                // Other users' stories - with visible rings (skip self user at index 0)
                ForEach(Array(users.enumerated()), id: \.element.id) { index, user in
                    if index != 0 {  // Skip self user
                        let hasSeen = app.seenStoryUserIds.contains(user.username)
                        let ringType: StoryRingType = hasSeen ? .seen : ((index == 4 || index == 17) ? .live : .normal)
                        
                        StoryPogView(
                            avatarImage: user.avatarImage,
                            username: user.username,
                            ringType: ringType,
                            isYourStory: false,
                            userId: user.username  // Use username for story mapping
                        )
                        .environmentObject(app)
                    }
                }
            }
            .padding(.horizontal, 9)
            .padding(.top, 8)
            .padding(.bottom, 0)
            .background(Color.white)
        }
    }
}

// MARK: - Story Ring Type
enum StoryRingType {
    case hidden   // 0% opacity (for self-pog)
    case normal   // Regular story ring
    case live     // Live streaming ring
    case seen     // Seen story (grey ring)
}

// MARK: - Story Pog Component
/// Base component for story pogs: 78pt pog, 92pt ring, consistent alignment
struct StoryPogView: View {
    let avatarImage: String?
    let username: String
    let ringType: StoryRingType
    let isYourStory: Bool
    let userId: String
    @EnvironmentObject var app: IGAppState
    
    var body: some View {
        GeometryReader { geometry in
            VStack(spacing: 6) {
                ZStack {
                    // Ring - 92pt (type determines which asset and opacity/color)
                    Group {
                        switch ringType {
                        case .hidden:
                            loadRingImage("Ring", size: 92)
                                .opacity(0.0)
                        case .normal:
                            loadRingImage("Ring", size: 92)
                                .opacity(1.0)
                        case .live:
                            loadRingImage("ring-live", size: 92)
                                .opacity(1.0)
                        case .seen:
                            // Grey ring for seen stories - uses ring-grey asset
                            loadRingImage("Ring-grey", size: 92)
                                .opacity(1.0)
                        }
                    }
                    
                    // Avatar - 78pt pog
                    Circle()
                        .fill(IGColor.surfaceEmphasized)
                        .frame(width: 78, height: 78)
                        .overlay(
                            Group {
                                if let avatarImage = avatarImage {
                                    BundleImage(name: avatarImage)
                                        .scaledToFill()
                                        .clipShape(Circle())
                                } else {
                                    Text(String(username.prefix(1)).uppercased())
                                        .font(IGFont.body(weight: .medium))
                                        .foregroundStyle(IGColor.textSecondary)
                                }
                            }
                        )
                    
                    // + button (only for self-pog)
                    if isYourStory {
                        Circle()
                            .fill(Color.black)
                            .frame(width: 22, height: 22)
                            .overlay(
                                Image(systemName: "plus")
                                    .font(.system(size: 12, weight: .bold))
                                    .foregroundStyle(.white)
                            )
                            .overlay(
                                Circle()
                                    .stroke(IGColor.background, lineWidth: 2)
                            )
                            .offset(x: 28, y: 28)  // Bottom-right of 78pt circle
                    }
                }
                .frame(width: 92, height: 92)  // Container size for ring
                
                // Username
                Text(username)
                    .font(IGTypography.body2)
                    .foregroundStyle(isYourStory ? IGColor.textSecondary : IGColor.textPrimary)
                    .lineLimit(1)
                    .frame(width: 92, alignment: .center)
            }
            .frame(width: 92)
            .contentShape(Rectangle())
            .onTapGesture {
                // Use tap gesture for immediate response
                let frame = geometry.frame(in: .global)
                
                if isYourStory {
                    // Self pog → Stories Live Camera
                    app.showStoriesLiveCamera = true
                } else {
                    // Other pogs → Stories Viewer
                    app.selectedStoryPogFrame = frame
                    app.selectedStoryUserId = userId
                    app.showStoriesViewer = true
                }
            }
        }
        .frame(width: 92, height: 130)
    }
    
    // Helper to load ring images with original colors (not template mode)
    private func loadRingImage(_ name: String, size: CGFloat) -> some View {
        let scale = Int(UIScreen.main.scale)
        let scaledNames = scale == 3 ? ["\(name)@3x", "\(name)@2x", name] :
                         scale == 2 ? ["\(name)@2x", name] : [name]
        
        // Try PNG files with original rendering mode
        for scaledName in scaledNames {
            if let path = Bundle.main.path(forResource: scaledName, ofType: "png"),
               let uiImage = UIImage(contentsOfFile: path) {
                return AnyView(
                    Image(uiImage: uiImage)
                        .resizable()
                        .renderingMode(.original)  // Preserve original colors
                        .aspectRatio(contentMode: .fit)
                        .frame(width: size, height: size)
                )
            }
        }
        
        // Fallback to empty view if not found
        return AnyView(EmptyView())
    }
}
