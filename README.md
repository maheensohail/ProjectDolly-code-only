# Project Dolly 🎬

An Instagram iOS sandbox built with SwiftUI — a high-fidelity prototype for testing features and design iterations.

## 📱 Overview

Project Dolly is a production-quality Instagram clone built from the ground up with SwiftUI, designed to serve as a sandbox environment for rapid prototyping and feature testing. It replicates Instagram's design system, interactions, and animations with pixel-perfect accuracy.

### Key Features

- **5 Core Surfaces**: Home Feed, Explore, Reels, Direct, Profile
- **Stories System**: Full stories experience with viewer, camera, and tray
- **Notifications Feed**: Complete notification system with multiple types
- **Real Interactions**: Like, comment, share, save, follow/unfollow
- **In-Feed Units (IFUs)**: Suggested users and reels units
- **Sponsored Content**: Ad carousel support with CTAs
- **Design System**: Complete token system for colors, typography, spacing
- **Dark Mode**: Full light/dark mode support throughout

## 🏗️ Architecture

```
Project Dolly/
├── Architecture/          # Navigation & state management
│   ├── Navigation/       # Tab bar, routing, modifiers
│   └── State/           # Global app state (IGAppState)
├── Components/           # Reusable UI components
│   ├── FeedPosts/       # Post cards, video players
│   ├── IFUs/            # In-Feed Units
│   ├── Notifications/   # Notification cells & components
│   ├── StoryTray/       # Stories tray & pogs
│   └── Sheets/          # Bottom sheets (comments, share, UAS)
├── DesignSystem/        # Design tokens & utilities
│   ├── Tokens/          # Colors, typography, spacing, sizing
│   ├── Icons/           # Icon system
│   └── Styles/          # Button styles, modifiers
├── Models/              # Data models
│   ├── User/           # IGUser model
│   ├── Post/           # IGPost model
│   ├── Notifications/  # Notification models
│   └── IGMock.swift    # Mock data generator
├── Surfaces/            # Top-level screens
│   ├── Home/           # Home feed
│   ├── Explore/        # Explore grid
│   ├── Reels/          # Reels viewer
│   ├── Direct/         # Messages
│   ├── Profile/        # User profile
│   ├── Stories/        # Stories viewer
│   ├── Camera/         # Camera experiences
│   └── Push-views/     # Notifications, etc.
└── Assets/              # Images, videos, icons
```

## 🎨 Design System

### Color Tokens (`IGColor`)

**Surfaces:**
- `background` - Primary background (white/black)
- `surface` - Default surface color
- `surfaceElevated` - Elevated surfaces (sheets, cards)
- `surfaceEmphasized` - Emphasized backgrounds
- `surfaceSecondary` - Secondary surfaces

**Text:**
- `textPrimary` - Primary text (black/near-white)
- `textSecondary` - Secondary text (gray)
- `textTertiary` - Tertiary text (light gray)
- `textInverse` - Inverse text (always white)

**Lines:**
- `lineDivider` - Divider lines
- `lineOutline` - Outline borders
- `borderSecondary` - Secondary borders
- `photoBorder` - Photo/thumbnail borders

