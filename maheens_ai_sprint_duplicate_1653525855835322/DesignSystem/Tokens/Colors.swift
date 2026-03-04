//
//  Colors.swift
//  Project Dolly
//
//  Instagram Color System
//  All colors adapt to light/dark mode dynamically
//

import SwiftUI

/// Instagram Color Tokens
/// All colors adapt to light/dark mode using UIColor dynamic colors
/// Semantic colors maintain consistent meaning across modes
/// 
/// Surfaces: Background layers and containers
/// Text: Content hierarchy (primary → tertiary)
/// Lines: Borders and dividers
/// Semantic: Interaction and brand colors
struct IGColor {
    // MARK: - Surfaces
    
    /// Primary background color - white (light) / black (dark)
    static let background = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor(hex: "000000")
            : UIColor(hex: "FFFFFF")
    })
    
    /// Surface color - white (light) / black (dark)
    static let surface = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor(hex: "000000")
            : UIColor(hex: "FFFFFF")
    })
    
    /// Elevated surface - white (light) / elevated dark (dark)
    static let surfaceElevated = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor(hex: "1D1F1F")
            : UIColor(hex: "FFFFFF")
    })
    
    /// Emphasized surface - light gray (light) / dark gray (dark)
    static let surfaceEmphasized = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor(hex: "252525")
            : UIColor(hex: "F5F5F5")
    })
    
    /// Secondary surface - lighter gray (light) / elevated dark (dark)
    static let surfaceSecondary = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor(hex: "25292E")
            : UIColor(hex: "F3F5F7")
    })
    
    // MARK: - Text
    
    /// Primary text - black (light) / near-white (dark)
    static let textPrimary = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor(hex: "F9F9F9")
            : UIColor(hex: "000000")
    })
    
    /// Secondary text - gray (light) / white 50% (dark)
    static let textSecondary = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor.white.withAlphaComponent(0.5)
            : UIColor(hex: "717171")
    })
    
    /// Tertiary text - light gray (light) / white 40% (dark)
    static let textTertiary = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor.white.withAlphaComponent(0.4)
            : UIColor(hex: "999999")
    })
    
    // MARK: - Lines
    
    /// Divider lines - light gray (light) / white 15% (dark)
    static let lineDivider = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor.white.withAlphaComponent(0.15)
            : UIColor(hex: "DFDFDF")
    })
    
    /// Outline borders - light gray (light) / dark gray (dark)
    static let lineOutline = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor(hex: "252525")
            : UIColor(hex: "DFDFDF")
    })
    
    /// Border secondary - subtle gray for seen stories and secondary borders
    static let borderSecondary = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor(hex: "2B3036")
            : UIColor(hex: "DBDFE4")
    })
    
    /// Media divider - 8% black (light) / 12% white (dark)
    static let mediaDivider = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor.white.withAlphaComponent(0.12)
            : UIColor.black.withAlphaComponent(0.08)
    })
    
    // MARK: - Interactive
    
    /// Highlight color - black (light) / white (dark)
    static let highlight = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor.white
            : UIColor.black
    })
    
    /// Pressed state - black 10% (light) / white 10% (dark)
    static let pressed = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor.white.withAlphaComponent(0.1)
            : UIColor.black.withAlphaComponent(0.1)
    })
    
    // MARK: - Story ring gradient (same in both modes)
    static let storyGradientStart = Color(hex: "FD1D1D")
    static let storyGradientMiddle = Color(hex: "E1306C")
    static let storyGradientEnd = Color(hex: "C13584")
    
    // MARK: - Semantic colors
    static let like = Color(hex: "ED4956")
    static let accentPrimary = Color(hex: "5465FE")
    static let inactiveColor = Color(hex: "DCE0E5")
    
    // MARK: - Notification Feed Colors
    
    /// Primary button background - IG blue
    static let buttonPrimary = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor(hex: "4A5DF9")
            : UIColor(hex: "4A5DF9")
    })
    
    /// Secondary button background - light gray (light) / dark gray (dark)
    static let buttonSecondary = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor(hex: "25292E")
            : UIColor(hex: "F0F2F5")
    })
    
    /// Temporary highlight background for unread notifications
    static let temporaryBackground = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor(hex: "212328")
            : UIColor(hex: "F5FBFF")
    })
    
    /// Link/action color - blue
    static let linkColor = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor(hex: "8593FF")
            : UIColor(hex: "3849DA")
    })
    
    /// Inverse text - always white
    static let textInverse = Color.white
    
    /// Photo border - subtle border for thumbnails
    static let photoBorder = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor.white.withAlphaComponent(0.15)
            : UIColor.black.withAlphaComponent(0.15)
    })
    
    /// Instagram gradient ring (conic gradient)
    static func maheens_ai_sprint_duplicate_1653525855835322Ring() -> AngularGradient {
        return AngularGradient(
            stops: [
                .init(color: Color(hex: "FFD600"), location: 0.14),
                .init(color: Color(hex: "FF7A00"), location: 0.38),
                .init(color: Color(hex: "FF0169"), location: 0.61),
                .init(color: Color(hex: "D300C5"), location: 0.83),
                .init(color: Color(hex: "FFD600"), location: 1.0)
            ],
            center: .center,
            startAngle: .degrees(0),
            endAngle: .degrees(360)
        )
    }
    
    /// Blue dot for unread badges
    static let badgeBlue = Color(hex: "5465FE")
    
    /// Always dark - for fixed dark elements
    static let alwaysDark = Color(hex: "0C1014")
    
    /// Always light - for fixed light elements
    static let alwaysLight = Color(hex: "FFFFFF")
    
    // MARK: - Status Colors
    
    /// Alert/Error state - red
    static let statusAlert = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor(hex: "FE6172")
            : UIColor(hex: "E0010D")
    })
    
    /// Positive/Success state - green
    static let statusPositive = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor(hex: "1CD164")
            : UIColor(hex: "118841")
    })
    
    /// Warning state - yellow/orange
    static let statusWarning = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor(hex: "FFE335")
            : UIColor(hex: "B88200")
    })
    
    /// Info state - purple/magenta
    static let statusInfo = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor(hex: "F53EF2")
            : UIColor(hex: "D300C5")
    })
    
    /// Neutral state - blue
    static let statusNeutral = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor(hex: "47AFFF")
            : UIColor(hex: "0B6ED3")
    })
    
    /// Undefined/Testing state - purple
    static let statusUndefined = Color(UIColor { traitCollection in
        traitCollection.userInterfaceStyle == .dark
            ? UIColor(hex: "9160FB")
            : UIColor(hex: "7638FA")
    })
}

// MARK: - Color Hex Extensions

/// Color Hex Initializer
/// Converts hex strings to SwiftUI Color
/// Supports 3, 6, and 8 character hex strings (with alpha)
/// Usage: Color(hex: "ED4956") or Color(hex: "#5465FE")
extension Color {
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

/// UIColor Hex Initializer
/// Converts hex strings to UIKit UIColor for use in dynamic color providers
/// Usage: UIColor(hex: "FFFFFF")
extension UIColor {
    convenience init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }
        self.init(
            red: CGFloat(r) / 255,
            green: CGFloat(g) / 255,
            blue: CGFloat(b) / 255,
            alpha: CGFloat(a) / 255
        )
    }
}
