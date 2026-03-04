//
//  NotificationModels.swift
//  Project Dolly
//
//  Instagram Notifications - Data models for the notifications feed
//  Integrated from Phil Li's notification feed prototype
//

import Foundation

// MARK: - Notification Type System

enum NotificationCategory: String, Codable {
    case friending = "friending_notifications"
    case like = "like_notifications"
    case subscription = "subscription_notifications"
    case comment = "comment_notifications"
    case birthday = "birthday_notifications"
    case iconBased = "icon_based_notifications"
    case xmeta = "xmeta_notifications"
}

enum FriendingSubtype: String, Codable {
    case followRequest = "follow_request"
    case followSuggestion = "follow_suggestion"
    case startFollowing = "start_following"
}

enum LikeSubtype: String, Codable {
    case singleton = "singleton"
    case aggregated = "aggregated"
}

enum SubscriptionSubtype: String, Codable {
    case story = "story_subscription"
    case reel = "reel_subscription"
    case post = "post_subscription"
    case live = "live_subscription"
}

struct NotificationType: Codable, Equatable {
    let category: NotificationCategory
    let friendingSubtype: FriendingSubtype?
    let likeSubtype: LikeSubtype?
    let subscriptionSubtype: SubscriptionSubtype?
    
    // Convenience initializers
    static func friending(_ subtype: FriendingSubtype) -> NotificationType {
        NotificationType(category: .friending, friendingSubtype: subtype, likeSubtype: nil, subscriptionSubtype: nil)
    }
    
    static func like(_ subtype: LikeSubtype) -> NotificationType {
        NotificationType(category: .like, friendingSubtype: nil, likeSubtype: subtype, subscriptionSubtype: nil)
    }
    
    static func subscription(_ subtype: SubscriptionSubtype) -> NotificationType {
        NotificationType(category: .subscription, friendingSubtype: nil, likeSubtype: nil, subscriptionSubtype: subtype)
    }
    
    static var comment: NotificationType {
        NotificationType(category: .comment, friendingSubtype: nil, likeSubtype: nil, subscriptionSubtype: nil)
    }
    
    static var birthday: NotificationType {
        NotificationType(category: .birthday, friendingSubtype: nil, likeSubtype: nil, subscriptionSubtype: nil)
    }
    
    static var iconBased: NotificationType {
        NotificationType(category: .iconBased, friendingSubtype: nil, likeSubtype: nil, subscriptionSubtype: nil)
    }
    
    static var xmeta: NotificationType {
        NotificationType(category: .xmeta, friendingSubtype: nil, likeSubtype: nil, subscriptionSubtype: nil)
    }
}

// MARK: - Supporting Models

struct NotificationUser: Identifiable, Codable, Equatable {
    let id: String
    let username: String
    let displayName: String
    let profileImageURL: String
    let isVerified: Bool
    let isFollowing: Bool
}

struct NotificationPost: Identifiable, Codable, Equatable {
    let id: String
    let imageURL: String
    let caption: String?
    let timestamp: Date
}

struct NotificationStory: Identifiable, Codable, Equatable {
    let id: String
    let imageURL: String
    let timestamp: Date
}

// MARK: - Main Notification Model

struct InstagramNotification: Identifiable, Codable, Equatable {
    let id: String
    let type: NotificationType
    let user: NotificationUser
    let timestamp: Date
    let isRead: Bool
    let post: NotificationPost?
    let story: NotificationStory?
    let comment: String?
    let likeCount: Int?
    let additionalUsers: [NotificationUser]?
    let actionText: String?
    let socialContext: String?
}

// MARK: - Cell Structure Models

// Note: StoryRingType is defined in StoryTrayView.swift - we'll use that

enum AppIconType: String, Codable {
    case facebook = "Facebook"
    case threads = "Threads"
    case meta = "Meta"
    case verified = "Verified"
}

enum ButtonType: String, Codable {
    case single = "single"
    case group = "group"
}

enum ButtonAction: String, Codable {
    case follow = "follow"
    case followBack = "follow_back"
    case confirm = "confirm"
    case following = "following"
    case message = "message"
    case dismiss = "dismiss"
    case like = "like"
    case reply = "reply"
    
    var label: String {
        switch self {
        case .follow: return "Follow"
        case .followBack: return "Follow back"
        case .confirm: return "Confirm"
        case .following: return "Following"
        case .message: return "Message"
        case .dismiss: return ""
        case .like: return "Like"
        case .reply: return "Reply"
        }
    }
    
