//
//  IGIcons.swift
//  Project Dolly
//
//  Instagram icon asset mapping - loads from Resources/icons
//

import SwiftUI

enum IGIcon {
    // Tab bar icons (outline/filled states)
    static let homeOutline = "home"
    static let homeFilled = "home-filled"
    static let reelsOutline = "reels"
    static let reelsFilled = "reels-filled"
    static let directOutline = "direct"
    static let directFilled = "direct-filled"
    static let exploreOutline = "search"  // search icon for explore
    static let exploreFilled = "search-filled"
    static let profileOutline = "profile"
    static let profileFilled = "profile-filled"
    
    // Action icons
    static let create = "create"
    static let createStory = "create-story"
    static let heartOutline = "heart"
    static let heartFilled = "heart-filled"
    static let commentOutline = "comment"
    static let shareOutline = "reshare"
    static let bookmarkOutline = "Save"
    static let bookmarkFilled = "Save"
    
    // Reels-specific icons (white versions for dark overlay)
    static let reelsHeart = "reels-heart"
    static let reelsComment = "reels-comment"
    static let reelsDirect = "reels-direct"
    static let reelsReshare = "reels-reshare"
    
    // Profile tab icons
    static let gridIcon = "photo-grid"
    static let videoIcon = "reels"  // Use reels icon for video tab
    static let taggedIcon = "tag-up"
    
    // Special
    static let wordmark = "Wordmark"
    
    // Helper function to load icon from bundle with proper resolution
    static func icon(_ name: String, size: CGFloat = 24) -> some View {
        let scale = Int(UIScreen.main.scale)
        
        // Handle both naming conventions for filled icons:
        // 1. Standard: icon-name@3x.png
        // 2. Filled: icon-name@3x-1.png (not icon-name-1@3x.png)
        var scaledNames: [String] = []
        
        if name.hasSuffix("-1") {
            // Filled icon: try @3x-1, @2x-1, then -1
            let baseName = String(name.dropLast(2))
            scaledNames = scale == 3 ? ["\(baseName)@3x-1", "\(baseName)@2x-1", name] :
                         scale == 2 ? ["\(baseName)@2x-1", name] : [name]
        } else {
            // Regular icon: standard @3x, @2x
            scaledNames = scale == 3 ? ["\(name)@3x", "\(name)@2x", name] :
                         scale == 2 ? ["\(name)@2x", name] : [name]
        }
        
        // Try PNG files
        for scaledName in scaledNames {
            if let path = Bundle.main.path(forResource: scaledName, ofType: "png"),
               let uiImage = UIImage(contentsOfFile: path) {
                return AnyView(
                    Image(uiImage: uiImage)
                        .resizable()
                        .renderingMode(.template)
                        .aspectRatio(contentMode: .fit)
                        .frame(width: size, height: size)
                )
            }
        }
        
        // Try PDF (scales perfectly at any resolution)
        if let path = Bundle.main.path(forResource: name, ofType: "pdf"),
           let uiImage = UIImage(contentsOfFile: path) {
            return AnyView(
                Image(uiImage: uiImage)
                    .resizable()
                    .renderingMode(.template)
                    .aspectRatio(contentMode: .fit)
                    .frame(width: size, height: size)
            )
        }
        
        // Fallback to SF Symbol
        return AnyView(
            Image(systemName: "circle")
                .resizable()
                .frame(width: size, height: size)
        )
    }
}
