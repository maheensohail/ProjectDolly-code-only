//
//  AdCTAButton.swift
//  Project Dolly
//
//  Ad CTA Button Component
//  40pt button with hairline divider, supports dwell highlight (3sec viewport)
//

import SwiftUI

/// Ad CTA Button
/// 40pt button with hairline divider, supports dwell highlight (3sec viewport)
/// Background changes to average color of ad media after dwelltime
struct AdCTAButton: View {
    let text: String
    let post: IGPost
    
    @State private var isPressed: Bool = false
    @State private var isDwelled: Bool = false
    @State private var dwellTimer: Timer?
    @State private var averageColor: Color = .gray
    @State private var isInViewport: Bool = false
    
    var body: some View {
        Button {
            // CTA action (would open advertiser link in real app)
        } label: {
            VStack(spacing: 0) {
                HStack(alignment: .center) {
                    Text(text)
                        .font(IGTypography.body1Bold)
                        .foregroundStyle((isPressed || isDwelled) ? .white : IGColor.textPrimary)
                    
                    Spacer()
                    
                    IGIcon.icon("chevron-right", size: 16)
                        .foregroundStyle((isPressed || isDwelled) ? .white : IGColor.textPrimary)
                }
                .padding(.horizontal, IGSpacing.medium)  // 16pt Instagram standard
                .frame(maxWidth: .infinity)
                .frame(height: 40)
                
                // Hairline separator
                Rectangle()
                    .fill(IGColor.lineDivider)
                    .frame(height: 0.5)
            }
            .background(isDwelled ? averageColor : (isPressed ? Color.gray : Color.clear))
            .animation(.easeInOut(duration: 0.4), value: isDwelled)
        }
        .buttonStyle(AdCTAButtonStyle(isPressed: $isPressed))
        .background(
            GeometryReader { geometry in
                Color.clear
                    .onAppear {
                        averageColor = extractAverageColor(from: post)
                        checkCTAVisibility(geometry: geometry)
                    }
                    .onChange(of: geometry.frame(in: .global).minY) { _, _ in
                        checkCTAVisibility(geometry: geometry)
                    }
            }
        )
        .onDisappear {
            isInViewport = false
            cancelDwellTimer()
        }
    }
    
    private func checkCTAVisibility(geometry: GeometryProxy) {
        let frame = geometry.frame(in: .global)
        let screenHeight = UIScreen.main.bounds.height
        
        let visibleHeight = min(frame.maxY, screenHeight) - max(frame.minY, 0)
        let visibilityRatio = visibleHeight / frame.height
        let isInCenterArea = frame.midY > screenHeight * 0.2 && frame.midY < screenHeight * 0.8
        
        let shouldBeVisible = visibilityRatio > 0.5 && isInCenterArea
        
        if shouldBeVisible && !isInViewport {
            isInViewport = true
            startDwellTimer()
        } else if !shouldBeVisible && isInViewport {
            isInViewport = false
            cancelDwellTimer()
        }
    }
    
    private func startDwellTimer() {
        guard !isDwelled, dwellTimer == nil else { return }
        
        dwellTimer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: false) { _ in
            withAnimation(.easeInOut(duration: 0.4)) {
                isDwelled = true
            }
        }
    }
    
    private func cancelDwellTimer() {
        dwellTimer?.invalidate()
        dwellTimer = nil
        if !isInViewport {
            isDwelled = false
        }
    }
    
    private func extractAverageColor(from post: IGPost) -> Color {
        var imageName: String?
        
        if let carousel = post.carouselImages, !carousel.isEmpty {
            imageName = carousel[0]
        } else if let image = post.image {
            imageName = image
        } else if post.videoName != nil {
            return Color(red: 0.3, green: 0.4, blue: 0.6)
        }
        
        guard let imageName = imageName else {
            return Color.gray
        }
        
        if let uiImage = loadImageFromBundle(imageName) {
            return uiImage.averageColor ?? Color.gray
        }
        
        return Color.gray
    }
    
    private func loadImageFromBundle(_ name: String) -> UIImage? {
        var ext = "png"
        var baseName = name
        
        if name.hasSuffix(".jpg.webp") {
            ext = "jpg.webp"
            baseName = name.replacingOccurrences(of: ".jpg.webp", with: "")
        } else if name.hasSuffix(".webp") {
            ext = "webp"
            baseName = name.replacingOccurrences(of: ".webp", with: "")
        } else if name.hasSuffix(".jpg") || name.hasSuffix(".jpeg") {
            ext = name.hasSuffix(".jpg") ? "jpg" : "jpeg"
            baseName = name.replacingOccurrences(of: ".\(ext)", with: "")
        } else if name.hasSuffix(".png") {
            ext = "png"
            baseName = name.replacingOccurrences(of: ".png", with: "")
        }
        
        if let url = Bundle.main.url(forResource: baseName, withExtension: ext),
           let image = UIImage(contentsOfFile: url.path) {
            return image
        }
        
        return nil
    }
}

/// Custom button style for Ad CTA to track press state
struct AdCTAButtonStyle: ButtonStyle {
    @Binding var isPressed: Bool
    
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .onChange(of: configuration.isPressed) { oldValue, newValue in
                isPressed = newValue
            }
    }
}

// MARK: - UIImage Extensions

/// Average Color Extension
/// Calculates the average color of an image for ad CTA dwell highlight
extension UIImage {
    var averageColor: Color? {
        guard let inputImage = CIImage(image: self) else { return nil }
        
        let extentVector = CIVector(x: inputImage.extent.origin.x,
                                    y: inputImage.extent.origin.y,
                                    z: inputImage.extent.size.width,
                                    w: inputImage.extent.size.height)
        
        guard let filter = CIFilter(name: "CIAreaAverage",
                                    parameters: [kCIInputImageKey: inputImage,
                                               kCIInputExtentKey: extentVector]) else { return nil }
        guard let outputImage = filter.outputImage else { return nil }
        
        var bitmap = [UInt8](repeating: 0, count: 4)
        let context = CIContext(options: [.workingColorSpace: kCFNull as Any])
        context.render(outputImage,
                      toBitmap: &bitmap,
                      rowBytes: 4,
                      bounds: CGRect(x: 0, y: 0, width: 1, height: 1),
                      format: .RGBA8,
                      colorSpace: nil)
        
        return Color(red: Double(bitmap[0]) / 255.0,
                    green: Double(bitmap[1]) / 255.0,
                    blue: Double(bitmap[2]) / 255.0,
                    opacity: 1.0)
    }
}

