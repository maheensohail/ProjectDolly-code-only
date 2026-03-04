//
//  StoriesCamera.swift
//  Project Dolly
//
//  Stories Camera - Full camera view accessed from "+" button
//  Visual design matched to Figma camera frame
//

import SwiftUI

// MARK: - Camera Effect Model

/// Represents a camera effect/filter in the effects carousel
struct CameraEffect: Identifiable {
    let id: Int
    let name: String
    let systemIcon: String?
    let imageName: String?
    let gradientColors: [Color]?
    
    /// All available camera effects for the carousel
    static let all: [CameraEffect] = [
        CameraEffect(id: 0, name: "Normal",   systemIcon: nil,            imageName: nil,                      gradientColors: nil),
        CameraEffect(id: 1, name: "Portrait", systemIcon: nil,            imageName: "DATA-IGtoolkit-image74", gradientColors: nil),
        CameraEffect(id: 2, name: "Focus",    systemIcon: "eye",          imageName: nil,                      gradientColors: nil),
        CameraEffect(id: 3, name: "Warm",     systemIcon: "sun.max.fill", imageName: nil,                      gradientColors: [Color(hex: "F7971E"), Color(hex: "FFD200")]),
        CameraEffect(id: 4, name: "Cool",     systemIcon: "snowflake",    imageName: nil,                      gradientColors: [Color(hex: "2193B0"), Color(hex: "6DD5ED")]),
        CameraEffect(id: 5, name: "Vivid",    systemIcon: "sparkles",     imageName: nil,                      gradientColors: [Color(hex: "EE0979"), Color(hex: "FF6A00")]),
    ]
}

// MARK: - Main Camera View

struct StoriesCamera: View {
    @EnvironmentObject var app: IGAppState
    
    var body: some View {
        GeometryReader { geometry in
            let screenWidth = geometry.size.width
            let screenHeight = geometry.size.height
            let statusBarHeight: CGFloat = 54
            let bottomBarHeight: CGFloat = 60
            let homeIndicatorHeight: CGFloat = 34
            let previewHeight = screenHeight - statusBarHeight - bottomBarHeight - homeIndicatorHeight
            
            ZStack {
                Color.black
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Status bar area (Dynamic Island / notch)
                    Color.black
                        .frame(width: screenWidth, height: statusBarHeight)
                    
                    // Camera preview area with all overlays
                    CameraPreviewArea(width: screenWidth, height: previewHeight)
                        .environmentObject(app)
                    
                    // Bottom toolbar (gallery + format bar + flip)
                    CameraBottomBar(isPresented: Binding(
                        get: { app.showStoriesCamera },
                        set: { app.showStoriesCamera = $0 }
                    ))
                    .frame(width: screenWidth, height: bottomBarHeight)
                    
                    // Home indicator
                    CameraHomeIndicator()
                        .frame(width: screenWidth, height: homeIndicatorHeight)
                }
            }
        }
        .ignoresSafeArea()
        .gesture(
            DragGesture(minimumDistance: 20)
                .onEnded { gesture in
                    // Swipe left to close camera (Project Dolly gesture)
                    if gesture.translation.width < -50 {
                        app.showStoriesCamera = false
                    }
                }
        )
    }
}

// MARK: - Camera Preview Area

/// Full-bleed camera preview with overlaid header, toolbar, effects carousel, and filter label
struct CameraPreviewArea: View {
    @EnvironmentObject var app: IGAppState
    let width: CGFloat
    let height: CGFloat
    
    @State private var selectedEffectIndex: Int = 0
    @State private var showFilterName: Bool = false
    
    var body: some View {
        ZStack {
            // Camera feed placeholder image — pinned to exact dimensions
            if let image = UIImage(named: "bubble-gum") {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: width, height: height)
                    .clipped()
            } else {
                Color(hex: "1A1A1A")
                    .frame(width: width, height: height)
            }
            
            // Header overlay with gradient + action buttons
            VStack(spacing: 0) {
                CameraHeader()
                    .environmentObject(app)
                Spacer()
            }
            .frame(width: width, height: height)
            
            // Right-side camera toolbar (vertically centered)
            HStack {
                Spacer()
                CameraSideToolbar()
                    .padding(.trailing, IGSpacing.small)
            }
            .frame(width: width, height: height)
            
            // Filter name label (fades in/out when effect changes)
            Text(CameraEffect.all[selectedEffectIndex].name)
                .font(IGTypography.heading2)
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(Color.black.opacity(0.5))
                )
                .opacity(showFilterName ? 1 : 0)
            