    var isPrimaryStyle: Bool {
        switch self {
        case .follow, .followBack, .confirm:
            return true
        case .following, .message, .dismiss, .like, .reply:
            return false
        }
    }
    
    var isSecondaryStyle: Bool {
        !isPrimaryStyle
    }
}

// MARK: - Left Addon Components

struct LeftAddon: Codable, Equatable {
    let type: LeftAddonType
    let variations: [LeftAddonVariation]?
    let background: String?
    let iconAsset: String?
    
    enum LeftAddonType: String, Codable {
        case profilePhoto = "profile_photo"
        case facePile = "face_pile"
        case icon = "icon"
        case appIcon = "app_icon"
    }
}

struct LeftAddonVariation: Codable, Equatable {
    let storyRing: String? // "none", "unseen", or "seen"
    let badge: Bool?
    let app: AppIconType?
    
    var storyRingType: StoryRingType {
        guard let storyRing = storyRing else { return StoryRingType.hidden }
        switch storyRing {
        case "none": return StoryRingType.hidden
        case "unseen": return StoryRingType.normal
        case "seen": return StoryRingType.seen
        default: return StoryRingType.hidden
        }
    }
}

// MARK: - Body Text Components

struct BodyText: Codable, Equatable {
    let type: BodyTextType
    let examples: [BodyTextExample]?
    
    enum BodyTextType: String, Codable {
        case bodyContent = "body_content"
        case context = "context"
    }
}

struct BodyTextExample: Codable, Equatable {
    let style: String?
}

// MARK: - Right Addon Components

struct RightAddon: Codable, Equatable {
    let type: RightAddonType
    let content: String?
    let variations: [RightAddonVariation]?
    
    enum RightAddonType: String, Codable {
        case thumbnail = "thumbnail"
        case button = "button"
        case icon = "icon"
        case none = "none"
    }
}

struct RightAddonVariation: Codable, Equatable {
    let buttonType: ButtonType?
    let buttons: [ButtonAction]?
}

// MARK: - Bottom Addon Components

struct BottomAddon: Codable, Equatable {
    let type: BottomAddonType
    let actions: [ButtonAction]?
    
    enum BottomAddonType: String, Codable {
        case inlineActionBar = "inline_action_bar"
        case none = "none"
    }
}

// MARK: - Cell Structure

struct CellStructure: Codable, Equatable {
    let leftAddon: [LeftAddon]
    let bodyText: [BodyText]
    let rightAddon: [RightAddon]
    let bottomAddon: BottomAddon?
}

// MARK: - Notification Extensions

extension InstagramNotification {
    var timeAgo: String {
        let formatter = DateComponentsFormatter()
        formatter.allowedUnits = [.year, .month, .day, .hour, .minute, .second]
        formatter.maximumUnitCount = 1
        formatter.unitsStyle = .abbreviated
        let now = Date()
        let interval = now.timeIntervalSince(timestamp)
        if let result = formatter.string(from: interval) {
            return result
        }
        return "0s"
    }

    var notificationTitle: String {
        // Special handling for aggregated likes
        if type.category == .like, type.likeSubtype == .aggregated {
            if let additionalUsers, !additionalUsers.isEmpty {
                let count = additionalUsers.count
                return "\(user.username) and \(count) others"
            }
        }
        
        // Special handling for xMeta/Threads notifications
        if type.category == .xmeta {
            return "Threads"
        }
        
        return user.username
    }
    
