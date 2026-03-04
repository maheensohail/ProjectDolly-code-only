//
//  StickerPackSandboxView.swift
//  Project Dolly
//
//  Sandbox for generating reaction sticker packs.
//  Pipeline: Scene photo → Vision analysis → Rewriter → 6 sticker images
//  Accessed from the Profile screen.
//

import SwiftUI
import PhotosUI

struct StickerPackSandboxView: View {
    @EnvironmentObject var app: IGAppState
    @StateObject private var viewModel = StickerPackViewModel()
    @State private var scenePhotoItem: PhotosPickerItem?
    @State private var likenessPhotoItem: PhotosPickerItem?
    @State private var showModelSettings = false
    @State private var showDebugPanel = false

    var body: some View {
        ZStack(alignment: .top) {
            IGColor.background.ignoresSafeArea()

            VStack(spacing: 0) {
                header

                ScrollView {
                    VStack(spacing: 20) {
                        likenessSection
                        sceneSection
                        modelSettingsSection
                        actionSection

                        if viewModel.isRunning || viewModel.pipelineStep == .complete {
                            pipelineProgressSection
                        }

                        if !viewModel.stickers.isEmpty {
                            stickerGridSection
                        }

                        if viewModel.sceneAnalysis != nil || viewModel.rawRewriterOutput != nil {
                            debugSection
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.bottom, 100)
                }
            }
        }
    }

    // MARK: - Header

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Sticker Pack")
                    .font(IGTypography.heading1)
                    .foregroundStyle(IGColor.textPrimary)
                Text("AI Reaction Stickers from Your Photos")
                    .font(IGTypography.body2)
                    .foregroundStyle(IGColor.textSecondary)
            }

            Spacer()

            if viewModel.pipelineStep != .idle {
                Button {
                    viewModel.reset()
                } label: {
                    Text("Reset")
                        .font(IGTypography.body2Bold)
                        .foregroundStyle(IGColor.statusAlert)
                }
            }

