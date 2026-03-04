//
//  UASSheet.swift
//  Project Dolly
//
//  Unified Attribution System Sheet
//  Shows tagged accounts/products/events when tapping UAS indicator
//

import SwiftUI

// MARK: - UAS Sheet
/// Bottom sheet that displays attribution items (accounts, products, events)
/// Similar presentation to Comments/Share sheets
struct UASSheet: View {
    let attribution: UASAttribution
    @Environment(\.dismiss) private var dismiss
    @State private var followingSet: Set<String> = []  // Track followed usernames
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                Text(attribution.type.sheetTitle)
                    .font(IGTypography.labelBold)
                    .foregroundStyle(IGColor.textPrimary)
                    .frame(maxWidth: .infinity)
                    .padding(.horizontal, 16)
                    .padding(.top, 24)
                    .padding(.bottom, 16)
                
                // Attribution items list
                ScrollView {
                    VStack(spacing: 10) {  // 10pt between items
                        ForEach(attribution.items) { item in
                            attributionItemView(item)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    .padding(.bottom, 16)  // Bottom padding for last item
                }
                .scrollIndicators(.hidden)
            }
            .background(Color(.systemBackground))
        }
    }
    
    // MARK: - Attribution Item View
    @ViewBuilder
    private func attributionItemView(_ item: UASAttributionItem) -> some View {
        switch item.type {
        case .accounts:
            accountItemView(item)
        case .products:
            productItemView(item)
        case .events:
            eventItemView(item)
        }
    }
    
    // MARK: - Account Item
    @ViewBuilder
    private func accountItemView(_ item: UASAttributionItem) -> some View {
        let username = item.username ?? ""
        let isFollowing = followingSet.contains(username)
        
        HStack(spacing: IGSpacing.medium) {
            // Avatar (tappable for profile)
            Button {
                // Navigate to profile (future implementation)
            } label: {
                if let avatarImage = item.avatarImage {
                    BundleImage(name: avatarImage)
                        .scaledToFill()
                        .frame(width: 44, height: 44)
                        .clipShape(Circle())
                } else {
                    Circle()
                        .fill(IGColor.surfaceEmphasized)
                        .frame(width: 44, height: 44)
                        .overlay(
                            Text(String(username.prefix(1).uppercased()))
                                .font(IGTypography.body1Bold)
                                .foregroundStyle(IGColor.textSecondary)
                        )
                }
            }
            .buttonStyle(.plain)
            
            // Username and display name (tappable for profile)
            Button {
                // Navigate to profile (future implementation)
            } label: {
                VStack(alignment: .leading, spacing: 2) {
                    HStack(spacing: 4) {
                        Text(username)
                            .font(IGTypography.body1Bold)
                            .foregroundStyle(IGColor.textPrimary)
                        
                        if item.isVerified {
                            IGIcon.icon("verified", size: 12)
                                .foregroundStyle(IGColor.textPrimary)
                        }
                    }
                    
                    if let displayName = item.displayName {
                        Text(displayName)
                            .font(IGTypography.body1)
                            .foregroundStyle(IGColor.textSecondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .buttonStyle(.plain)
            
            // Follow button (functional toggle)
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    if isFollowing {
                        followingSet.remove(username)
                    } else {
                        followingSet.insert(username)
                    }
                }
            } label: {
                Text(isFollowing ? "Following" : "Follow")
                    .font(IGTypography.body1Bold)
                    .foregroundStyle(isFollowing ? IGColor.textPrimary : Color.white)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 7)
                    .background(isFollowing ? IGColor.textSecondary.opacity(0.15) : IGColor.accentPrimary)
                    .cornerRadius(8)
            }
            .buttonStyle(.igPress)
        }
        .padding(.vertical, IGSpacing.small)
    }
    
    // MARK: - Product Item (future implementation)
    @ViewBuilder
    private func productItemView(_ item: UASAttributionItem) -> some View {
        Button {
            // Navigate to product (future implementation)
        } label: {
            HStack(spacing: IGSpacing.medium) {
                // Product image placeholder
                Rectangle()
                    .fill(IGColor.surfaceEmphasized)
                    .frame(width: 44, height: 44)
                    .cornerRadius(4)
                
                Text(item.productName ?? "")
                    .font(IGTypography.body1Bold)
                    .foregroundStyle(IGColor.textPrimary)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(IGColor.textSecondary)
            }
            .padding(.vertical, IGSpacing.small)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Event Item (future implementation)
    @ViewBuilder
    private func eventItemView(_ item: UASAttributionItem) -> some View {
        Button {
            // Navigate to event (future implementation)
        } label: {
            HStack(spacing: IGSpacing.medium) {
                // Event icon
                ZStack {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(IGColor.surfaceEmphasized)
                        .frame(width: 44, height: 44)
                    
                    IGIcon.icon("calendar", size: 20)
                        .foregroundStyle(IGColor.textPrimary)
                }
                
                VStack(alignment: .leading, spacing: 2) {
                    Text(item.eventName ?? "")
                        .font(IGTypography.body1Bold)
                        .foregroundStyle(IGColor.textPrimary)
                    
                    if let date = item.eventDate {
                        Text(date)
                            .font(IGTypography.body2)
                            .foregroundStyle(IGColor.textSecondary)
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(IGColor.textSecondary)
            }
            .padding(.vertical, IGSpacing.small)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
}

