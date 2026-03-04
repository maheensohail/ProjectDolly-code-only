//
//  StickersSheet.swift
//  Project Dolly
//
//  Stickers sheet for Stories post-capture
//  Presents sticker categories and trending sticker thumbnails
//

import SwiftUI

// MARK: - Sticker Category Model

private struct StickerCategory: Identifiable {
    let id: String
    let label: String
    let iconName: String       // SF Symbol name
    let iconColor: Color
    let rotation: Double       // Slight playful tilt
}

private let stickerCategories: [StickerCategory] = [
    StickerCategory(id: "location", label: "Location", iconName: "mappin.and.ellipse", iconColor: Color(hex: "ED4956"), rotation: 1),
    StickerCategory(id: "mention", label: "@mention", iconName: "at", iconColor: Color(hex: "5465FE"), rotation: -1),
    StickerCategory(id: "music", label: "Music", iconName: "music.note", iconColor: Color(hex: "FF0169"), rotation: 1),
    StickerCategory(id: "photo", label: "Photo", iconName: "photo", iconColor: Color(hex: "1CD164"), rotation: 1),
    StickerCategory(id: "gif", label: "GIF", iconName: "magnifyingglass", iconColor: Color(hex: "1CD164"), rotation: 1),
    StickerCategory(id: "addyours", label: "Add yours", iconName: "plus.rectangle.on.rectangle", iconColor: Color(hex: "FF0169"), rotation: -1),
    StickerCategory(id: "frames", label: "Frames", iconName: "rectangle.split.2x2", iconColor: Color(hex: "5465FE"), rotation: -1),
    StickerCategory(id: "reveal", label: "Reveal", iconName: "eye.slash", iconColor: Color(hex: "FF7A00"), rotation: 1),
    StickerCategory(id: "cutouts", label: "Cutouts", iconName: "scissors", iconColor: Color(hex: "FFD600"), rotation: -1),
    StickerCategory(id: "questions", label: "Questions", iconName: "questionmark.bubble", iconColor: Color(hex: "FF0169"), rotation: 1),
    StickerCategory(id: "avatar", label: "Avatar", iconName: "person.crop.circle", iconColor: Color(hex: "5465FE"), rotation: -1),
    StickerCategory(id: "poll", label: "Poll", iconName: "chart.bar", iconColor: Color(hex: "FF7A00"), rotation: 1),
    StickerCategory(id: "link", label: "Link", iconName: "link", iconColor: Color(hex: "5465FE"), rotation: -1),
    StickerCategory(id: "aistickers", label: "AI Stickers", iconName: "sparkles", iconColor: Color(hex: "D300C5"), rotation: 1),
    StickerCategory(id: "hashtag", label: "#hashtag", iconName: "number", iconColor: Color(hex: "5465FE"), rotation: -1),
    StickerCategory(id: "donation", label: "Donation", iconName: "heart.circle", iconColor: Color(hex: "ED4956"), rotation: 1),
    StickerCategory(id: "countdown", label: "Countdown", iconName: "timer", iconColor: Color(hex: "D300C5"), rotation: -1),
]

// MARK: - Stickers Sheet

struct StickersSheet: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 0) {
            // Drag handle
            Capsule()
                .fill(Color.white.opacity(0.3))
                .frame(width: 36, height: 5)
                .padding(.top, 16)
                .padding(.bottom, 8)
            
            // Search bar
            StickerSearchBar()
                .padding(.horizontal, IGSpacing.medium)
                .padding(.vertical, IGSpacing.medium)
            
            // Scrollable content
            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Core sticker categories
                    StickerCategoryGrid()
                    
                    // Trending stickers section
                    TrendingStickerRows()
                }
                .padding(.bottom, 40)
            }
        }
        .background(
            Color(hex: "2D2D2D").opacity(0.74)
                .background(.ultraThinMaterial)
                .environment(\.colorScheme, .dark)
        )
        .presentationDetents([.large])
        .presentationCornerRadius(IGCornerRadius.large)
        .presentationDragIndicator(.hidden)
        .preferredColorScheme(.dark)
    }
}

// MARK: - Search Bar

private struct StickerSearchBar: View {
    var body: some View {
        HStack(spacing: 6) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 16))
                .foregroundStyle(.white)
            
            Text("Search")
                .font(IGTypography.label)
                .foregroundStyle(.white)
            
            Spacer()
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(
            RoundedRectangle(cornerRadius: 10)
                .fill(.white.opacity(0.15))
        )
        .frame(height: 36)
    }
}

