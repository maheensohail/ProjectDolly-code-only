//
//  NotificationsViewModel.swift
//  Project Dolly
//
//  Instagram Notifications - View model managing notification data and state
//  Integrated from Phil Li's notification feed prototype
//

import Foundation
import SwiftUI
import Combine

class NotificationsViewModel: ObservableObject {
    @Published var notifications: [InstagramNotification] = []
    @Published var highlightsNotifications: [InstagramNotification] = []
    @Published var moreNotifications: [InstagramNotification] = []
    @Published var isRefreshing = false
    
    init() {
        loadSampleNotifications()
        updateSectionNotifications()
    }
    
    func markAsRead(_ notification: InstagramNotification) {
        guard let index = notifications.firstIndex(where: { $0.id == notification.id }) else { return }
        
        objectWillChange.send()
        
        notifications[index] = InstagramNotification(
            id: notification.id,
            type: notification.type,
            user: notification.user,
            timestamp: notification.timestamp,
            isRead: true,
            post: notification.post,
            story: notification.story,
            comment: notification.comment,
            likeCount: notification.likeCount,
            additionalUsers: notification.additionalUsers,
            actionText: notification.actionText,
            socialContext: notification.socialContext
        )
        
        updateSectionNotifications()
    }
    
    func refresh() async {
        isRefreshing = true
        
        // Simulate network delay
        try? await Task.sleep(nanoseconds: 1_000_000_000)
        
        await MainActor.run {
            // Shuffle and update timestamps for demo
            notifications.shuffle()
            notifications = notifications.enumerated().map { index, notification in
                let newTimestamp = Date().addingTimeInterval(-Double.random(in: 180...21600))
                return InstagramNotification(
                    id: notification.id,
                    type: notification.type,
                    user: notification.user,
                    timestamp: newTimestamp,
                    isRead: Bool.random() ? notification.isRead : false,
                    post: notification.post,
                    story: notification.story,
                    comment: notification.comment,
                    likeCount: notification.likeCount,
                    additionalUsers: notification.additionalUsers,
                    actionText: notification.actionText,
                    socialContext: notification.socialContext
                )
            }
            
            updateSectionNotifications()
            isRefreshing = false
        }
    }
    
    private func updateSectionNotifications() {
        // Highlights: First 7 notifications with social context
        let notificationsWithSocialContext = notifications.filter { $0.socialContext != nil }
        let newHighlights = Array(notificationsWithSocialContext.prefix(7))
        
        // More: All notifications without social context
        let highlightIDs = Set(newHighlights.map { $0.id })
        let newMore = notifications
            .filter { !highlightIDs.contains($0.id) }
            .map { notification in
                InstagramNotification(
                    id: notification.id,
                    type: notification.type,
                    user: notification.user,
                    timestamp: notification.timestamp,
                    isRead: notification.isRead,
                    post: notification.post,
                    story: notification.story,
                    comment: notification.comment,
                    likeCount: notification.likeCount,
                    additionalUsers: notification.additionalUsers,
                    actionText: notification.actionText,
                    socialContext: nil
                )
            }
        
        highlightsNotifications = newHighlights
        moreNotifications = newMore
    }
    
