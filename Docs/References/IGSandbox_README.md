# Instagram Sandbox (SwiftUI) – README

This repository (single-file aggregate provided for Cursor) is a **SwiftUI sandbox** that mirrors Instagram’s core IA and interaction patterns so designers and PMs can rapidly prototype, test polish, and validate feature ideas.

> Current IA: **Home · Reels · Direct · Explore · Profile**  
> Create lives on **Home (top-left)**; the wordmark is **centered**.  
> Tabs are **swipeable** (page-style `TabView`) with a **custom tab bar**.

---

## Quick Start (Cursor or Xcode)

1. **Create a new SwiftUI iOS App** project (iOS 17+ recommended).  
2. **Add `IGSandbox_All.swift`** to the project root.  
3. Build & run (⌘R). You should see:
   - Home feed with Stories tray, posts, pull-to-refresh, centered wordmark, and **Create** on the top-left.
   - Reels vertical pager (placeholder).
   - Direct list (mocked threads).
   - Explore grid (mock tiles).
   - Custom tab bar with **horizontal swipe** between tabs.

If you prefer a multi-file structure, split the aggregate into the files listed below.

---

## File Map (when split)

```
IGSandbox/
├─ IGSandboxApp.swift
├─ IGAppState.swift
├─ DesignSystem.swift
├─ RootTabView.swift           # swipeable pages + custom tab bar
├─ IGTabBar.swift
├─ HomeFeedScreen.swift        # Create top-left + centered wordmark
├─ StoryTrayView.swift
├─ PostCardView.swift
├─ ReelsScreen.swift
├─ DirectScreen.swift
├─ ExploreScreen.swift
├─ ProfileScreen.swift
└─ IGMock.swift
```

---

## Architecture Overview

- **Design System (`DesignSystem.swift`)**: central tokens (spacing, type, color). Extend to add dark/light variants, motion constants, and brand accents.
- **State (`IGAppState`)**: shared observable for selected tab, reselect-to-top trigger, and global flags (e.g., Reels autoplay). Keeps views stateless and easy to test.
- **Navigation (`RootTabView`)**: page-style `TabView` for swipe between tabs + custom **`IGTabBar`** for IG-specific behaviors (badges, reselect-to-top).
- **Features**: each top-level surface lives in its own `Screen` file. Child components (Story tray, Post card) are isolated and previewable.
- **Mocks (`IGMock`)**: deterministic sample data for Previews and development.

**Why this way?**  
- Mirrors IG’s mental model while staying **modular & maintainable**.  
- Keeps files small for Cursor’s inline edits.  
- Enables rapid iteration on polish/animation without network or data dependencies.

---

## Key Interactions & Behaviors

- **Swipeable Tabs**: `TabView` with `.page(indexDisplayMode: .never)`; changes mirrored to `IGAppState.selectedTab`.
- **Reselect-to-Top**: re-tapping Home triggers a scroll-to-top event via `feedScrollToTopTrigger`.
- **Create on Home**: leading toolbar button; wordmark sits in `.principal` to center.
- **Double‑Tap Like**: burst heart animation on post media.
- **Reels Pager**: vertical paged layout (placeholder) + autoplay toggle (mock).

---

## Coding Guidelines

- **Small files, small views**: when a file grows large, split by component.
- **Preview everything**: all views should include `#Preview` with **mock data** (no network calls).
- **Token-first styling**: add/modify styles via `DesignSystem.swift`—avoid magic numbers.
- **Accessibility**: label critical buttons (e.g., “Create”, “Direct”). Prefer Dynamic Type-friendly text where possible.
- **Animations**: centralize motion in a future `IGMotion.swift` (durations, curves) to maintain consistency.

---

## Planner Mode (for Cursor)

When you ask the assistant to enter **Planner Mode**, it will:
1. Ask **4–6 clarifying questions** (scope, assets, target OS, motion refs).
2. Propose a **step-by-step plan** with phases and acceptance criteria.
3. On approval, **implement** phase-by-phase, noting what’s done and what’s next.

Use this for larger feature adds (Story Viewer, Composer, Following Tab experiments).

---

## Architecture Mode (for larger changes)

Use **Architecture Mode** when modifying core patterns (navigation, rendering, performance):
1. Expect a **5‑paragraph tradeoff analysis** (e.g., TabView vs. UIPageViewController, AVFoundation decisions, caching).
2. Assistant will ask **4–6 questions** to size constraints.
3. It will propose an **architecture** and, after approval, a concrete **implementation plan**.

---

## Next Steps / Backlog

- **IG Chrome & Badges**: DM unread count, activity dots, haptics on tab selection.
- **Story Viewer**: progress ring, swipe to advance/dismiss, long-press to pause.
- **Reels AV**: AVPlayer integration, pause on tab change, sound behavior, comments sheet.
- **Search/Explore**: sticky search bar, recent on focus, live suggestions, grid polish.
- **Feature Flags**: `FeatureFlags` struct + in-app debug panel to toggle IA experiments (Reels Second, Following tab).
- **Motion System**: shared timing/curve presets; polish for like burst, tab transitions, story ring.
- **Typography**: swap SF with **Instagram Sans** if licensing allows; otherwise tune tracking/weight for closer feel.

---

## Contributing / Working Style

- Keep PRs small and focused on **one surface or component**.
- Prefer **composition over inheritance**. Avoid singletons—pass state via `EnvironmentObject` only when it’s truly global.
- Co-locate small components with their parent `Screen` and promote to `CoreUI` once they’re reused.

---

## Troubleshooting

- **Blank screen**: ensure `RootTabView()` is the app root and `IGAppState()` is injected via `.environmentObject`.
- **Tab swipe not working**: check `TabView` uses `.page(indexDisplayMode: .never)` and `pageIndex` ↔ `selectedTab` sync.
- **Previews fail**: remove complex env objects or supply mocks; avoid async/data tasks in previews.

---

## License & Fonts

This sandbox uses **SF** by default. If you have rights to **Instagram Sans**, add it to the project and wrap in a small typography provider inside `DesignSystem.swift`.

---

**Questions?** Ping here with **Planner Mode** and the feature you want to add (e.g., *“Planner Mode: Story Viewer MVP”*). The assistant will scope, plan, and implement in phases.

