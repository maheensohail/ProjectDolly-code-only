//
//  StoriesLiveCamera.swift
//  Project Dolly
//
//  Stories Live Camera - Gallery Creation View (Leonard's implementation)
//  Accessed from self pog tap in Stories tray
//

import SwiftUI

struct StoriesLiveCamera: View {
    @EnvironmentObject var app: IGAppState
    @State private var showLiveCamera = false
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                // Black background
                Color.black
                    .ignoresSafeArea()
                
                VStack(spacing: 0) {
                    // Top spacer - 54pt from top of screen
                    Color.clear
                        .frame(height: 54)
                    
                    // Gallery Navigation Bar
                    GalleryNavigationBar(
                        isPresented: Binding(
                            get: { app.showStoriesLiveCamera },
                            set: { app.showStoriesLiveCamera = $0 }
                        )
                    )
                    
                    // Destination Tool Bar
                    DestinationToolBar()
                    
                    // Gallery Header
                    GalleryHeader()
                    
                    // Media Grid
                    MediaGrid(showLiveCamera: $showLiveCamera)
                }
                .ignoresSafeArea(edges: [.top, .bottom])
                .gesture(
                    DragGesture()
                        .onEnded { value in
                            // Swipe left (negative translation) to dismiss and bring home back
                            if value.translation.width < -50 {
                                withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
                                    app.showStoriesLiveCamera = false
                                }
                            }
                        }
                )
                
                // Live Camera View - slides in from top
                if showLiveCamera {
                    LiveCameraView(isPresented: $showLiveCamera)
                        .transition(.move(edge: .top))
                        .zIndex(10)
                        .id("LiveCameraView")
                }
            }
        }
        .preferredColorScheme(.dark)
    }
}

// MARK: - Gallery Navigation Bar

struct GalleryNavigationBar: View {
    @Binding var isPresented: Bool
    
    var body: some View {
        HStack(spacing: 0) {
            // Close button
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
                        .frame(width: 24, height: 24)
                        .foregroundColor(.white)
                } else {
                    Image(systemName: "xmark")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                        .foregroundColor(.white)
                }
            }
            
            Spacer()
            
            // Title
            Text("Add to story")
                .font(IGTypography.labelBold)
                .foregroundColor(.white)
            
            Spacer()
            
            // Settings button
            Button(action: {
                // Settings action
            }) {
                if let image = UIImage(named: "settings") {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 24, height: 24)
                } else {
                    Image(systemName: "gearshape")
                        .font(.system(size: 18, weight: .medium))
                        .foregroundColor(.white)
                        .frame(width: 24, height: 24)
                }
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 44)
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Destination Tool Bar

struct DestinationToolBar: View {
    let titles = ["Drafts", "Templates", "Music", "AI Images", "Canvas"]
    
    var body: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(titles, id: \.self) { title in
                    DestinationTile(title: title)
                }
            }
            .padding(.horizontal, 16)
        }
        .frame(height: 116)
    }
}

// MARK: - Destination Tile

struct DestinationTile: View {
    let title: String
    
    var body: some View {
        VStack(spacing: 0) {
            // Icon placeholder - using SF Symbols as fallback
            if let image = UIImage(named: iconName(for: title)) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 44, height: 44)
                    .padding(.top, 12)
                    .padding(.horizontal, 30)
            } else {
                Image(systemName: sfSymbolName(for: title))
                    .resizable()
                    .scaledToFit()
                    .frame(width: 44, height: 44)
                    .foregroundColor(.white)
                    .padding(.top, 12)
                    .padding(.horizontal, 30)
            }
            
            Text(title)
                .font(.body2Emphasized)
                .foregroundColor(.white)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 12)
                .padding(.bottom, 12)
        }
        .frame(width: 104, height: 84)
        .background(IGColor.alwaysDark)
        .cornerRadius(12)
    }
    
    private func iconName(for title: String) -> String {
        switch title {
        case "Drafts":
            return "destinationtbar_drafts"
        case "Templates":
            return "destinationtbar_templates"
        case "Music":
            return "destinationtbar_music"
        case "AI Images":
            return "destinationtbar_aiimages"
        case "Canvas":
            return "destinationtbar_canvas"
        default:
            return "destinationtbar_drafts"
        }
    }
    
    private func sfSymbolName(for title: String) -> String {
        switch title {
        case "Drafts":
            return "doc.text"
        case "Templates":
            return "square.grid.2x2"
        case "Music":
            return "music.note"
        case "AI Images":
            return "sparkles"
        case "Canvas":
            return "paintpalette"
        default:
            return "square"
        }
    }
}

// MARK: - Gallery Header

struct GalleryHeader: View {
    var body: some View {
        HStack(spacing: 0) {
            // Recents label with chevron
            HStack(spacing: 8) {
                Text("Recents")
                    .font(IGTypography.labelBold)
                    .foregroundColor(.white)
                
                if let image = UIImage(named: "chevron-down-pano") {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 16, height: 16)
                        .foregroundColor(.white)
                } else {
                    Image(systemName: "chevron.down")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 12, height: 12)
                        .foregroundColor(.white)
                }
            }
            .padding(.leading, 16)
            
