//
//  CreationToolsSheet.swift
//  Project Dolly
//
//  Expandable AI editing tools for Stories post-capture.
//  Starts as a compact 3×2 dot-grid handle, then morphs into
//  a frosted glass panel with tool buttons when tapped.
//

import SwiftUI

// MARK: - Tool Definition

private struct EditingTool: Identifiable {
    let id: String
    let label: String
    let bundleIcon: String
    let fallbackSFSymbol: String
}

private let topRow: [EditingTool] = [
    EditingTool(id: "light", label: "Light", bundleIcon: "coverage-full", fallbackSFSymbol: "sun.max"),
    EditingTool(id: "zoom", label: "Zoom", bundleIcon: "zoom", fallbackSFSymbol: "plus.magnifyingglass"),
    EditingTool(id: "expression", label: "Expression", bundleIcon: "face2-gen-ai", fallbackSFSymbol: "face.smiling"),
]

private let bottomRow: [EditingTool] = [
    EditingTool(id: "clean", label: "Clean", bundleIcon: "sparkles", fallbackSFSymbol: "sparkles"),
    EditingTool(id: "add", label: "Add", bundleIcon: "circle-add", fallbackSFSymbol: "plus.circle"),
    EditingTool(id: "remove", label: "Remove", bundleIcon: "circle-subtract", fallbackSFSymbol: "minus.circle"),
]

// MARK: - Expandable Creation Tools

struct ExpandableCreationTools: View {
    @Binding var isExpanded: Bool
    @Binding var showDebug: Bool
    var sourceImage: UIImage?
    var currentEditedImage: UIImage?
    @ObservedObject var weatherEditVM: WeatherEditViewModel
    @EnvironmentObject var app: IGAppState
    @State private var selectedTool: String? = nil
    @State private var wheelDragging: Bool = false
    @Namespace private var glassNamespace

    private let collapsedWidth: CGFloat = 42
    private let collapsedHeight: CGFloat = 35
    private let expandedHeight: CGFloat = 332
    private let cornerRadius: CGFloat = 60
    private let dotSize: CGFloat = 3.5
    private let dotSpacing: CGFloat = 3.5

    private var debugButtonColor: Color {
        switch weatherEditVM.currentStep {
        case .idle: return .white.opacity(0.4)
        case .analyzing: return .blue
        case .analysisReady: return .cyan
        case .generating: return .orange
        case .done: return .green
        case .failed: return .red
        }
    }

