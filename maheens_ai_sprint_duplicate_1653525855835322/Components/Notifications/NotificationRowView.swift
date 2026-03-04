//
//  NotificationRowView.swift
//  Project Dolly
//
//  Instagram Notifications - Complete notification row
//  Assembles left addon, body text, right addon, and bottom addon
//

import SwiftUI

// MARK: - Notification Row View

struct NotificationRowView: View {
    let notification: InstagramNotification
    let isInHighlightsSection: Bool
    let onTap: () -> Void
    @State private var isCellPressed = false
    
    init(notification: InstagramNotification, isInHighlightsSection: Bool, onTap: @escaping () -> Void = {}) {
        self.notification = notification
        self.isInHighlightsSection = isInHighlightsSection
        self.onTap = onTap
    }
    
    // Computed properties for cell configuration
    private var isComment: Bool {
        notification.type.category == .comment
    }
    
    private var shouldHighlightBackground: Bool {
        isInHighlightsSection && !notification.isRead
    }
    
    private var highlightBackgroundColor: Color {
        return IGColor.temporaryBackground
    }
    
    private var isFriendingWithContext: Bool {
        notification.type.category == .friending && notification.socialContext != nil
    }
    
    private var hasBottomAddon: Bool {
        notification.cellStructure.bottomAddon != nil
    }
    
    // Two-line cells (4pt padding): Simple notifications
    // Eight-pt padding needed for: Comments, cells with bottom addons, friending with context
    private var isTwoLineCell: Bool {
        !hasBottomAddon && !isComment && !isFriendingWithContext
    }
    
    var body: some View {
        return ZStack {
            // Background that doesn't scale
            Rectangle()
                .fill(shouldHighlightBackground ? highlightBackgroundColor : IGColor.background)
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            // Content that scales
            HStack(alignment: .center, spacing: 0) {
                VStack(alignment: .leading, spacing: IGSpacing.xsmall) {
                    // Use top alignment for comments or friending with social context
                    let useTopAlignmentForLeft = isComment || isFriendingWithContext
                    let leftAddonPadding: CGFloat = (isComment || isFriendingWithContext) ? 4 : 0
                    
                    // Right addon uses top alignment for comments
                    let useTopAlignmentForRight = isComment
                    let rightAddonPadding: CGFloat = isComment ? 2 : 0
                    
                    // Body text alignment: top for comments, center for everything else
                    let useTopAlignmentForBody = isComment
                    
                    HStack(alignment: .top, spacing: IGSpacing.small) {
                        // Left addon - profile photo, face pile, icon, or app icon
                        if let leftAddon = notification.cellStructure.leftAddon.first {
                            if useTopAlignmentForLeft {
                                // Top aligned with padding
                                LeftAddonView(addon: leftAddon, notification: notification, isInHighlightsSection: isInHighlightsSection)
                                    .padding(.top, leftAddonPadding)
                            } else {
                                // Center aligned
                                VStack {
                                    Spacer()
                                    LeftAddonView(addon: leftAddon, notification: notification, isInHighlightsSection: isInHighlightsSection)
                                    Spacer()
                                }
                            }
                        }
                        
                        // Body text content
                        let hasVisibleRightAddon = notification.cellStructure.rightAddon.first?.type != RightAddon.RightAddonType.none
                        
                        if hasVisibleRightAddon {
                            // Standard layout with thumbnail/buttons on the right
                            HStack(alignment: useTopAlignmentForBody ? .top : .center, spacing: IGSpacing.xsmall) {
                                BodyTextView(
                                    bodyText: notification.cellStructure.bodyText,
                                    notification: notification
                                )
                                
                                Spacer()
                                
                                // Right addon - thumbnail, buttons, icon, or none
                                if let rightAddon = notification.cellStructure.rightAddon.first {
                                    if useTopAlignmentForRight {
                                        // Top aligned with padding
                                        RightAddonView(addon: rightAddon, notification: notification)
                                            .padding(.top, rightAddonPadding)
                                    } else {
                                        // Center aligned
                                        VStack {
                                            Spacer()
                                            RightAddonView(addon: rightAddon, notification: notification)
                                            Spacer()
                                        }
                                    }
                                }
                            }
                        } else {
                            // Full-width layout when no thumbnail
                            VStack {
                                Spacer()
                                BodyTextView(
                                    bodyText: notification.cellStructure.bodyText,
                                    notification: notification
                                )
                                .frame(maxWidth: .infinity, alignment: .leading)
                                Spacer()
                            }
                        }
                    }
                    
                    // Bottom addon - inline action bar
                    if let bottomAddon = notification.cellStructure.bottomAddon,
                       bottomAddon.type == .inlineActionBar {
                        BottomAddonView(addon: bottomAddon, notification: notification)
                            .padding(.leading, 44 + IGSpacing.small) // Align with body text
                    }
                }
            }
            .padding(.leading, IGSpacing.medium)
            .padding(.trailing, IGSpacing.medium)
            .padding(.vertical, isTwoLineCell ? IGSpacing.xxsmall : IGSpacing.xsmall)
            .scaleEffect(isCellPressed ? 0.98 : 1.0)
            .animation(.easeInOut(duration: 0.1), value: isCellPressed)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            withAnimation(.easeInOut(duration: 0.1)) {
                isCellPressed = true
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                withAnimation(.easeInOut(duration: 0.1)) {
                    isCellPressed = false
                }
            }
            onTap()
        }
    }
}



