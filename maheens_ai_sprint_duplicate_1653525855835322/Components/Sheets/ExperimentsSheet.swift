//
//  ExperimentsSheet.swift
//  Project Dolly
//

import SwiftUI

struct ExperimentsSheet: View {
    @EnvironmentObject var app: IGAppState
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            header

            Rectangle()
                .fill(IGColor.lineDivider)
                .frame(height: 0.5)

            ScrollView {
                VStack(spacing: 12) {
                    aiEditToggleRow

                    creationToolsToggleRow

                    if app.creationToolsEnabled {
                        glassFadeToggleRow
                            .padding(.leading, 24)
                    }

                    screenshotModeToggleRow

                    Rectangle()
                        .fill(IGColor.lineDivider)
                        .frame(height: 0.5)
                        .padding(.horizontal, 4)

                    sandboxLink(
                        icon: "square.3.layers.3d",
                        title: "SAM3 Sandbox",
                        subtitle: "Segment Anything Model 3",
                        color: IGColor.accentPrimary
                    ) {
                        dismiss()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                                app.showSAM3Sandbox = true
                            }
                        }
                    }

                    sandboxLink(
                        icon: "star.square.on.square",
                        title: "Sticker Pack",
                        subtitle: "AI Sticker Generator",
                        color: IGColor.statusInfo
                    ) {
                        dismiss()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                                app.showStickerPackSandbox = true
                            }
                        }
                    }

                    sandboxLink(
                        icon: "eye.circle",
                        title: "Vision Sandbox",
                        subtitle: "Llama 3.2 Image Analysis",
                        color: IGColor.statusPositive
                    ) {
                        dismiss()
                        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                                app.showVisionSandbox = true
                            }
                        }
                    }

                    Rectangle()
                        .fill(IGColor.lineDivider)
                        .frame(height: 0.5)
                        .padding(.horizontal, 4)

                    screenshotToolsSection
                }
                .padding(.horizontal, 16)
                .padding(.top, 16)
                .padding(.bottom, 40)
            }
        }
    }

    // MARK: - Header

    private var header: some View {
        ZStack {
            Text("Experiments")
                .font(IGTypography.labelBold)
                .foregroundStyle(IGColor.textPrimary)

            HStack {
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundStyle(IGColor.textTertiary)
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 24)
        .padding(.bottom, 16)
    }

    // MARK: - AI Edit Toggle

    private var aiEditToggleRow: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: IGCornerRadius.small)
                    .fill(app.aiEditDemoMode ? Color.green.opacity(0.15) : IGColor.surfaceEmphasized)
                    .frame(width: 40, height: 40)

                Image(systemName: "sparkles")
                    .font(.system(size: 16))
                    .foregroundStyle(app.aiEditDemoMode ? .green : IGColor.textTertiary)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("AI Edit Demo")
                    .font(IGTypography.body1Bold)
                    .foregroundStyle(IGColor.textPrimary)

                Text("Use pre-baked images instead of live API")
                    .font(IGTypography.body2)
                    .foregroundStyle(IGColor.textSecondary)
            }

            Spacer()

            Toggle("", isOn: $app.aiEditDemoMode)
                .labelsHidden()
                .tint(.green)
        }
        .padding(12)
        .background(IGColor.surfaceEmphasized)
        .clipShape(RoundedRectangle(cornerRadius: IGCornerRadius.medium))
    }

    // MARK: - Creation Tools Toggle

    private var creationToolsToggleRow: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: IGCornerRadius.small)
                    .fill(app.creationToolsEnabled ? IGColor.accentPrimary.opacity(0.15) : IGColor.surfaceEmphasized)
                    .frame(width: 40, height: 40)

                Image(systemName: "wand.and.stars")
                    .font(.system(size: 16))
                    .foregroundStyle(app.creationToolsEnabled ? IGColor.accentPrimary : IGColor.textTertiary)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("Creation Tools")
                    .font(IGTypography.body1Bold)
                    .foregroundStyle(IGColor.textPrimary)

                Text("AI editing tools in post-capture")
                    .font(IGTypography.body2)
                    .foregroundStyle(IGColor.textSecondary)
            }

            Spacer()

            Toggle("", isOn: $app.creationToolsEnabled)
                .labelsHidden()
                .tint(IGColor.accentPrimary)
        }
        .padding(12)
        .background(IGColor.surfaceEmphasized)
        .clipShape(RoundedRectangle(cornerRadius: IGCornerRadius.medium))
    }

    // MARK: - Screenshot Mode Toggle

    private var screenshotModeToggleRow: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: IGCornerRadius.small)
                    .fill(app.postCaptureIsScreenshot ? Color.purple.opacity(0.15) : IGColor.surfaceEmphasized)
                    .frame(width: 40, height: 40)

                Image(systemName: "rectangle.on.rectangle")
                    .font(.system(size: 16))
                    .foregroundStyle(app.postCaptureIsScreenshot ? .purple : IGColor.textTertiary)
            }

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text("Screenshot Mode")
                        .font(IGTypography.body1Bold)
                        .foregroundStyle(IGColor.textPrimary)

                    Text("AUTO")
                        .font(.system(size: 8, weight: .bold, design: .monospaced))
                        .foregroundStyle(.purple)
                        .padding(.horizontal, 5)
                        .padding(.vertical, 2)
                        .background(.purple.opacity(0.12))
                        .clipShape(Capsule())
                }

                Text("Auto-detected from photo metadata (override below)")
                    .font(IGTypography.body2)
                    .foregroundStyle(IGColor.textSecondary)
            }

            Spacer()

            Toggle("", isOn: $app.postCaptureIsScreenshot)
                .labelsHidden()
                .tint(.purple)
        }
        .padding(12)
        .background(IGColor.surfaceEmphasized)
        .clipShape(RoundedRectangle(cornerRadius: IGCornerRadius.medium))
    }

    // MARK: - Glass Fade Toggle

    private var glassFadeToggleRow: some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: IGCornerRadius.small)
                    .fill(app.glassFadeOnScrub ? IGColor.statusInfo.opacity(0.15) : IGColor.surfaceEmphasized)
                    .frame(width: 36, height: 36)

                Image(systemName: "drop.halffull")
                    .font(.system(size: 14))
                    .foregroundStyle(app.glassFadeOnScrub ? IGColor.statusInfo : IGColor.textTertiary)
            }

            VStack(alignment: .leading, spacing: 2) {
                Text("Glass Fade on Scrub")
                    .font(IGTypography.body1Bold)
                    .foregroundStyle(IGColor.textPrimary)

                Text("Transition to clear glass while using dial")
                    .font(IGTypography.body2)
                    .foregroundStyle(IGColor.textSecondary)
            }

            Spacer()

            Toggle("", isOn: $app.glassFadeOnScrub)
                .labelsHidden()
                .tint(IGColor.statusInfo)
        }
        .padding(12)
        .background(IGColor.surfaceEmphasized)
        .clipShape(RoundedRectangle(cornerRadius: IGCornerRadius.medium))
    }

    // MARK: - Screenshot Tools Section

    private var screenshotToolsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Screenshot Tools")
                .font(IGTypography.body2Bold)
                .foregroundStyle(IGColor.textSecondary)
                .padding(.leading, 4)

            VStack(spacing: 6) {
                ForEach(ScreenshotTool.primaryTools) { tool in
                    screenshotToolRow(tool: tool, implemented: true)
                }

                ForEach(ScreenshotTool.upcomingTools) { tool in
                    screenshotToolRow(tool: tool, implemented: false)
                }
            }
        }
    }

    private func screenshotToolRow(tool: ScreenshotTool, implemented: Bool) -> some View {
        HStack(spacing: 12) {
            ZStack {
                RoundedRectangle(cornerRadius: IGCornerRadius.small)
                    .fill(implemented ? Color.purple.opacity(0.15) : IGColor.surfaceEmphasized)
                    .frame(width: 36, height: 36)

                Image(systemName: tool.sfSymbol)
                    .font(.system(size: 14))
                    .foregroundStyle(implemented ? .purple : IGColor.textTertiary)
            }

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 6) {
                    Text(tool.label)
                        .font(IGTypography.body1Bold)
                        .foregroundStyle(IGColor.textPrimary)

                    if !implemented {
                        Text("COMING SOON")
                            .font(.system(size: 8, weight: .bold, design: .monospaced))
                            .foregroundStyle(.orange)
                            .padding(.horizontal, 5)
                            .padding(.vertical, 2)
                            .background(.orange.opacity(0.12))
                            .clipShape(Capsule())
                    }
                }

                Text(screenshotToolDescription(tool))
                    .font(IGTypography.body2)
                    .foregroundStyle(IGColor.textSecondary)
            }

            Spacer()

            if implemented {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 16))
                    .foregroundStyle(.green)
            } else {
                Image(systemName: "clock.fill")
                    .font(.system(size: 16))
                    .foregroundStyle(IGColor.textTertiary)
            }
        }
        .padding(10)
        .background(IGColor.surfaceEmphasized)
        .clipShape(RoundedRectangle(cornerRadius: IGCornerRadius.medium))
        .opacity(implemented ? 1 : 0.7)
    }

    private func screenshotToolDescription(_ tool: ScreenshotTool) -> String {
        switch tool {
        case .cleanUp: return "Slider controls intensity — basics (status bar only) to extra clean (all UI chrome)"
        case .remix: return "Re-render as comic, notebook, watercolor, news, billboard, or whiteboard"
        case .reimagine: return "Slider controls creativity — accurate reproduction to wild reinterpretation"
        }
    }

    // MARK: - Sandbox Link

    private func sandboxLink(
        icon: String,
        title: String,
        subtitle: String,
        color: Color,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 12) {
                ZStack {
                    RoundedRectangle(cornerRadius: IGCornerRadius.small)
                        .fill(color.opacity(0.15))
                        .frame(width: 40, height: 40)

                    Image(systemName: icon)
                        .font(.system(size: 16))
                        .foregroundStyle(color)
                }

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(IGTypography.body1Bold)
                        .foregroundStyle(IGColor.textPrimary)

                    Text(subtitle)
                        .font(IGTypography.body2)
                        .foregroundStyle(IGColor.textSecondary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundStyle(IGColor.textTertiary)
            }
            .padding(12)
            .background(IGColor.surfaceEmphasized)
            .clipShape(RoundedRectangle(cornerRadius: IGCornerRadius.medium))
        }
        .buttonStyle(.plain)
    }
}