            // Effects carousel at bottom
            VStack {
                Spacer()
                CameraEffectsCarousel(selectedIndex: $selectedEffectIndex)
                    .padding(.bottom, IGSpacing.medium)
            }
            .frame(width: width, height: height)
        }
        .frame(width: width, height: height)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .onChange(of: selectedEffectIndex) { _, newValue in
            // Show filter name briefly when switching away from Normal
            if newValue != 0 {
                withAnimation(.easeIn(duration: 0.15)) {
                    showFilterName = true
                }
            } else {
                withAnimation(.easeOut(duration: 0.2)) {
                    showFilterName = false
                }
            }
        }
        .task(id: selectedEffectIndex) {
            // Auto-hide filter name after 1 second (task auto-cancels on re-trigger)
            guard selectedEffectIndex != 0 else { return }
            try? await Task.sleep(for: .seconds(1.0))
            withAnimation(.easeOut(duration: 0.3)) {
                showFilterName = false
            }
        }
    }
}

// MARK: - Camera Effects Carousel

/// Horizontally scrollable carousel of camera effects
/// Items scale down and fade as they move away from center along a flat line
/// A persistent white ring at center acts as the "frame" that items scroll into
struct CameraEffectsCarousel: View {
    @Binding var selectedIndex: Int
    @State private var dragOffset: CGFloat = 0
    
    private let effects = CameraEffect.all
    private let itemSpacing: CGFloat = 80
    private let baseSize: CGFloat = 72
    
    var body: some View {
        ZStack {
            // Moving effect circles — scroll horizontally, scale by distance
            ForEach(effects) { effect in
                let relativeX = CGFloat(effect.id - selectedIndex) * itemSpacing + dragOffset
                let normalizedDist = min(abs(relativeX / itemSpacing), 3.0)
                
                // Scale: 1.0 at center → 0.45 at 3 items away
                let scale = max(0.45, 1.0 - normalizedDist * 0.183)
                
                // Opacity: 1.0 at center → 0.0 at 2.5 items away
                let itemOpacity = max(0.0, 1.0 - normalizedDist * 0.4)
                
                // Center progress: 1.0 when centered, 0.0 when 0.5+ items away
                // Drives crossfade between white fill (capture look) and effect preview
                let centerProgress = max(0.0, 1.0 - normalizedDist * 2.0)
                
                let itemSize = baseSize * scale
                
                EffectCircleView(
                    effect: effect,
                    size: itemSize,
                    centerProgress: centerProgress
                )
                .opacity(itemOpacity)
                .offset(x: relativeX)
                .zIndex(Double(10 - Int(normalizedDist * 3)))
            }
            
            // Fixed capture ring — always visible at center, items scroll "into" it
            Circle()
                .strokeBorder(Color.white, lineWidth: 3)
                .frame(width: baseSize, height: baseSize)
                .zIndex(20)
                .allowsHitTesting(false)
        }
        .frame(maxWidth: .infinity)
        .frame(height: 80)
        .contentShape(Rectangle())
        .gesture(
            DragGesture(minimumDistance: 5)
                .onChanged { value in
                    dragOffset = value.translation.width
                }
                .onEnded { value in
                    // Project final position using velocity
                    let velocity = value.predictedEndTranslation.width - value.translation.width
                    let projectedOffset = dragOffset + velocity * 0.3
                    let indexShift = Int(round(-projectedOffset / itemSpacing))
                    let newIndex = max(0, min(effects.count - 1, selectedIndex + indexShift))
                    
                    withAnimation(.spring(response: IGAnimation.springResponse, dampingFraction: IGAnimation.springDamping)) {
                        selectedIndex = newIndex
                        dragOffset = 0
                    }
                }
        )
    }
}

// MARK: - Effect Circle View

/// Individual effect circle that scrolls through the fixed capture ring
/// Shows white fill when centered (capture-button interior) and effect preview when off-center
struct EffectCircleView: View {
    let effect: CameraEffect
    let size: CGFloat
    let centerProgress: CGFloat
    
    var body: some View {
        ZStack {
            // White fill — fades in as item locks into the center ring
            if centerProgress > 0 {
                Circle()
                    .fill(Color.white)
                    .frame(width: size * 0.82, height: size * 0.82)
                    .opacity(Double(centerProgress))
            }
            
            // Effect preview — visible when not fully centered
            if centerProgress < 1 {
                effectContent
                    .frame(width: size * 0.85, height: size * 0.85)
                    .clipShape(Circle())
                    .opacity(Double(1 - centerProgress))
            }
        }
        .frame(width: size, height: size)
    }
    
