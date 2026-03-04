//
//  ProfileScreen.swift
//  Project Dolly
//
//  User profile with header, stats, bio, and content grid.
//

import SwiftUI
import UniformTypeIdentifiers

struct ProfileScreen: View {
    @EnvironmentObject var app: IGAppState
    @State private var selectedTab: ProfileTab = .posts
    @State private var previousTabIndex: Int = 0
    @State private var scrollOffset: CGFloat = 0
    @State private var lastScrollOffset: CGFloat = 0
    @State private var headerOffset: CGFloat = 0
    @AppStorage("profileTabOrder") private var tabOrderData: Data = Data()
    @State private var tabOrder: [ProfileTab] = ProfileTab.allCases
    @State private var reelsFilter: String = "Latest"
    
    var body: some View {
        ZStack(alignment: .top) {
            // Main content with scroll tracking
            ScrollViewWithOffsetTracking(scrollOffset: $scrollOffset, scrollToTopTrigger: app.profileScrollToTopTrigger) {
                ScrollViewReader { proxy in
                    VStack(alignment: .leading, spacing: 0) {
                        // Anchor for scroll-to-top
                        Color.clear
                            .frame(height: 0)
                            .id("profile_top")
                        
                        // Top padding for nav bar
                        Color.clear
                            .frame(height: IGSize.contentTopPadding)
                        
                        // Header: Avatar + Name & Stats (vertically centered)
                        HStack(alignment: .center, spacing: 20) {
                        // Avatar with + button (self-pog design from stories)
                        ZStack {
                            // Avatar - 78pt pog
                            if let avatarImage = IGMock.users.first?.avatarImage {
                                BundleImage(name: avatarImage)
                                    .scaledToFill()
                                    .frame(width: 78, height: 78)
                                    .clipShape(Circle())
                            } else {
                                Circle()
                                    .fill(IGColor.surfaceEmphasized)
                                    .frame(width: 78, height: 78)
                            }
                            
                            // + button (bottom-right)
                            Circle()
                                .fill(Color.black)
                                .frame(width: 22, height: 22)
                                .overlay(
                                    Image(systemName: "plus")
                                        .font(.system(size: 12, weight: .bold))
                                        .foregroundStyle(.white)
                                )
                                .overlay(
                                    Circle()
                                        .stroke(IGColor.background, lineWidth: 2)
                                )
                                .offset(x: 28, y: 28)
                        }
                        .frame(width: 78, height: 78)
                        
                            // Name & Stats (right side, vertically centered, left-aligned)
                            VStack(alignment: .leading, spacing: 8) {
                                // Name & Pronouns
                        HStack(spacing: 6) {
                            Text("Aimi Schröder")
                                .font(IGTypography.body1Bold)
                                .foregroundStyle(IGColor.textPrimary)
                            
                            Text("she/her")
                                .font(IGTypography.body1)
                                .foregroundStyle(IGColor.textSecondary)
                        }
                        
                                // Stats (left-aligned)
                                HStack(spacing: 32) {
                                    StatView(count: "40", label: "posts")
                                    StatView(count: "801", label: "followers")
                                    StatView(count: "439", label: "following")
                                }
                            }
                            
                            Spacer()
                        }
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                        
                        // Bio
                        VStack(alignment: .leading, spacing: 4) {
                        Text("For the love of bakes\nJoin the community 🧈")
                            .font(IGTypography.body1)
                            .foregroundStyle(IGColor.textPrimary)
                            .fixedSize(horizontal: false, vertical: true)
                        
                        HStack(spacing: 4) {
                            IGIcon.icon("app-threads-pano", size: 14)
                                .foregroundStyle(IGColor.textPrimary)
                            
                            Text("aimi.allover")
                                .font(IGTypography.body1Bold)
                                .foregroundStyle(IGColor.textPrimary)
                        }
                        .padding(.top, 4)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    
                    // Buttons
                    HStack(spacing: 8) {
                        Button {
                            // Edit profile
                        } label: {
                            Text("Edit profile")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(IGColor.textPrimary)
                                .frame(maxWidth: .infinity)
                                .frame(height: 32)
                                .background(Color(hex: "EFEFEF"))
                                .cornerRadius(8)
                        }
                        
                        Button {
                            // Share profile
                        } label: {
                            Text("Share Profile")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundStyle(IGColor.textPrimary)
                                .frame(maxWidth: .infinity)
                                .frame(height: 32)
                                .background(Color(hex: "EFEFEF"))
                                .cornerRadius(8)
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 12)
                    
                    // Sticker Pack Generator Button
                    Button {
                        withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                            app.showStickerPackSandbox = true
                        }
                    } label: {
                        HStack(spacing: 8) {
                            Image(systemName: "face.smiling")
                                .font(.system(size: 14))
                            Text("Create Sticker Pack")
                                .font(.system(size: 14, weight: .semibold))
                        }
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity)
                        .frame(height: 32)
                        .background(
                            LinearGradient(
                                colors: [.purple, .pink, .orange],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .cornerRadius(8)
                    }
                    .padding(.horizontal, 16)
                    .padding(.top, 8)
                    
                        // Tab Bar with Glass Background
                        TabBarWithGlassBackground(
                            selectedTab: $selectedTab,
                            previousTabIndex: $previousTabIndex,
                            tabOrder: $tabOrder,
                            onReorderComplete: saveTabOrder,
                            reelsFilter: $reelsFilter
                        )
                        .padding(.horizontal, 16)
                        .padding(.top, 16)
                        
                        // Tab Content
                        ProfileTabContentView(
                            selectedTab: $selectedTab,
                            previousTabIndex: $previousTabIndex,
                            tabOrder: tabOrder,
                            reelsFilter: reelsFilter
                        )
                    }
                    .onChange(of: app.profileScrollToTopTrigger) { _, _ in
                        withAnimation(.easeInOut(duration: IGAnimation.fastOut)) {
                            proxy.scrollTo("profile_top", anchor: .top)
                        }
                    }
                }
            }
            .background(IGColor.background)
            .ignoresSafeArea(edges: .top)
            .onChange(of: scrollOffset) { _, value in
                let delta = value - lastScrollOffset
                
                // Near top - always show
                if value <= 10 {
                    if headerOffset != 0 {
                        withAnimation(.easeOut(duration: 0.25)) {
                            headerOffset = 0
                        }
                    }
                } else {
                    // Calculate new offset with bounds
                    let maxOffset: CGFloat = -IGSize.headerHeight + 60
                    let newOffset = headerOffset - delta
                    let clampedOffset = min(0, max(maxOffset, newOffset))
                    
                    if abs(clampedOffset - headerOffset) > 0.1 {
                        headerOffset = clampedOffset
                    }
                }
                
                lastScrollOffset = value
            }
            
            // Custom header overlay
            ZStack(alignment: .bottom) {
                IGColor.background
                
                // Title - centered
                HStack(spacing: 4) {
                    Text("aimi.allover")
                        .font(IGTypography.heading1)
                        .foregroundStyle(IGColor.textPrimary)
                    
                    Image(systemName: "chevron.down")
                        .font(.system(size: 12, weight: .semibold))
                        .foregroundStyle(IGColor.textPrimary)
                }
                .frame(maxWidth: .infinity)
                .padding(.bottom, 10)
                
                // Side buttons - bottom-aligned with 16pt padding
                HStack(alignment: .bottom, spacing: 0) {
                    // Left button - uncontained "+"
                    Button {
                        // Add
                    } label: {
                        Image(systemName: "plus")
                            .font(.system(size: 22, weight: .regular))
                            .foregroundStyle(IGColor.textPrimary)
                    }
                    .padding(.leading, 16)
                    .padding(.bottom, 10)
                    
                    Spacer()
                    
                    // Right buttons
                    HStack(spacing: 20) {
                        Button {
                            // Threads
                        } label: {
                            IGIcon.icon("app-threads-pano", size: 24)
                                .foregroundStyle(IGColor.textPrimary)
                        }
                        
                        Button {
                            // Menu
                        } label: {
                            IGIcon.icon("menu", size: 24)
                                .foregroundStyle(IGColor.textPrimary)
                        }
                    }
                    .padding(.trailing, 16)
                    .padding(.bottom, 10)
                }
            }
            .frame(height: IGSize.headerHeight)
            .offset(y: headerOffset)
        }
        .ignoresSafeArea(edges: .top)
        .onAppear {
            loadTabOrder()
        }
    }
    
    // MARK: - Tab Order Persistence
    private func loadTabOrder() {
        guard !tabOrderData.isEmpty else {
            tabOrder = ProfileTab.allCases
            return
        }
        
        do {
            let decoder = JSONDecoder()
            let savedOrder = try decoder.decode([Int].self, from: tabOrderData)
            let reconstructed = savedOrder.compactMap { rawValue in
                ProfileTab(rawValue: rawValue)
            }
            
            // Ensure all tabs are present (in case new tabs were added)
            let allTabs = ProfileTab.allCases
            let missingTabs = allTabs.filter { !reconstructed.contains($0) }
            tabOrder = reconstructed + missingTabs
        } catch {
            tabOrder = ProfileTab.allCases
        }
    }
    
    private func saveTabOrder() {
        do {
            let encoder = JSONEncoder()
            let rawValues = tabOrder.map { $0.rawValue }
            tabOrderData = try encoder.encode(rawValues)
        } catch {
            print("Failed to save tab order: \(error)")
        }
    }
}

enum ProfileTab: Int, CaseIterable {
    case posts = 0
    case saved = 1
    case reels = 2
    case reposts = 3
    case tagged = 4
    
    var icon: String {
        switch self {
        case .posts: return "photo-grid-tall-pano"
        case .saved: return "story-highlight-pano"
        case .reels: return "reels-new"
        case .reposts: return "reshare"
        case .tagged: return "tag-up-pano"
        }
    }
    
    var filledIcon: String {
        switch self {
        case .posts: return "photo-grid-tall-pano-1"
        case .saved: return "story-highlight-pano-1"
        case .reels: return "reels-new-1"
        case .reposts: return "reshare"
        case .tagged: return "tag-up-pano-1"
        }
    }
    
    var index: Int {
        ProfileTab.allCases.firstIndex(of: self) ?? 0
    }
}

struct StatView: View {
    let count: String
    let label: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(count)
                .font(.system(size: 16, weight: .semibold))
                .foregroundStyle(IGColor.textPrimary)
            Text(label)
                .font(.system(size: 13))
                .foregroundStyle(IGColor.textPrimary)
        }
    }
}

