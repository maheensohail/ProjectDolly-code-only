# Stories Viewer Integration Guide

**For: Leonard Jung (Stories DRI)**  
**From: Base Template Team**  
**Date: October 27, 2025**

---

## 🏗️ Architecture Overview

### **Project Structure**
```
Project Dolly/
├── Architecture/
│   ├── Navigation/      # Core navigation (tabs, page scroll)
│   ├── State/           # App-wide state (IGAppState.swift)
│   └── Utilities/       # Scroll tracking, nav bar config
├── DesignSystem/
│   ├── Tokens/          # Colors, Spacing, Sizing, Typography, Animation, CornerRadius
│   ├── Icons/           # Icon management (IGIcons.swift)
│   └── Styles/          # Button styles, custom modifiers
├── Surfaces/
│   ├── Home/            # Home feed
│   ├── Reels/           # Reels viewer
│   ├── Direct/          # Direct messages
│   ├── Explore/         # Explore grid
│   └── Profile/         # Profile screen
├── Components/
│   ├── FeedPosts/       # Post cards, video players
│   ├── Ads/             # Ad components
│   ├── IFUs/            # In-feed units (SUs, RIFUs)
│   ├── Sheets/          # Comments, Share, UAS sheets
│   └── Tray/            # Stories tray, Notes tray
└── Models/              # Data models (IGMock.swift, etc.)
```

---

## 🎨 Design System (REQUIRED)

### **Colors - Use IGColor (NO Asset Catalog colors)**
```swift
import SwiftUI

// Surfaces
IGColor.background           // Primary background
IGColor.surface             // Surface color
IGColor.surfaceElevated     // Elevated surfaces
IGColor.surfaceEmphasized   // Emphasized surfaces

// Text Hierarchy
IGColor.textPrimary         // Primary text
IGColor.textSecondary       // Secondary text
IGColor.textTertiary        // Tertiary text

// Lines
IGColor.lineDivider         // Divider lines
IGColor.lineOutline         // Outline borders
IGColor.mediaDivider        // Media dividers

// Interactive
IGColor.highlight           // Highlight state
IGColor.pressed             // Pressed state

// Semantic
IGColor.like                // Like/heart red
IGColor.accentPrimary       // Instagram blue
IGColor.inactiveColor       // Inactive elements
```

**❌ DO NOT:**
- Create new color assets in Assets.xcassets
- Use hardcoded hex colors
- Use Color(red:green:blue:)

**✅ DO:**
- Use IGColor tokens
- Define new semantic colors in `DesignSystem/Tokens/Colors.swift` if needed

---

### **Typography - Use IGTypography**
```swift
import SwiftUI

// Display & Headings
IGTypography.display        // 28pt Bold - Large titles
IGTypography.heading1       // 20pt Bold - Screen titles
IGTypography.heading2       // 17pt Semibold - Subsections

// Labels
IGTypography.labelBold      // 14pt Semibold - Action buttons
IGTypography.label          // 14pt Regular - Standard labels

// Body Text
IGTypography.body1Bold      // 14pt Semibold - Usernames, emphasis
IGTypography.body1          // 14pt Regular - Standard body
IGTypography.body2Bold      // 12pt Semibold - Emphasized secondary
IGTypography.body2          // 12pt Regular - Secondary text
```

**❌ DO NOT:**
- Use `.font(.system(size: X, weight: Y))` directly
- Create custom font definitions
- Use hardcoded font sizes