            Spacer()
            
            // Multiselect button
            Button(action: {
                // Multiselect action
            }) {
                if let image = UIImage(named: "multiselect_dark") {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                        .frame(width: 32, height: 32)
                } else {
                    Image(systemName: "checkmark.circle")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 32, height: 32)
                        .foregroundColor(.white)
                }
            }
            .padding(.trailing, 12)
        }
        .frame(height: 52)
        .frame(maxWidth: .infinity)
    }
}

// MARK: - Media Grid

struct MediaGrid: View {
    @EnvironmentObject var app: IGAppState
    @Binding var showLiveCamera: Bool
    @State private var photoService = PhotoLibraryService()

    let columns = [
        GridItem(.fixed(129.5), spacing: 1),
        GridItem(.fixed(129.5), spacing: 1),
        GridItem(.fixed(129.5), spacing: 1)
    ]

    private let fallbackImages = [
        "bubble-gum",
        "mochi-muffins-recipe",
        "DATA-IGtoolkit-image188",
        "DATA-IGtoolkit-image190",
        "DATA-IGtoolkit-image233",
        "DATA-IGtoolkit-image248",
        "DATA-IGtoolkit-image482",
        "DATA-IGtoolkit-image591",
        "DATA-IGtoolkit-image63",
        "DATA-IGtoolkit-image74",
        "DATA-IGtoolkit-image785",
        "DATA-IGtoolkit-image805",
        "DATA-IGtoolkit-image89"
    ]

    private var hasRealPhotos: Bool { !photoService.recentPhotos.isEmpty }

    var body: some View {
        ScrollView {
            LazyVGrid(columns: columns, spacing: 1) {
                Button(action: {
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                        app.showPostCapture = false
                        app.showStoriesLiveCamera = false
                        app.showStoriesCamera = true
                    }
                }) {
                    ZStack {
                        IGColor.alwaysDark

                        if let image = UIImage(named: "camera-pano") {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFit()
                                .frame(width: 24, height: 24)
                                .foregroundColor(.white)
                        } else {
                            Image(systemName: "camera.fill")
                                .resizable()
                                .scaledToFit()
                                .frame(width: 24, height: 24)
                                .foregroundColor(.white)
                        }
                    }
                    .frame(width: 129.5, height: 230.22)
                }
                .buttonStyle(.plain)
                .contentShape(Rectangle())

                if hasRealPhotos {
                    ForEach(0..<photoService.recentPhotos.count, id: \.self) { index in
                        RealPhotoTile(
                            image: photoService.recentPhotos[index],
                            photoIndex: index,
                            photoService: photoService
                        )
                        .environmentObject(app)
                    }
                } else {
                    ForEach(0..<fallbackImages.count, id: \.self) { index in
                        GalleryImageTile(imageName: fallbackImages[index])
                            .environmentObject(app)
                    }
                }
            }
        }
        .onAppear {
            photoService.requestAccessAndFetch(limit: 200)
            if !hasRealPhotos {
                WeatherEditViewModel.preloadSceneDetection(for: fallbackImages)
            }
        }
    }
}

// MARK: - Real Photo Tile (camera roll)

struct RealPhotoTile: View {
    @EnvironmentObject var app: IGAppState
    let image: UIImage
    let photoIndex: Int
    let photoService: PhotoLibraryService

    var body: some View {
        GeometryReader { geometry in
            let globalFrame = geometry.frame(in: .global)

            Button(action: {
                app.postCaptureSourceFrame = globalFrame
                app.postCaptureImage = image
                app.postCaptureImageName = nil
                app.postCapturePhotoIndex = photoIndex
                app.postCaptureIsScreenshot = photoService.isScreenshot(at: photoIndex)
                app.showPostCapture = true

                photoService.fetchFullResolution(at: photoIndex) { fullRes in
                    if let fullRes {
                        app.postCaptureImage = fullRes
                    }
                }
            }) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFill()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .clipped()
            }
            .buttonStyle(.plain)
            .contentShape(Rectangle())
        }
        .frame(width: 129.5, height: 230.22)
        .clipped()
    }
}

// MARK: - Gallery Image Tile (bundle fallback)

struct GalleryImageTile: View {
    @EnvironmentObject var app: IGAppState
    let imageName: String

    var body: some View {
        GeometryReader { geometry in
            let globalFrame = geometry.frame(in: .global)

            Button(action: {
                app.postCaptureSourceFrame = globalFrame
                app.postCaptureImageName = imageName
                app.postCaptureImage = nil
                app.postCapturePhotoIndex = nil
                if let img = UIImage(named: imageName) {
                    app.postCaptureIsScreenshot = PhotoLibraryService.looksLikeScreenshot(img)
                } else {
                    app.postCaptureIsScreenshot = false
                }
                app.showPostCapture = true
            }) {
                if let image = UIImage(named: imageName) {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                        .frame(width: geometry.size.width, height: geometry.size.height)
                        .clipped()
                } else {
                    Color.gray
                }
            }
            .buttonStyle(.plain)
            .contentShape(Rectangle())
        }
        .frame(width: 129.5, height: 230.22)
        .clipped()
    }
}

// MARK: - Preview