// MARK: - Sticker Category Grid (flow layout)

private struct StickerCategoryGrid: View {
    var body: some View {
        // Manual wrap layout matching Figma rows
        let rows: [[StickerCategory]] = buildRows()
        
        VStack(spacing: IGSpacing.small) {
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                HStack(spacing: IGSpacing.small) {
                    ForEach(row) { category in
                        StickerCategoryPill(category: category)
                    }
                }
            }
        }
        .padding(.horizontal, IGSpacing.medium)
    }
    
    /// Build rows matching the Figma layout
    private func buildRows() -> [[StickerCategory]] {
        // Row groupings matching the Figma screenshot
        let indices: [[Int]] = [
            [0, 1, 2],       // Location, @mention, Music
            [3, 4, 5],       // Photo, GIF, Add yours
            [6, 7],          // Frames, Reveal
            [8, 9],          // Cutouts, Questions
            [10, 11, 12],    // Avatar, Poll, Link
            [13],            // AI Stickers
            [14, 15],        // #hashtag, Donation
            [16],            // Countdown
        ]
        return indices.map { group in
            group.compactMap { idx in
                idx < stickerCategories.count ? stickerCategories[idx] : nil
            }
        }
    }
}

// MARK: - Sticker Category Pill

private struct StickerCategoryPill: View {
    let category: StickerCategory
    
    var body: some View {
        Button(action: {}) {
            HStack(spacing: 6) {
                Image(systemName: category.iconName)
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(category.iconColor)
                    .frame(width: 18, height: 18)
                
                Text(category.label)
                    .font(.system(size: 16, weight: .regular))
                    .foregroundStyle(IGColor.alwaysDark)
                    .lineLimit(1)
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 8)
            .background(
                RoundedRectangle(cornerRadius: IGSpacing.small)
                    .fill(.white)
                    .shadow(color: .black.opacity(0.12), radius: 8, x: 0, y: 2)
            )
            .rotationEffect(.degrees(category.rotation))
        }
    }
}

// MARK: - Trending Sticker Rows

private struct TrendingStickerRows: View {
    // Placeholder sticker data — expressive phrase names
    private let stickerNames = [
        "BFFR", "Fam", "Mid", "W", "OMG",
        "Vibes", "POV", "TBH", "TYSM", "IYKYK",
        "Touch Grass", "No Crumbs", "4K", "TTM", "Standing"
    ]
    
    var body: some View {
        VStack(spacing: 16) {
            // Row 1
            stickerRow(Array(stickerNames.prefix(5)), offset: 0)
            // Row 2
            stickerRow(Array(stickerNames.dropFirst(5).prefix(5)), offset: 5)
            // Row 3
            stickerRow(Array(stickerNames.dropFirst(10).prefix(5)), offset: 10)
        }
        .padding(.horizontal, IGSpacing.medium)
    }
    
    private func stickerRow(_ names: [String], offset: Int) -> some View {
        HStack(spacing: 12) {
            ForEach(Array(names.enumerated()), id: \.offset) { index, name in
                StickerThumbnail(name: name, colorIndex: offset + index)
            }
        }
    }
}

// MARK: - Sticker Thumbnail

private struct StickerThumbnail: View {
    let name: String
    let colorIndex: Int
    
    // Rotating pastel colors for visual variety
    private let colors: [Color] = [
        Color(hex: "ED4956"), Color(hex: "FF7A00"), Color(hex: "FFD600"),
        Color(hex: "1CD164"), Color(hex: "5465FE"), Color(hex: "D300C5"),
        Color(hex: "FF0169"), Color(hex: "4A5DF9"),
    ]
    
    var body: some View {
        Button(action: {}) {
            ZStack {
                RoundedRectangle(cornerRadius: IGCornerRadius.small)
                    .fill(colors[colorIndex % colors.count].opacity(0.15))
                
                Text(name)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(colors[colorIndex % colors.count])
                    .multilineTextAlignment(.center)
            }
            .frame(width: 64, height: 64)
        }
    }
}

// MARK: - Preview

#Preview {
    Color.black
        .sheet(isPresented: .constant(true)) {
            StickersSheet()
        }
}
