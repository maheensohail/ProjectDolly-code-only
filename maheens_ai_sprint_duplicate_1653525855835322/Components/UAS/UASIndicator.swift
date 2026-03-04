//
//  UASIndicator.swift
//  Project Dolly
//
//  Unified Attribution System Indicator
//  Reusable overlay component for media attribution tags
//

import SwiftUI

// MARK: - UAS Indicator
/// Small circular indicator that overlays on media to show attributions
/// Positioned in bottom-left corner of photos/carousels
struct UASIndicator: View {
    let attribution: UASAttribution
    let onTap: () -> Void
    
    var body: some View {
        Button {
            onTap()
        } label: {
            ZStack {
                Circle()
                    .fill(Color(hex: "262626").opacity(0.9))
                    .frame(width: 26, height: 26)
                
                IGIcon.icon(attribution.type.iconName, size: 12)
                    .foregroundStyle(.white)
            }
        }
        .buttonStyle(.plain)
    }
}

