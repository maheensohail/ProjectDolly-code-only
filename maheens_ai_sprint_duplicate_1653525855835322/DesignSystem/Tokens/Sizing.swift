//
//  Sizing.swift
//  Project Dolly
//
//  Instagram Sizing System
//  Consistent sizing for avatars, icons, and chrome elements
//

import SwiftUI

/// Instagram Size Scale
/// Consistent sizing for avatars, icons, and chrome elements
/// Usage: IGSize.avatar (32pt), IGSize.iconLarge (24pt)
enum IGSize {
    // MARK: - Avatars
    static let avatarSmall: CGFloat = 30
    static let avatar: CGFloat = 32
    static let avatarStory: CGFloat = 74
    static let storyRingWidth: CGFloat = 3.2
    static let storyRingPadding: CGFloat = 3.5
    
    // MARK: - Icons
    static let iconSmall: CGFloat = 18
    static let icon: CGFloat = 22
    static let iconLarge: CGFloat = 24
    static let iconXLarge: CGFloat = 26
    
    // MARK: - Chrome
    static let navBarHeight: CGFloat = 44
    static let tabBarHeight: CGFloat = 49
    static let statusBarHeight: CGFloat = 44
    
    // MARK: - Header heights (consistent across all screens)
    static let headerHeight: CGFloat = 104  // Standard navigation header
    static let contentTopPadding: CGFloat = 104  // Content padding below header
    
    // MARK: - Helper function
    
    /// Abbreviate large numbers (e.g., 22,089 → 22K)
    static func abbreviateNumber(_ number: Int) -> String {
        let absNumber = abs(number)
        
        if absNumber >= 1_000_000 {
            let millions = Double(absNumber) / 1_000_000.0
            return String(format: "%.1fM", millions).replacingOccurrences(of: ".0M", with: "M")
        } else if absNumber >= 1_000 {
            let thousands = Double(absNumber) / 1_000.0
            return String(format: "%.1fK", thousands).replacingOccurrences(of: ".0K", with: "K")
        } else {
            return "\(number)"
        }
    }
}