    private func loadSampleNotifications() {
        // Sample users for notifications - using Phil's profile photos
        let sampleUsers = [
            NotificationUser(id: "1", username: "gwangurl77", displayName: "Gwan", profileImageURL: "Handle=gwangurl77", isVerified: true, isFollowing: true),
            NotificationUser(id: "2", username: "alo.daiane1", displayName: "Daiane", profileImageURL: "Handle=alo.daiane1", isVerified: false, isFollowing: false),
            NotificationUser(id: "3", username: "kalindi_rainbows", displayName: "Kalindi", profileImageURL: "Handle=kalindi_rainbows", isVerified: false, isFollowing: true),
            NotificationUser(id: "4", username: "paulo.amoda1", displayName: "Paulo", profileImageURL: "Handle=paulo.amoda1", isVerified: true, isFollowing: false),
            NotificationUser(id: "5", username: "princess_peace", displayName: "Princess", profileImageURL: "Handle=princess_peace", isVerified: false, isFollowing: true),
            NotificationUser(id: "6", username: "mika_florist45", displayName: "Mika", profileImageURL: "Handle=mika_florist45", isVerified: false, isFollowing: false)
        ]
        
        // Sample posts for notifications - using Phil's thumbnail photos
        let samplePosts = [
            NotificationPost(id: "post1", imageURL: "thumbnail", caption: "Beautiful sunset from my hike today! 🌅", timestamp: Date().addingTimeInterval(-3600)),
            NotificationPost(id: "post2", imageURL: "thumbnail 2", caption: "Morning coffee and a good book 📚", timestamp: Date().addingTimeInterval(-7200)),
            NotificationPost(id: "post3", imageURL: "thumbnail 3", caption: "Forest adventure with friends", timestamp: Date().addingTimeInterval(-10800)),
            NotificationPost(id: "post4", imageURL: "Type=Landscape", caption: "City lights at night", timestamp: Date().addingTimeInterval(-14400))
        ]
        
        // Sample stories for notifications
        let sampleStories = [
            NotificationStory(id: "story1", imageURL: "Type=Square", timestamp: Date().addingTimeInterval(-1800)),
            NotificationStory(id: "story2", imageURL: "Mixed media", timestamp: Date().addingTimeInterval(-3600)),
            NotificationStory(id: "story3", imageURL: "Video", timestamp: Date().addingTimeInterval(-5400))
        ]
        
        notifications = [
            // HIGHLIGHTS SECTION - Notifications with social context
            
            // Reel subscription (3 min ago)
            InstagramNotification(
                id: "reel_1",
                type: .subscription(.reel),
                user: NotificationUser(id: "jennifer", username: "jennifer.villanueva", displayName: "Jennifer", profileImageURL: "Handle=vasudaydreams", isVerified: false, isFollowing: true),
                timestamp: Date().addingTimeInterval(-180),
                isRead: false,
                post: NotificationPost(id: "reel1", imageURL: "1Mixed media", caption: "are you going to see JB at Coachella?!", timestamp: Date().addingTimeInterval(-180)),
                story: nil,
                comment: nil,
                likeCount: nil,
                additionalUsers: nil,
                actionText: nil,
                socialContext: "Favorite"
            ),
            
            // Story like (20 min ago)
            InstagramNotification(
                id: "story_like_1",
                type: .like(.singleton),
                user: sampleUsers[0],
                timestamp: Date().addingTimeInterval(-1200),
                isRead: false,
                post: nil,
                story: sampleStories[0],
                comment: nil,
                likeCount: nil,
                additionalUsers: nil,
                actionText: nil,
                socialContext: "New follower"
            ),
            
            // Story subscription (1 hour ago)
            InstagramNotification(
                id: "story_sub_1",
                type: .subscription(.story),
                user: sampleUsers[1],
                timestamp: Date().addingTimeInterval(-3600),
                isRead: false,
                post: nil,
                story: sampleStories[1],
                comment: nil,
                likeCount: nil,
                additionalUsers: nil,
                actionText: "Amazing hike",
                socialContext: "3k followers"
            ),
            
            // Follow request (5 min ago)
            InstagramNotification(
                id: "follow_req_1",
                type: .friending(.followRequest),
                user: sampleUsers[2],
                timestamp: Date().addingTimeInterval(-300),
                isRead: false,
                post: nil,
                story: nil,
                comment: nil,
                likeCount: nil,
                additionalUsers: nil,
                actionText: nil,
                socialContext: "3 in common"
            ),
            
            // Started following (2 hours ago)
            InstagramNotification(
                id: "follow_start_1",
                type: .friending(.startFollowing),
                user: sampleUsers[3],
                timestamp: Date().addingTimeInterval(-7200),
                isRead: false,
                post: nil,
                story: nil,
                comment: nil,
                likeCount: nil,
                additionalUsers: nil,
                actionText: nil,
                socialContext: "9 in common"
            ),
            
            // Birthday (13 min ago)
            InstagramNotification(
                id: "birthday_1",
                type: .birthday,
                user: sampleUsers[4],
                timestamp: Date().addingTimeInterval(-800),
                isRead: false,
                post: nil,
                story: nil,
                comment: nil,
                likeCount: nil,
                additionalUsers: nil,
                actionText: nil,
                socialContext: "Close friends"
            ),
            
            // Follow suggestion (15 min ago)
            InstagramNotification(
                id: "follow_sugg_1",
                type: .friending(.followSuggestion),
                user: sampleUsers[5],
                timestamp: Date().addingTimeInterval(-900),
                isRead: false,
                post: nil,
                story: nil,
                comment: nil,
                likeCount: nil,
                additionalUsers: nil,
                actionText: nil,
                socialContext: "15 in common"
            ),
            
            // MORE SECTION - Notifications without social context
            
            // Story subscription (3.5 min ago)
            InstagramNotification(
                id: "story_2",
                type: .subscription(.story),
                user: sampleUsers[0],
                timestamp: Date().addingTimeInterval(-210),
                isRead: true,
                post: nil,
                story: sampleStories[0],
                comment: nil,
                likeCount: nil,
                additionalUsers: nil,
                actionText: "Love this view",
                socialContext: nil
            ),
            
            // Post subscription (55 min ago)
            InstagramNotification(
                id: "post_sub_1",
                type: .subscription(.post),
                user: sampleUsers[1],
                timestamp: Date().addingTimeInterval(-3300),
                isRead: true,
                post: samplePosts[0],
                story: nil,
                comment: nil,
                likeCount: nil,
                additionalUsers: nil,
                actionText: nil,
                socialContext: nil
            ),
            
            // Reel subscription (3 hours ago)
            InstagramNotification(
                id: "reel_2",
                type: .subscription(.reel),
                user: sampleUsers[2],
                timestamp: Date().addingTimeInterval(-10800),
                isRead: true,
                post: samplePosts[1],
                story: nil,
                comment: nil,
                likeCount: nil,
                additionalUsers: nil,
                actionText: nil,
                socialContext: nil
            ),
            
            // Aggregated like (10 min ago)
            InstagramNotification(
                id: "like_agg_1",
                type: .like(.aggregated),
                user: sampleUsers[3],
                timestamp: Date().addingTimeInterval(-600),
                isRead: false,
                post: samplePosts[2],
                story: nil,
                comment: nil,
                likeCount: nil,
                additionalUsers: [sampleUsers[0], sampleUsers[1], sampleUsers[2]],
                actionText: nil,
                socialContext: nil
            ),
            
            // Comment on story (45 min ago)
            InstagramNotification(
                id: "comment_1",
                type: .comment,
                user: sampleUsers[4],
                timestamp: Date().addingTimeInterval(-2700),
                isRead: true,
                post: nil,
                story: sampleStories[2],
                comment: "So beautiful! 😍",
                likeCount: nil,
                additionalUsers: nil,
                actionText: nil,
                socialContext: nil
            ),
            
            // Comment on post (50 min ago)
            InstagramNotification(
                id: "comment_2",
                type: .comment,
                user: sampleUsers[5],
                timestamp: Date().addingTimeInterval(-3000),
                isRead: true,
                post: samplePosts[3],
                story: nil,
                comment: "Thanks for the amazing day @you",
                likeCount: nil,
                additionalUsers: nil,
                actionText: nil,
                socialContext: nil
            ),
            
            // Live subscription (1 hour ago)
            InstagramNotification(
                id: "live_1",
                type: .subscription(.live),
                user: sampleUsers[0],
                timestamp: Date().addingTimeInterval(-3600),
                isRead: true,
                post: nil,
                story: nil,
                comment: nil,
                likeCount: nil,
                additionalUsers: nil,
                actionText: nil,
                socialContext: nil
            ),
            
            // Started following (25 min ago)
            InstagramNotification(
                id: "follow_2",
                type: .friending(.startFollowing),
                user: sampleUsers[1],
                timestamp: Date().addingTimeInterval(-1500),
                isRead: true,
                post: nil,
                story: nil,
                comment: nil,
                likeCount: nil,
                additionalUsers: nil,
                actionText: nil,
                socialContext: nil
            ),
            
            // Follow request (1 hour ago)
            InstagramNotification(
                id: "follow_req_2",
                type: .friending(.followRequest),
                user: sampleUsers[2],
                timestamp: Date().addingTimeInterval(-3600),
                isRead: false,
                post: nil,
                story: nil,
                comment: nil,
                likeCount: nil,
                additionalUsers: nil,
                actionText: nil,
                socialContext: nil
            )
        ]
    }
}