// MARK: - Profile All Grid (Posts Tab)

struct ProfileAllGridView: View {
    // Generate content with Reels, Carousels, and Photos
    let posts = IGMock.profilePosts
    
    var body: some View {
        let minHeight = UIScreen.main.bounds.height - 400
        
        LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: 1),
                GridItem(.flexible(), spacing: 1),
                GridItem(.flexible(), spacing: 1)
            ],
            spacing: 1
        ) {
            ForEach(Array(posts.enumerated()), id: \.offset) { idx, post in
                let contentType = determineContentType(index: idx)
                
                GeometryReader { geo in
                    if let imageName = post.image {
                        BundleImage(name: imageName)
                            .scaledToFill()
                            .frame(width: geo.size.width, height: geo.size.height)
                            .clipped()
                            .overlay(alignment: .topTrailing) {
                                // Show icon based on content type
                                if contentType == .reels {
                                    IGIcon.icon("reels-new-1", size: 16)
                                        .foregroundStyle(.white.opacity(0.9))
                                        .padding(10)
                                        } else if contentType == .carousel {
                                            IGIcon.icon("carousel-filled", size: 16)
                                                .foregroundStyle(.white.opacity(0.9))
                                                .padding(10)
                                        }
                                // Photos have no icon
                            }
                    }
                }
                .aspectRatio(3/4, contentMode: .fit)
            }
        }
        .frame(minHeight: minHeight)
    }
    
    private func determineContentType(index: Int) -> ContentType {
        // Distribute content types: ~30% Reels, ~20% Carousels, ~50% Photos
        let hash = index % 10
        if hash == 0 || hash == 3 || hash == 7 {
            return .reels
        } else if hash == 2 || hash == 5 {
            return .carousel
        } else {
            return .photo
        }
    }
}

