//
//  LightingControlWheel.swift
//  Project Dolly
//
//  Horizontal capsule slider for adjusting lighting parameters.
//  Two modes: Weather options (icons) and Clock (time labels).
//  Icons adapt based on the detected SceneType.
//  Format bar below toggles between modes.
//

import SwiftUI

// MARK: - Wheel Mode

enum WheelMode {
    case options
    case time
}

// MARK: - Time Options

private let timeOptions: [LightEditOption] = [
    LightEditOption(
        id: "noon", label: "12 PM",
        promptDescription: "bright midday sunlight at noon, strong overhead light with short shadows, vivid clear sky, high color temperature, evenly lit scene with maximum daylight",
        loadingMessage: "Setting to noon...",
        bundleIcon: "", fallbackSFSymbol: "sun.max.fill"
    ),
    LightEditOption(
        id: "evening", label: "6 PM",
        promptDescription: "warm golden hour evening light at 6 PM, rich amber sunset tones, long dramatic shadows, sun low on the horizon casting warm directional light, orange and pink sky",
        loadingMessage: "Setting to evening...",
        bundleIcon: "", fallbackSFSymbol: "sunset.fill"
    ),
    LightEditOption(
        id: "midnight", label: "12 AM",
        promptDescription: "deep midnight darkness at 12 AM, night sky with moonlight, cool blue-tinted ambient light, stars visible, artificial street lights or ambient glow, very dark shadows",
        loadingMessage: "Setting to midnight...",
        bundleIcon: "", fallbackSFSymbol: "moon.fill"
    ),
    LightEditOption(
        id: "dawn", label: "6 AM",
        promptDescription: "soft early morning dawn light at 6 AM, gentle pink and purple sunrise glow on the horizon, cool misty atmosphere, delicate pastel tones, first light of day breaking through",
        loadingMessage: "Setting to dawn...",
        bundleIcon: "", fallbackSFSymbol: "sunrise.fill"
    ),
]

// MARK: - Lighting Control Wheel

struct LightingControlWheel: View {
    var sceneType: SceneType = .outdoor
    var onBack: () -> Void
    var onOptionSelected: ((LightEditOption) -> Void)?
    @Binding var isDragging: Bool
    var initialIndoorLevel: CGFloat
    var initialOutdoorIndex: Int

    @State private var selectedIndex: Int
    @State private var dragProgress: CGFloat?
    @State private var mode: WheelMode
    @State private var clockProgress: CGFloat = 0.5
    @State private var indoorProgress: CGFloat

    private let trackWidth: CGFloat = 289
    private let trackHeight: CGFloat = 48
    private let iconSize: CGFloat = 24
    private let thumbPadding: CGFloat = 24

    private var isIndoorContinuous: Bool {
        sceneType == .indoor && mode == .options
    }

    init(sceneType: SceneType = .outdoor, onBack: @escaping () -> Void, onOptionSelected: ((LightEditOption) -> Void)? = nil, isDragging: Binding<Bool>, initialIndoorLevel: CGFloat = 50, initialOutdoorIndex: Int = 0) {
        self.sceneType = sceneType
        self.onBack = onBack
        self.onOptionSelected = onOptionSelected
        self._isDragging = isDragging
        self.initialIndoorLevel = initialIndoorLevel
        self.initialOutdoorIndex = initialOutdoorIndex
        let clampedIndex = max(0, min(initialOutdoorIndex, sceneType.options.count - 1))
        self._mode = State(initialValue: .options)
        self._selectedIndex = State(initialValue: sceneType == .indoor ? 0 : clampedIndex)
        self._indoorProgress = State(initialValue: min(1, max(0, initialIndoorLevel / 100)))
    }

    // MARK: - Computed Properties

    private var currentOptions: [LightEditOption] {
        mode == .time ? timeOptions : sceneType.options
    }

    private var optionCount: Int { currentOptions.count }

    private var usableWidth: CGFloat { trackWidth - thumbPadding * 2 }

    private func thumbX(for index: Int) -> CGFloat {
        guard optionCount > 1 else { return trackWidth / 2 }
        return thumbPadding + usableWidth * CGFloat(index) / CGFloat(optionCount - 1)
    }

    private var currentThumbX: CGFloat {
        if let progress = dragProgress {
            return thumbPadding + usableWidth * max(0, min(1, progress))
        }
        if mode == .time {
            return thumbPadding + usableWidth * clockProgress
        }
        if isIndoorContinuous {
            return thumbPadding + usableWidth * indoorProgress
        }
        return thumbX(for: selectedIndex)
    }

    private func nearestIndex(forProgress progress: CGFloat) -> Int {
        guard optionCount > 1 else { return 0 }
        let clamped = max(0, min(1, progress))
        return max(0, min(optionCount - 1, Int(round(clamped * CGFloat(optionCount - 1)))))
    }

