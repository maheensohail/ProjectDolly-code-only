//
//  ContextualSubstring.swift
//  Project Dolly
//
//  Contextual Substring View Component
//  Displays rotating contextual info (location, music, partnerships, etc.)
//

import SwiftUI

/// Contextual Substring View
/// Displays rotating contextual info (location, music, partnerships, etc.)
/// Rotates every 4 seconds with 1 second fade transition
struct ContextualSubstringView: View {
    let substrings: [ContextualSubstring]
    let darkMode: Bool
    @State private var currentIndex: Int = 0
    @State private var rotationTimer: Timer?
    
    var body: some View {
        HStack(spacing: 6) {
            // Optional icon
            if let iconName = substrings[currentIndex].icon {
                IGIcon.icon(iconName, size: 12)
                    .foregroundStyle(darkMode ? .white.opacity(0.9) : IGColor.textPrimary)
            }
            
            // Text (with rotation if multiple substrings)
            // Special handling for partnerships to make account name bold
            Group {
                if substrings[currentIndex].type == .partnership {
                    let text = substrings[currentIndex].text
                    if text.hasPrefix("In partnership with ") {
                        let accountName = String(text.dropFirst("In partnership with ".count))
                        (Text("In partnership with ")
                            .font(IGTypography.body2)
                         + Text(accountName)
                            .font(IGTypography.body2Bold))
                        .foregroundStyle(darkMode ? .white.opacity(0.9) : IGColor.textPrimary)
                    } else {
                        Text(text)
                            .font(IGTypography.body2)
                            .foregroundStyle(darkMode ? .white.opacity(0.9) : IGColor.textPrimary)
                    }
                } else {
                    Text(substrings[currentIndex].text)
                        .font(IGTypography.body2)
                        .foregroundStyle(darkMode ? .white.opacity(0.9) : IGColor.textPrimary)
                }
            }
            .lineLimit(1)
            .id("substring-\(currentIndex)")
        }
        .transition(.opacity)
        .animation(.easeInOut(duration: 1.0), value: currentIndex)
        .onAppear {
            startRotation()
        }
        .onDisappear {
            stopRotation()
        }
    }
    
    private func startRotation() {
        guard substrings.count > 1 else { return }
        
        // 3 seconds per string + 1 second transition = 4 seconds total
        rotationTimer = Timer.scheduledTimer(withTimeInterval: 4.0, repeats: true) { _ in
            withAnimation(.easeInOut(duration: 1.0)) {
                currentIndex = (currentIndex + 1) % substrings.count
            }
        }
    }
    
    private func stopRotation() {
        rotationTimer?.invalidate()
        rotationTimer = nil
    }
}

