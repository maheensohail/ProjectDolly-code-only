//
//  Animation.swift
//  Project Dolly
//
//  Instagram Animation System
//  Timing and curves for consistent motion
//

import SwiftUI

/// Instagram Animation Timing & Curves
/// Based on Material Design timing functions and Instagram web specs
/// 
/// Duration:
/// - fastIn/fastOut: 250ms (standard transitions)
/// - shortIn/shortOut: 280ms/200ms (subtle movements)
/// - mediumIn: 500ms (sheet presentations)
/// 
/// Springs:
/// - response: 0.3s (bouncy feel)
/// - damping: 0.7 (moderate bounce)
/// 
/// Interactions:
/// - pressTransition: 200ms (button feedback)
/// - pressScale: 0.95 (subtle squish)
enum IGAnimation {
    // MARK: - Duration
    static let fastIn: Double = 0.25
    static let fastOut: Double = 0.25
    static let mediumIn: Double = 0.5
    static let shortIn: Double = 0.28
    static let shortOut: Double = 0.2
    
    // MARK: - Springs
    static let springResponse: Double = 0.3
    static let springDamping: Double = 0.7
    
    // MARK: - Interaction timing (from scraped web data)
    static let pressTransition: Double = 0.2
    static let pressScale: CGFloat = 0.95
}

