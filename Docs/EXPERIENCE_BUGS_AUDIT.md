# Experience Bugs Audit - Project Dolly

**Date:** October 22, 2025  
**Auditor:** AI Code Review System  
**Scope:** Full codebase UX review

---

## Executive Summary

This audit identifies **23 experience bugs** across 5 main categories:
- 🔴 **Critical:** 5 issues (user-facing crashes or major UX breaks)
- 🟡 **High Priority:** 8 issues (noticeable UX problems)
- 🟢 **Medium Priority:** 7 issues (polish & consistency)
- 🔵 **Low Priority:** 3 issues (nice-to-haves)

---

## 🔴 Critical Issues (5)

### BUG-001: Reels Screen - Duplicate onAppear Calls
**File:** `ReelsScreen.swift` (lines 131, 210)  
**Severity:** 🔴 Critical  
**Impact:** Video lifecycle confusion, potential memory leaks

**Description:**
`viewModel.onAppear()` is called twice:
1. Line 131: Inside the ZStack's onAppear
2. Line 210: Inside the GeometryReader's onAppear

This causes the autoplay state to be set twice and could lead to race conditions.

**Fix:**
```swift
// Remove duplicate at line 131
.onAppear {
    // Remove: viewModel.onAppear()
    
    // Keep only the animation timer
    Timer.scheduledTimer(withTimeInterval: 0.033, repeats: true) { _ in
        animationTime += 0.033
    }
}
// Keep the one at line 210
```

---

### BUG-002: ExploreScreen - Video Looping in Grid Tiles
**File:** `ExploreScreen.swift` (VideoThumbnail component)  
**Severity:** 🔴 Critical  
**Impact:** Battery drain, performance issues, not Instagram behavior

**Description:**
Videos in the Explore grid are auto-playing and looping. Instagram's actual behavior:
- Shows static thumbnail only
- No video playback in grid
- Video plays only after tapping into full-screen view

Current implementation creates AVPlayer instances for every visible video tile, causing:
- Excessive battery usage
- Memory pressure
- Poor scrolling performance

**Fix:**
Remove all video playback logic from `VideoThumbnail`. Keep only thumbnail generation:
```swift
struct VideoThumbnail: View {
    // Remove: @State private var player: AVPlayer?
    // Remove: @State private var timeObserver: Any?
    // Remove: @State private var videoReady = false
    // Remove: setupVideoLoop()
    // Remove: cleanup()
    // Remove: VideoLoopLayer
    
    // Keep only: thumbnail generation and display
}
```

---

### BUG-003: HomeFeedScreen - Missing Video Thumbnail Generation
**File:** `PostCardView.swift` (FeedVideoView)  
**Severity:** 🔴 Critical  
**Impact:** Black screen/loading spinner until video loads

**Description:**
Feed videos (RIFU) don't generate thumbnails before video loads, causing:
- Black screen or grey placeholder while video buffers
- Poor perceived performance
- Jarring transition when video appears

**Current Code (line 639-643):**
```swift
} else {
    // Fallback while thumbnail loads
    Color.black.opacity(0.1)
}
```

**Fix:**
The thumbnail generation exists but sometimes fails silently. Add better error handling and always show a thumbnail.

---

### BUG-004: Reels Screen - Audio Session Conflicts
**File:** `ReelsScreen.swift` (line 841)  
**Severity:** 🔴 Critical  
**Impact:** Audio doesn't play or conflicts with system audio

**Description:**
Audio session is configured as `.ambient` which allows mixing but doesn't request audio focus:
```swift
try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
```

Instagram's actual behavior:
- Takes exclusive audio focus
- Pauses other apps' audio
- Uses `.playback` category, not `.ambient`

**Fix:**
```swift
try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default, options: [])
try AVAudioSession.sharedInstance().setActive(true)
```

---

### BUG-005: PostCardView - Video Viewport Detection Timing
**File:** `PostCardView.swift` (FeedVideoView, lines 673-694)  
**Severity:** 🔴 Critical  
**Impact:** Videos don't pause when scrolled out of view

