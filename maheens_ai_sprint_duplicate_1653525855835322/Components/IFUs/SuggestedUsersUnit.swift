//
//  SuggestedUsersUnit.swift
//  Project Dolly
//
//  Suggested Users Unit (SU) - In-Feed Unit
//  Horizontal scrolling cards showing accounts to follow
//

import SwiftUI

// MARK: - Suggested Users Unit (SU)

/// Suggested Users Unit
/// Horizontal scrolling cards showing accounts to follow
/// Shows 2 full cards + peek of 3rd card
/// Cards: 104pt avatar, username, social string, Follow button, dismiss X
struct SuggestedUsersUnit: View {
    let users: [IGUser]
    @State private var dismissedUsers: Set<String> = []
    
    var visibleUsers: [IGUser] {
        users.filter { !dismissedUsers.contains($0.username) }.prefix(6).map { $0 }
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            // Header
            HStack(alignment: .center) {
                Text("Suggested for you")
                    .font(IGTypography.body1Bold)
                    .foregroundStyle(IGColor.textPrimary)
                
                Spacer()
                
                Button {
                    // Navigate to see all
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
                    
                    ForEach(visibleUsers) { user in
                        SuggestedUserCard(user: user) {
                            dismissedUsers.insert(user.username)
                        }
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

// MARK: - Suggested User Card

/// Individual user card within Suggested Users Unit
/// Features:
/// - 104pt circular avatar
/// - Username with 4pt padding above
/// - Diagonal facepile (2 avatars, 16pt each)
/// - Social string: "Followed by [user] + X others"
/// - Follow/Following button (32pt height)
/// - Dismiss X button (top-right)
struct SuggestedUserCard: View {
    let user: IGUser
    let onDismiss: () -> Void
    @State private var isFollowing: Bool = false
    @State private var isDismissing: Bool = false
    
    // Generate stable facepile avatars based on user
    private var facepileAvatars: (String, String) {
        let hash = abs(user.username.hashValue)
        let avatar1Index = (hash % 20) + 1
        let avatar2Index = ((hash / 20) % 20) + 1
        return ("avatar_\(avatar1Index).png", "avatar_\(avatar2Index).png")
    }
    
    // Calculate card dimensions (fluid height, fixed width)
    private var cardWidth: CGFloat {
        let screenWidth = UIScreen.main.bounds.width
        let peekAmount: CGFloat = 10
        let cardSpacing: CGFloat = 12
        let horizontalPadding: CGFloat = IGSpacing.medium * 2  // 32pt total (16pt each side)
        
        // 2 full cards + 10pt peek of 3rd card
        let availableWidth = screenWidth - horizontalPadding - (cardSpacing * 2) - peekAmount
        return availableWidth / 2
    }
    
    var body: some View {
        VStack(spacing: 0) {
            VStack(spacing: 8) {
                // Avatar (104x104) with top padding
                if let avatarImage = user.avatarImage {
                    BundleImage(name: avatarImage)
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 104, height: 104)
                        .clipShape(Circle())
                } else {
                    Circle()
                        .fill(Color.gray)
                        .frame(width: 104, height: 104)
                }
                
                // Account name with 4pt padding above
                Text(user.username)
                    .font(IGTypography.body1Bold)
                    .foregroundStyle(IGColor.textPrimary)
                    .lineLimit(1)
                    .padding(.top, 4)
                
                // Social string with facepile
                HStack(alignment: .top, spacing: 10) {
                    // Diagonal facepile (24x24pt square) - stable avatars per user
                    let avatars = facepileAvatars
                    ZStack(alignment: .topLeading) {
                        // Second avatar (top right)
                        BundleImage(name: avatars.1)
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 16, height: 16)
                            .clipShape(Circle())
                            .overlay(
                                Circle()
                                    .stroke(Color.white, lineWidth: 1.5)
                            )
                            .offset(x: 8, y: 0)
                        
                        // First avatar (bottom left, in front)
                        BundleImage(name: avatars.0)
                            .aspectRatio(contentMode: .fill)
                            .frame(width: 16, height: 16)
                            .clipShape(Circle())
                            .overlay(
                                Circle()
                                    .stroke(Color.white, lineWidth: 1.5)
                            )
                            .offset(x: 0, y: 8)
                            .zIndex(1)
                    }
                    .frame(width: 24, height: 24)
                    .padding(.top, 2)
                    
                    // Generate unique social string per user
                    let socialString = generateSocialString(for: user)
                    Text("Followed by \(socialString.name) + \(socialString.count) others")
                        .font(IGTypography.body2)
                        .foregroundStyle(IGColor.textSecondary)
                        .lineLimit(2)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                // Follow button with 2pt top padding
                Button {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        isFollowing.toggle()
                    }
                } label: {
                    Text(isFollowing ? "Following" : "Follow")
                        .font(IGTypography.body1Bold)
                        .foregroundStyle(isFollowing ? IGColor.textPrimary : .white)
                        .fixedSize(horizontal: true, vertical: false)
                        .frame(maxWidth: .infinity)
                        .frame(height: 32)
                        .background(isFollowing ? Color(hex: "F3F5F7") : IGColor.accentPrimary)
                        .cornerRadius(8)
                        .animation(.easeInOut(duration: 0.2), value: isFollowing)
                }
                .padding(.top, 2)
            }
            .padding(.top, 8)
            .padding(.horizontal, 12)
            .padding(.bottom, 12)
        }
        .frame(width: cardWidth)
        .background(Color.white)
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(IGColor.lineDivider, lineWidth: 1)
        )
        .overlay(alignment: .topTrailing) {
            // Close button (X)
            Button {
                withAnimation(.easeOut(duration: 0.3)) {
                    isDismissing = true
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        onDismiss()
                    }
                }
            } label: {
                IGIcon.icon("x", size: 12)
                    .foregroundColor(.black)
            }
            .padding(.top, 12)
            .padding(.trailing, 12)
        }
        .opacity(isDismissing ? 0 : 1)
    }
    
    private func generateSocialString(for user: IGUser) -> (name: String, count: Int) {
        let names = ["j_f_w", "sara.designs", "mike_photo", "emma.art", "alex.dev", "riley_creative"]
        let counts = [3, 5, 7, 12, 8, 4]
        let hash = abs(user.username.hashValue)
        let index = hash % names.count
        return (names[index], counts[index])
    }
}

