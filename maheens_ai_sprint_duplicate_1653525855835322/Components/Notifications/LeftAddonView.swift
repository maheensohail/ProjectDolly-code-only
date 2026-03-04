//
//  LeftAddonView.swift
//  Project Dolly
//
//  Instagram Notifications - Left addon components
//  Profile photos, face piles, icons, and app icons
//

import SwiftUI

// MARK: - Left Addon View

struct LeftAddonView: View {
    let addon: LeftAddon
    let notification: InstagramNotification
    let isInHighlightsSection: Bool
    @State private var isPressed = false
    
    var body: some View {
        Group {
            switch addon.type {
            case .profilePhoto:
                ProfilePhotoView(
                    notification: notification,
                    variation: addon.variations?.first,
                    isInHighlightsSection: isInHighlightsSection
                )
            case .facePile:
                FacePileView(
                    notification: notification,
                    variation: addon.variations?.first,
                    isInHighlightsSection: isInHighlightsSection
                )
            case .icon:
                IconView(
                    background: addon.background,
                    iconAsset: addon.iconAsset
                )
            case .appIcon:
                AppIconView(
                    variation: addon.variations?.first
                )
            }
        }
        .scaleEffect(isPressed ? 0.95 : 1.0)
        .animation(.easeInOut(duration: 0.1), value: isPressed)
        .onTapGesture {
            withAnimation {
                isPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation {
                    isPressed = false
                }
            }
        }
    }
}

// MARK: - Profile Photo View

struct ProfilePhotoView: View {
    let notification: InstagramNotification
    let variation: LeftAddonVariation?
    let isInHighlightsSection: Bool
    
    var body: some View {
        ZStack {
            let shouldShowBadge = (variation?.badge == true) && !notification.isRead
            let effectiveStoryRing = variation?.storyRingType ?? StoryRingType.hidden
            
            // Main profile image
            let avatarImage = notification.user.profileImageURL
            if let uiImage = UIImage(named: avatarImage) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 44, height: 44)
                    .clipShape(Circle())
            } else {
                // Fallback placeholder
                Circle()
                    .fill(IGColor.surfaceEmphasized)
                    .frame(width: 44, height: 44)
                    .overlay(
                        Image(systemName: "person.circle.fill")
                            .font(.system(size: 32))
                            .foregroundColor(IGColor.textSecondary)
                    )
            }
            
            // Story ring
            if effectiveStoryRing != .hidden {
                if effectiveStoryRing == .normal {
                    Circle()
                        .inset(by: 0.9)
                        .stroke(
                            IGColor.maheens_ai_sprint_duplicate_1653525855835322Ring(),
                            lineWidth: 1.8
                        )
                        .frame(width: 52, height: 52)
                } else {
                    Circle()
                        .inset(by: 0.9)
                        .stroke(
                            LinearGradient(
                                colors: [IGColor.textSecondary, IGColor.textSecondary],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            ),
                            lineWidth: 1.8
                        )
                        .frame(width: 52, height: 52)
                }
            }
            
            // Badge (heart icon)
            if shouldShowBadge {
                badgeView
            }
        }
        .frame(width: 44, height: 44)
    }
    
    @ViewBuilder
    private var badgeView: some View {
        VStack {
            Spacer()
            HStack {
                Spacer()
                ZStack(alignment: .center) {
                    // Red heart background with border
                    Circle()
                        .fill(IGColor.like)
                        .frame(width: 18, height: 18)
                        .overlay(
                            Circle()
                                .stroke(
                                    isInHighlightsSection ? IGColor.temporaryBackground : IGColor.background,
                                    lineWidth: 2.44
                                )
                        )
                    
                    // Heart icon - filled version
                    if let heartImage = UIImage(named: "heart_filled_24 2") {
                        Image(uiImage: heartImage)
                            .resizable()
                            .renderingMode(.template)
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 10, height: 10)
                            .foregroundColor(.white)
                    } else {
                        Image(systemName: "heart.fill")
                            .font(.system(size: 8))
                            .foregroundColor(.white)
                    }
                }
                .frame(width: 18, height: 18)
                .offset(x: 1, y: 1)
            }
        }
        .frame(width: 44, height: 44)
    }
}

// MARK: - Face Pile View

struct FacePileView: View {
    let notification: InstagramNotification
    let variation: LeftAddonVariation?
    let isInHighlightsSection: Bool
    
