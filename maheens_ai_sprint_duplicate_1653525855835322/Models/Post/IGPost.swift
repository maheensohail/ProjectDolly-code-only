//
//  IGPost.swift
//  Project Dolly
//
//  Post Model and Contextual Substring Types
//

import Foundation

// MARK: - Contextual Substring

/// Contextual Substring Type
/// Different types of contextual info shown on posts
enum ContextualSubstringType {
    case location
    case music
    case madeWithEdits
    case partnership
    case suggested
    case sponsored  // Ads
    case paidPartnership  // Co-creator partnerships
}

/// Contextual Substring Model
/// Represents contextual info displayed on posts (location, music, partnerships, etc.)
struct ContextualSubstring {
    let type: ContextualSubstringType
    let text: String
    let icon: String?  // Optional icon name from IGIcons
}

// MARK: - Post Model

/// Instagram Post Model
/// Represents a post in the feed (photo, carousel, video/reel, or ad)
struct IGPost: Identifiable {
    let id = UUID()
    let user: IGUser
    let coCreator: IGUser?  // Optional co-creator for paid partnerships
    let image: String?  // Photo from Resources/Photos
    let videoName: String?  // Video from Resources/Videos
    let carouselImages: [String]?  // Multiple photos for carousel
    let caption: String
    let likes: Int
    let likedBy: [String]  // Usernames who liked this
    let comments: Int
    let shares: Int
    let facePileAvatars: [String]  // 1-3 avatars for facepile
    let audioName: String?  // Song name for reels
    let audioArtist: String?  // Artist name for reels
    let albumArt: String?  // Album art image for reels
    let contextualSubstrings: [ContextualSubstring]  // Contextual info (location, music, etc)
    let isSuggested: Bool  // Recommended content (shows Follow button)
    let isSponsored: Bool  // Is this an ad?
    let ctaText: String?  // CTA button text for ads (e.g., "Shop Now", "Learn More")
    let uasAttribution: UASAttribution?  // Tagged accounts/products/events (UAS)
}

