//
//  LiveCameraView.swift
//  Project Dolly
//
//  Live Camera View - Slides in from top when camera tile tapped in gallery
//  Leonard's implementation integrated with Project Dolly
//

import SwiftUI

struct LiveCameraView: View {
    @Binding var isPresented: Bool
    @State private var showDebug = false
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                Color.black
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Top spacing - 54pt from top (Dynamic Island Area)
                    Rectangle()
                        .fill(showDebug ? Color.red.opacity(0.3) : Color.clear)
                        .frame(height: 54)
                        .frame(maxWidth: .infinity)
                        .contentShape(Rectangle())
                        .onTapGesture {
                            showDebug.toggle()
                        }
                    
                    ZStack {
                        // Camera preview placeholder (use gallery media)
                        if let image = UIImage(named: "bubble-gum") {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFill()
                                .frame(width: geometry.size.width)
                                .clipped()
                                .cornerRadius(30)
                                .background(showDebug ? Color.blue.opacity(0.3) : Color.clear)
                        } else {
                            Color.gray
                                .frame(width: geometry.size.width)
                                .cornerRadius(30)
                        }
                        
                        VStack(spacing: 0) {
                            // Top Camera Actions aligned to top of media layer
                            LiveCameraTopActions(
                                showDebug: showDebug,
                                isPresented: $isPresented
                            )
                            
                            Spacer()
                            
                            // Shutter Cluster aligned to bottom of media layer
                            LiveCameraShutterCluster(showDebug: showDebug)
                        }
                    }
                    
                    // Camera Format Switcher at bottom - exactly 94pt
                    LiveCameraFormatSwitcher(isPresented: $isPresented)
                        .background(showDebug ? Color.green.opacity(0.3) : Color.clear)
                }
            }
        }
        .ignoresSafeArea()
    }
}

// MARK: - Top Camera Actions

struct LiveCameraTopActions: View {
    let showDebug: Bool
    @Binding var isPresented: Bool
    
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                // Close icon - 12px from left
                Button(action: {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                        isPresented = false
                    }
                }) {
                    if let image = UIImage(named: "close") {
                        Image(uiImage: image)
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 44, height: 44)
                            .foregroundColor(.white)
                    } else {
                        Image(systemName: "xmark")
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundColor(.white)
                    }
                }
                .frame(width: 44, height: 44)
                .padding(.leading, 12)
                
                Spacer()
                
                // Flash icon - horizontally centered
                Button(action: {
                    // Flash action
                }) {
                    if let image = UIImage(named: "flash") {
                        Image(uiImage: image)
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 44, height: 44)
                            .foregroundColor(.white)
                    } else {
                        Image(systemName: "bolt.slash.fill")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(.white)
                    }
                }
                .frame(width: 44, height: 44)
                
                Spacer()
                
                // Settings icon - 12px from right
                Button(action: {
                    // Settings action
                }) {
                    if let image = UIImage(named: "settings") {
                        Image(uiImage: image)
                            .renderingMode(.template)
                            .resizable()
                            .scaledToFit()
                            .frame(width: 44, height: 44)
                            .foregroundColor(.white)
                    } else {
                        Image(systemName: "gearshape")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(.white)
                    }
                }
                .frame(width: 44, height: 44)
                .padding(.trailing, 12)
            }
            .padding(.top, 12)
            
            Spacer()
        }
        .frame(height: 86)
        .frame(maxWidth: .infinity)
        .background(showDebug ? Color.red.opacity(0.3) : Color.clear)
    }
}

// MARK: - Shutter Cluster

struct LiveCameraShutterCluster: View {
    let showDebug: Bool
    
