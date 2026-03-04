//
//  IGShareModels.swift
//  Project Dolly
//
//  Models for share sheet functionality
//

import Foundation

struct IGShareContact: Identifiable, Hashable {
    let id = UUID()
    let name: String
    let profileImageUrl: String
    let isGroup: Bool
    let groupCount: Int?
    
    init(name: String, profileImageUrl: String, isGroup: Bool = false, groupCount: Int? = nil) {
        self.name = name
        self.profileImageUrl = profileImageUrl
        self.isGroup = isGroup
        self.groupCount = groupCount
    }
}

struct IGShareAction: Identifiable, Hashable {
    let id = UUID()
    let title: String
    let iconName: String
    
    init(title: String, iconName: String) {
        self.title = title
        self.iconName = iconName
    }
}

