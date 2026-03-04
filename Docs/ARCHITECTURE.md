# Architecture Guide

## Overview

Project Dolly follows a clean, scalable architecture built around SwiftUI best practices. The system is designed for maintainability, testability, and rapid feature iteration.

## Core Architecture

### State Management

**IGAppState** (`Architecture/State/IGAppState.swift`)
- Single source of truth using `ObservableObject`
- Published properties for UI state
- Injected via `@EnvironmentObject` throughout the app

```swift
@EnvironmentObject var app: IGAppState

// Example usage:
app.selectedTab = .explore
app.showStoriesViewer = true
app.seenStoryUserIds.insert("username")
```

### Navigation

**Three Navigation Layers:**

1. **Tab Navigation** (`RootTabView`)
   - Bottom tab bar for 5 core surfaces
   - Persists across user flows
   - State managed in `IGAppState.selectedTab`

2. **Modal Surfaces** (Stories, Camera)
   - Placed behind main tabs in Z-stack
   - Revealed by sliding tabs away
   - Black background for smooth transitions

3. **Push Views** (Notifications, etc.)
   - Slide from right edge
   - Cover entire screen
   - Dismissible via back button or left-edge swipe

### Component Hierarchy

```
RootTabView (Root)
├── Black background layer
├── Modal surfaces (Camera, Stories Camera)
├── Main content (with tabs)
│   ├── TabView (5 tabs)
│   │   ├── HomeFeedScreen
│   │   ├── ExploreScreen
│   │   ├── ReelsScreen
│   │   ├── DirectScreen
│   │   └── ProfileScreen
│   └── Custom Tab Bar
├── Stories Viewer (full-screen overlay)
└── Push Views (Notifications, etc.)
```

## Design System

### Token Architecture

All visual properties use centralized tokens:

- **Colors**: `IGColor` - Semantic color tokens with light/dark support
- **Typography**: `IGTypography` - Type scale matching Instagram
- **Spacing**: `IGSpacing` - Consistent padding/margins
- **Sizing**: `IGSize` - Icon sizes, heights, dimensions
- **Corner Radius**: `IGCornerRadius` - Border radius values
- **Animation**: `IGAnimation` - Reusable spring curves

### Color System

**Three-tier structure:**

1. **Semantic Tokens** (use these)
   ```swift
   IGColor.background
   IGColor.textPrimary
   IGColor.buttonPrimary
   ```

2. **Dynamic Color Provider** (internal)
   ```swift
   Color.dynamicColor(light: "#FFFFFF", dark: "#000000")
   ```

3. **Hex Conversion** (utilities)
   ```swift
   Color(hex: "ED4956")
   ```

## Data Flow

### Models

**Core Models:**
- `IGUser` - User profile with story state
- `IGPost` - Feed posts with media, engagement
- `InstagramNotification` - Notification items
- `Comment` - Post comments
- `ShareTarget` - Share sheet destinations
- `UASUser` - Suggested users

**Mock Data:**
- `IGMock.users` - Sample users
- `IGMock.posts` - Sample posts with various types
- Avatars, photos, videos loaded from Assets

### State Updates

```swift
// Component reads state
@EnvironmentObject var app: IGAppState

// User interacts
Button {
    // Component updates state
    withAnimation {
        app.showNotifications = true
    }
}

// UI automatically updates
```

## Component Patterns

### Reusable Components

**Atomic Design Approach:**

1. **Atoms** - Smallest units
   - Icons, buttons, text styles
   - Example: `IGIcon.icon()`

2. **Molecules** - Simple combinations
   - Profile photo with ring
   - Like button with count
   - Example: `StoryPogView`, `ProfilePhotoView`

3. **Organisms** - Complex components
   - Post cards, notification rows
   - Example: `PostCardView`, `NotificationRowView`

4. **Templates** - Page layouts
   - Feed screens, viewer experiences
   - Example: `HomeFeedScreen`, `StoriesViewer`

### View Structure