    var body: some View {
        ZStack {
            let shouldShowBadge = (variation?.badge == true) && !notification.isRead
            
            // Background profile image (larger, positioned top-left)
            let avatarImage = notification.user.profileImageURL
            if let uiImage = UIImage(named: avatarImage) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 32, height: 32)
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .stroke(IGColor.background, lineWidth: 2)
                    )
                    .offset(x: -6, y: -6)
            }
            
            // Second profile image (same size, positioned bottom-right)
            if let additionalUsers = notification.additionalUsers,
               !additionalUsers.isEmpty {
                let avatarImage = additionalUsers[0].profileImageURL
                if let uiImage = UIImage(named: avatarImage) {
                Image(uiImage: uiImage)
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 32, height: 32)
                    .clipShape(Circle())
                    .overlay(
                        Circle()
                            .stroke(IGColor.background, lineWidth: 2)
                    )
                    .offset(x: 6, y: 6)
                }
            }
            
            // Single badge positioned on the foreground profile image
            if shouldShowBadge {
                VStack {
                    Spacer()
                    HStack {
                        Spacer()
                        ZStack(alignment: .center) {
                            // Red heart background with border
                            Circle()
                                .fill(IGColor.like)
                                .frame(width: 18, height: 18)
                                .overlay(
                                    Circle()
                                        .stroke(
                                            isInHighlightsSection ? IGColor.temporaryBackground : IGColor.background,
                                            lineWidth: 2.44
                                        )
                                )
                            
                            if let heartImage = UIImage(named: "heart_filled_24 2") {
                                Image(uiImage: heartImage)
                                    .resizable()
                                    .renderingMode(.template)
                                    .aspectRatio(contentMode: .fit)
                                    .frame(width: 10, height: 10)
                                    .foregroundColor(.white)
                            } else {
                                Image(systemName: "heart.fill")
                                    .font(.system(size: 8))
                                    .foregroundColor(.white)
                            }
                        }
                        .frame(width: 18, height: 18)
                        .offset(x: 6 + 2, y: 6 + 2)
                    }
                }
                .frame(width: 32, height: 32)
            }
        }
        .frame(width: 44, height: 44)
    }
}

// MARK: - Icon View

struct IconView: View {
    let background: String?
    let iconAsset: String?
    
    var body: some View {
        ZStack {
            // Background
            let bgColor: Color = {
                if background == "gray" {
                    return IGColor.surfaceEmphasized
                } else if background == "black" {
                    return IGColor.alwaysDark
                } else {
                    return IGColor.temporaryBackground
                }
            }()
            
            Circle()
                .fill(bgColor)
                .frame(width: 44, height: 44)
            
            // Icon
            if let icon = iconAsset, !icon.isEmpty {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(IGColor.textInverse)
            } else {
                Image(systemName: "bell.badge.fill")
                    .font(.system(size: 18, weight: .medium))
                    .foregroundColor(IGColor.textPrimary)
            }
        }
    }
}

// MARK: - App Icon View

struct AppIconView: View {
    let variation: LeftAddonVariation?
    
    var body: some View {
        ZStack {
            // Threads uses a special asset, others use colored circles
            if variation?.app == .threads {
                // Use Threads icon if available
                Circle()
                    .fill(IGColor.alwaysDark)
                    .frame(width: 44, height: 44)
                
                Image(systemName: "at")
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
            } else {
                Circle()
                    .fill(appIconBackground(for: variation?.app))
                    .frame(width: 44, height: 44)
                
                Image(systemName: appIconSystemName(for: variation?.app))
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.white)
            }
        }
    }
    
    private func appIconBackground(for app: AppIconType?) -> Color {
        switch app {
        case .facebook:
            return Color(hex: "0095F6")
        case .threads:
            return IGColor.alwaysDark
        case .meta:
            return Color(hex: "7638FA")
        case .verified:
            return Color(hex: "0095F6")
        case .none:
            return IGColor.textSecondary
        }
    }
    
    private func appIconSystemName(for app: AppIconType?) -> String {
        switch app {
        case .facebook:
            return "person.2.fill"
        case .threads:
            return "at"
        case .meta:
            return "infinity"
        case .verified:
            return "checkmark.seal.fill"
        case .none:
            return "questionmark.circle.fill"
        }
    }
}