    var body: some View {
        HStack(spacing: 0) {
            Spacer()
                .frame(width: UIScreen.main.bounds.width * 0.04)
            
            // Effect placeholders - using simple circles for now
            Circle()
                .fill(Color.white.opacity(0.3))
                .frame(width: 36, height: 36)
                .background(showDebug ? Color.purple.opacity(0.3) : Color.clear)
            
            Spacer()
            
            Circle()
                .fill(Color.white.opacity(0.3))
                .frame(width: 48, height: 48)
                .background(showDebug ? Color.orange.opacity(0.3) : Color.clear)
            
            Spacer()
            
            // Shutter button (center)
            Circle()
                .stroke(Color.white, lineWidth: 6)
                .frame(width: 76, height: 76)
                .background(showDebug ? Color.yellow.opacity(0.3) : Color.clear)
            
            Spacer()
            
            Circle()
                .fill(Color.white.opacity(0.3))
                .frame(width: 48, height: 48)
                .background(showDebug ? Color.pink.opacity(0.3) : Color.clear)
            
            Spacer()
            
            Circle()
                .fill(Color.white.opacity(0.3))
                .frame(width: 36, height: 36)
                .background(showDebug ? Color.cyan.opacity(0.3) : Color.clear)
            
            Spacer()
                .frame(width: UIScreen.main.bounds.width * 0.04)
        }
        .frame(height: 128)
        .frame(maxWidth: .infinity)
        .background(showDebug ? Color.indigo.opacity(0.3) : Color.clear)
    }
}

// MARK: - Camera Format Switcher

struct LiveCameraFormatSwitcher: View {
    @Binding var isPresented: Bool
    
    var body: some View {
        ZStack(alignment: .topTrailing) {
            VStack(spacing: 0) {
                Color.clear
                    .frame(height: 12)
                
                HStack(spacing: 0) {
                    // Gallery Square - last picture from gallery
                    if let image = UIImage(named: "bubble-gum") {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 32, height: 32)
                            .clipShape(RoundedRectangle(cornerRadius: 4))
                            .overlay(
                                RoundedRectangle(cornerRadius: 4)
                                    .strokeBorder(Color.white, lineWidth: 2)
                            )
                            .padding(.leading, 16)
                            .onTapGesture {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                    isPresented = false
                                }
                            }
                    }
                    
                    Spacer()
                }
                
                Spacer()
            }
            
            // Format Bar - 10px from top, 56px from right
            LiveCameraFormatBar()
                .padding(.top, 10)
                .padding(.trailing, 56)
            
            // Flip icon - 10px from top, 16px from right
            Button(action: {}) {
                Circle()
                    .fill(Color.white.opacity(0.3))
                    .frame(width: 40, height: 40)
                    .overlay(
                        Image(systemName: "camera.rotate")
                            .font(.system(size: 20, weight: .medium))
                            .foregroundColor(.white)
                    )
            }
            .padding(.top, 10)
            .padding(.trailing, 16)
        }
        .frame(height: 94)
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Format Bar

struct LiveCameraFormatBar: View {
    @State private var dragOffset: CGFloat = 0
    @State private var currentOffset: CGFloat = -59.5 // Start with STORY centered (second position)
    
    let formats = ["POST", "STORY", "REEL", "LIVE"]
    let itemWidth: CGFloat = 59.5 // 238 / 4
    
    var centerIndex: Int {
        let totalOffset = currentOffset + dragOffset
        let rawIndex = Int(round(-totalOffset / itemWidth)) + 1
        return max(0, min(3, rawIndex))
    }
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(Array(formats.enumerated()), id: \.element) { index, format in
                Text(format)
                    .font(centerIndex == index ? .body1Emphasized : .body1)
                    .foregroundColor(centerIndex == index ? .white : Color(red: 168/255, green: 168/255, blue: 168/255))
                    .frame(width: itemWidth, height: 40)
            }
        }
        .offset(x: currentOffset + dragOffset)
        .frame(width: 238, height: 40)
        .clipped()
        .gesture(
            DragGesture()
                .onChanged { value in
                    dragOffset = value.translation.width
                }
                .onEnded { value in
                    // Snap to nearest format
                    let targetIndex = centerIndex
                    currentOffset = -CGFloat(targetIndex - 1) * itemWidth
                    dragOffset = 0
                }
        )
    }
}

// MARK: - Preview