```swift
struct ExampleView: View {
    // MARK: - Properties
    @EnvironmentObject var app: IGAppState
    @State private var localState: Bool = false
    let data: DataModel
    
    // MARK: - Body
    var body: some View {
        VStack(spacing: IGSpacing.small) {
            headerView
            contentView
            footerView
        }
        .padding(.horizontal, IGSpacing.medium)
    }
    
    // MARK: - Subviews
    private var headerView: some View {
        // Header implementation
    }
    
    private var contentView: some View {
        // Content implementation
    }
}
```

## Performance

### Lazy Loading

- `LazyVStack` for feeds (Home, Explore)
- `LazyVGrid` for grids (Explore, Gallery)
- Pagination ready (mock data currently loads all)

### Image Loading

- `BundleImage()` for local assets
- `CachedAsyncImage` for remote images (when implemented)
- Thumbnail variants for previews

### Video Playback

- `AVPlayer` for videos
- Lazy initialization on scroll
- Automatic cleanup on disappear

## Animations

### Spring Curves

**Fast & bouncy** (Stories, quick actions):
```swift
.spring(response: 0.21, dampingFraction: 0.82)
```

**Medium & smooth** (Tab transitions):
```swift
.spring(response: 0.4, dampingFraction: 0.85)
```

**Slow & deliberate** (Sheet presentations):
```swift
.spring(response: 0.5, dampingFraction: 0.88)
```

### Gesture-Driven

- `DragGesture` for swipe interactions
- `interactiveSpring()` for gesture-driven animations
- High-priority gestures for critical affordances

## File Organization

### Naming Conventions

- **Files**: PascalCase (e.g., `PostCardView.swift`)
- **Folders**: PascalCase (e.g., `FeedPosts/`)
- **Tokens**: PascalCase structs, camelCase properties
- **Components**: Descriptive, purpose-driven names

### Grouping

**By Feature** (Surfaces, Components):
```
Components/
├── FeedPosts/
│   ├── PostCardView.swift
│   └── PostVideoPlayer.swift
└── Notifications/
    ├── NotificationRowView.swift
    ├── LeftAddonView.swift
    └── ...
```

**By Type** (Models, Architecture):
```
Models/
├── User/
│   └── IGUser.swift
└── Post/
    └── IGPost.swift
```

## Testing Strategy

### Current State
- Manual testing via simulator
- Mock data for all scenarios
- Visual testing against Instagram

### Future Enhancements
- Unit tests for models
- Snapshot tests for components
- Integration tests for flows
- Performance benchmarks

## Best Practices

### When Adding Features

1. **Check existing tokens** - Use before creating new ones
2. **Match Instagram behavior** - Maintain fidelity
3. **Component composition** - Build with existing pieces
4. **State at right level** - Local vs global state
5. **Performance first** - Lazy, cached, optimized

### Code Quality

- Clear, descriptive names
- MARK comments for organization
- Document complex logic
- Consistent formatting
- No magic numbers (use tokens)

### Common Patterns

**Toggle states:**
```swift
withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
    app.showSheet = true
}
```

**Conditional rendering:**
```swift
if let user = selectedUser {
    ProfileView(user: user)
}
```

**List iteration:**
```swift
ForEach(posts) { post in
    PostCardView(post: post)
}
```

## Scalability Considerations

### Current Limitations
- Mock data only (no networking)
- In-memory state (no persistence)
- Single user perspective (no auth)

### Future Extensions
- API integration layer
- Data persistence (Core Data/Realm)
- Authentication system
- Push notifications
- Analytics tracking

## Troubleshooting

### Common Issues

**Gesture conflicts:**
- Use `.highPriorityGesture()` for critical affordances
- Define clear hit areas with padding
- Test edge cases (simultaneous gestures)

**Animation glitches:**
- Ensure state updates are in animation blocks
- Check for competing animations
- Use `.animation(nil)` to disable when needed

**Layout issues:**
- Use GeometryReader sparingly
- Prefer native SwiftUI layout
- Test on multiple screen sizes

---

This architecture is designed to scale from rapid prototyping to production-ready features while maintaining code quality and Instagram-level polish.

