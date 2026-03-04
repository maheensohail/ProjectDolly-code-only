# Contributing to Project Dolly

Thank you for your interest in contributing to Project Dolly! This guide will help you understand our development process and standards.

## 🎯 Project Philosophy

Project Dolly is an Instagram sandbox for rapid prototyping and feature testing. Our goal is to maintain:

1. **Instagram Fidelity** - Pixel-perfect match to Instagram's design
2. **Code Quality** - Clean, maintainable, scalable code
3. **Performance** - Smooth 60fps animations and interactions
4. **Design System First** - Token-based styling throughout

## 🏗️ Before You Start

### Understanding the Codebase

1. Read [`README.md`](README.md) for project overview
2. Review [`ARCHITECTURE.md`](ARCHITECTURE.md) for technical details
3. Explore the design system tokens in `DesignSystem/Tokens/`
4. Run the app and interact with existing features

### Development Environment

- **Xcode**: 15.0 or later
- **iOS**: 17.0+ target
- **Swift**: 5.9+
- **Device**: Test on iPhone 15 Pro or similar

## 📐 Design System

### Always Use Tokens

**✅ DO:**
```swift
Text("Hello")
    .font(IGTypography.body1)
    .foregroundColor(IGColor.textPrimary)
    .padding(.horizontal, IGSpacing.medium)
```

**❌ DON'T:**
```swift
Text("Hello")
    .font(.system(size: 14))
    .foregroundColor(.black)
    .padding(.horizontal, 16)
```

### Token Reference

- **Colors**: `IGColor.*` (surfaces, text, interactive, status)
- **Typography**: `IGTypography.*` (display → body2)
- **Spacing**: `IGSpacing.*` (xxsmall → xlarge)
- **Sizing**: `IGSize.*` (icons, headers, dimensions)
- **Corner Radius**: `IGCornerRadius.*` (xSmall → avatar)
- **Animation**: `IGAnimation.*` (spring curves)

### When to Add New Tokens

Only add tokens if:
1. The value is reused across multiple components
2. It represents a semantic meaning (not a one-off value)
3. It needs light/dark mode variants
4. It's part of Instagram's documented design system

**Process:**
1. Check if existing token can be used
2. Propose new token with rationale
3. Add to appropriate token file
4. Document in comments
5. Update README.md if significant

## 🎨 Code Style

### File Structure

```swift
// 1. Imports
import SwiftUI
import AVKit

// 2. Main view
struct MyView: View {
    // MARK: - Properties
    @EnvironmentObject var app: IGAppState
    @State private var isExpanded: Bool = false
    let data: DataModel
    
    // MARK: - Body
    var body: some View {
        // Main view hierarchy
    }
    
    // MARK: - Subviews
    private var headerView: some View {
        // Subview implementation
    }
    
    // MARK: - Actions
    private func handleTap() {
        // Action implementation
    }
}

// 3. Preview
#Preview {
    MyView(data: mockData)
        .environmentObject(IGAppState())
}
```

### Naming Conventions

- **Views**: `PascalCase` ending in `View` (e.g., `PostCardView`)
- **Variables**: `camelCase` (e.g., `isLoading`, `postData`)
- **Constants**: `camelCase` for local, `SCREAMING_SNAKE` for global
- **Functions**: `camelCase` verbs (e.g., `handleLikeTap`, `loadContent`)
- **Booleans**: `is`, `has`, `should` prefixes (e.g., `isVisible`, `hasSeenStory`)

### Comments

**DO comment:**
- Complex algorithms or calculations
- Non-obvious behavior or workarounds
- Public APIs and tokens
- MARK: sections for organization

**DON'T comment:**
- Obvious code (e.g., `// Set background to white`)
- Redundant descriptions
- Commented-out code (delete it instead)

### SwiftUI Best Practices

**State Management:**
```swift
// ✅ Local state for UI-only
@State private var isAnimating = false

// ✅ Environment for global state
@EnvironmentObject var app: IGAppState

// ✅ Binding for parent-child communication
@Binding var isPresented: Bool

// ❌ ObservableObject for every component
```

**View Composition:**
```swift
// ✅ Extract complex views
var body: some View {
    VStack {
        headerView
        contentView
        footerView
    }
}

private var headerView: some View {
    // Complex header logic
}

// ❌ Nested inline views
var body: some View {
    VStack {
        HStack {
            VStack {
                // 50 lines of code...
            }
        }
    }
}
```