// MARK: - Profile Highlights Grid

struct ProfileHighlightsGridView: View {
    let highlights = [
        ("317710637_136073222580476_8598646319782590937_n.jpg", "Friends"),
        ("ATLStillRoswellHouseIntEileenPortrait20_Instagram_Various_Toolkit_None_O.jpg", "Family"),
        ("ATXStillFarmfieldLaying04_Instagram_Various_Toolkit_None_O.jpg", "Travel"),
        ("IGC_Austin23_LockhartCityPark_SkatePark_001714.jpg", "Recipes")
    ]
    
    var body: some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: 1),
                GridItem(.flexible(), spacing: 1),
                GridItem(.flexible(), spacing: 1)
            ],
            spacing: 1,
            pinnedViews: []
        ) {
            ForEach(Array(highlights.enumerated()), id: \.offset) { idx, highlight in
                GeometryReader { geo in
                    BundleImage(name: highlight.0)
                        .scaledToFill()
                        .frame(width: geo.size.width, height: geo.size.height)
                        .clipped()
                        .overlay(alignment: .bottomLeading) {
                            // Bottom-left title
                            Text(highlight.1)
                                .font(IGTypography.body2Bold)
                                .foregroundStyle(.white)
                                .padding(.horizontal, 10)
                                .padding(.bottom, 10)
                        }
                }
                .aspectRatio(3/4, contentMode: .fit)
            }
        }
    }
}