            Button {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                    app.showStickerPackSandbox = false
                }
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(IGColor.textSecondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 60)
        .padding(.bottom, 12)
        .background(IGColor.background)
    }

    // MARK: - Likeness Section

    private var likenessSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                sectionLabel("Your Likeness")
                Spacer()
                if viewModel.likenessImage != nil {
                    PhotosPicker(selection: $likenessPhotoItem, matching: .images) {
                        Text("Change")
                            .font(IGTypography.body2Bold)
                            .foregroundStyle(IGColor.linkColor)
                    }
                }
            }

            HStack(spacing: 16) {
                if let likeness = viewModel.likenessImage {
                    Image(uiImage: likeness)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: 72, height: 72)
                        .clipShape(Circle())
                        .overlay(
                            Circle()
                                .stroke(
                                    LinearGradient(
                                        colors: [.purple, .pink, .orange, .yellow],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    ),
                                    lineWidth: 3
                                )
                        )
                } else {
                    PhotosPicker(selection: $likenessPhotoItem, matching: .images) {
                        Circle()
                            .fill(IGColor.surfaceEmphasized)
                            .frame(width: 72, height: 72)
                            .overlay(
                                Image(systemName: "person.crop.circle.badge.plus")
                                    .font(.system(size: 28))
                                    .foregroundStyle(IGColor.textTertiary)
                            )
                    }
                }

                VStack(alignment: .leading, spacing: 4) {
                    if viewModel.likenessImage != nil {
                        Label("Photo loaded", systemImage: "checkmark.circle.fill")
                            .font(IGTypography.body1Bold)
                            .foregroundStyle(.green)

                        Text("Your photo is passed directly to the image model for likeness.")
                            .font(IGTypography.body2)
                            .foregroundStyle(IGColor.textTertiary)
                    } else {
                        Text("Tap to add your photo")
                            .font(IGTypography.body1Bold)
                            .foregroundStyle(IGColor.textPrimary)
                        Text("This person will appear on every sticker.")
                            .font(IGTypography.body2)
                            .foregroundStyle(IGColor.textTertiary)
                    }
                }
            }
            .padding(12)
            .background(IGColor.surfaceEmphasized)
            .clipShape(RoundedRectangle(cornerRadius: 12))
        }
        .onChange(of: likenessPhotoItem) { _, newValue in
            loadPhoto(newValue) { image in
                viewModel.likenessImage = image
            }
        }
    }

    // MARK: - Scene Section

    private var sceneSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                sectionLabel("Scene Photo")
                Spacer()
                if viewModel.sceneImage != nil {
                    PhotosPicker(selection: $scenePhotoItem, matching: .images) {
                        Text("Change")
                            .font(IGTypography.body2Bold)
                            .foregroundStyle(IGColor.linkColor)
                    }

                    Button {
                        viewModel.sceneImage = nil
                        scenePhotoItem = nil
                    } label: {
                        Text("Clear")
                            .font(IGTypography.body2Bold)
                            .foregroundStyle(IGColor.statusAlert)
                    }
                }
            }

            Text("The AI reads this photo's vibe to shape your sticker reactions.")
                .font(IGTypography.body2)
                .foregroundStyle(IGColor.textTertiary)

            if let scene = viewModel.sceneImage {
                Image(uiImage: scene)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxWidth: .infinity)
                    .frame(maxHeight: 240)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(IGColor.lineOutline, lineWidth: 1)
                    )

                // Show scene analysis if available
                if let analysis = viewModel.sceneAnalysis {
                    Text(analysis.prefix(150) + (analysis.count > 150 ? "..." : ""))
                        .font(IGTypography.body2)
                        .foregroundStyle(IGColor.textTertiary)
                        .padding(8)
                        .background(IGColor.surfaceEmphasized)
                        .clipShape(RoundedRectangle(cornerRadius: 8))
                }
            } else {
                PhotosPicker(selection: $scenePhotoItem, matching: .images) {
                    VStack(spacing: 12) {
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.system(size: 32))
                            .foregroundStyle(IGColor.textTertiary)
                        Text("Select a scene photo")
                            .font(IGTypography.body1)
                            .foregroundStyle(IGColor.textSecondary)
                        Text("Party, dinner, hangout, trip — any moment")
                            .font(IGTypography.body2)
                            .foregroundStyle(IGColor.textTertiary)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 160)
                    .background(IGColor.surfaceEmphasized)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
        .onChange(of: scenePhotoItem) { _, newValue in
            loadPhoto(newValue) { image in
                viewModel.sceneImage = image
            }
        }
    }

    // MARK: - Model Settings

    private var modelSettingsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    showModelSettings.toggle()
                }
            } label: {
                HStack {
                    Image(systemName: "gearshape")
                        .font(.system(size: 14))
                    Text("Model Settings")
                        .font(IGTypography.body1Bold)
                    Spacer()
                    Text("\(viewModel.selectedVisionModel.displayName)")
                        .font(IGTypography.body2)
                        .foregroundStyle(IGColor.textTertiary)
                    Image(systemName: showModelSettings ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundStyle(IGColor.textTertiary)
                }
                .foregroundStyle(IGColor.textPrimary)
            }

            if showModelSettings {
                VStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Vision Model (image analysis)")
                            .font(IGTypography.body2Bold)
                            .foregroundStyle(IGColor.textSecondary)

                        ForEach(VisionModel.allCases) { model in
                            modelRow(
                                name: model.displayName,
                                description: model.description,
                                isSelected: viewModel.selectedVisionModel == model
                            ) { viewModel.selectedVisionModel = model }
                        }
                    }

                    Divider().foregroundStyle(IGColor.lineOutline)

                    VStack(alignment: .leading, spacing: 6) {
                        Text("Rewriter Model (prompt generation)")
                            .font(IGTypography.body2Bold)
                            .foregroundStyle(IGColor.textSecondary)

                        ForEach(RewriterModel.allCases) { model in
                            modelRow(
                                name: model.displayName,
                                description: model.description,
                                isSelected: viewModel.selectedRewriterModel == model
                            ) { viewModel.selectedRewriterModel = model }
                        }
                    }
                }
                .padding(12)
                .background(IGColor.surfaceEmphasized)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    private func modelRow(name: String, description: String, isSelected: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: 10) {
                Image(systemName: isSelected ? "checkmark.circle.fill" : "circle")
                    .font(.system(size: 18))
                    .foregroundStyle(isSelected ? IGColor.accentPrimary : IGColor.textTertiary)
                VStack(alignment: .leading, spacing: 2) {
                    Text(name).font(IGTypography.body1Bold).foregroundStyle(IGColor.textPrimary)
                    Text(description).font(IGTypography.body2).foregroundStyle(IGColor.textTertiary)
                }
                Spacer()
            }
            .padding(.vertical, 4)
        }
    }

    // MARK: - Action Section

    private var actionSection: some View {
        VStack(spacing: 12) {
            Button {
                viewModel.runPipeline()
            } label: {
                HStack(spacing: 8) {
                    if viewModel.isRunning {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "wand.and.stars")
                    }
                    Text(viewModel.isRunning ? viewModel.pipelineStep.label : "Generate Sticker Pack")
                        .font(IGTypography.labelBold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(viewModel.canRun ? IGColor.buttonPrimary : Color.gray.opacity(0.4))
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .disabled(!viewModel.canRun)

            if let error = viewModel.errorMessage {
                HStack(alignment: .top, spacing: 6) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(IGColor.statusAlert)
                    Text(error)
                        .font(IGTypography.body2)
                        .foregroundStyle(IGColor.statusAlert)
                        .textSelection(.enabled)
                }
                .padding(10)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(IGColor.statusAlert.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
    }

    // MARK: - Pipeline Progress

    private var pipelineProgressSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionLabel("Progress")

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(IGColor.surfaceEmphasized)
                        .frame(height: 8)
                    RoundedRectangle(cornerRadius: 4)
                        .fill(LinearGradient(colors: [.purple, .pink, .orange], startPoint: .leading, endPoint: .trailing))
                        .frame(width: geo.size.width * viewModel.progress, height: 8)
                        .animation(.easeInOut(duration: 0.4), value: viewModel.progress)
                }
            }
            .frame(height: 8)

            HStack {
                ForEach(StickerPipelineStep.allCases, id: \.rawValue) { step in
                    if step != .idle {
                        stepIndicator(step)
                        if step != .complete { Spacer() }
                    }
                }
            }
        }
        .padding(12)
        .background(IGColor.surfaceEmphasized)
        .clipShape(RoundedRectangle(cornerRadius: 12))
    }

    private func stepIndicator(_ step: StickerPipelineStep) -> some View {
        let isActive = viewModel.pipelineStep.rawValue >= step.rawValue
        let isCurrent = viewModel.pipelineStep == step

        return VStack(spacing: 4) {
            ZStack {
                Circle()
                    .fill(isActive ? IGColor.accentPrimary : IGColor.surfaceEmphasized)
                    .frame(width: 24, height: 24)
                    .overlay(Circle().stroke(isActive ? IGColor.accentPrimary : IGColor.lineOutline, lineWidth: 1.5))

                if isCurrent && viewModel.isRunning {
                    ProgressView().scaleEffect(0.5).tint(.white)
                } else if isActive {
                    Image(systemName: "checkmark")
                        .font(.system(size: 10, weight: .bold))
                        .foregroundStyle(.white)
                }
            }
            Text(step.label)
                .font(.system(size: 9, weight: isCurrent ? .bold : .regular))
                .foregroundStyle(isActive ? IGColor.textPrimary : IGColor.textTertiary)
                .lineLimit(1)
                .fixedSize()
        }
    }

    // MARK: - Sticker Grid

    private var stickerGridSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionLabel("Your Sticker Pack")

            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12)
            ], spacing: 16) {
                ForEach(Array(viewModel.stickers.enumerated()), id: \.element.id) { index, sticker in
                    stickerCard(sticker, index: index)
                }
            }
        }
    }

    private func stickerCard(_ sticker: StickerItem, index: Int) -> some View {
        VStack(spacing: 6) {
            ZStack {
                RoundedRectangle(cornerRadius: 12)
                    .fill(IGColor.surfaceEmphasized)
                    .aspectRatio(1, contentMode: .fit)

                if let image = sticker.image {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fit)
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                        .padding(4)
                } else if sticker.isLoading || (viewModel.pipelineStep == .generatingStickers && sticker.image == nil && sticker.error == nil) {
                    VStack(spacing: 6) {
                        ProgressView().scaleEffect(0.8)
                        Text("Generating...").font(.system(size: 9)).foregroundStyle(IGColor.textTertiary)
                    }
                } else if sticker.error != nil {
                    VStack(spacing: 4) {
                        Image(systemName: "exclamationmark.triangle").font(.system(size: 16)).foregroundStyle(IGColor.statusAlert)
                        Text("Tap to retry").font(.system(size: 10, weight: .medium)).foregroundStyle(IGColor.statusAlert)
                    }
                    .onTapGesture { viewModel.regenerateSticker(at: index) }
                }
            }
            .overlay(RoundedRectangle(cornerRadius: 12).stroke(IGColor.lineOutline, lineWidth: 0.5))
            .contextMenu {
                Button { viewModel.regenerateSticker(at: index) } label: {
                    Label("Regenerate", systemImage: "arrow.clockwise")
                }
            }

            Text(sticker.reaction)
                .font(.system(size: 10, weight: .semibold))
                .foregroundStyle(IGColor.textSecondary)
                .lineLimit(1)
                .truncationMode(.tail)
        }
    }

    // MARK: - Debug Section

    private var debugSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) { showDebugPanel.toggle() }
            } label: {
                HStack {
                    Text("Debug Output")
                        .font(IGTypography.body1Bold)
                        .foregroundStyle(IGColor.textPrimary)
                    Spacer()
                    Image(systemName: showDebugPanel ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundStyle(IGColor.textTertiary)
                }
            }

            if showDebugPanel {
                VStack(alignment: .leading, spacing: 16) {
                    if let analysis = viewModel.rawSceneAnalysis {
                        debugBlock(title: "Scene Analysis (\(viewModel.selectedVisionModel.displayName))", content: analysis)
                    }
                    if let rewriter = viewModel.rawRewriterOutput {
                        debugBlock(title: "Rewriter Output (\(viewModel.selectedRewriterModel.displayName))", content: rewriter)
                    }
                }
            }
        }
    }

    private func debugBlock(title: String, content: String) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title).font(IGTypography.body2Bold).foregroundStyle(IGColor.accentPrimary)
            ScrollView {
                Text(content)
                    .font(.system(size: 11, design: .monospaced))
                    .foregroundStyle(IGColor.textSecondary)
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(8)
            }
            .frame(maxHeight: 200)
            .background(IGColor.surfaceEmphasized)
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }

    // MARK: - Helpers

    private func sectionLabel(_ text: String) -> some View {
        Text(text).font(IGTypography.body1Bold).foregroundStyle(IGColor.textPrimary)
    }

    private func loadPhoto(_ item: PhotosPickerItem?, completion: @escaping (UIImage) -> Void) {
        guard let item = item else { return }
        Task {
            if let data = try? await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                completion(image)
            }
        }
    }
}