    private var displayedOption: LightEditOption {
        if let progress = dragProgress {
            let idx = nearestIndex(forProgress: progress)
            return currentOptions[idx]
        }
        return currentOptions[min(selectedIndex, currentOptions.count - 1)]
    }

    // MARK: - Clock Helpers

    private var currentClockMinutes: Int {
        let progress = dragProgress ?? clockProgress
        return totalMinutesFromProgress(max(0, min(1, progress)))
    }

    private func totalMinutesFromProgress(_ progress: CGFloat) -> Int {
        let raw = progress * 1440
        let snapped = Int((raw / 30).rounded()) * 30
        return min(1410, max(0, snapped))
    }

    private func formattedTimeString(from totalMinutes: Int) -> String {
        let hour24 = totalMinutes / 60
        let minute = totalMinutes % 60
        let hour12 = hour24 == 0 ? 12 : (hour24 > 12 ? hour24 - 12 : hour24)
        let ampm = hour24 < 12 ? "AM" : "PM"
        return String(format: "%d:%02d %@", hour12, minute, ampm)
    }

    private func promptForMinutes(_ totalMinutes: Int) -> String {
        let hour = totalMinutes / 60
        let timeStr = formattedTimeString(from: totalMinutes)
        switch hour {
        case 0...3:
            return "deep midnight darkness at \(timeStr), night sky with moonlight, cool blue-tinted ambient light, stars visible, artificial street lights or ambient glow, very dark shadows"
        case 4...5:
            return "pre-dawn at \(timeStr), first hints of light on the eastern horizon, deep blue sky transitioning to lighter tones, cool misty atmosphere, very early morning stillness"
        case 6...7:
            return "soft early morning dawn light at \(timeStr), gentle pink and purple sunrise glow on the horizon, cool misty atmosphere, delicate pastel tones, first light of day breaking through"
        case 8...9:
            return "fresh morning light at \(timeStr), warm low-angle sunlight with long soft shadows, bright clean sky, crisp and vibrant colors, gentle golden warmth"
        case 10...11:
            return "bright late morning light at \(timeStr), sun climbing higher with shortening shadows, clear vivid sky, balanced warm daylight, evenly illuminated scene"
        case 12...13:
            return "bright midday sunlight at \(timeStr), strong overhead light with short shadows, vivid clear sky, high color temperature, evenly lit scene with maximum daylight"
        case 14...15:
            return "warm afternoon sunlight at \(timeStr), sun beginning to lower, slightly warmer light than midday, moderate shadows starting to lengthen, rich saturated colors"
        case 16...17:
            return "warm golden hour light at \(timeStr), rich amber tones, long dramatic shadows, sun low casting warm directional light, soft diffused golden glow"
        case 18...19:
            return "warm golden hour evening light at \(timeStr), rich amber sunset tones, long dramatic shadows, sun low on the horizon casting warm directional light, orange and pink sky"
        case 20...21:
            return "dusky twilight at \(timeStr), deep blue and purple sky with remnants of sunset on the horizon, city lights beginning to glow, cool ambient light with warm artificial highlights"
        case 22...23:
            return "late night darkness at \(timeStr), deep dark sky, cool blue-tinted ambient light, artificial street lights and ambient glow, strong contrast between light sources and shadows"
        default:
            return "natural ambient light at \(timeStr)"
        }
    }

    // MARK: - Indoor Continuous Helpers

    private var currentIndoorLevel: CGFloat {
        let progress = dragProgress ?? indoorProgress
        return max(0, min(100, progress * 100))
    }

    private func indoorRangeLabel(for level: CGFloat) -> String {
        switch level {
        case 0..<15:    return "Midnight"
        case 15..<30:   return "Moody"
        case 30..<45:   return "Cozy"
        case 45..<60:   return "Natural"
        case 60..<75:   return "Airy"
        case 75..<90:   return "Glow"
        default:        return "Radiant"
        }
    }

    private func indoorPrompt(for level: CGFloat) -> String {
        switch level {
        case 0..<15:
            return "very dark indoor scene, deep shadows with minimal visibility, near-blackout room with faint ambient traces, heavy underexposure"
        case 15..<30:
            return "dim moody indoor room lighting, soft shadows, cozy but dramatic low-light atmosphere, warm undertones with reduced visibility"
        case 30..<45:
            return "warm cozy indoor lighting with soft golden tungsten glow from table lamps or candles, amber tones, comfortable inviting intimate atmosphere"
        case 45..<60:
            return "balanced natural indoor daylight, realistic room lighting from windows, neutral color temperature, even illumination with gentle shadows"
        case 60..<75:
            return "bright window light indoors, soft shadows, open airy feel, slightly elevated exposure, clean whites with gentle natural glow"
        case 75..<90:
            return "brightened indoor exposure with clean Instagram aesthetic, lifted shadows, glowing highlights, even luminous illumination throughout the space"
        default:
            return "very bright indoor lighting, high exposure almost studio-lit, blown highlights, maximum brightness with crisp clean white light filling every corner"
        }
    }

