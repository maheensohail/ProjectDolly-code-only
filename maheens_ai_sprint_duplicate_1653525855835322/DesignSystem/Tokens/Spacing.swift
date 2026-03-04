//
//  Spacing.swift
//  Project Dolly
//
//  Instagram Spacing System
//  Consistent spacing tokens for layouts and components
//

import SwiftUI

/// Instagram Spacing Tokens
/// Consistent spacing values for padding, gaps, and margins
struct IGSpacing {
    /// 2pt - Minimal spacing
    static let xxsmall: CGFloat = 4
    
    /// 8pt - Small spacing for tight layouts
    static let xsmall: CGFloat = 8
    
    /// 12pt - Standard small spacing
    static let small: CGFloat = 12
    
    /// 16pt - Medium spacing (most common)
    static let medium: CGFloat = 16
    
    /// 24pt - Large spacing
    static let large: CGFloat = 24
    
    /// 32pt - Extra large spacing
    static let xlarge: CGFloat = 32
    
    /// 44pt - Touch target size (iOS standard)
    static let touchTarget: CGFloat = 44
}