    var notificationBody: String {
        switch type.category {
        case .friending:
            guard let subtype = type.friendingSubtype else { return "" }
            switch subtype {
            case .followRequest:
                return "Requested to follow you"
            case .followSuggestion:
                return "New follow suggestion"
            case .startFollowing:
                return "Started following you"
            }
            
        case .like:
            guard let subtype = type.likeSubtype else { return "" }
            switch subtype {
            case .singleton:
                if self.story != nil {
                    return "Liked your story"
                } else {
                    return "Liked your post"
                }
            case .aggregated:
                if self.story != nil {
                    return "Liked your story"
                } else {
                    return "Liked your post"
                }
            }
            
        case .subscription:
            guard let subtype = type.subscriptionSubtype else { return "" }
            let ugcContent: String
            if let post = post, let caption = post.caption {
                ugcContent = caption
            } else if let story = story {
                ugcContent = actionText ?? ""
            } else {
                ugcContent = actionText ?? ""
            }
            
            switch subtype {
            case .story:
                if ugcContent.isEmpty {
                    return "Added a new story"
                }
                return "New story: \(ugcContent)"
            case .reel:
                return "New reel: \(ugcContent)"
            case .post:
                return "New post: \(ugcContent)"
            case .live:
                return "Started a live video"
            }
            
        case .comment:
            if let commentText = comment {
                if story != nil {
                    return "Commented on your story: \(commentText)"
                } else {
                    return "Commented on your post: \(commentText)"
                }
            } else {
                if story != nil {
                    return "Commented on your story"
                } else {
                    return "Commented on your post"
                }
            }
            
        case .birthday:
            return "Celebrates birthday today"
            
        case .iconBased:
            return actionText ?? ""
            
        case .xmeta:
            if let additionalUsers, !additionalUsers.isEmpty {
                let firstUser = additionalUsers[0].username
                return "\(user.username) and \(firstUser) posted on Threads for the first time"
            }
            return actionText ?? "\(user.username) posted on Threads for the first time"
        }
    }
    
    // MARK: - Cell Structure Configuration
    
