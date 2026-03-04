//
//  IGUser.swift
//  Project Dolly
//
//  User Model
//

import Foundation

/// Instagram User Model
/// Represents a user account in the app
struct IGUser: Identifiable {
    let id = UUID()
    let username: String
    let avatarImage: String?  // Avatar from Resources/Avatars
    let isVerified: Bool
    let hasStory: Bool  // Whether user has an active story
    var hasSeenStory: Bool = false  // Whether user's story has been seen (defaults to false)
}