// MARK: - Profile Reels Grid

struct ProfileReelsGridView: View {
    // Filter posts that are marked as Reels in the All tab
    var reelPosts: [IGPost] {
        IGMock.profilePosts.enumerated().compactMap { idx, post in
            let hash = idx % 10
            if hash == 0 || hash == 3 || hash == 7 {
                return post
            }
            return nil
        }
    }
    
    var body: some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: 1),
                GridItem(.flexible(), spacing: 1),
                GridItem(.flexible(), spacing: 1)
            ],
            spacing: 1,
            pinnedViews: []
        ) {
            ForEach(Array(reelPosts.enumerated()), id: \.offset) { idx, post in
                GeometryReader { geo in
                    if let imageName = post.image {
                        BundleImage(name: imageName)
                            .scaledToFill()
                            .frame(width: geo.size.width, height: geo.size.height)
                            .clipped()
                            .overlay(alignment: .topTrailing) {
                                IGIcon.icon("reels-new-1", size: 16)
                                    .foregroundStyle(.white.opacity(0.9))
                                    .padding(10)
                            }
                    }
                }
                .aspectRatio(3/4, contentMode: .fit)
            }
        }
    }
}

// MARK: - Profile Tagged Grid

struct ProfileTaggedGridView: View {
    // Shuffled content - different order than "all" tab
    var taggedPosts: [IGPost] {
        // Use seeded random to get consistent but different order
        var generator = SeededRandomNumberGenerator(seed: 42)
        return Array(IGMock.profilePosts.prefix(9).shuffled(using: &generator))
    }
    
    var body: some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: 1),
                GridItem(.flexible(), spacing: 1),
                GridItem(.flexible(), spacing: 1)
            ],
            spacing: 1
        ) {
            ForEach(Array(taggedPosts.enumerated()), id: \.offset) { idx, post in
                let contentType = determineContentType(index: idx)
                
                GeometryReader { geo in
                    if let imageName = post.image {
                        BundleImage(name: imageName)
                            .scaledToFill()
                            .frame(width: geo.size.width, height: geo.size.height)
                            .clipped()
                            .overlay(alignment: .topTrailing) {
                                // Show icon based on content type
                                if contentType == .reels {
                                    IGIcon.icon("reels-new-1", size: 16)
                                        .foregroundStyle(.white.opacity(0.9))
                                        .padding(10)
                                } else if contentType == .carousel {
                                    IGIcon.icon("carousel-filled", size: 16)
                                        .foregroundStyle(.white.opacity(0.9))
                                        .padding(10)
                                }
                                // Photos have no icon
                            }
                    }
                }
                .aspectRatio(3/4, contentMode: .fit)
            }
        }
    }
    
    private func determineContentType(index: Int) -> ContentType {
        // Use same distribution as All tab
        let hash = index % 10
        if hash == 0 || hash == 3 || hash == 7 {
            return .reels
        } else if hash == 2 || hash == 5 {
            return .carousel
        } else {
            return .photo
        }
    }
}