    var cellStructure: CellStructure {
        switch type.category {
        case .friending:
            guard let subtype = type.friendingSubtype else {
                return CellStructure(leftAddon: [], bodyText: [], rightAddon: [], bottomAddon: nil)
            }
            
            switch subtype {
            case .followRequest:
                return CellStructure(
                    leftAddon: [
                        LeftAddon(
                            type: .profilePhoto,
                            variations: [LeftAddonVariation(storyRing: "none", badge: false, app: nil)],
                            background: nil,
                            iconAsset: nil
                        )
                    ],
                    bodyText: [
                        BodyText(type: .bodyContent, examples: nil),
                        BodyText(type: .context, examples: [BodyTextExample(style: "timestamp")])
                    ],
                    rightAddon: [
                        RightAddon(
                            type: .button,
                            content: nil,
                            variations: [RightAddonVariation(buttonType: .group, buttons: [.confirm, .dismiss])]
                        )
                    ],
                    bottomAddon: nil
                )
                
            case .followSuggestion:
                return CellStructure(
                    leftAddon: [
                        LeftAddon(
                            type: .profilePhoto,
                            variations: [LeftAddonVariation(storyRing: "none", badge: false, app: nil)],
                            background: nil,
                            iconAsset: nil
                        )
                    ],
                    bodyText: [
                        BodyText(type: .bodyContent, examples: nil),
                        BodyText(type: .context, examples: [BodyTextExample(style: "timestamp")])
                    ],
                    rightAddon: [
                        RightAddon(
                            type: .button,
                            content: nil,
                            variations: [RightAddonVariation(buttonType: .single, buttons: [.follow])]
                        )
                    ],
                    bottomAddon: nil
                )
                
            case .startFollowing:
                return CellStructure(
                    leftAddon: [
                        LeftAddon(
                            type: .profilePhoto,
                            variations: [LeftAddonVariation(storyRing: "none", badge: false, app: nil)],
                            background: nil,
                            iconAsset: nil
                        )
                    ],
                    bodyText: [
                        BodyText(type: .bodyContent, examples: nil),
                        BodyText(type: .context, examples: [BodyTextExample(style: "timestamp")])
                    ],
                    rightAddon: [
                        RightAddon(
                            type: .button,
                            content: nil,
                            variations: [RightAddonVariation(buttonType: .single, buttons: [.followBack])]
                        )
                    ],
                    bottomAddon: nil
                )
            }
            
        case .like:
            guard let subtype = type.likeSubtype else {
                return CellStructure(leftAddon: [], bodyText: [], rightAddon: [], bottomAddon: nil)
            }
            
            switch subtype {
            case .singleton:
                return CellStructure(
                    leftAddon: [
                        LeftAddon(
                            type: .profilePhoto,
                            variations: [LeftAddonVariation(storyRing: "none", badge: true, app: nil)],
                            background: nil,
                            iconAsset: nil
                        )
                    ],
                    bodyText: [
                        BodyText(type: .bodyContent, examples: nil),
                        BodyText(type: .context, examples: [BodyTextExample(style: "timestamp")])
                    ],
                    rightAddon: [
                        RightAddon(
                            type: .thumbnail,
                            content: "image",
                            variations: nil
                        )
                    ],
                    bottomAddon: nil
                )
                
            case .aggregated:
                return CellStructure(
                    leftAddon: [
                        LeftAddon(
                            type: .facePile,
                            variations: [LeftAddonVariation(storyRing: nil, badge: true, app: nil)],
                            background: nil,
                            iconAsset: nil
                        )
                    ],
                    bodyText: [
                        BodyText(type: .bodyContent, examples: nil),
                        BodyText(type: .context, examples: [BodyTextExample(style: "timestamp")])
                    ],
                    rightAddon: [
                        RightAddon(
                            type: .thumbnail,
                            content: "image",
                            variations: nil
                        )
                    ],
                    bottomAddon: nil
                )
            }
            
        case .subscription:
            guard let subtype = type.subscriptionSubtype else {
                return CellStructure(leftAddon: [], bodyText: [], rightAddon: [], bottomAddon: nil)
            }
            
            let hasStoryRing = (subtype == .story || subtype == .live)
            let rightAddonType: RightAddon.RightAddonType = (subtype == .live) ? .none : .thumbnail
            
            return CellStructure(
                leftAddon: [
                    LeftAddon(
                        type: .profilePhoto,
                        variations: [LeftAddonVariation(storyRing: hasStoryRing ? "unseen" : "none", badge: false, app: nil)],
                        background: nil,
                        iconAsset: nil
                    )
                ],
                bodyText: [
                    BodyText(type: .bodyContent, examples: nil),
                    BodyText(type: .context, examples: [BodyTextExample(style: "timestamp")])
                ],
                rightAddon: [
                    RightAddon(
                        type: rightAddonType,
                        content: rightAddonType == .thumbnail ? "image" : nil,
                        variations: nil
                    )
                ],
                bottomAddon: nil
            )
            
        case .comment:
            return CellStructure(
                leftAddon: [
                    LeftAddon(
                        type: .profilePhoto,
                        variations: [LeftAddonVariation(storyRing: .none, badge: false, app: nil)],
                        background: nil,
                        iconAsset: nil
                    )
                ],
                bodyText: [
                    BodyText(type: .bodyContent, examples: nil),
                    BodyText(type: .context, examples: [BodyTextExample(style: "timestamp")])
                ],
                rightAddon: [
                    RightAddon(
                        type: .thumbnail,
                        content: "image",
                        variations: nil
                    )
                ],
                bottomAddon: BottomAddon(
                    type: .inlineActionBar,
                    actions: [.like, .reply, .message]
                )
            )
            
        case .birthday:
            return CellStructure(
                leftAddon: [
                    LeftAddon(
                        type: .profilePhoto,
                        variations: [LeftAddonVariation(storyRing: .none, badge: false, app: nil)],
                        background: nil,
                        iconAsset: nil
                    )
                ],
                bodyText: [
                    BodyText(type: .bodyContent, examples: nil),
                    BodyText(type: .context, examples: [BodyTextExample(style: "timestamp")])
                ],
                rightAddon: [
                    RightAddon(
                        type: .button,
                        content: nil,
                        variations: [RightAddonVariation(buttonType: .single, buttons: [.message])]
                    )
                ],
                bottomAddon: nil
            )
            
        case .iconBased:
            return CellStructure(
                leftAddon: [
                    LeftAddon(
                        type: .icon,
                        variations: nil,
                        background: "gray",
                        iconAsset: "bell.badge.fill"
                    )
                ],
                bodyText: [
                    BodyText(type: .bodyContent, examples: nil),
                    BodyText(type: .context, examples: [BodyTextExample(style: "timestamp")])
                ],
                rightAddon: [
                    RightAddon(
                        type: .none,
                        content: nil,
                        variations: nil
                    )
                ],
                bottomAddon: nil
            )
            
        case .xmeta:
            return CellStructure(
                leftAddon: [
                    LeftAddon(
                        type: .appIcon,
                        variations: [LeftAddonVariation(storyRing: nil, badge: nil, app: .threads)],
                        background: nil,
                        iconAsset: nil
                    )
                ],
                bodyText: [
                    BodyText(type: .bodyContent, examples: nil),
                    BodyText(type: .context, examples: [BodyTextExample(style: "timestamp")])
                ],
                rightAddon: [
                    RightAddon(
                        type: .none,
                        content: nil,
                        variations: nil
                    )
                ],
                bottomAddon: nil
            )
        }
    }
}

