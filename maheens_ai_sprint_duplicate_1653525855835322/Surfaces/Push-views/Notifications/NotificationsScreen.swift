//
//  NotificationsScreen.swift
//  Project Dolly
//
//  Instagram Notifications Feed
//  Integrated from Phil Li's notification feed prototype
//  Push-view presentation (slides from right, covers bottom nav)
//

import SwiftUI

struct NotificationsScreen: View {
    @EnvironmentObject var app: IGAppState
    @StateObject private var viewModel = NotificationsViewModel()
    @State private var scrollOffset: CGFloat = 0
    
    var body: some View {
        ZStack {
            IGColor.background
                .ignoresSafeArea()
            
            VStack(spacing: 0) {
                // Header
                headerView
                
                // Notifications list
                notificationsListView
            }
        }
    }
    
    private var headerView: some View {
        VStack(spacing: 0) {
            // Safe area spacer
            Color.clear
                .frame(height: 0)
                .frame(maxWidth: .infinity)
                .background(IGColor.background)
                .edgesIgnoringSafeArea(.top)
            
            // Nav bar content
            ZStack {
                // Back button on the left
                HStack {
                    Button(action: {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                            app.showNotifications = false
                        }
                    }) {
                        Image(systemName: "chevron.left")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(IGColor.textPrimary)
                            .frame(width: 44, height: 44)
                    }
                    Spacer()
                }
                
                // Centered title
                Text("Notifications")
                    .font(IGTypography.heading1)
                    .foregroundColor(IGColor.textPrimary)
            }
            .frame(height: 44)
            .padding(.horizontal, IGSpacing.medium)
            .background(IGColor.background)
        }
    }
    
    private var notificationsListView: some View {
        ScrollView {
            LazyVStack(spacing: 0, pinnedViews: []) {
                // Highlights section
                if !viewModel.highlightsNotifications.isEmpty {
                    VStack(alignment: .leading, spacing: 0) {
                        HStack {
                            Text("Highlights")
                                .font(IGTypography.labelBold)
                                .foregroundColor(IGColor.textPrimary)
                                .padding(.horizontal, IGSpacing.medium)
                                .padding(.top, IGSpacing.medium)
                                .padding(.bottom, IGSpacing.xsmall)
                            Spacer()
                        }
                        .background(IGColor.background)
                        
                        ForEach(viewModel.highlightsNotifications) { notification in
                            NotificationRowView(notification: notification, isInHighlightsSection: true) {
                                viewModel.markAsRead(notification)
                            }
                            .id("\(notification.id)-\(notification.isRead)")
                        }
                    }
                }
                
                // More section
                if !viewModel.moreNotifications.isEmpty {
                    VStack(alignment: .leading, spacing: 0) {
                        HStack {
                            Text("More")
                                .font(IGTypography.labelBold)
                                .foregroundColor(IGColor.textPrimary)
                                .padding(.horizontal, IGSpacing.medium)
                                .padding(.top, IGSpacing.medium)
                                .padding(.bottom, IGSpacing.xsmall)
                            Spacer()
                        }
                        .background(IGColor.background)
                        
                        ForEach(Array(viewModel.moreNotifications.enumerated()), id: \.element.id) { index, notification in
                            // First 2 unread notifications in More section can also get badge treatments
                            let unreadIndex = viewModel.moreNotifications.prefix(10).filter { !$0.isRead }.firstIndex(where: { $0.id == notification.id })
                            let shouldApplyBadging = unreadIndex != nil && unreadIndex! < 2
                            
                            NotificationRowView(notification: notification, isInHighlightsSection: shouldApplyBadging) {
                                viewModel.markAsRead(notification)
                            }
                            .id("\(notification.id)-\(notification.isRead)")
                        }
                    }
                }
            }
            .padding(.bottom, 32)
            .background(IGColor.background)
        }
        .background(IGColor.background)
        .refreshable {
            await viewModel.refresh()
        }
    }
}

// MARK: - Preview