// MARK: - Content Type Enum

enum ContentType {
    case reels
    case carousel
    case photo
}

// MARK: - Empty State View

struct ProfileEmptyStateView: View {
    let title: String
    let subtitle: String
    
    var body: some View {
        let minHeight = UIScreen.main.bounds.height - 400
        
        VStack(spacing: 8) {
            Text(title)
                .font(IGTypography.heading1)
                .foregroundStyle(IGColor.textPrimary)
            
            Text(subtitle)
                .font(IGTypography.body1)
                .foregroundStyle(IGColor.textSecondary)
        }
        .frame(maxWidth: .infinity)
        .frame(minHeight: minHeight, alignment: .top)
        .padding(.top, 100)
    }
}

// MARK: - Seeded Random Number Generator

struct SeededRandomNumberGenerator: RandomNumberGenerator {
    private var state: UInt64
    
    init(seed: UInt64) {
        self.state = seed
    }
    
    mutating func next() -> UInt64 {
        state = state &* 6364136223846793005 &+ 1442695040888963407
        return state
    }
}

// MARK: - Tab Bar with Glass Background

struct TabBarWithGlassBackground: View {
    @Binding var selectedTab: ProfileTab
    @Binding var previousTabIndex: Int
    @Binding var tabOrder: [ProfileTab]
    let onReorderComplete: () -> Void
    @Binding var reelsFilter: String
    
    @Namespace private var glassNamespace
    @State private var isAnimating: Bool = false
    @State private var liquidScale: CGFloat = 1.0
    @State private var liquidScaleX: CGFloat = 1.0
    @State private var liquidScaleY: CGFloat = 1.0
    @State private var draggedTab: ProfileTab?
    @State private var lineExpandsWithChevron: Bool = true
    @State private var tabScale: CGFloat = 1.0
    @State private var showReelsChevron: Bool = true
    
    var body: some View {
        VStack(spacing: 0) {
            ZStack(alignment: .leading) {
                backgroundLayer
                foregroundLayer
            }
            
            // Divider
            Rectangle()
                .fill(Color(hex: "DBDBDB"))
                .frame(height: 0.5)
        }
    }
    
    private var backgroundLayer: some View {
        HStack(spacing: 0) {
            ForEach(tabOrder, id: \.self) { tab in
                backgroundTabItem(for: tab)
                    .frame(maxWidth: .infinity)
            }
        }
    }
    
    @ViewBuilder
    private func backgroundTabItem(for: ProfileTab) -> some View {
        ProfileTabItem(
            tab: `for`,
            isSelected: selectedTab == `for`,
            shouldAnimateChevron: true,
            showReelsChevron: lineExpandsWithChevron,
            reelsFilter: $reelsFilter
        )
        .scaleEffect(selectedTab == `for` ? tabScale : 1.0)
        .opacity(selectedTab == `for` ? 0.001 : 0)
        .background(glassBackground(for: `for`))
        .overlay(alignment: .bottom) {
            if selectedTab == `for` {
                Rectangle()
                    .fill(IGColor.textPrimary)
                    .frame(height: 2)
                    .matchedGeometryEffect(id: "bottomBorder", in: glassNamespace)
            }
        }
    }
    
    @ViewBuilder
    private func glassBackground(for tab: ProfileTab) -> some View {
        if selectedTab == tab {
            Capsule()
                .fill(.clear)
                .scaleEffect(x: liquidScaleX, y: liquidScaleY)
                .matchedGeometryEffect(id: "glassBackground", in: glassNamespace)
        }
    }
    