    private func indoorLoadingMessage(for level: CGFloat) -> String {
        switch level {
        case 0..<15:    return "Dimming to midnight..."
        case 15..<30:   return "Setting the mood..."
        case 30..<45:   return "Warming it up..."
        case 45..<60:   return "Balancing the light..."
        case 60..<75:   return "Brightening up..."
        case 75..<90:   return "Adding glow..."
        default:        return "Going radiant..."
        }
    }

    var activeOption: LightEditOption {
        let opts = sceneType.options
        return opts[min(selectedIndex, opts.count - 1)]
    }

    var activeTimeOption: LightEditOption {
        return timeOptions[min(selectedIndex, timeOptions.count - 1)]
    }

    // MARK: - Body

    var body: some View {
        VStack(spacing: 12) {
            sliderView

            formatBar
        }
    }

    // MARK: - Slider

    private var sliderView: some View {
        let fillWidth = max(trackHeight, currentThumbX + trackHeight / 2)

        return ZStack(alignment: .leading) {
            // Track: FixedAlwaysDarkBlur — #2b3036 at 50% over backdrop blur 22.5
            Capsule()
                .fill(Color(red: 0x2b/255, green: 0x30/255, blue: 0x36/255).opacity(0.5))
                .background(.ultraThinMaterial, in: Capsule())
                .environment(\.colorScheme, .dark)

            // Fill glow (soft bloom, clipped to track)
            Capsule()
                .fill(Color.white.opacity(0.06))
                .frame(width: min(fillWidth + 24, trackWidth), height: trackHeight)
                .blur(radius: 16)

            // Fill capsule with glass gradient
            Capsule()
                .fill(
                    LinearGradient(
                        stops: [
                            .init(color: .white.opacity(0.32), location: 0),
                            .init(color: .white.opacity(0.20), location: 0.6),
                            .init(color: .white.opacity(0.14), location: 1.0),
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .overlay(
                    RadialGradient(
                        colors: [.white.opacity(0.12), .clear],
                        center: .trailing,
                        startRadius: 0,
                        endRadius: fillWidth * 0.5
                    )
                    .clipShape(Capsule())
                )
                .shadow(
                    color: Color(red: 12/255, green: 16/255, blue: 20/255).opacity(0.16),
                    radius: 16, x: 0, y: 8
                )
                .frame(width: min(fillWidth, trackWidth), height: trackHeight)

            // Thumb content
            Group {
                if mode == .time {
                    Text(formattedTimeString(from: currentClockMinutes))
                        .font(IGTypography.body2Bold)
                        .foregroundStyle(.white)
                        .fixedSize()
                        .frame(width: 0, alignment: .trailing)
                        .offset(x: currentThumbX + 12)
                } else if isIndoorContinuous {
                    Text(indoorRangeLabel(for: currentIndoorLevel))
                        .font(IGTypography.body2Bold)
                        .foregroundStyle(.white)
                        .fixedSize()
                        .contentTransition(.numericText())
                        .animation(.easeInOut(duration: 0.15), value: indoorRangeLabel(for: currentIndoorLevel))
                        .frame(width: 0, alignment: .trailing)
                        .offset(x: currentThumbX + 12)
                } else {
                    let option = displayedOption
                    Group {
                        if let text = option.dialText {
                            Text(text)
                                .font(IGTypography.body2Bold)
                                .foregroundStyle(.white)
                        } else {
                            iconView(
                                bundleIcon: option.bundleIcon,
                                fallback: option.fallbackSFSymbol
                            )
                        }
                    }
                    .offset(x: currentThumbX - iconSize / 2)
                }
            }
        }
        .frame(width: trackWidth, height: trackHeight)
        .clipShape(Capsule())
        .contentShape(Capsule())
        .gesture(sliderGesture)
    }

    // MARK: - Gesture

    private var sliderGesture: some Gesture {
        DragGesture(minimumDistance: 0)
            .onChanged { value in
                if !isDragging {
                    withAnimation(.easeOut(duration: 0.2)) {
                        isDragging = true
                    }
                }
                let progress = (value.location.x - thumbPadding) / usableWidth
                withAnimation(.interactiveSpring(response: 0.08, dampingFraction: 0.9)) {
                    dragProgress = max(0, min(1, progress))
                }
            }
            .onEnded { _ in
                let progress = dragProgress ?? 0

                if mode == .time {
                    let clampedProgress = max(0, min(1, progress))
                    let minutes = totalMinutesFromProgress(clampedProgress)
                    let snappedProgress = CGFloat(minutes) / 1440.0
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                        clockProgress = snappedProgress
                        dragProgress = nil
                    }
                    withAnimation(.easeIn(duration: 0.3)) {
                        isDragging = false
                    }
                    let timeStr = formattedTimeString(from: minutes)
                    let option = LightEditOption(
                        id: "time_\(minutes)",
                        label: timeStr,
                        promptDescription: promptForMinutes(minutes),
                        loadingMessage: "Setting to \(timeStr)...",
                        bundleIcon: "", fallbackSFSymbol: "clock",
                        dialText: timeStr
                    )
                    onOptionSelected?(option)
                } else if isIndoorContinuous {
                    let clampedProgress = max(0, min(1, progress))
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                        indoorProgress = clampedProgress
                        dragProgress = nil
                    }
                    withAnimation(.easeIn(duration: 0.3)) {
                        isDragging = false
                    }
                    let level = clampedProgress * 100
                    let label = indoorRangeLabel(for: level)
                    let option = LightEditOption(
                        id: "indoor_\(Int(level))",
                        label: label,
                        promptDescription: indoorPrompt(for: level),
                        loadingMessage: indoorLoadingMessage(for: level),
                        bundleIcon: "", fallbackSFSymbol: "lightbulb.fill"
                    )
                    onOptionSelected?(option)
                } else {
                    let newIndex = nearestIndex(forProgress: progress)
                    withAnimation(.spring(response: 0.25, dampingFraction: 0.8)) {
                        selectedIndex = newIndex
                        dragProgress = nil
                    }
                    withAnimation(.easeIn(duration: 0.3)) {
                        isDragging = false
                    }
                    onOptionSelected?(currentOptions[newIndex])
                }
            }
    }

    // MARK: - Format Bar

    private var formatBar: some View {
        HStack(alignment: .center, spacing: 16) {
            Button {
                withAnimation(.spring(
                    response: IGAnimation.springResponse,
                    dampingFraction: IGAnimation.springDamping
                )) {
                    mode = .options
                    selectedIndex = 0
                    dragProgress = nil
                }
            } label: {
                Text(sceneType == .outdoor ? "WEATHER" : "LIGHT")
                    .font(mode == .options ? IGTypography.body2Bold : IGTypography.body2)
                    .foregroundStyle(.white.opacity(mode == .options ? 1.0 : 0.7))
                    .frame(width: 72)
            }

            Button {
                withAnimation(.spring(
                    response: IGAnimation.springResponse,
                    dampingFraction: IGAnimation.springDamping
                )) {
                    mode = .time
                    selectedIndex = 0
                    dragProgress = nil
                }
            } label: {
                Text("CLOCK")
                    .font(mode == .time ? IGTypography.body2Bold : IGTypography.body2)
                    .foregroundStyle(.white.opacity(mode == .time ? 1.0 : 0.7))
                    .frame(width: 72)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 11)
        .frame(width: 390, alignment: .center)
        .contentShape(RoundedRectangle(cornerRadius: 50))
    }

    // MARK: - Icon View

    private func iconView(bundleIcon: String, fallback: String, size: CGFloat = 24) -> some View {
        Group {
            if let uiImage = loadBundleIcon(bundleIcon) {
                Image(uiImage: uiImage)
                    .resizable()
                    .renderingMode(.template)
                    .aspectRatio(contentMode: .fit)
                    .frame(width: size, height: size)
                    .foregroundStyle(.white)
            } else {
                Image(systemName: fallback)
                    .font(.system(size: size * 0.75, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(width: size, height: size)
            }
        }
    }

    private func loadBundleIcon(_ name: String) -> UIImage? {
        let scale = Int(UIScreen.main.scale)
        let scaledNames = scale == 3
            ? ["\(name)@3x", "\(name)@2x", name]
            : scale == 2 ? ["\(name)@2x", name] : [name]

        for scaledName in scaledNames {
            if let path = Bundle.main.path(forResource: scaledName, ofType: "png"),
               let image = UIImage(contentsOfFile: path) {
                return image
            }
        }
        return nil
    }
}

// MARK: - Preview

#Preview("Outdoor") {
    ZStack {
        Color.black.ignoresSafeArea()
        LightingControlWheel(sceneType: .outdoor, onBack: {}, isDragging: .constant(false))
    }
    .preferredColorScheme(.dark)
}

#Preview("Indoor") {
    ZStack {
        Color.black.ignoresSafeArea()
        LightingControlWheel(sceneType: .indoor, onBack: {}, isDragging: .constant(false))
    }
    .preferredColorScheme(.dark)
}
