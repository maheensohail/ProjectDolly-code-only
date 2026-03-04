//
//  BodyTextView.swift
//  Project Dolly
//
//  Instagram Notifications - Body text components
//  Notification text with badging and social context
//

import SwiftUI

// MARK: - Body Text View

struct BodyTextView: View {
    let bodyText: [BodyText]
    let notification: InstagramNotification
    
    private var hasTitle: Bool {
        notification.type.category != .xmeta
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            // Title line
            if hasTitle {
                Text(notification.notificationTitle)
                    .font(IGTypography.body1Bold)
                    .foregroundColor(IGColor.textPrimary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            // Body Content
            bodyContent
            
            // Social context (timestamp + context)
            metaContent
        }
        .multilineTextAlignment(.leading)
    }
    
    @ViewBuilder
    private var bodyContent: some View {
        let bodyString = notification.notificationBody
        
        if notification.type.category == .xmeta {
            // Threads notification logic
            if let additionalUsers = notification.additionalUsers, !additionalUsers.isEmpty {
                let user1 = notification.user.username
                let user2 = additionalUsers[0].username
                
                (Text(user1).font(IGTypography.body1Bold) +
                 Text(" and ").font(IGTypography.body1) +
                 Text(user2).font(IGTypography.body1Bold) +
                 Text(" posted on Threads for the first time").font(IGTypography.body1))
                .foregroundColor(IGColor.textPrimary)
                .lineSpacing(2)
            } else {
                (Text(notification.user.username).font(IGTypography.body1Bold) +
                 Text(" posted on Threads for the first time").font(IGTypography.body1))
                .foregroundColor(IGColor.textPrimary)
                .lineSpacing(2)
            }
        } else if notification.socialContext != nil {
            // For notifications with social context, just show the body string
            Text(bodyString)
                .font(IGTypography.body1)
                .foregroundColor(IGColor.textPrimary)
                .lineSpacing(2)
        } else {
            // For notifications without social context, show body + timestamp
            (Text(bodyString)
                .font(IGTypography.body1)
                .foregroundColor(IGColor.textPrimary) +
             Text(" \(notification.timeAgo)")
                .font(IGTypography.body2)
                .baselineOffset(0.5)
                .foregroundColor(IGColor.textSecondary))
            .lineSpacing(2)
        }
    }
    
    @ViewBuilder
    private var metaContent: some View {
        if let socialContext = notification.socialContext {
            let timestampString = "\(notification.timeAgo)"
            let nbsp = "\u{00A0}"
            
            let completeString = "\(timestampString)\(nbsp)•\(nbsp)\(socialContext)"
            
            Text(completeString)
                .font(IGTypography.body2)
                .foregroundColor(IGColor.textSecondary)
        }
    }
}

// MARK: - Blue Dot (for unread notifications)

struct BlueDot: View {
    var body: some View {
        Circle()
            .fill(IGColor.badgeBlue)
            .frame(width: 6, height: 6)
    }
}