    private var foregroundLayer: some View {
        HStack(spacing: 0) {
            ForEach(tabOrder, id: \.self) { tab in
                tabItemView(for: tab)
                    .frame(maxWidth: .infinity)
                    .onDrop(of: [.text], delegate: TabDropDelegate(
                        tab: tab,
                        draggedTab: $draggedTab,
                        tabOrder: $tabOrder,
                        onReorderComplete: onReorderComplete
                    ))
            }
        }
    }
    
    @ViewBuilder
    private func tabItemView(for tab: ProfileTab) -> some View {
        Group {
            if selectedTab == tab {
                // Selected tab
                ProfileTabItem(
                    tab: tab,
                    isSelected: true,
                    shouldAnimateChevron: true,
                    showReelsChevron: showReelsChevron,
                    reelsFilter: $reelsFilter
                )
                .scaleEffect(tabScale)
            } else {
                // Unselected tab
                ProfileTabItem(
                    tab: tab,
                    isSelected: false,
                    shouldAnimateChevron: true,
                    showReelsChevron: showReelsChevron,
                    reelsFilter: $reelsFilter
                )
                .onTapGesture {
                    handleTabSwitch(to: tab)
                }
            }
        }
        .contentShape(Rectangle())
        .draggable("\(tab.rawValue)") {
            // Drag preview
            ProfileTabItem(
                tab: tab,
                isSelected: selectedTab == tab,
                shouldAnimateChevron: false,
                showReelsChevron: selectedTab == tab,
                reelsFilter: $reelsFilter
            )
            .clipShape(Capsule())
            .compositingGroup()
            .shadow(radius: 0)
            .onAppear {
                self.draggedTab = tab
                
                // Heavy haptic when starting drag
                let impact = UIImpactFeedbackGenerator(style: .heavy)
                impact.impactOccurred()
            }
        }
    }
    
    private func handleTabSwitch(to tab: ProfileTab) {
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
        
        // Animate Reels chevron out if leaving Reels tab
        if selectedTab == .reels {
            showReelsChevron = false
        }
        lineExpandsWithChevron = false
        
        withAnimation(.timingCurve(0.86, 0.0, 0.07, 1.0, duration: 0.25)) {
            previousTabIndex = tabOrder.firstIndex(of: selectedTab) ?? 0
            selectedTab = tab
            tabScale = 1.1
        }
        
        // Animate Reels chevron in if entering Reels tab
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            withAnimation(.spring(response: 0.25, dampingFraction: 0.75)) {
                if tab == .reels {
                    showReelsChevron = true
                }
                lineExpandsWithChevron = true
                tabScale = 1.0
                isAnimating = false
            }
        }
    }
}

// MARK: - Tab Drop Delegate

struct TabDropDelegate: DropDelegate {
    let tab: ProfileTab
    @Binding var draggedTab: ProfileTab?
    @Binding var tabOrder: [ProfileTab]
    let onReorderComplete: () -> Void
    
    func performDrop(info: DropInfo) -> Bool {
        // Immediate haptic feedback on drop
        let impact = UIImpactFeedbackGenerator(style: .light)
        impact.impactOccurred()
        
        // Clear dragged state and save
        draggedTab = nil
        onReorderComplete()
        return true
    }
    
    func dropEntered(info: DropInfo) {
        guard let draggedTab = draggedTab,
              draggedTab != tab,
              let fromIndex = tabOrder.firstIndex(of: draggedTab),
              let toIndex = tabOrder.firstIndex(of: tab) else {
            return
        }
        
        withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
            tabOrder.move(fromOffsets: IndexSet(integer: fromIndex), toOffset: toIndex > fromIndex ? toIndex + 1 : toIndex)
        }
    }
}

// MARK: - Profile Tab Item

struct ProfileTabItem: View {
    let tab: ProfileTab
    var isSelected: Bool = false
    var shouldAnimateChevron: Bool = true
    var showReelsChevron: Bool = true
    @Binding var reelsFilter: String
    
