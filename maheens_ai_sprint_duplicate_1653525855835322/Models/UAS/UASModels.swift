//
//  UASModels.swift
//  Project Dolly
//
//  Unified Attribution System Models
//  Supports: Account Tags, Product Tags, Event Tags
//

import Foundation

// MARK: - UAS Attribution Type
/// Types of attributions that can overlay on media
enum UASAttributionType {
    case accounts
    case products
    case events
    
    var iconName: String {
        switch self {
        case .accounts:
            return "user"
        case .products:
            return "shopping-bag"
        case .events:
            return "calendar"
        }
    }
    
    var sheetTitle: String {
        switch self {
        case .accounts:
            return "In this post"
        case .products:
            return "Products"
        case .events:
            return "Events"
        }
    }
}

// MARK: - UAS Attribution Item
/// Generic attribution item that can represent different types
struct UASAttributionItem: Identifiable {
    let id = UUID()
    let type: UASAttributionType
    let username: String?          // For accounts
    let displayName: String?       // For accounts (full name)
    let avatarImage: String?       // For accounts
    let isVerified: Bool           // For accounts
    let productName: String?       // For products
    let productImage: String?      // For products
    let eventName: String?         // For events
    let eventDate: String?         // For events
    
    // Convenience initializer for account tags
    static func accountTag(username: String, displayName: String, avatarImage: String?, isVerified: Bool = false) -> UASAttributionItem {
        UASAttributionItem(
            type: .accounts,
            username: username,
            displayName: displayName,
            avatarImage: avatarImage,
            isVerified: isVerified,
            productName: nil,
            productImage: nil,
            eventName: nil,
            eventDate: nil
        )
    }
    
    // Convenience initializer for product tags
    static func productTag(name: String, image: String?) -> UASAttributionItem {
        UASAttributionItem(
            type: .products,
            username: nil,
            displayName: nil,
            avatarImage: nil,
            isVerified: false,
            productName: name,
            productImage: image,
            eventName: nil,
            eventDate: nil
        )
    }
    
    // Convenience initializer for event tags
    static func eventTag(name: String, date: String) -> UASAttributionItem {
        UASAttributionItem(
            type: .events,
            username: nil,
            displayName: nil,
            avatarImage: nil,
            isVerified: false,
            productName: nil,
            productImage: nil,
            eventName: name,
            eventDate: date
        )
    }
}

// MARK: - UAS Attribution
/// Container for a collection of attribution items of the same type
struct UASAttribution {
    let type: UASAttributionType
    let items: [UASAttributionItem]
    
    var isEmpty: Bool {
        items.isEmpty
    }
}