    /// Renders the effect's visual preview based on its type
    @ViewBuilder
    private var effectContent: some View {
        if let imageName = effect.imageName, let img = UIImage(named: imageName) {
            // Photo-based effect (e.g., Portrait)
            Image(uiImage: img)
                .resizable()
                .scaledToFill()
        } else if let colors = effect.gradientColors {
            // Gradient-based effect with optional icon overlay (e.g., Warm, Cool, Vivid)
            Circle()
                .fill(LinearGradient(colors: colors, startPoint: .topLeading, endPoint: .bottomTrailing))
                .overlay(
                    Group {
                        if let icon = effect.systemIcon {
                            Image(systemName: icon)
                                .font(.system(size: size * 0.3, weight: .medium))
                                .foregroundColor(.white)
                        }
                    }
                )
        } else if let icon = effect.systemIcon {
            // Icon-only effect (e.g., Focus)
            Circle()
                .fill(Color.white.opacity(0.15))
                .overlay(
                    Image(systemName: icon)
                        .font(.system(size: size * 0.35, weight: .medium))
                        .foregroundColor(.white.opacity(0.8))
                )
        } else {
            // Normal — simple white ring outline (smaller echo of the fixed ring)
            Circle()
                .strokeBorder(Color.white, lineWidth: 2)
        }
    }
}

// MARK: - Camera Header

/// Top header with gradient background, close/flash/settings buttons
/// Close and Settings use glass (ultra-thin material) circle backgrounds
struct CameraHeader: View {
    @EnvironmentObject var app: IGAppState
    
    var body: some View {
        ZStack(alignment: .top) {
            // Subtle gradient for legibility over camera content
            LinearGradient(
                colors: [Color.black.opacity(0.3), Color.clear],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 100)
            
            // Action buttons row
            HStack {
                // Close button — glass circle backdrop
                Button(action: {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        app.showStoriesCamera = false
                    }
                }) {
                    ZStack {
                        Circle()
                            .fill(.ultraThinMaterial)
                            .frame(width: IGSpacing.touchTarget, height: IGSpacing.touchTarget)
                        
                        if let img = UIImage(named: "x") {
                            Image(uiImage: img)
                                .renderingMode(.template)
                                .resizable()
                                .scaledToFit()
                                .frame(width: IGSize.iconLarge, height: IGSize.iconLarge)
                                .foregroundColor(.white)
                        } else {
                            Image(systemName: "xmark")
                                .font(.system(size: 18, weight: .semibold))
                                .foregroundColor(.white)
                        }
                    }
                }
                
                Spacer()
                
                // Flash button — no background, icon only
                Button(action: {}) {
                    if let img = UIImage(named: "flash") {
                        Image(uiImage: img)
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(width: IGSpacing.touchTarget, height: IGSpacing.touchTarget)
                            .foregroundColor(.white)
                    } else {
                        Image(systemName: "bolt.slash.fill")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(.white)
                    }
                }
                .frame(width: IGSpacing.touchTarget, height: IGSpacing.touchTarget)
                
                Spacer()
                
                // Settings button — glass circle backdrop
                Button(action: {}) {
                    ZStack {
                        Circle()
                            .fill(.ultraThinMaterial)
                            .frame(width: IGSpacing.touchTarget, height: IGSpacing.touchTarget)
                        
                        if let img = UIImage(named: "settings") {
                            Image(uiImage: img)
                                .renderingMode(.template)
                                .resizable()
                                .scaledToFit()
                                .frame(width: IGSize.iconLarge, height: IGSize.iconLarge)
                                .foregroundColor(.white)
                        } else {
                            Image(systemName: "gearshape")
                                .font(.system(size: 18, weight: .medium))
                                .foregroundColor(.white)
                        }
                    }
                }
            }
            .padding(.horizontal, IGSpacing.small)
            .padding(.top, IGSpacing.small)
        }
    }
}

// MARK: - Camera Side Toolbar