**Interactive:**
- `highlight` - Highlight state
- `pressed` - Pressed state
- `buttonPrimary` - Primary buttons (#4A5DF9)
- `buttonSecondary` - Secondary buttons
- `linkColor` - Links and actions

**Status Colors:**
- `statusAlert` - Errors/alerts (red)
- `statusPositive` - Success (green)
- `statusWarning` - Warnings (yellow)
- `statusInfo` - Info states (purple)
- `statusNeutral` - Neutral (blue)

**Special:**
- `like` - Like red (#ED4956)
- `accentPrimary` - IG blue (#5465FE)
- `badgeBlue` - Unread badges
- `temporaryBackground` - Unread notification highlight
- `maheens_ai_sprint_duplicate_1653525855835322Ring()` - Story ring gradient

### Typography Tokens (`IGTypography`)

- `display` - 28pt Bold - Large titles, onboarding
- `heading1` - 20pt Bold - Screen titles, headers
- `heading2` - 17pt Semibold - Subsection headers
- `labelBold` - 16pt Semibold - Section headers, emphasized labels
- `label` - 16pt Regular - Button labels
- `body1Bold` - 14pt Semibold - Usernames, emphasized text
- `body1` - 14pt Regular - Captions, body text
- `body2Bold` - 12pt Semibold - Metadata, counters
- `body2` - 12pt Regular - Timestamps, secondary info

### Spacing Tokens (`IGSpacing`)

- `xxsmall` - 4pt - Minimal spacing
- `xsmall` - 8pt - Small spacing
- `small` - 12pt - Standard small
- `medium` - 16pt - **Instagram standard horizontal padding**
- `large` - 24pt - Large spacing
- `xlarge` - 32pt - Extra large spacing
- `touchTarget` - 44pt - iOS touch target size

### Corner Radius (`IGCornerRadius`)

- `xSmall` - 4pt - Tight rounding
- `small` - 8pt - **Thumbnail standard** (36×49pt)
- `medium` - 12pt - Cards, containers
- `large` - 16pt - Larger cards
- `avatar` - 1000pt - Circular (avatars)

### Sizing (`IGSize`)

- `iconSmall` - 16pt
- `iconMedium` - 20pt
- `iconLarge` - 24pt
- `headerHeight` - 104pt (44pt nav + 60pt safe area)
- `contentTopPadding` - 104pt

## 📐 Layout Guidelines

### Feed Posts
- **Horizontal padding**: 16pt (`IGSpacing.medium`)
- **Post header**: 16pt top, 12pt bottom padding
- **Social UFI**: 52pt height, 16pt horizontal padding
- **Caption**: 16pt horizontal padding, 8pt vertical
- **Timestamp**: 16pt horizontal padding, 16pt bottom

### Stories
- **Pog size**: 78pt (avatar)
- **Ring size**: 92pt (gradient ring)
- **Tray padding**: 9pt horizontal, 8pt top, 0pt bottom
- **Username spacing**: 6pt below pog

### Notification Cells
- **Two-line cells**: 4pt vertical padding (simple notifications)
- **Complex cells**: 8pt vertical padding (comments, bottom addons)
- **Horizontal padding**: 16pt
- **Profile photo**: 44pt with optional 52pt story ring
- **Thumbnails**: 36×49pt with 8pt corner radius

## 🚀 Getting Started

### Requirements
- Xcode 15.0+
- iOS 17.0+
- Swift 5.9+

### Building
1. Clone the repository
2. **Open `Project Dolly.xcodeproj`** at the root
3. Select your target device/simulator
4. Build and run (⌘R)

### Project Structure

All source code is in `Project Dolly/`:
- **Architecture**: Core navigation and state
- **Components**: Reusable UI building blocks
- **DesignSystem**: Tokens, styles, utilities
- **Models**: Data structures and mock data
- **Surfaces**: Main screens and flows
- **Assets**: Images, videos, icons

## 🎯 Design Principles

1. **Token-First**: All styling uses design system tokens
2. **Component-Based**: Modular, reusable components
3. **Performance**: Lazy loading, pagination, optimized scrolling
4. **Fidelity**: Pixel-perfect match to Instagram's design
5. **Maintainability**: Clean architecture, clear naming, documented code

## 📚 Documentation

- **[ARCHITECTURE.md](Docs/ARCHITECTURE.md)** - Technical deep-dive and patterns
- **[CONTRIBUTING.md](Docs/CONTRIBUTING.md)** - Contribution guidelines
- **[PROJECT_STATUS.md](Docs/PROJECT_STATUS.md)** - Current status and roadmap
- **[Assets/README.md](Project Dolly/Assets/README.md)** - Asset organization guide

## 📦 Assets

Assets are organized by type:
- **Avatars**: User profile photos (@1x, @2x, @3x)
- **Photos**: Feed post images
- **Videos**: Reels and video posts
- **Icons**: UI icons and symbols
- **Stories**: Story content media
- **Profile photos**: Notification avatars
- **Thumbnail photos**: Post/story thumbnails
- **Album Art**: Music integration assets

## 🔧 Key Components

### IGAppState
Global observable state managing:
- Tab selection
- Sheet presentations
- Stories viewer state
- Camera states
- Notifications

### PostCardView
Main feed post component supporting:
- Photos, videos, carousels
- Like, comment, share, save
- Caption expansion
- Comment previews
- Sponsored posts with CTAs

### StoriesViewer
Full-screen stories experience:
- Tap to advance/go back
- Pull down to dismiss
- Progress indicators
- Story ring animations

### NotificationRowView
Dynamic notification cells with:
- Profile photos with badges
- Face piles for aggregated likes
- Inline action bars
- Follow/confirm buttons
- Thumbnail previews

## 📝 Code Style

- **Naming**: Clear, descriptive names (e.g., `IGSpacing.medium`)
- **Organization**: Grouped by MARK comments
- **Comments**: Document complex logic, not obvious code
- **Formatting**: Consistent indentation, spacing

## 🤝 Contributing

This is a sandbox prototype for feature testing and design iteration. When adding new features:

1. Use existing design tokens
2. Follow established patterns
3. Maintain component modularity
4. Document new patterns
5. Test on multiple screen sizes

## 📄 License

This is a prototype project for educational and testing purposes.

---

**Built with ❤️ using SwiftUI**

*Last updated: March 2026*
