//
//  IGButtonStyle.swift
//  Project Dolly
//
//  Button styles matching Instagram's interaction patterns.
//  Based on scraped web specs: 0.95 scale on press, 200ms transition.
//

import SwiftUI

/// Instagram-style button with press scale animation (for feed/home)
struct IGPressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? IGAnimation.pressScale : 1.0)
            .animation(.easeOut(duration: IGAnimation.pressTransition), value: configuration.isPressed)
    }
}

/// Reels-specific button with more aggressive press animation
/// From scraped specs: 0.9 scale, 150ms (faster and more pronounced than feed)
struct ReelsPressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.9 : 1.0)
            .animation(.easeOut(duration: 0.15), value: configuration.isPressed)
    }
}

extension ButtonStyle where Self == IGPressableButtonStyle {
    static var igPress: IGPressableButtonStyle { IGPressableButtonStyle() }
}

extension ButtonStyle where Self == ReelsPressableButtonStyle {
    static var reelsPress: ReelsPressableButtonStyle { ReelsPressableButtonStyle() }
}