**Performance:**
```swift
// ✅ Lazy loading for long lists
LazyVStack {
    ForEach(items) { item in
        ItemView(item: item)
    }
}

// ✅ Unique identifiers
ForEach(posts, id: \.id) { post in
    PostView(post: post)
}

// ❌ Heavy computation in body
var body: some View {
    let processedData = heavyComputation() // Bad!
    return Text(processedData)
}
```

## 🎬 Animations

### Standard Spring Curves

Use `IGAnimation` tokens for consistency:

- **Fast**: `IGAnimation.springFast` - Quick actions (0.21s)
- **Medium**: `IGAnimation.springMedium` - Standard transitions (0.4s)
- **Slow**: `IGAnimation.springSlow` - Sheet presentations (0.5s)

### Gesture-Driven Animations

```swift
.gesture(
    DragGesture()
        .onChanged { value in
            // Update offset
            dragOffset = value.translation.height
        }
        .onEnded { value in
            withAnimation(.spring(response: 0.4, dampingFraction: 0.85)) {
                // Snap to final position
            }
        }
)
```

## 🧪 Testing

### Manual Testing Checklist

Before submitting:
- [ ] Tested on iPhone 15 Pro (or equivalent)
- [ ] Tested in light mode
- [ ] Tested in dark mode
- [ ] No layout issues on different screen sizes
- [ ] Smooth 60fps animations
- [ ] No console warnings or errors
- [ ] Matches Instagram's behavior

### Edge Cases

Test these scenarios:
- Empty states (no posts, no notifications)
- Long text (usernames, captions)
- Network errors (when implemented)
- Rapid interactions (double-tap, spam)
- Gesture conflicts (simultaneous touches)

## 🚀 Pull Request Process

### Before Submitting

1. **Build succeeds** with no warnings
2. **Code is clean** (no commented code, debug logs)
3. **Tokens are used** throughout
4. **Formatting is consistent**
5. **Preview works** for all new views

### PR Description Template

```markdown
## Summary
Brief description of changes

## Type of Change
- [ ] New feature
- [ ] Bug fix
- [ ] Design system update
- [ ] Refactoring
- [ ] Documentation

## Screenshots/Video
[Attach media showing changes]

## Instagram Reference
[Link or screenshot of Instagram behavior]

## Testing
- Tested on: iPhone 15 Pro Simulator
- Modes: Light & Dark
- Edge cases: [List tested edge cases]

## Checklist
- [ ] Follows design system
- [ ] Uses tokens (no magic numbers)
- [ ] Includes SwiftUI preview
- [ ] Matches Instagram fidelity
- [ ] No warnings or errors
- [ ] Tested in both themes
```

### Review Process

1. **Automated checks** (build, lint)
2. **Design review** (fidelity, tokens)
3. **Code review** (quality, patterns)
4. **Testing** (functionality, edge cases)
5. **Merge** (squash and merge)

## 🎨 Design Fidelity

### Measuring Accuracy

Use these tools to verify:
- Screenshot overlay comparison
- Inspector tools (spacing, sizing)
- Color picker (exact hex values)
- Video comparison (frame-by-frame)

### Acceptable Deviations

- Minor iOS differences (navigation bars, system fonts)
- Unavailable assets (use placeholders)
- Unreleased features (mark as WIP)

### Not Acceptable

- Different spacing/sizing
- Different colors
- Different animations
- Missing interactions

## 🐛 Bug Reports

### Good Bug Report

```markdown
**Description:**
The like button doesn't animate when tapped

**Steps to Reproduce:**
1. Open app
2. Navigate to Home feed
3. Tap heart icon on any post
4. Observe no animation

**Expected:**
Heart should scale up and turn red with spring animation

**Actual:**
Heart turns red but no animation plays

**Device:**
iPhone 15 Pro Simulator, iOS 17.0

**Screenshots:**
[Attach comparison to Instagram]
```

## 📚 Resources

### Instagram Design References

- Instagram app (primary reference)
- [`Docs/`](Docs/) folder (scraped specs and analysis)
- [`Documentation/`](Docs/Documentation/) folder (design system PDFs)

### SwiftUI Resources

- [Apple SwiftUI Docs](https://developer.apple.com/documentation/swiftui/)
- [Human Interface Guidelines](https://developer.apple.com/design/human-interface-guidelines/)
- [SwiftUI Lab](https://swiftui-lab.com/)

## ❓ Questions?

- Check existing code for patterns
- Review `ARCHITECTURE.md` for technical details
- Look at similar components for reference
- Ask in discussions or issues

---

Thank you for contributing to Project Dolly! 🎬

