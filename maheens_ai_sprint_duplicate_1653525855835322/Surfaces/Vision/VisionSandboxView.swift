//
//  VisionSandboxView.swift
//  Project Dolly
//
//  Sandbox environment for experimenting with MetaGen Vision
//  (Llama 3.2 Vision) image analysis and understanding.
//

import PhotosUI
import SwiftUI

struct VisionSandboxView: View {
    @EnvironmentObject var app: IGAppState
    @StateObject private var viewModel = MetaGenVisionViewModel()
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var customPrompt = ""
    @State private var showModelPicker = false

    var body: some View {
        ZStack(alignment: .top) {
            IGColor.background.ignoresSafeArea()

            VStack(spacing: 0) {
                header
                ScrollView {
                    VStack(spacing: 20) {
                        imageSection
                        if viewModel.selectedImage != nil {
                            modelSection
                            quickActionsSection
                            customPromptSection
                        }
                        if viewModel.isAnalyzing || viewModel.resultText != nil || viewModel.errorMessage != nil {
                            resultsSection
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
                Text("Vision Sandbox")
                    .font(IGTypography.heading1)
                    .foregroundStyle(IGColor.textPrimary)
                Text("Llama 3.2 Vision \u{00B7} Image Analysis")
                    .font(IGTypography.body2)
                    .foregroundStyle(IGColor.textSecondary)
            }

            Spacer()

            Button {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                    app.showVisionSandbox = false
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

    // MARK: - Image Section

    private var imageSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionLabel("Source Image")

            if let image = viewModel.selectedImage {
                Image(uiImage: image)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxWidth: .infinity)
                    .frame(maxHeight: 280)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(IGColor.lineOutline, lineWidth: 1)
                    )

                HStack(spacing: 12) {
                    Text("\(Int(image.size.width)) \u{00D7} \(Int(image.size.height))")
                        .font(.system(size: 11, weight: .medium, design: .monospaced))
                        .foregroundStyle(IGColor.textTertiary)

                    Spacer()

                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        Text("Change")
                            .font(IGTypography.body2Bold)
                            .foregroundStyle(IGColor.linkColor)
                    }

                    Button {
                        viewModel.reset()
                        selectedPhoto = nil
                    } label: {
                        Text("Clear")
                            .font(IGTypography.body2Bold)
                            .foregroundStyle(IGColor.statusAlert)
                    }
                }
            } else {
                PhotosPicker(selection: $selectedPhoto, matching: .images) {
                    VStack(spacing: 12) {
                        Image(systemName: "eye.circle")
                            .font(.system(size: 36))
                            .foregroundStyle(IGColor.textTertiary)
                        Text("Tap to select an image")
                            .font(IGTypography.body1)
                            .foregroundStyle(IGColor.textSecondary)
                        Text("Choose a photo to analyze with Llama Vision")
                            .font(IGTypography.body2)
                            .foregroundStyle(IGColor.textTertiary)
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 180)
                    .background(IGColor.surfaceEmphasized)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
            }
        }
        .onChange(of: selectedPhoto) { _, newValue in
            loadPhoto(newValue)
        }
    }

    // MARK: - Model Section

    private var modelSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionLabel("Model")

            HStack(spacing: 8) {
                ForEach(MetaGenVisionModel.allCases) { model in
                    Button {
                        viewModel.selectedModel = model
                    } label: {
                        VStack(spacing: 4) {
                            Text(model == .llama32Vision11B ? "11B" : "90B")
                                .font(IGTypography.labelBold)
                            Text(model.subtitle)
                                .font(.system(size: 10))
                                .lineLimit(1)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            viewModel.selectedModel == model
                                ? IGColor.buttonPrimary
                                : IGColor.surfaceEmphasized
                        )
                        .foregroundStyle(
                            viewModel.selectedModel == model
                                ? IGColor.textInverse
                                : IGColor.textPrimary
                        )
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }
                }
            }
        }
    }

