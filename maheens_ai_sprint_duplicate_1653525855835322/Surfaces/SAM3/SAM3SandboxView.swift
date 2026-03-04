//
//  SAM3SandboxView.swift
//  Project Dolly
//
//  Sandbox environment for experimenting with SAM3
//  (Segment Anything Model 3) image segmentation.
//  Accessed by tapping the Instagram wordmark in the home feed.
//

import SwiftUI
import PhotosUI

struct SAM3SandboxView: View {
    @EnvironmentObject var app: IGAppState
    @StateObject private var viewModel = SAM3ViewModel()
    @State private var selectedPhoto: PhotosPickerItem?
    @State private var showDebug = false

    var body: some View {
        ZStack(alignment: .top) {
            IGColor.background.ignoresSafeArea()

            VStack(spacing: 0) {
                // MARK: - Header
                header

                // MARK: - Content
                ScrollView {
                    VStack(spacing: 20) {
                        imageSection
                        promptSection

                        if viewModel.compositeImage != nil ||
                            viewModel.isSegmenting ||
                            viewModel.errorMessage != nil {
                            resultsSection
                        }

                        displayOptionsSection

                        if viewModel.result != nil {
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
        VStack(spacing: 0) {
            HStack {
                VStack(alignment: .leading, spacing: 2) {
                    Text("SAM3 Sandbox")
                        .font(IGTypography.heading1)
                        .foregroundStyle(IGColor.textPrimary)
                    Text("Segment Anything Model 3")
                        .font(IGTypography.body2)
                        .foregroundStyle(IGColor.textSecondary)
                }

                Spacer()

                Button {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                        app.showSAM3Sandbox = false
                    }
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.title2)
                        .foregroundStyle(IGColor.textSecondary)
                }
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
                // Show selected image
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
                    // Image dimensions
                    Text("\(Int(viewModel.imageSize.width)) x \(Int(viewModel.imageSize.height))")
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
                // Empty state - pick an image
                PhotosPicker(selection: $selectedPhoto, matching: .images) {
                    VStack(spacing: 12) {
                        Image(systemName: "photo.on.rectangle.angled")
                            .font(.system(size: 36))
                            .foregroundStyle(IGColor.textTertiary)
                        Text("Tap to select an image")
                            .font(IGTypography.body1)
                            .foregroundStyle(IGColor.textSecondary)
                        Text("Choose a photo from your library")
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

    // MARK: - Prompt Section

    private var promptSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionLabel("Text Prompt")

            TextField("What to find (e.g. dog, person, car, sky)...", text: $viewModel.prompt)
                .font(IGTypography.body1)
                .padding(12)
                .background(IGColor.surfaceEmphasized)
                .clipShape(RoundedRectangle(cornerRadius: 10))

            // Quick prompt suggestions
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(["person", "face", "dog", "car", "sky", "building", "text", "hand"], id: \.self) { suggestion in
                        Button {
                            viewModel.prompt = suggestion
                        } label: {
                            Text(suggestion)
                                .font(IGTypography.body2)
                                .foregroundStyle(
                                    viewModel.prompt == suggestion
                                        ? IGColor.textInverse
                                        : IGColor.textPrimary
                                )
                                .padding(.horizontal, 12)
                                .padding(.vertical, 6)
                                .background(
                                    viewModel.prompt == suggestion
                                        ? IGColor.buttonPrimary
                                        : IGColor.surfaceEmphasized
                                )
                                .clipShape(Capsule())
                        }
                    }
                }
            }

            // Segment button
            Button {
                viewModel.segment()
            } label: {
                HStack(spacing: 8) {
                    if viewModel.isSegmenting {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.8)
                    }
                    Text(viewModel.isSegmenting ? "Segmenting..." : "Run Segmentation")
                        .font(IGTypography.labelBold)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(segmentButtonDisabled ? Color.gray.opacity(0.4) : IGColor.buttonPrimary)
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 12))
            }
            .disabled(segmentButtonDisabled)
        }
    }

    // MARK: - Results Section

    private var resultsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionLabel("Results")

            if viewModel.isSegmenting {
                HStack {
                    Spacer()
                    VStack(spacing: 12) {
                        ProgressView()
                            .scaleEffect(1.3)
                        Text("Processing with SAM3...")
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
                // Error display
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
            } else if let composite = viewModel.compositeImage {
                // Composite image with masks + boxes
                Image(uiImage: composite)
                    .resizable()
                    .aspectRatio(contentMode: .fit)
                    .frame(maxWidth: .infinity)
                    .frame(maxHeight: 400)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(IGColor.accentPrimary.opacity(0.3), lineWidth: 2)
                    )

                // Stats row
                if let result = viewModel.result {
                    HStack(spacing: 12) {
                        statPill(
                            icon: "square.3.layers.3d",
                            label: "Objects",
                            value: "\(result.count ?? 0)"
                        )
                        if let scores = result.scores, let best = scores.max() {
                            statPill(
                                icon: "checkmark.seal.fill",
                                label: "Best Score",
                                value: String(format: "%.1f%%", best * 100)
                            )
                        }
                        if let masks = result.masks {
                            statPill(
                                icon: "paintbrush.fill",
                                label: "Masks",
                                value: "\(masks.count)"
                            )
                        }
                    }
                }

                // Per-object details
                if !viewModel.detectedObjects.isEmpty {
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Detected Objects")
                            .font(IGTypography.body2Bold)
                            .foregroundStyle(IGColor.textSecondary)

                        ForEach(viewModel.detectedObjects) { obj in
                            HStack(spacing: 10) {
                                Circle()
                                    .fill(Color(uiColor: obj.color))
                                    .frame(width: 12, height: 12)
                                Text("Object \(obj.id + 1)")
                                    .font(IGTypography.body2Bold)
                                    .foregroundStyle(IGColor.textPrimary)
                                Spacer()
                                Text(String(format: "%.1f%%", obj.score * 100))
                                    .font(.system(size: 12, weight: .semibold, design: .monospaced))
                                    .foregroundStyle(IGColor.textSecondary)
                                Text(String(format: "(%d,%d,%d,%d)",
                                    Int(obj.box.minX), Int(obj.box.minY),
                                    Int(obj.box.maxX), Int(obj.box.maxY)))
                                    .font(.system(size: 10, design: .monospaced))
                                    .foregroundStyle(IGColor.textTertiary)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .padding(12)
                    .background(IGColor.surfaceEmphasized)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
        }
    }

    // MARK: - Display Options

    private var displayOptionsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            if viewModel.result != nil {
                sectionLabel("Display Options")

                VStack(spacing: 8) {
                    Toggle("Show Masks", isOn: $viewModel.showMasks)
                        .font(IGTypography.body1)
                        .tint(IGColor.buttonPrimary)
                        .onChange(of: viewModel.showMasks) { _, _ in
                            viewModel.refreshComposite()
                        }

                    Toggle("Show Bounding Boxes", isOn: $viewModel.showBoxes)
                        .font(IGTypography.body1)
                        .tint(IGColor.buttonPrimary)
                        .onChange(of: viewModel.showBoxes) { _, _ in
                            viewModel.refreshComposite()
                        }

                    Toggle("Show Scores", isOn: $viewModel.showScores)
                        .font(IGTypography.body1)
                        .tint(IGColor.buttonPrimary)
                        .onChange(of: viewModel.showScores) { _, _ in
                            viewModel.refreshComposite()
                        }

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Mask Opacity: \(Int(viewModel.maskOpacity * 100))%")
                            .font(IGTypography.body2)
                            .foregroundStyle(IGColor.textSecondary)
                        Slider(value: $viewModel.maskOpacity, in: 0.1...0.8, step: 0.05)
                            .tint(IGColor.buttonPrimary)
                            .onChange(of: viewModel.maskOpacity) { _, _ in
                                viewModel.refreshComposite()
                            }
                    }
                }
                .padding(12)
                .background(IGColor.surfaceEmphasized)
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
        }
    }

    // MARK: - Debug Section

    private var debugSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    showDebug.toggle()
                }
            } label: {
                HStack {
                    Text("Raw API Response")
                        .font(IGTypography.body1Bold)
                        .foregroundStyle(IGColor.textPrimary)
                    Spacer()
                    Image(systemName: showDebug ? "chevron.up" : "chevron.down")
                        .font(.caption)
                        .foregroundStyle(IGColor.textTertiary)
                }
            }

            if showDebug, let json = viewModel.rawJSON {
                ScrollView(.horizontal, showsIndicators: true) {
                    Text(prettyPrintJSON(json))
                        .font(.system(size: 11, design: .monospaced))
                        .foregroundStyle(IGColor.textSecondary)
                        .textSelection(.enabled)
                        .padding(10)
                }
                .frame(maxHeight: 300)
                .background(IGColor.surfaceEmphasized)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
    }

    // MARK: - Helpers

    private var segmentButtonDisabled: Bool {
        viewModel.selectedImage == nil ||
        viewModel.prompt.trimmingCharacters(in: .whitespaces).isEmpty ||
        viewModel.isSegmenting
    }

    private func sectionLabel(_ text: String) -> some View {
        Text(text)
            .font(IGTypography.body1Bold)
            .foregroundStyle(IGColor.textPrimary)
    }

    private func statPill(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 12))
                .foregroundStyle(IGColor.buttonPrimary)
            VStack(alignment: .leading, spacing: 1) {
                Text(value)
                    .font(IGTypography.body2Bold)
                    .foregroundStyle(IGColor.textPrimary)
                Text(label)
                    .font(.system(size: 10))
                    .foregroundStyle(IGColor.textTertiary)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(IGColor.surfaceEmphasized)
        .clipShape(RoundedRectangle(cornerRadius: 8))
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

    private func prettyPrintJSON(_ jsonString: String) -> String {
        guard let data = jsonString.data(using: .utf8),
              let jsonObj = try? JSONSerialization.jsonObject(with: data),
              let prettyData = try? JSONSerialization.data(withJSONObject: jsonObj, options: [.prettyPrinted, .sortedKeys]),
              let pretty = String(data: prettyData, encoding: .utf8) else {
            return jsonString
        }
        // Truncate masks in display (they're huge base64 strings)
        return truncateMasksInJSON(pretty)
    }

    private func truncateMasksInJSON(_ json: String) -> String {
        // Replace long base64 mask strings with truncated versions for readability
        var result = json
        let pattern = "\"([A-Za-z0-9+\\/=]{200,})\""
        if let regex = try? NSRegularExpression(pattern: pattern) {
            let range = NSRange(result.startIndex..., in: result)
            result = regex.stringByReplacingMatches(
                in: result,
                range: range,
                withTemplate: "\"<base64 data truncated...>\""
            )
        }
        return result
    }
}