**Description:**
The viewport detection uses a 50% threshold but doesn't account for:
- Fast scrolling (videos keep playing after leaving viewport)
- Tab switching (videos continue playing on inactive tabs)
- App backgrounding

**Fix:**
Add additional lifecycle checks:
```swift
.onChange(of: app.selectedTab) { _, newTab in
    if newTab != .home {
        isInViewport = false
        viewModel.stop()
    }
}
.onReceive(NotificationCenter.default.publisher(for: UIApplication.willResignActiveNotification)) { _ in
    viewModel.stop()
}
```

---

## 🟡 High Priority Issues (8)

### BUG-006: HomeFeedScreen - Header Flicker During Fast Scroll
**File:** `HomeFeedScreen.swift` (lines 89-127)  
**Severity:** 🟡 High  
**Impact:** Visual stutter during scroll

**Description:**
Header offset updates are throttled to every 5pts, but this causes visible stepping during fast scrolls:
```swift
let roundedValue = round(value / 5) * 5
```

**Fix:**
Reduce throttling to 2-3pts for smoother animation, or use a better throttling mechanism like time-based instead of distance-based.

---

### BUG-007: ReelsScreen - Video Scrubber UX Issues
**File:** `ReelsScreen.swift` (lines 743-791)  
**Severity:** 🟡 High  
**Impact:** Poor interaction UX

**Issues:**
1. Scrubber grows from 2pt to 9pt when dragging (line 773-779) - too drastic
2. No haptic feedback when scrubbing
3. Touch area is only 20pt tall (line 754) - should be 44pt per iOS guidelines
4. Progress bar starts from bottom (unusual), should be centered

**Fix:**
```swift
// Increase touch target
.frame(height: 44)  // Line 754

// Smoother height transition
.frame(height: isDragging ? 4 : 2)  // Lines 773, 779

// Add haptic feedback
.onChanged { value in
    isDragging = true
    UIImpactFeedbackGenerator(style: .light).impactOccurred()
    // ... existing code
}
```

---

### BUG-008: All Screens - Inconsistent Header Height Calculations
**Files:** Multiple  
**Severity:** 🟡 High  
**Impact:** Layout shifts, inconsistent spacing

**Locations:**
- `HomeFeedScreen.swift`: Uses 104pt header (line 32)
- `DirectScreen.swift`: Uses 98pt padding + 104pt header (lines 68, 240)
- `ProfileScreen.swift`: Uses 100pt padding + 104pt header (lines 29, 314)
- `ReelsScreen.swift`: Calculates dynamic height with safe areas (lines 31-39)

**Issue:**
Different screens use different header heights and padding calculations, causing:
- Inconsistent content positioning
- Layout jumps when switching tabs
- Confusion about the "correct" value

**Fix:**
Create a centralized header height constant:
```swift
// In DesignSystem.swift
enum IGSize {
    static let navigationBarHeight: CGFloat = 104
    static let contentTopPadding: CGFloat = 104  // Consistent across all screens
}
```

---

### BUG-009: StoryTrayView - Missing Horizontal Bounce
**File:** `StoryTrayView.swift` (line 12)  
**Severity:** 🟡 High  
**Impact:** Non-native scrolling feel

**Description:**
Story tray uses default `ScrollView(.horizontal)` without `.bounces` configuration. Instagram's story tray has:
- Bounce at start and end
- Momentum scrolling
- Spring animation when released

**Fix:**
SwiftUI's ScrollView has this by default, but ensure it's not disabled. Consider adding paging if needed.

---

### BUG-010: PostCardView - Caption Expansion Logic Inconsistent
**File:** `PostCardView.swift` (lines 320-383)  
**Severity:** 🟡 High  
**Impact:** Inconsistent caption truncation

**Issue:**
Caption expansion uses character count heuristic (>50 chars) instead of actual line rendering:
```swift
let needsExpansion = (post.user.username.count + post.caption.count) > 50
```