    // MARK: - Quick Actions

    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionLabel("Quick Actions")

            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 8),
                GridItem(.flexible(), spacing: 8),
            ], spacing: 8) {
                quickActionButton(
                    icon: "text.viewfinder",
                    title: "Describe",
                    subtitle: "What's in this image?",
                    action: viewModel.describeImage
                )
                quickActionButton(
                    icon: "number",
                    title: "Hashtags",
                    subtitle: "Suggest IG hashtags",
                    action: viewModel.suggestHashtags
                )
                quickActionButton(
                    icon: "text.quote",
                    title: "Caption",
                    subtitle: "Write IG caption",
                    action: viewModel.generateCaption
                )
                quickActionButton(
                    icon: "doc.text.viewfinder",
                    title: "Extract Text",
                    subtitle: "OCR / read text",
                    action: viewModel.extractText
                )
            }
        }
    }

    private func quickActionButton(
        icon: String,
        title: String,
        subtitle: String,
        action: @escaping () -> Void
    ) -> some View {
        Button {
            action()
        } label: {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.system(size: 18))
                    .foregroundStyle(IGColor.buttonPrimary)
                    .frame(width: 24)

                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(IGTypography.body1Bold)
                        .foregroundStyle(IGColor.textPrimary)
                    Text(subtitle)
                        .font(.system(size: 10))
                        .foregroundStyle(IGColor.textTertiary)
                        .lineLimit(1)
                }

                Spacer()
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(IGColor.surfaceEmphasized)
            .clipShape(RoundedRectangle(cornerRadius: 10))
        }
        .disabled(viewModel.isAnalyzing)
        .opacity(viewModel.isAnalyzing ? 0.5 : 1)
    }

    // MARK: - Custom Prompt Section

    private var customPromptSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionLabel("Custom Prompt")

            HStack(spacing: 8) {
                TextField("Ask anything about this image...", text: $customPrompt)
                    .font(IGTypography.body1)
                    .padding(12)
                    .background(IGColor.surfaceEmphasized)
                    .clipShape(RoundedRectangle(cornerRadius: 10))

                Button {
                    guard !customPrompt.trimmingCharacters(in: .whitespaces).isEmpty else { return }
                    viewModel.analyze(prompt: customPrompt)
                } label: {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.system(size: 32))
                        .foregroundStyle(
                            customPrompt.trimmingCharacters(in: .whitespaces).isEmpty || viewModel.isAnalyzing
                                ? Color.gray.opacity(0.4)
                                : IGColor.buttonPrimary
                        )
                }
                .disabled(customPrompt.trimmingCharacters(in: .whitespaces).isEmpty || viewModel.isAnalyzing)
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach([
                        "What emotions does this convey?",
                        "What style of photography is this?",
                        "Suggest similar content ideas",
                        "Rate the composition 1-10",
                    ], id: \.self) { suggestion in
                        Button {
                            customPrompt = suggestion
                        } label: {
                            Text(suggestion)
                                .font(IGTypography.body2)
                                .foregroundStyle(IGColor.textPrimary)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(IGColor.surfaceEmphasized)
                                .clipShape(Capsule())
                        }
                    }
                }
            }
        }
    }

    // MARK: - Results Section

    private var resultsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            if let action = viewModel.lastAction {
                sectionLabel("Result \u{2014} \(action)")
            } else {
                sectionLabel("Result")
            }

            if viewModel.isAnalyzing {
                HStack {
                    Spacer()
                    VStack(spacing: 12) {
                        ProgressView()
                            .scaleEffect(1.3)
                        Text("Analyzing with \(viewModel.selectedModel.displayName)...")
                            .font(IGTypography.body2)
                            .foregroundStyle(IGColor.textSecondary)
                        Text("This may take 10-30 seconds")
                            .font(IGTypography.body2)
                            .foregroundStyle(IGColor.textTertiary)
                    }
                    .padding(.vertical, 40)
                    Spacer()
                }
            } else if let error = viewModel.errorMessage {
                VStack(alignment: .leading, spacing: 8) {
                    HStack(spacing: 6) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .foregroundStyle(IGColor.statusAlert)
                        Text("Error")
                            .font(IGTypography.body1Bold)
                            .foregroundStyle(IGColor.statusAlert)
                    }
                    Text(error)
                        .font(.system(size: 12, design: .monospaced))
                        .foregroundStyle(IGColor.textSecondary)
                        .textSelection(.enabled)
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(IGColor.statusAlert.opacity(0.08))
                .clipShape(RoundedRectangle(cornerRadius: 10))
            } else if let text = viewModel.resultText {
                VStack(alignment: .leading, spacing: 8) {
                    Text(text)
                        .font(IGTypography.body1)
                        .foregroundStyle(IGColor.textPrimary)
                        .textSelection(.enabled)

                    Divider()

                    HStack(spacing: 12) {
                        Button {
                            UIPasteboard.general.string = text
                        } label: {
                            Label("Copy", systemImage: "doc.on.doc")
                                .font(IGTypography.body2Bold)
                                .foregroundStyle(IGColor.linkColor)
                        }

                        Spacer()

                        Text("\(text.count) chars")
                            .font(.system(size: 10, design: .monospaced))
                            .foregroundStyle(IGColor.textTertiary)
                    }
                }
                .padding(12)
                .background(IGColor.surfaceEmphasized)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
    }

    // MARK: - Helpers

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(IGTypography.body1Bold)
            .foregroundStyle(IGColor.textPrimary)
    }

    private func loadPhoto(_ item: PhotosPickerItem?) {
        guard let item = item else { return }
        Task {
            if let data = try? await item.loadTransferable(type: Data.self),
               let image = UIImage(data: data) {
                viewModel.selectedImage = image
                viewModel.clearResults()
            }
        }
    }
}
