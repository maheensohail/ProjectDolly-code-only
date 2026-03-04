//
//  IGTypography.swift
//  Project Dolly
//
//  Instagram Typography System
//  Central reference for all text styles in the app
//

import SwiftUI

/// Instagram Typography System
/// All text in the app should use these predefined styles for consistency
enum IGTypography {
    
    // MARK: - Display
    /// Display: 28pt, Bold
    /// Use for: Large titles, onboarding screens
    static let display = Font.system(size: 28, weight: .bold)
    
    // MARK: - Headings
    /// Heading 1: 20pt, Bold
    /// Use for: Screen titles, section headers
    static let heading1 = Font.system(size: 20, weight: .bold)
    
    /// Heading 2: 17pt, Semibold
    /// Use for: Subsection headers, prominent labels
    static let heading2 = Font.system(size: 17, weight: .semibold)
    
    // MARK: - Labels
    /// Label Bold: 16pt, Semibold
    /// Use for: Action buttons, emphasized labels, section headers
    static let labelBold = Font.system(size: 16, weight: .semibold)
    
    /// Label: 16pt, Regular
    /// Use for: Standard labels, button labels
    static let label = Font.system(size: 16, weight: .regular)
    
    // MARK: - Body
    /// Body 1 Bold: 14pt, Semibold
    /// Use for: Usernames, emphasized body text
    static let body1Bold = Font.system(size: 14, weight: .semibold)
    
    /// Body 1: 14pt, Regular
    /// Use for: Post captions, bios, standard body text
    static let body1 = Font.system(size: 14, weight: .regular)
    
    /// Body 2 Bold: 12pt, Semibold
    /// Use for: Metadata, counters, small emphasized text
    static let body2Bold = Font.system(size: 12, weight: .semibold)
    
    /// Body 2: 12pt, Regular
    /// Use for: Timestamps, secondary info, small body text
    static let body2 = Font.system(size: 12, weight: .regular)
    
    // MARK: - Convenience Extensions
    
    /// Apply typography style with color
    static func style(_ font: Font, color: Color) -> some View {
        EmptyView()
            .font(font)
            .foregroundStyle(color)
    }
}

// MARK: - View Extension for Easy Typography Application
extension Text {
    /// Apply Display style
    func igDisplay(color: Color = IGColor.textPrimary) -> some View {
        self.font(IGTypography.display)
            .foregroundStyle(color)
    }
    
    /// Apply Heading 1 style
    func igHeading1(color: Color = IGColor.textPrimary) -> some View {
        self.font(IGTypography.heading1)
            .foregroundStyle(color)
    }
    
    /// Apply Heading 2 style
    func igHeading2(color: Color = IGColor.textPrimary) -> some View {
        self.font(IGTypography.heading2)
            .foregroundStyle(color)
    }
    
    /// Apply Label Bold style
    func igLabelBold(color: Color = IGColor.textPrimary) -> some View {
        self.font(IGTypography.labelBold)
            .foregroundStyle(color)
    }
    
    /// Apply Label style
    func igLabel(color: Color = IGColor.textPrimary) -> some View {
        self.font(IGTypography.label)
            .foregroundStyle(color)
    }
    
    /// Apply Body 1 Bold style
    func igBody1Bold(color: Color = IGColor.textPrimary) -> some View {
        self.font(IGTypography.body1Bold)
            .foregroundStyle(color)
    }
    
    /// Apply Body 1 style
    func igBody1(color: Color = IGColor.textPrimary) -> some View {
        self.font(IGTypography.body1)
            .foregroundStyle(color)
    }
    
    /// Apply Body 2 Bold style
    func igBody2Bold(color: Color = IGColor.textPrimary) -> some View {
        self.font(IGTypography.body2Bold)
            .foregroundStyle(color)
    }
    
    /// Apply Body 2 style
    func igBody2(color: Color = IGColor.textPrimary) -> some View {
        self.font(IGTypography.body2)
            .foregroundStyle(color)
    }
}

// MARK: - Legacy Helper (for compatibility)
/// IGFont - Helper for creating fonts with optional weights
/// Provides backward compatibility with older code
enum IGFont {
    /// Body text with optional weight
    static func body(weight: Font.Weight = .regular) -> Font {
        return Font.system(size: 14, weight: weight)
    }
    
    /// Caption text with optional weight
    static func caption(weight: Font.Weight = .regular) -> Font {
        return Font.system(size: 12, weight: weight)
    }
    
    /// Caption small text with optional weight
    static func captionSmall(weight: Font.Weight = .regular) -> Font {
        return Font.system(size: 11, weight: weight)
    }
}

// MARK: - Font Extension (for Leonard's Stories integration)
extension Font {
    /// Body 1: 14pt Regular (maps to IGTypography.body1)
    static let body1 = IGTypography.body1
    
    /// Body 1 Emphasized: 14pt Semibold (maps to IGTypography.body1Bold)
    static let body1Emphasized = IGTypography.body1Bold
    
    /// Body 2: 12pt Regular (maps to IGTypography.body2)
    static let body2 = IGTypography.body2
    
    /// Body 2 Emphasized: 12pt Semibold (maps to IGTypography.body2Bold)
    static let body2Emphasized = IGTypography.body2Bold
}