/// Vertical toolbar on the right side of the camera preview
/// Contains: Text (Aa), Boomerang, Layout grid, Chevron down
struct CameraSideToolbar: View {
    var body: some View {
        VStack(spacing: IGSpacing.xxsmall) {
            // Text tool (Aa)
            cameraToolbarButton(
                systemIcon: "textformat.size",
                size: 22
            )
            
            // Boomerang (∞)
            cameraToolbarButton(
                systemIcon: "infinity",
                size: 22
            )
            
            // Layout grid
            cameraToolbarButton(
                systemIcon: "rectangle.grid.2x2",
                size: 20
            )
            
            // Chevron down (more options)
            Button(action: {}) {
                if let img = UIImage(named: "chevron-down-pano") {
                    Image(uiImage: img)
                        .renderingMode(.template)
                        .resizable()
                        .scaledToFit()
                        .frame(width: IGSize.iconLarge, height: IGSize.iconLarge)
                        .foregroundColor(.white)
                        .frame(width: IGSpacing.touchTarget, height: IGSpacing.touchTarget)
                } else {
                    Image(systemName: "chevron.down")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.white)
                        .frame(width: IGSpacing.touchTarget, height: IGSpacing.touchTarget)
                }
            }
        }
    }
    
    /// Reusable toolbar button with SF Symbol
    private func cameraToolbarButton(systemIcon: String, size: CGFloat) -> some View {
        Button(action: {}) {
            Image(systemName: systemIcon)
                .font(.system(size: size, weight: .medium))
                .foregroundColor(.white)
                .frame(width: IGSpacing.touchTarget, height: IGSpacing.touchTarget)
        }
    }
}

// MARK: - Camera Bottom Bar

/// Bottom toolbar with gallery thumbnail, pill-shaped format bar, and flip button
/// Includes left/right shade gradients for edge-fade effect
struct CameraBottomBar: View {
    @Binding var isPresented: Bool
    
    var body: some View {
        ZStack {
            // Background
            Color.black
            
            // Format bar pill (centered, offset 20pt right per Figma)
            FormatBar()
                .offset(x: 20)
            
            // Left shade gradient (fades from black to clear, over format bar edges)
            HStack(spacing: 0) {
                LinearGradient(
                    stops: [
                        .init(color: .black, location: 0),
                        .init(color: .black, location: 0.5),
                        .init(color: .clear, location: 1.0)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .frame(width: 80)
                
                Spacer()
            }
            
            // Right shade gradient (fades from clear to black)
            HStack(spacing: 0) {
                Spacer()
                
                LinearGradient(
                    stops: [
                        .init(color: .clear, location: 0),
                        .init(color: .black, location: 0.5),
                        .init(color: .black, location: 1.0)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .frame(width: 80)
            }
            
            // Gallery thumbnail (left) and Flip button (right) — top layer
            HStack {
                // Gallery thumbnail — white container with inner photo
                Button(action: {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        isPresented = false
                    }
                }) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 6)
                            .fill(Color.white)
                            .frame(width: 36, height: 36)
                            .shadow(color: Color.black.opacity(0.2), radius: 0.5)
                            .shadow(color: Color.black.opacity(0.15), radius: 5)
                        
                        if let img = UIImage(named: "bubble-gum") {
                            Image(uiImage: img)
                                .resizable()
                                .scaledToFill()
                                .frame(width: 32, height: 32)
                                .clipShape(RoundedRectangle(cornerRadius: 4))
                        } else {
                            RoundedRectangle(cornerRadius: 4)
                                .fill(Color.gray)
                                .frame(width: 32, height: 32)
                        }
                    }
                }
                
                Spacer()
                
                // Flip camera button
                Button(action: {}) {
                    Image(systemName: "arrow.triangle.2.circlepath")
                        .font(.system(size: 20, weight: .medium))
                        .foregroundColor(.white)
                        .frame(width: 40, height: 40)
                }
            }
            .padding(.horizontal, IGSpacing.medium)
        }
    }
}

// MARK: - Format Bar

/// Pill-shaped format selector: POST / STORY / REEL / LIVE
/// Matches Figma: dark pill background with shadow
struct FormatBar: View {
    @State private var selectedIndex: Int = 1 // Start on STORY
    
    let formats = ["POST", "STORY", "REEL", "LIVE"]
    
    var body: some View {
        HStack(spacing: IGSpacing.medium) {
            ForEach(Array(formats.enumerated()), id: \.element) { index, format in
                Text(format)
                    .font(selectedIndex == index ? .body1Emphasized : .body1)
                    .foregroundColor(selectedIndex == index ? .white : .white.opacity(0.7))
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            selectedIndex = index
                        }
                    }
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 11)
        .background(
            Capsule()
                .fill(Color(hex: "1A1A1A"))
        )
        .shadow(color: .black.opacity(0.5), radius: 10, x: 0, y: 8)
    }
}

// MARK: - Home Indicator

/// Bottom home indicator bar (white pill, 34pt area)
struct CameraHomeIndicator: View {
    var body: some View {
        VStack {
            Spacer()
            RoundedRectangle(cornerRadius: 100)
                .fill(Color(hex: "F5F5F5"))
                .frame(width: 134, height: 5)
                .padding(.bottom, IGSpacing.xsmall)
        }
        .background(Color.black)
    }
}
