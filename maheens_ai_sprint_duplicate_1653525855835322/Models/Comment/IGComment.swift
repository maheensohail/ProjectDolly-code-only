//
//  IGComment.swift
//  Project Dolly
//
//  Comment Model
//

import Foundation

/// Instagram Comment Model
/// Represents a comment or reply on a post
struct IGComment: Identifiable {
    let id = UUID()
    let username: String
    let profileImageUrl: String
    let text: String
    let timeAgo: String
    let likes: String
    var replies: [IGComment] = []
    var hasReplies: Bool = false
    var replyCount: Int = 0
}