    var body: some View {
        if tab == .reels && isSelected {
            // Reels tab with menu
            Menu {
                Button {
                    reelsFilter = "Latest"
                    let impact = UIImpactFeedbackGenerator(style: .light)
                    impact.impactOccurred()
                } label: {
                    HStack {
                        Text("Latest")
                        if reelsFilter == "Latest" {
                            Spacer()
                            Image(systemName: "checkmark")
                        }
                    }
                }
                
                Button {
                    reelsFilter = "Most viewed"
                    let impact = UIImpactFeedbackGenerator(style: .light)
                    impact.impactOccurred()
                } label: {
                    HStack {
                        Text("Most viewed")
                        if reelsFilter == "Most viewed" {
                            Spacer()
                            Image(systemName: "checkmark")
                        }
                    }
                }
            } label: {
                tabIconWithChevron
            }
            .simultaneousGesture(
                TapGesture().onEnded {
                    let impact = UIImpactFeedbackGenerator(style: .light)
                    impact.impactOccurred()
                }
            )
        } else {
            // Regular tab
            tabIconWithChevron
        }
    }
    
    private var tabIconWithChevron: some View {
        IGIcon.icon(isSelected ? tab.filledIcon : tab.icon, size: 24)
            .foregroundStyle(isSelected ? IGColor.textPrimary : Color(hex: "8E8E8E"))
            .overlay(alignment: .trailing) {
                // Chevron ONLY for Reels tab
                if isSelected && tab == .reels {
                    IGIcon.icon("chevron-down-pano", size: 12)
                        .foregroundStyle(IGColor.textPrimary)
                        .opacity(showReelsChevron ? 1 : 0)
                        .blur(radius: showReelsChevron ? 0 : 4)
                        .offset(x: showReelsChevron ? 16 : 8)
                        .animation(.spring(response: 0.3, dampingFraction: 0.75), value: showReelsChevron)
                }
            }
            .padding(.vertical, 12)
            .padding(.horizontal, 4)
            .frame(maxWidth: .infinity)
    }
}

// MARK: - Profile Tab Content View

struct ProfileTabContentView: View {
    @Binding var selectedTab: ProfileTab
    @Binding var previousTabIndex: Int
    let tabOrder: [ProfileTab]
    let reelsFilter: String
    
    @State private var scrollPosition: ProfileTab?
    
    var body: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                LazyHStack(alignment: .top, spacing: 0) {
                    ForEach(tabOrder, id: \.self) { tab in
                        tabContent(for: tab)
                            .containerRelativeFrame(.horizontal)
                            .opacity(selectedTab == tab ? 1.0 : 0.3)
                            .blur(radius: selectedTab == tab ? 0 : 40)
                            .animation(.timingCurve(0.86, 0.0, 0.07, 1.0, duration: 0.25), value: selectedTab)
                            .id(tab)
                    }
                }
                .scrollTargetLayout()
            }
            .scrollTargetBehavior(.paging)
            .scrollPosition(id: $scrollPosition)
            .onChange(of: scrollPosition) { oldValue, newValue in
                if let newValue = newValue, newValue != selectedTab {
                    withAnimation(.timingCurve(0.86, 0.0, 0.07, 1.0, duration: 0.25)) {
                        previousTabIndex = tabOrder.firstIndex(of: selectedTab) ?? 0
                        selectedTab = newValue
                    }
                    let impact = UIImpactFeedbackGenerator(style: .light)
                    impact.impactOccurred()
                }
            }
            .onChange(of: selectedTab) { oldValue, newValue in
                if scrollPosition != newValue {
                    withAnimation(.timingCurve(0.86, 0.0, 0.07, 1.0, duration: 0.25)) {
                        scrollPosition = newValue
                    }
                }
            }
            .onAppear {
                scrollPosition = selectedTab
            }
        }
    }
    
    @ViewBuilder
    private func tabContent(for tab: ProfileTab) -> some View {
        switch tab {
        case .posts:
            ProfileAllGridView()
        case .saved:
            ProfileHighlightsGridView()
        case .reels:
            ProfileReelsGridView()
        case .reposts:
            ProfileEmptyStateView(
                title: "No reposts",
                subtitle: "There are no reposts to show."
            )
        case .tagged:
            ProfileTaggedGridView()
        }
    }
}
