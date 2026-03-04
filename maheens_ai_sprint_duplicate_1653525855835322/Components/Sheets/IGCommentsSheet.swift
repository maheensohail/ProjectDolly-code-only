//
//  IGCommentsSheet.swift
//  Project Dolly
//
//  Full-featured comments sheet with replies, emoji reactions, and input field
//

import SwiftUI

struct IGCommentsSheet: View {
    let comments: [IGComment]
    let reelAuthor: String
    @State private var isScrolling = false
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header
                VStack(spacing: 0) {
                    ZStack {
                        Text("Comments")
                            .font(IGTypography.labelBold)
                            .foregroundStyle(IGColor.textPrimary)
                        
                        HStack {
                            Spacer()
                            
                            Button(action: {}) {
                                Image(systemName: "info.circle")
                                    .font(.system(size: 24))
                                    .foregroundStyle(IGColor.textPrimary)
                            }
                            .buttonStyle(PlainButtonStyle())
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 24)
                    .padding(.bottom, 16)
                    
                    // Divider at bottom of nav (only visible when scrolling)
                    Rectangle()
                        .fill(Color.secondary.opacity(0.25))
                        .frame(height: 0.5)
                        .opacity(isScrolling ? 0.25 : 0)
                }
                
                // Comments list
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(comments) { comment in
                            IGCommentRow(comment: comment)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                }
                .scrollIndicators(.hidden)
                
                // Bottom input area
                VStack(spacing: 0) {
                    // Divider above emojis
                    Rectangle()
                        .fill(Color.secondary.opacity(0.25))
                        .frame(height: 0.5)
                    
                    // Emoji reactions
                    HStack(spacing: 0) {
                        ForEach(["😂", "👏", "🔥", "👏", "😭", "😍", "😮", "😂"], id: \.self) { emoji in
                            Text(emoji)
                                .font(.system(size: 20))
                                .frame(maxWidth: .infinity)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    
                    // Input field
                    HStack(spacing: 12) {
                        // Profile image
                        if let firstUser = IGMock.users.first, let avatarImage = firstUser.avatarImage {
                            BundleImage(name: avatarImage)
                                .scaledToFill()
                                .frame(width: 48, height: 48)
                                .clipShape(Circle())
                        } else {
                            Circle()
                                .fill(Color.gray)
                                .frame(width: 48, height: 48)
                        }
                        
                        // Text input
                        HStack {
                            Text("Add a comment for \(reelAuthor)")
                                .foregroundColor(.secondary)
                                .font(.system(size: 16))
                            
                            Spacer()
                        }
                        .frame(maxWidth: .infinity, minHeight: 32)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 8)
                        .background(Color(.systemGray5))
                        .cornerRadius(100)
                    }
                    .frame(height: 48)
                    .padding(.horizontal, 16)
                    .padding(.bottom, 8)
                    .background(Color(.systemBackground))
                }
                .background(Color(.systemBackground))
            }
            .background(Color(.systemBackground))
        }
    }
}

struct IGCommentRow: View {
    let comment: IGComment
    @State private var showReplies = false
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Profile image
            BundleImage(name: comment.profileImageUrl)
                .scaledToFill()
                .frame(width: 32, height: 32)
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 8) {
                // Username, time, and text
                VStack(alignment: .leading, spacing: 8) {
                    // Username and time
                    HStack {
                        Text(comment.username)
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.primary)
                        
                        Text(comment.timeAgo)
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                    }
                    
                    // Comment text
                    Text(comment.text)
                        .font(.system(size: 14))
                        .foregroundColor(.primary)
                        .lineLimit(nil)
                }
                .contentShape(Rectangle())
                .onTapGesture {
                    if showReplies {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            showReplies = false
                        }
                    }
                }
                
                // Reply button
                Button(action: {}) {
                    HStack(spacing: 4) {
                        Text("Reply")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.secondary)
                    }
                }
                .buttonStyle(PlainButtonStyle())
                
                // View replies if available
                if comment.hasReplies {
                    // Display replies when expanded
                    if showReplies {
                        VStack(spacing: 12) {
                            ForEach(comment.replies) { reply in
                                IGReplyRow(reply: reply)
                            }
                        }
                        .padding(.top, 8)
                    }
                    
                    // Toggle button
                    HStack {
                        Divider()
                            .frame(width: 32, height: 1)
                            .background(Color.secondary)
                            .opacity(0.5)
                        
                        Button(action: {
                            withAnimation(.easeInOut(duration: 0.2)) {
                                showReplies.toggle()
                            }
                        }) {
                            Text(showReplies ? "Hide replies" : "View \(comment.replyCount) more \(comment.replyCount == 1 ? "reply" : "replies")")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.secondary)
                        }
                        .buttonStyle(PlainButtonStyle())
                    }
                    .padding(.top, showReplies ? 12 : 0)
                }
            }
            
            Spacer()
            
            // Like button and count
            VStack(spacing: 4) {
                Button(action: {}) {
                    IGIcon.icon(IGIcon.reelsHeart, size: 12)
                        .foregroundColor(.secondary)
                        .opacity(0.5)
                }
                .buttonStyle(PlainButtonStyle())
                
                Text(comment.likes)
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                    .frame(width: 30, alignment: .center)
            }
            .frame(maxHeight: .infinity, alignment: .top)
            .padding(.trailing, 0)
        }
    }
}

struct IGReplyRow: View {
    let reply: IGComment
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Profile image
            BundleImage(name: reply.profileImageUrl)
                .scaledToFill()
                .frame(width: 32, height: 32)
                .clipShape(Circle())
            
            VStack(alignment: .leading, spacing: 8) {
                // Username and time
                HStack {
                    Text(reply.username)
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.primary)
                    
                    Text(reply.timeAgo)
                        .font(.system(size: 14))
                        .foregroundColor(.secondary)
                }
                
                // Reply text
                Text(reply.text)
                    .font(.system(size: 14))
                    .foregroundColor(.primary)
                    .lineLimit(nil)
                
                // Reply button
                Button(action: {}) {
                    HStack(spacing: 4) {
                        Text("Reply")
                            .font(.system(size: 12, weight: .bold))
                            .foregroundColor(.secondary)
                    }
                }
                .buttonStyle(PlainButtonStyle())
            }
            
            Spacer()
            
            // Like button and count
            VStack(spacing: 4) {
                Button(action: {}) {
                    IGIcon.icon(IGIcon.reelsHeart, size: 12)
                        .foregroundColor(.secondary)
                        .opacity(0.5)
                }
                .buttonStyle(PlainButtonStyle())
                
                Text(reply.likes)
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
                    .frame(width: 30, alignment: .center)
            }
            .frame(maxHeight: .infinity, alignment: .center)
            .padding(.trailing, 0)
        }
    }
}