    var body: some View {
        ZStack {
            // Glass background only — inside container for morphing
            GlassEffectContainer(spacing: 20) {
                if isExpanded {
                    let shouldFade = app.glassFadeOnScrub && wheelDragging
                    let variant: Glass = shouldFade
                        ? .clear.tint(.black.opacity(0.25)).interactive()
                        : .regular.tint(.white.opacity(0.1)).interactive()

                    RoundedRectangle(cornerRadius: cornerRadius)
                        .fill(.clear)
                        .glassEffect(variant, in: .rect(cornerRadius: cornerRadius))
                        .glassEffectID("tools", in: glassNamespace)
                } else {
                    Capsule()
                        .fill(.clear)
                        .glassEffect(.regular, in: .capsule)
                        .glassEffectID("tools", in: glassNamespace)
                }
            }
            .environment(\.colorScheme, .dark)

            // Content — sits on top, outside the glass container
            dotGrid
                .opacity(isExpanded ? 0 : 1)
                .scaleEffect(isExpanded ? 0.5 : 1)

            if isExpanded {
                if selectedTool != nil {
                    ZStack {
                        LightingControlWheel(
                            sceneType: weatherEditVM.sceneType ?? .outdoor,
                            onBack: {
                                withAnimation(.spring(
                                    response: IGAnimation.springResponse,
                                    dampingFraction: IGAnimation.springDamping
                                )) {
                                    selectedTool = nil
                                }
                            },
                            onOptionSelected: { option in
                                if let img = currentEditedImage ?? sourceImage {
                                    weatherEditVM.generateLightEdit(option: option, sourceImage: img)
                                }
                            },
                            isDragging: $wheelDragging,
                            initialIndoorLevel: weatherEditVM.detectedLightLevel,
                            initialOutdoorIndex: weatherEditVM.detectedWeatherIndex
                        )

                        // Debug button — top right of wheel area
                        VStack {
                            HStack {
                                Spacer()
                                Button {
                                    withAnimation(.spring(response: 0.3, dampingFraction: 0.85)) {
                                        showDebug.toggle()
                                    }
                                } label: {
                                    ZStack {
                                        Circle()
                                            .fill(Color.black.opacity(0.3))
                                            .frame(width: 32, height: 32)
                                        Image(systemName: "ant.fill")
                                            .font(.system(size: 13, weight: .medium))
                                            .foregroundStyle(debugButtonColor)
                                    }
                                }
                                .padding(.trailing, 8)
                                .padding(.top, 4)
                            }
                            Spacer()
                        }

                        // Status text — bottom of wheel area, pass-through for gestures
                        VStack {
                            Spacer()
                            if weatherEditVM.isAnalyzing {
                                HStack(spacing: 6) {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                        .scaleEffect(0.6)
                                    Text("Analyzing scene...")
                                        .font(.system(size: 10, weight: .medium))
                                        .foregroundStyle(.white.opacity(0.6))
                                }
                                .padding(.bottom, 4)
                            } else if weatherEditVM.isGenerating {
                                HStack(spacing: 6) {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .orange))
                                        .scaleEffect(0.6)
                                    Text(weatherEditVM.selectedOption?.loadingMessage ?? "Generating...")
                                        .font(.system(size: 10, weight: .medium))
                                        .foregroundStyle(.white.opacity(0.6))
                                }
                                .padding(.bottom, 4)
                            } else if weatherEditVM.currentStep == .analysisReady {
                                HStack(spacing: 4) {
                                    Image(systemName: "checkmark.circle.fill")
                                        .font(.system(size: 10))
                                        .foregroundStyle(.green)
                                    Text("Scene analyzed — turn dial")
                                        .font(.system(size: 10, weight: .medium))
                                        .foregroundStyle(.white.opacity(0.5))
                                }
                                .padding(.bottom, 4)
                            }
                        }
                        .allowsHitTesting(false)
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.95)))
                } else {
                    VStack(spacing: 52) {
                        toolRow(topRow)
                        toolRow(bottomRow)
                    }
                    .transition(.opacity.combined(with: .scale(scale: 0.8)))
                }
            }
        }
        .frame(
            width: isExpanded ? nil : collapsedWidth,
            height: isExpanded ? expandedHeight : collapsedHeight
        )
        .frame(maxWidth: isExpanded ? .infinity : nil)
        .contentShape(Rectangle())
        .onTapGesture {
            if !isExpanded {
                withAnimation(.spring(
                    response: IGAnimation.springResponse,
                    dampingFraction: IGAnimation.springDamping
                )) {
                    isExpanded = true
                }
                if let img = sourceImage {
                    weatherEditVM.preAnalyze(image: img)
                }
            }
        }
    }

    // MARK: - Dot Grid (collapsed state)

    private var dotGrid: some View {
        VStack(spacing: dotSpacing) {
            HStack(spacing: dotSpacing) {
                ForEach(0..<3, id: \.self) { _ in
                    Circle()
                        .fill(.white)
                        .frame(width: dotSize, height: dotSize)
                }
            }
            HStack(spacing: dotSpacing) {
                ForEach(0..<3, id: \.self) { _ in
                    Circle()
                        .fill(.white)
                        .frame(width: dotSize, height: dotSize)
                }
            }
        }
    }

    // MARK: - Tool Row

    private func toolRow(_ tools: [EditingTool]) -> some View {
        HStack(spacing: 40) {
            ForEach(tools) { tool in
                toolButton(tool)
            }
        }
    }

    // MARK: - Tool Button

    private func toolButton(_ tool: EditingTool) -> some View {
        Button {
            withAnimation(.spring(
                response: IGAnimation.springResponse,
                dampingFraction: IGAnimation.springDamping
            )) {
                selectedTool = tool.id
            }
        } label: {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(Color.black.opacity(0.28))
                        .frame(width: 60, height: 60)

                    toolIcon(bundleIcon: tool.bundleIcon, fallback: tool.fallbackSFSymbol)
                }

                Text(tool.label)
                    .font(IGTypography.body2Bold)
                    .foregroundStyle(.white)
            }
        }
        .buttonStyle(.plain)
    }

    // MARK: - Icon Loader

    private func toolIcon(bundleIcon: String, fallback: String) -> some View {
        Group {
            if let uiImage = loadBundleIcon(bundleIcon) {
                Image(uiImage: uiImage)
                    .resizable()
                    .renderingMode(.template)
                    .aspectRatio(contentMode: .fit)
                    .frame(width: 24, height: 24)
                    .foregroundStyle(.white)
            } else {
                Image(systemName: fallback)
                    .font(.system(size: 20, weight: .medium))
                    .foregroundStyle(.white)
                    .frame(width: 24, height: 24)
            }
        }
    }

    private func loadBundleIcon(_ name: String) -> UIImage? {
        let scale = Int(UIScreen.main.scale)
        let scaledNames = scale == 3
            ? ["\(name)@3x", "\(name)@2x", name]
            : scale == 2
                ? ["\(name)@2x", name]
                : [name]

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

#Preview {
    ZStack {
        Color.black.ignoresSafeArea()

        Image(systemName: "photo.artframe")
            .font(.system(size: 120))
            .foregroundStyle(.gray.opacity(0.3))

        VStack {
            Spacer()
            ExpandableCreationTools(
                isExpanded: .constant(false),
                showDebug: .constant(false),
                weatherEditVM: WeatherEditViewModel()
            )
            .padding(.bottom, 11)
        }
    }
    .preferredColorScheme(.dark)
}

#Preview("Expanded") {
    ZStack {
        Color.black.ignoresSafeArea()

        Image(systemName: "photo.artframe")
            .font(.system(size: 120))
            .foregroundStyle(.gray.opacity(0.3))

        VStack {
            Spacer()
            ExpandableCreationTools(
                isExpanded: .constant(true),
                showDebug: .constant(false),
                weatherEditVM: WeatherEditViewModel()
            )
            .padding(.bottom, 11)
        }
    }
    .preferredColorScheme(.dark)
}