Problems:
- Username length affects caption truncation (shouldn't)
- 50 chars is arbitrary (depends on font, width, emojis)
- No actual line counting

**Fix:**
Use SwiftUI's `.lineLimit(2)` with `truncationMode` and a proper "more" button that checks if text was actually truncated.

---

### BUG-011: ReelsScreen - Missing Pull-to-Refresh
**File:** `ReelsScreen.swift`  
**Severity:** 🟡 High  
**Impact:** No way to refresh content

**Description:**
Instagram's Reels screen supports pull-to-refresh when at the top position. Current implementation has no refresh mechanism.

**Fix:**
Add `.refreshable` modifier to ScrollView:
```swift
ScrollView(.vertical, showsIndicators: false) {
    // ... existing content
}
.refreshable {
    await viewModel.loadNewReels()
}
```

---

### BUG-012: DirectScreen - Thread List Not Sorted by Recency
**File:** `DirectScreen.swift` (lines 15-22)  
**Severity:** 🟡 High  
**Impact:** Unrealistic message ordering

**Description:**
While there's a `sortedUsers` computed property that attempts to sort by recency, the `getRecencyMinutes` function uses a hash-based lookup that returns static values. Real Instagram dynamically updates based on actual message timestamps.

**Fix:**
Either:
1. Add proper timestamp tracking to IGMock data
2. Or document that this is mock data and will be dynamic in production

---

### BUG-013: InFeedUnits - Card Dismiss Animation Janky
**File:** `InFeedUnits.swift` (SuggestedUserCard, lines 185-194)  
**Severity:** 🟡 High  
**Impact:** Choppy dismiss animation

**Description:**
The dismiss animation uses two separate animations with delays:
1. Fade out (300ms)
2. Slide out (300ms after delay)

This causes a pause between animations and feels janky.

**Fix:**
```swift
Button {
    withAnimation(.spring(response: 0.4, dampingFraction: 0.8)) {
        isDismissing = true
        onDismiss()
    }
} label: {
    // ... icon
}
```

Remove the opacity-based fade and use a combined spring animation.

---

## 🟢 Medium Priority Issues (7)

### BUG-014: HomeFeedScreen - Pagination Loading Indicator Always Visible
**File:** `HomeFeedScreen.swift` (lines 72-79)  
**Severity:** 🟢 Medium  
**Impact:** Visual clutter

**Description:**
The loading indicator is shown whenever `hasMorePosts` is true, even when not actively loading:
```swift
if hasMorePosts {
    ProgressView()
}
```

**Fix:**
```swift
if hasMorePosts && isLoadingMore {
    ProgressView()
} else if !hasMorePosts {
    Text("You're all caught up")
        .foregroundStyle(IGColor.textSecondary)
}
```

---

### BUG-015: PostCardView - Ad CTA Dwell Timer Not Cancelled Properly
**File:** `PostCardView.swift` (AdCTAButton, lines 1009-1028)  
**Severity:** 🟢 Medium  
**Impact:** Unwanted dwell highlights

**Description:**
The dwell timer continues running even after the CTA leaves the viewport. The cleanup logic keeps `isDwelled` state:
```swift
if !isInViewport {
    isDwelled = false  // Only resets when fully gone
}
```

**Fix:**
Reset `isDwelled` immediately when leaving viewport:
```swift
if !shouldBeVisible && isInViewport {
    isInViewport = false
    isDwelled = false  // Reset immediately
    cancelDwellTimer()
}
```

---

### BUG-016: ReelsScreen - Marquee Text Animation Never Stops
**File:** `ReelsScreen.swift` (MarqueeText, lines 1293-1300)  
**Severity:** 🟢 Medium  
**Impact:** Battery drain from continuous animation

**Description:**
The marquee text uses `.repeatForever()` which continues animating even when:
- Reel is not active
- User switched tabs
- App is backgrounded

**Fix:**
```swift
@State private var shouldAnimate: Bool = false

// In body
.onAppear { shouldAnimate = true }
.onDisappear { shouldAnimate = false }

// In animation
withAnimation(
    shouldAnimate ?
    Animation.linear(duration: Double(textWidth) / 30)
        .repeatForever(autoreverses: false)
    : .default
) {
    offset = shouldAnimate ? -(textWidth + 20) : 0
}
```

---

### BUG-017: ExploreScreen - Search Bar Not Functional
**File:** `ExploreScreen.swift` (line 17-20)  
**Severity:** 🟢 Medium  
**Impact:** Non-functional UI element

**Description:**
Search bar is rendered but has no TextField, no search functionality:
```swift
// Search bar
searchBar()  // Just a visual mock
```

**Fix:**
Either:
1. Implement actual search functionality
2. Or add a comment that this is intentionally non-functional in the sandbox

---

### BUG-018: ProfileScreen - Grid Items Don't Show Video Thumbnails
**File:** `ProfileScreen.swift` (lines 203-213)  
**Severity:** 🟢 Medium  
**Impact:** Videos show as black squares

**Description:**
When a post has a `videoName`, it just shows a grey/black box instead of generating a thumbnail from the video:
```swift
} else if let videoName = post.videoName {
    ZStack {
        Color(hex: "262626")  // Just grey, no thumbnail
    }
}
```

**Fix:**
Generate thumbnails like in other video components:
```swift
else if let videoName = post.videoName {
    VideoThumbnailView(videoName: videoName)
        .frame(width: geo.size.width, height: geo.size.height)
}
```

---

### BUG-019: StoryTrayView - Missing Padding Consistency
**File:** `StoryTrayView.swift` (line 34)  
**Severity:** 🟢 Medium  
**Impact:** Slight visual misalignment

**Description:**
Story tray uses 9pt horizontal padding while other screens use 16pt:
```swift
.padding(.horizontal, 9)
```

This creates inconsistent alignment with post content below it.

**Fix:**
```swift
.padding(.horizontal, 16)
// Adjust spacing between items if needed to maintain peek
```

---

### BUG-020: DirectScreen - Notes Pog Bubble Positioning Fragile
**File:** `DirectScreen.swift` (NotesPog, line 431)  
**Severity:** 🟢 Medium  
**Impact:** Bubble might clip or misalign on different screen sizes

**Description:**
Thought bubble uses hard-coded offset:
```swift
.offset(y: -78)
```

This works for current design but is fragile if pog size changes or on different device sizes.

**Fix:**
Use GeometryReader for dynamic positioning or make it a percentage-based offset.

---

## 🔵 Low Priority Issues (3)

### BUG-021: PostCardView - Double Tap Like Has No Visual Feedback
**File:** `PostCardView.swift` (lines 160-169)  
**Severity:** 🔵 Low  
**Impact:** Missing delight moment

**Description:**
Double-tap like shows a heart animation, but if you double-tap when already liked, nothing happens. Instagram shows the animation anyway as confirmation.

**Fix:**
```swift
.onTapGesture(count: 2) {
    liked = true  // Set regardless of current state
    // Show animation every time
    withAnimation(.spring(response: IGAnimation.springResponse, dampingFraction: IGAnimation.springDamping)) {
        showLikeAnimation = true
    }
}
```

---

### BUG-022: ReelsScreen - No Visual Feedback on Tab Switch
**File:** `ReelsScreen.swift` (lines 161-181)  
**Severity:** 🔵 Low  
**Impact:** Tab selection feels unresponsive

**Description:**
When switching between "Reels" and "Friends" tabs, there's no visual indication that the tap was registered (no scale/opacity change).

**Fix:**
Add `.scaleEffect` on press:
```swift
@State private var reelsTabPressed = false

Button(action: { ... }) {
    Text("Reels")
        // ... existing styling
        .scaleEffect(reelsTabPressed ? 0.95 : 1.0)
}
.simultaneousGesture(
    DragGesture(minimumDistance: 0)
        .onChanged { _ in reelsTabPressed = true }
        .onEnded { _ in reelsTabPressed = false }
)
```

---

### BUG-023: IGTabBar - Missing Reselect Animation
**File:** `IGTabBar.swift` (lines 37-40)  
**Severity:** 🔵 Low  
**Impact:** Reselect feels laggy

**Description:**
When reselecting the current tab (to scroll to top), there's no button animation or haptic feedback to confirm the action was registered.

**Fix:**
```swift
Button {
    if selected == tab {
        // Add haptic feedback
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
        
        // Add scale animation
        withAnimation(.spring(response: 0.3)) {
            // trigger reselect
        }
    }
    selected = tab
}
```

---

## Summary by Category

### 🎥 Video Playback Issues (6)
- BUG-002: Explore videos auto-playing (Critical)
- BUG-003: Feed video thumbnails missing (Critical)
- BUG-004: Audio session conflicts (Critical)
- BUG-005: Viewport detection incomplete (Critical)
- BUG-016: Marquee animation never stops (Medium)
- BUG-018: Profile grid video thumbnails (Medium)

### 🎨 Animation & Interaction (6)
- BUG-007: Scrubber UX issues (High)
- BUG-013: Card dismiss janky (High)
- BUG-015: Ad CTA dwell timer (Medium)
- BUG-021: Double tap feedback (Low)
- BUG-022: Tab switch feedback (Low)
- BUG-023: Reselect animation (Low)

### 📐 Layout & Positioning (5)
- BUG-001: Duplicate onAppear (Critical)
- BUG-006: Header flicker (High)
- BUG-008: Inconsistent header heights (High)
- BUG-019: Story tray padding (Medium)
- BUG-020: Notes bubble positioning (Medium)

### 🔄 Content Loading (4)
- BUG-011: No pull-to-refresh (High)
- BUG-012: Thread sorting (High)
- BUG-014: Loading indicator always visible (Medium)
- BUG-017: Search not functional (Medium)

### 📝 Text & Content (2)
- BUG-009: Story tray bounce (High)
- BUG-010: Caption expansion logic (High)

---

## Recommended Fix Priority

### Sprint 1 (Critical - Fix Immediately)
1. **BUG-002** - Remove Explore video auto-play (biggest perf impact)
2. **BUG-004** - Fix audio session category
3. **BUG-001** - Remove duplicate onAppear
4. **BUG-005** - Improve viewport detection
5. **BUG-003** - Fix video thumbnails

### Sprint 2 (High - Fix Next)
6. **BUG-008** - Centralize header heights
7. **BUG-010** - Fix caption truncation
8. **BUG-007** - Improve scrubber UX
9. **BUG-011** - Add pull-to-refresh
10. **BUG-006** - Smooth header scroll

### Sprint 3 (Medium - Polish)
11. **BUG-013** - Fix card dismiss
12. **BUG-014** - Conditional loading indicator
13. **BUG-015** - Fix dwell timer
14. **BUG-016** - Stop marquee on inactive
15. **BUG-018** - Profile video thumbnails

### Backlog (Low - Nice to Have)
16-23. All Low priority items

---

## Testing Recommendations

### Performance Testing
- [ ] Profile app with Instruments (CPU, Memory, Energy)
- [ ] Test on older devices (iPhone SE 3rd gen or older)
- [ ] Test with 20+ reels loaded
- [ ] Monitor battery drain during 5min session

### Interaction Testing
- [ ] Test all tap targets (should be 44x44pt minimum)
- [ ] Test with VoiceOver enabled
- [ ] Test with Reduce Motion enabled
- [ ] Test on iPad (layout might break)

### Edge Cases
- [ ] Test with no internet (mock data should work)
- [ ] Test with airplane mode while videos playing
- [ ] Test rapid tab switching
- [ ] Test with low battery mode

---

## Notes

- Most issues are polish-level, not blockers
- Video playback needs the most attention (6 critical issues)
- Overall architecture is solid, just needs refinement
- No crashes detected in current implementation
- All issues have clear fixes documented

**Audit Complete** ✅

