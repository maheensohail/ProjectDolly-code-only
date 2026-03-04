# Project Dolly - Team Collaboration Guide

**Version:** 2.0  
**Last Updated:** October 23, 2025  
**For:** Meta Design Team

---

## 📋 Table of Contents

1. [Project Overview](#project-overview)
2. [Architecture Explained](#architecture-explained)
3. [Why This Structure Matters](#why-this-structure-matters)
4. [Working with the Codebase](#working-with-the-codebase)
5. [Best Practices](#best-practices)
6. [Common Scenarios](#common-scenarios)
7. [Do's and Don'ts](#dos-and-donts)
8. [Maintaining Code Quality](#maintaining-code-quality)

---

## Project Overview

### What is Project Dolly?

Project Dolly is a **pixel-perfect Instagram replica** built with SwiftUI, designed for designers to:
- Test new feature concepts
- Prototype interactions
- Validate design decisions
- Experiment without production constraints

### Goals

✅ **Easy to understand** - Clear organization, intuitive structure  
✅ **Easy to modify** - Change one thing without breaking others  
✅ **Easy to collaborate** - Multiple people working simultaneously  
✅ **Easy to maintain** - Consistent patterns, no technical debt

---

## Architecture Explained

### 🏗️ Folder Structure

```
Project Dolly/
├── Architecture/          # How the app is structured
├── DesignSystem/         # Visual language & tokens
├── Surfaces/             # Main app screens
├── Components/           # Reusable UI pieces
├── Models/               # Data structures
├── Assets/               # Media files
└── ProjectDollyApp.swift # App entry point
```

---

### 📁 Architecture/

**Purpose:** Controls how the app flows and navigates

**Contains:**
- `Navigation/` - Tab bar, page scrolling, navigation patterns
- `State/` - Global app state (selected tab, scroll positions)
- `Utilities/` - Navigation helpers, scroll readers

**Why it exists:**
Separates "how the app works" from "what the app shows." If you need to change navigation patterns, you work here without touching surfaces or components.

**When to modify:**
- Adding a new tab to the app
- Changing how navigation works
- Updating global app behavior

**Example files:**
- `RootTabView.swift` - Main tab bar container
- `IGAppState.swift` - Global state management

---

### 🎨 DesignSystem/

**Purpose:** Single source of truth for all visual styling

**Contains:**
- `Tokens/` - Colors, spacing, sizing, typography, animation, corner radius
- `Icons/` - Icon loading utilities
- `Styles/` - Button styles, custom modifiers
- `Utilities/` - Helper views (BundleImage)

**Why it exists:**
**Consistency and maintainability.** Instead of using random values like `16pt` or `#3C3C3C` throughout the code, everything references tokens. Change a token once, update everywhere.

**Benefits:**
- ✅ Update app-wide styling in seconds
- ✅ Maintain visual consistency automatically
- ✅ Easy to implement design system changes
- ✅ No hunting for hard-coded values

**When to modify:**
- Updating brand colors
- Changing spacing standards
- Adjusting typography scale
- Adding new design tokens

**Example usage:**
```swift
// ❌ BAD - Hard-coded values
.padding(.horizontal, 16)
.foregroundStyle(Color(hex: "#000000"))
.font(.system(size: 14, weight: .semibold))

// ✅ GOOD - Using tokens
.padding(.horizontal, IGSpacing.large)
.foregroundStyle(IGColor.textPrimary)
.font(IGTypography.body1Bold)
```

**Token Files:**
- `Colors.swift` - All color definitions
- `Spacing.swift` - Padding, margins, gaps
- `Sizing.swift` - Component sizes, heights, widths
- `Typography.swift` - Font styles
- `Animation.swift` - Timing curves, durations
- `CornerRadius.swift` - Border radius values

---

### 📱 Surfaces/

**Purpose:** Main screens that users navigate to

**Contains:**
- `Home/` - Feed screen
- `Reels/` - Vertical video feed
- `Direct/` - Messages screen
- `Explore/` - Discovery grid
- `Profile/` - User profile

**Why it exists:**
Surfaces are the "pages" of the app. They compose components together to create full experiences.

**Key principle:**
Surfaces should be **composition-focused**. They arrange components but don't define complex UI themselves.

**When to modify:**
- Changing layout of a main screen
- Adding new features to a surface
- Reordering content on a page

**Example structure:**
```swift
// HomeFeedScreen.swift
struct HomeFeedScreen: View {
    var body: some View {
        ScrollView {
            StoryTrayView(...)          // Component
            ForEach(posts) { post in
                PostCardView(post: post) // Component
            }
            SuggestedUsersUnit(...)     // Component
        }
    }
}
```

---

### 🧩 Components/

**Purpose:** Reusable UI building blocks

**Contains:**
- `FeedPosts/` - Post cards, video players
- `Ads/` - Sponsored content, CTA buttons
- `IFUs/` - In-feed units (Suggested Users, Reels promo)
- `StoryTray/` - Story scrolling component
- `Sheets/` - Comments, share overlays
- `Shared/` - Cross-component utilities

**Why it exists:**
**Reusability and isolation.** Build once, use everywhere. Change a component, update all instances automatically.

**Key principles:**
1. **Single Responsibility** - Each component does one thing well
2. **Self-Contained** - Components shouldn't depend on siblings
3. **Reusable** - Can be used in multiple surfaces
4. **Well-Named** - Name describes what it is/does

**When to modify:**
- Updating UI of a specific component
- Fixing bugs in component behavior
- Adding new variants to a component

**When to create new:**
- Building a new reusable UI element
- Extracting repeated code into a component
- Creating a new feature element

**Example hierarchy:**
```
PostCardView (complex component)
├── PostHeader (sub-component)
├── MediaContainer (sub-component)
├── AdCTAButton (extracted component)
├── SocialUFI (sub-component)
└── CaptionView (sub-component)
```

---

### 📊 Models/

**Purpose:** Data structures and mock data

**Contains:**
- `User/` - User account model (`IGUser`)
- `Post/` - Post model (`IGPost`, contextual substrings)
- `Comment/` - Comment model (`IGComment`)
- `Share/` - Share contact models
- `IGMock.swift` - Mock data generator

**Why it exists:**
**Separation of data from presentation.** Models define the structure of data; components define how to display it.

**Key principles:**
1. **Immutable** - Use `let` for properties (Swift structs)
2. **Clear** - Property names are self-documenting
3. **Identifiable** - Conform to `Identifiable` for SwiftUI lists
4. **Focused** - Each model represents one concept

**When to modify:**
- Adding new data properties
- Creating new model types
- Updating mock data generation

**Example:**
```swift
struct IGPost: Identifiable {
    let id = UUID()
    let user: IGUser
    let image: String?
    let videoName: String?
    let carouselImages: [String]?
    let caption: String
    let likes: Int
    // ... more properties
}
```

---

### 🖼️ Assets/

**Purpose:** Physical media files used in the app

**Contains:**
- `Icons/` - PDF vector icons
- `Avatars/` - User profile photos
- `Photos/` - Feed post images
- `Videos/` - Feed and reel videos
- `AlbumArt/` - Music album covers
- `Carousels/` - Multi-image post sets
- `Ads/` - Sponsored content media

**Why it exists:**
**Organized media management.** All visual assets in one place, logically grouped.

**Key principles:**
1. **Descriptive Names** - `nike-carousel-1.jpg`, not `img_001.jpg`
2. **Correct Folder** - Put files where they logically belong
3. **Optimized** - Use appropriate formats (PDF for icons, JPG for photos)

**When to modify:**
- Adding new media assets
- Replacing existing assets
- Organizing new asset categories

---

## Why This Structure Matters

### 🤝 For Collaboration

#### Problem: Merge Conflicts
**Without structure:**
```
All code in one file → 3 people editing → constant conflicts
```

**With structure:**
```
Person A: Works on HomeFeedScreen.swift
Person B: Works on PostCardView.swift
Person C: Works on Colors.swift
→ No conflicts, smooth collaboration ✅
```

#### Problem: Breaking Changes
**Without structure:**
```
Change one thing → breaks 10 others → hours debugging
```

**With structure:**
```
Change PostCardView.swift → only affects PostCardView
Change IGColor.primary → updates everywhere automatically ✅
```

#### Problem: Understanding Code
**Without structure:**
```
New team member: "Where do I add X?"
Experienced member: "Uh... let me search..."
```

**With structure:**
```
New team member: "Where do I add a new surface?"
Answer: "Surfaces/ folder" ✅
```

---

### 🚀 For Velocity

#### Faster Feature Development
1. **Clear ownership** - Know exactly which files to modify
2. **Component reuse** - Don't rebuild what exists
3. **Less debugging** - Isolated changes mean isolated bugs
4. **Parallel work** - Multiple features in development simultaneously

#### Faster Onboarding
1. **Self-documenting** - Folder names explain purpose
2. **Predictable** - Similar patterns throughout
3. **Searchable** - Know where to look for anything
4. **Reference-able** - Existing code shows best practices

---

### 🛡️ For Quality

#### Consistency
- Design tokens ensure visual consistency
- Component reuse ensures behavioral consistency
- Patterns ensure code consistency

#### Maintainability
- Change propagates automatically through tokens
- Components update everywhere when modified
- Clear ownership means clear responsibility

#### Scalability
- Add new features without restructuring
- Grow team without coordination overhead
- Expand codebase without complexity explosion

---

## Working with the Codebase

### 🔍 Finding Code

**"Where do I find X?"**

| Looking for... | Check... |
|---------------|----------|
| How navigation works | `Architecture/Navigation/` |
| Color definitions | `DesignSystem/Tokens/Colors.swift` |
| Main feed screen | `Surfaces/Home/HomeFeedScreen.swift` |
| Post card UI | `Components/FeedPosts/PostCardView.swift` |
| User data structure | `Models/User/IGUser.swift` |
| Profile photos | `Assets/Avatars/` |

**"Where does X get used?"**

Use Xcode's **Find Navigator** (⌘⇧F):
```
1. Press ⌘⇧F
2. Search for component/token name
3. See all usages across project
```

---

### ✏️ Making Changes

#### Scenario: Update a Color

**Location:** `DesignSystem/Tokens/Colors.swift`

```swift
// Change this:
static let accentPrimary = Color(hex: "#0095F6")

// To this:
static let accentPrimary = Color(hex: "#FF0000")

// Result: All blue accents → red everywhere automatically ✅
```

**Impact:** App-wide  
**Risk:** Low (change is centralized)

---

#### Scenario: Modify a Component

**Location:** `Components/FeedPosts/PostCardView.swift`

```swift
// Add a new button to the post UFI
HStack {
    likeButton
    commentButton
    shareButton
    sendButton
    bookmarkButton
    newCustomButton  // ← Add here
}
```

**Impact:** Every post in the feed  
**Risk:** Medium (affects all posts, but isolated to one file)

**Testing:** Check Home feed to verify

---

#### Scenario: Add a New Surface

**Steps:**
1. Create `Surfaces/NewScreen/NewScreen.swift`
2. Build the screen using existing components
3. Add navigation in `Architecture/Navigation/RootTabView.swift`
4. Add tab icon in `Assets/Icons/`

**Impact:** Adds new functionality  
**Risk:** Low (new code, doesn't affect existing)

---

#### Scenario: Create a New Component

**Steps:**
1. Identify the category (`FeedPosts`, `Ads`, `Shared`, etc.)
2. Create `Components/[Category]/NewComponent.swift`
3. Use design tokens (no hard-coded values!)
4. Test in isolation first
5. Integrate into surface

**Template:**
```swift
import SwiftUI

struct NewComponent: View {
    // MARK: - Properties
    let data: SomeType
    
    // MARK: - State
    @State private var isPressed = false
    
    // MARK: - Body
    var body: some View {
        VStack(spacing: IGSpacing.medium) {
            // Use design tokens ✅
        }
        .padding(IGSpacing.large)
        .background(IGColor.surface)
        .cornerRadius(IGCornerRadius.medium)
    }
}
```

---

### 🔄 Common Workflows

#### Workflow: Prototyping a New Feature

1. **Understand scope** - Is it a component? A surface? Both?
2. **Check existing** - Can I reuse/modify existing components?
3. **Create branch** - `git checkout -b feature/new-thing`
4. **Build in isolation** - Create component standalone first
5. **Use tokens** - Reference design system, don't hard-code
6. **Test thoroughly** - Check different data states
7. **Integrate** - Add to surface/navigation
8. **Document** - Add comments if complex
9. **Commit** - Clear message: "Add [feature name]"
10. **Pull request** - Let team review

---

#### Workflow: Fixing a Bug

1. **Reproduce** - Verify the bug exists
2. **Locate** - Find the component/file responsible
3. **Understand** - Read surrounding code for context
4. **Fix** - Make minimal, targeted change
5. **Test** - Verify fix works, didn't break anything
6. **Commit** - Clear message: "Fix [specific issue]"

---

#### Workflow: Updating Design Tokens

1. **Identify scope** - Which token needs updating?
2. **Find file** - `DesignSystem/Tokens/[TokenType].swift`
3. **Update value** - Change the token definition
4. **Build project** - Xcode updates all references
5. **Visual check** - Scroll through app surfaces
6. **Commit** - Message: "Update [token name] to [new value]"

---

## Best Practices

### ✅ Code Organization

#### Use Design Tokens Everywhere
```swift
// ❌ DON'T
.padding(16)
.font(.system(size: 14))
.foregroundColor(Color(hex: "#000000"))

// ✅ DO
.padding(IGSpacing.large)
.font(IGTypography.body1)
.foregroundStyle(IGColor.textPrimary)
```

#### Keep Components Focused
```swift
// ❌ DON'T - One massive component doing everything
struct FeedScreen: View {
    var body: some View {
        // 1000 lines of UI code...
    }
}

// ✅ DO - Composed of smaller components
struct FeedScreen: View {
    var body: some View {
        ScrollView {
            StoryTrayView(stories: stories)
            ForEach(posts) { post in
                PostCardView(post: post)
            }
        }
    }
}
```

#### Name Things Clearly
```swift
// ❌ DON'T
struct View1 { }
let data = getData()
var x = 16

// ✅ DO
struct PostHeaderView { }
let userPosts = fetchUserPosts()
let horizontalPadding = IGSpacing.large
```

---

### ✅ Component Design

#### Make Components Reusable
```swift
// ❌ DON'T - Tightly coupled to one use case
struct ProfileButton: View {
    var body: some View {
        Button("Edit Profile") { editProfile() }
    }
}

// ✅ DO - Flexible, reusable
struct IGButton: View {
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(title, action: action)
            .buttonStyle(.igPress)
    }
}
```

#### Accept Data, Not Services
```swift
// ❌ DON'T - Component fetches its own data
struct UserView: View {
    var body: some View {
        let user = UserService.getCurrentUser() // ❌
        Text(user.name)
    }
}

// ✅ DO - Component receives data
struct UserView: View {
    let user: IGUser // ✅
    
    var body: some View {
        Text(user.username)
    }
}
```

---

### ✅ State Management

#### Keep State Local When Possible
```swift
// ❌ DON'T - Global state for local UI
@EnvironmentObject var app: IGAppState
var body: some View {
    Button { app.buttonPressed.toggle() } // ❌
}

// ✅ DO - Local state for local UI
@State private var isPressed = false
var body: some View {
    Button { isPressed.toggle() } // ✅
}
```

#### Use Environment for Shared State
```swift
// ✅ DO - App-wide state (which tab selected, audio muted, etc.)
@EnvironmentObject var app: IGAppState

// Access app-wide state
if app.selectedTab == .home { ... }
app.feedAudioMuted.toggle()
```

---

### ✅ File Organization

#### One Component Per File
```swift
// ❌ DON'T - Multiple unrelated components in one file
// Components.swift
struct PostCard { }
struct StoryTray { }
struct AdBanner { }

// ✅ DO - One component per file
// PostCardView.swift
struct PostCardView { }

// StoryTrayView.swift
struct StoryTrayView { }

// AdBanner.swift
struct AdBanner { }
```

#### Group Related Files
```
// ✅ Good grouping
Components/
  FeedPosts/
    PostCardView.swift
    VideoPlayerView.swift
  Ads/
    AdCTAButton.swift
```

---

### ✅ Documentation

#### Comment Complex Logic
```swift
// ✅ Explain non-obvious code
// Viewport detection: Only play video if 50%+ visible
let visibilityRatio = visibleHeight / videoHeight
let shouldPlay = visibilityRatio > 0.5
```

#### Use MARK for Organization
```swift
struct PostCardView: View {
    // MARK: - Properties
    let post: IGPost
    
    // MARK: - State
    @State private var liked = false
    
    // MARK: - Body
    var body: some View { ... }
    
    // MARK: - Helper Methods
    private func likePost() { ... }
}
```

---

## Common Scenarios

### Scenario 1: "I want to change the app's primary blue color"

**File:** `DesignSystem/Tokens/Colors.swift`

```swift
// Line ~10
static let accentPrimary = Color(hex: "#0095F6")  // Change this value
```

**Impact:** All blue UI elements update  
**Risk:** Low  
**Testing:** Visual sweep of all surfaces

---

### Scenario 2: "I want to add a new button to posts"

**File:** `Components/FeedPosts/PostCardView.swift`

**Find:** The UFI section (~line 213)

```swift
HStack(alignment: .center, spacing: 16) {
    likeButton
    commentButton
    shareButton
    sendButton
    
    Spacer()
    
    bookmarkButton
    // Add your new button here
}
```

**Impact:** All posts in feed  
**Risk:** Medium  
**Testing:** Check Home feed, Reels, Profile

---

### Scenario 3: "I want to prototype a new feed unit"

**Steps:**

1. **Create file:** `Components/IFUs/NewUnit.swift`

```swift
import SwiftUI

struct NewUnit: View {
    let data: [SomeType]
    
    var body: some View {
        VStack(spacing: IGSpacing.medium) {
            // Your UI here
        }
        .padding(.horizontal, IGSpacing.large)
    }
}
```

2. **Add to feed:** `Surfaces/Home/HomeFeedScreen.swift`

```swift
ScrollView {
    StoryTrayView(...)
    
    ForEach(posts.prefix(5)) { post in
        PostCardView(post: post)
    }
    
    NewUnit(data: mockData)  // ← Add here
    
    // ... rest of feed
}
```

**Impact:** Home feed only  
**Risk:** Low  
**Testing:** Check Home feed scrolling

---

### Scenario 4: "I want to test a design system change"

**Recommended workflow:**

1. Create a branch: `git checkout -b experiment/new-spacing`
2. Update token: `DesignSystem/Tokens/Spacing.swift`
3. Build and run (⌘+R)
4. Visually review all surfaces
5. If good → commit, if not → revert

**Impact:** Potentially app-wide  
**Risk:** Medium  
**Testing:** Full app review

---

## Do's and Don'ts

### ✅ DO

#### File Organization
- ✅ **DO** put new components in the correct category folder
- ✅ **DO** create new folders if you're adding a new category
- ✅ **DO** keep related files together

#### Code Quality
- ✅ **DO** use design tokens for all styling
- ✅ **DO** name variables descriptively
- ✅ **DO** add comments for complex logic
- ✅ **DO** keep components focused and small

#### Collaboration
- ✅ **DO** create feature branches
- ✅ **DO** write clear commit messages
- ✅ **DO** test your changes thoroughly
- ✅ **DO** ask questions if unsure

#### Assets
- ✅ **DO** use descriptive filenames
- ✅ **DO** optimize images before adding
- ✅ **DO** put assets in correct subfolders

---

### ❌ DON'T

#### File Organization
- ❌ **DON'T** put files in the root `Project Dolly/` folder
- ❌ **DON'T** create random folder structures
- ❌ **DON'T** mix different concerns in one file

#### Code Quality
- ❌ **DON'T** hard-code values (use tokens!)
- ❌ **DON'T** create 1000+ line files
- ❌ **DON'T** copy-paste code (create components)
- ❌ **DON'T** use vague names (`var x`, `View1`)

#### Collaboration
- ❌ **DON'T** commit directly to main
- ❌ **DON'T** commit broken code
- ❌ **DON'T** make massive changes without discussion
- ❌ **DON'T** skip testing

#### Assets
- ❌ **DON'T** use generic names (`image1.jpg`)
- ❌ **DON'T** add huge unoptimized files
- ❌ **DON'T** mix asset types in wrong folders

---

## Maintaining Code Quality

### 🔍 Code Review Checklist

When reviewing code (yours or others):

#### Structure
- [ ] Files in correct folders?
- [ ] One component per file?
- [ ] Clear, descriptive names?

#### Design System
- [ ] Using tokens, not hard-coded values?
- [ ] Following existing patterns?
- [ ] Consistent with app style?

#### Functionality
- [ ] Does it work as intended?
- [ ] Handles edge cases?
- [ ] No console errors/warnings?

#### Testing
- [ ] Tested on simulator?
- [ ] Checked multiple surfaces?
- [ ] Verified no regressions?

#### Documentation
- [ ] Complex logic commented?
- [ ] MARK sections used?
- [ ] Clear commit message?

---

### 🛠️ Refactoring Guidelines

**When to refactor:**
- Component exceeds 300 lines
- Code is duplicated 3+ times
- File has unclear responsibility
- Hard to understand/modify

**How to refactor:**
1. **Understand** - Read code thoroughly
2. **Plan** - Decide what to extract/reorganize
3. **Test first** - Ensure current code works
4. **Make changes** - Extract, rename, reorganize
5. **Test after** - Verify functionality unchanged
6. **Commit** - Clear message about refactoring

**Refactoring patterns:**

#### Extract Component
```swift
// Before: 500 line file
struct FeedScreen: View {
    var body: some View {
        // 500 lines...
    }
}

// After: Multiple focused files
struct FeedScreen: View {
    var body: some View {
        ScrollView {
            StoryTrayView()      // Extracted
            PostListView()       // Extracted
            SuggestedUsersUnit() // Extracted
        }
    }
}
```

#### Extract Token
```swift
// Before: Hard-coded values
.padding(16)
.padding(16)
.padding(16)

// After: Centralized token
// In Spacing.swift:
static let large: CGFloat = 16

// In usage:
.padding(IGSpacing.large)
```

---

### 📊 Metrics for Success

#### Good Signs ✅
- Most files < 300 lines
- No hard-coded styling values
- Clear component boundaries
- Easy to find anything
- Fast to add features
- Rare merge conflicts

#### Warning Signs ⚠️
- Files exceeding 500 lines
- Hard-coded values appearing
- Unclear file purposes
- Difficulty finding code
- Frequent breaking changes
- Constant merge conflicts

---

## Quick Reference

### File Location Cheat Sheet

| I need to... | Go to... |
|-------------|---------|
| Change app navigation | `Architecture/Navigation/` |
| Update a color | `DesignSystem/Tokens/Colors.swift` |
| Change spacing standard | `DesignSystem/Tokens/Spacing.swift` |
| Modify home feed | `Surfaces/Home/HomeFeedScreen.swift` |
| Update post card UI | `Components/FeedPosts/PostCardView.swift` |
| Add new icon | `Assets/Icons/` |
| Create new component | `Components/[Category]/` |
| Update data model | `Models/[Type]/` |
| Add design token | `DesignSystem/Tokens/` |

---

### Design Token Quick Reference

```swift
// Colors
IGColor.textPrimary          // Black (dark mode: white)
IGColor.textSecondary        // Gray
IGColor.accentPrimary        // Instagram blue
IGColor.like                 // Red
IGColor.surface              // White (dark mode: dark gray)

// Spacing
IGSpacing.xxSmall            // 2pt
IGSpacing.xSmall             // 4pt
IGSpacing.small              // 8pt
IGSpacing.medium             // 12pt
IGSpacing.large              // 16pt
IGSpacing.xLarge             // 24pt
IGSpacing.xxLarge            // 32pt

// Sizing
IGSize.avatar                // 32pt
IGSize.iconSmall             // 16pt
IGSize.iconMedium            // 20pt
IGSize.iconLarge             // 24pt

// Typography
IGTypography.display         // 28pt bold
IGTypography.heading1        // 20pt bold
IGTypography.body1Bold       // 14pt semibold
IGTypography.body1           // 14pt regular
IGTypography.caption         // 12pt regular

// Corner Radius
IGCornerRadius.small         // 8pt
IGCornerRadius.medium        // 12pt
IGCornerRadius.large         // 16pt

// Animation
IGAnimation.fastIn           // 0.25s
IGAnimation.fastOut          // 0.2s
```

---

## Getting Help

### Questions?

**"Where should X go?"** → Check this guide's folder explanations

**"How do I do Y?"** → Check Common Scenarios section

**"Why does Z work this way?"** → Check Architecture Explained

**"Is this the right approach?"** → Check Best Practices

### Still Stuck?

1. Search this document (⌘+F)
2. Check existing similar code
3. Ask a team member
4. Document what you learn!

---

## Conclusion

This structure exists to make **your life easier**. It's designed for:
- **Speed** - Find and modify code quickly
- **Safety** - Change one thing without breaking others
- **Collaboration** - Work together without conflicts
- **Quality** - Maintain consistency and standards

**Remember:**
- Use design tokens
- Keep components focused
- Organize files logically
- Test your changes
- Ask questions

**Most importantly:** This is a living system. If you find ways to improve it, speak up! We're all building this together.

---

**Happy prototyping! 🚀**

---

*Last updated: October 23, 2025*  
*Questions or suggestions? Reach out to the team.*