**✅ DO:**
- Use IGTypography tokens
- Request new typography styles if needed (we'll add them)

---

### **Spacing - Use IGSpacing**
```swift
IGSpacing.xxSmall    // 2pt
IGSpacing.xSmall     // 4pt
IGSpacing.small      // 8pt
IGSpacing.medium     // 12pt
IGSpacing.large      // 16pt
IGSpacing.xLarge     // 20pt
IGSpacing.xxLarge    // 24pt
IGSpacing.xxxLarge   // 32pt
```

---

### **Sizing - Use IGSize**
```swift
IGSize.avatarSmall          // 30pt
IGSize.avatarMedium         // 40pt
IGSize.avatarLarge          // 56pt
IGSize.storyTrayHeight      // 118pt
IGSize.buttonHeight         // 44pt
IGSize.iconSize             // 24pt
IGSize.iconSizeSmall        // 16pt
```

---

### **Animation - Use IGAnimation**
```swift
IGAnimation.fastIn          // 0.25s - Quick entrances
IGAnimation.fastOut         // 0.2s - Quick exits
IGAnimation.standard        // 0.3s - Standard transitions
IGAnimation.slow            // 0.4s - Slow, deliberate

// Spring animations
.animation(.spring(response: 0.3, dampingFraction: 0.8), value: state)
```

---

### **Corner Radius - Use IGCornerRadius**
```swift
IGCornerRadius.xSmall       // 4pt
IGCornerRadius.small        // 8pt
IGCornerRadius.medium       // 12pt
IGCornerRadius.large        // 16pt
IGCornerRadius.xLarge       // 24pt
IGCornerRadius.xxLarge      // 32pt
IGCornerRadius.avatar       // 1000pt (full circle)
```

---

## 🎭 Stories Viewer Integration

### **Where Stories Viewer Should Live**
```
Project Dolly/
└── Surfaces/
    └── Stories/
        ├── StoriesViewer.swift          # Main viewer
        ├── StoriesProgressBar.swift     # Progress indicators
        ├── StoriesHeader.swift          # Top header (close, more)
        ├── StoriesControls.swift        # Tap/swipe controls
        └── StoriesMediaView.swift       # Photo/Video content
```

### **State Management**

**DO NOT create separate state managers.** Use existing `IGAppState`:

```swift
// In IGAppState.swift (we'll add):
@Published var showStoriesViewer: Bool = false
@Published var selectedStoryUserId: String? = nil
@Published var currentStoryIndex: Int = 0
```

### **Presentation**

Stories viewer should be presented as a **full-screen modal** from the Stories tray:

```swift
// In StoryTrayView.swift (we'll add):
.fullScreenCover(isPresented: $app.showStoriesViewer) {
    StoriesViewer(userId: app.selectedStoryUserId ?? "")
        .environmentObject(app)
}
```

---

## 🚫 What NOT to Touch

**DO NOT modify these files:**
- `RootTabView.swift` - Core navigation
- `IGTabBar.swift` - Tab bar
- `IGAppState.swift` - State management (unless adding Stories-specific state)
- Any files in `DesignSystem/` (request changes instead)
- `HomeFeedScreen.swift`, `ReelsScreen.swift`, etc. (existing surfaces)

---

## ✅ Integration Checklist

Before submitting your Stories viewer code:

### **Design System Compliance**
- [ ] All colors use `IGColor` tokens
- [ ] All typography uses `IGTypography` tokens
- [ ] All spacing uses `IGSpacing` tokens
- [ ] All animations use `IGAnimation` tokens
- [ ] All corner radius uses `IGCornerRadius` tokens
- [ ] No hardcoded values

### **File Organization**
- [ ] All Stories files in `Surfaces/Stories/`
- [ ] Components broken into separate files (not one giant file)
- [ ] Clear file headers with purpose documentation

### **State Management**
- [ ] Uses existing `IGAppState` (no new state managers)
- [ ] State changes follow existing patterns
- [ ] Uses `@EnvironmentObject var app: IGAppState`

### **Code Quality**
- [ ] No force unwraps (`!`) except in safe contexts
- [ ] Proper error handling
- [ ] Comments explain "why", not "what"
- [ ] SwiftUI previews for all components

### **Asset Management**
- [ ] Stories-specific images in `Assets/Stories/`
- [ ] Icons follow existing naming convention
- [ ] No duplicate assets

---

## 🤝 Collaboration Process

1. **Share your Stories branch** with us for review
2. **We'll review** for design system compliance
3. **We'll tokenize** any hardcoded values
4. **We'll refactor** if needed to match architecture
5. **We'll merge** once everything aligns

---

## 📞 Questions?

If you need:
- New design tokens (colors, spacing, etc.)
- New typography styles
- Changes to existing architecture
- Clarification on any patterns

**Contact us before implementing** so we can add them to the design system properly.

---

## 🎯 Goal

Your Stories viewer should feel like a **native part of the app**, not a separate feature bolted on. By following these guidelines, we ensure:
- **Consistency** across all surfaces
- **Maintainability** for future designers
- **Scalability** as the app grows
- **Quality** that matches Instagram standards

Welcome to the team! 🎉

