# Xcode Project Migration Guide

## 🎯 Goal
Update the Xcode project to recognize the new folder structure and file locations.

---

## ⚠️ Before You Start

1. **Backup is already created:** `Project Dolly Backup/` ✅
2. **Close Xcode** if it's currently open
3. **Time needed:** ~15-30 minutes

---

## 📝 Step-by-Step Instructions

### Step 1: Open Project
1. Navigate to: `/Users/gabealves/Documents/Projects/X-Code/IG Sandbox/Project Dolly/`
2. Double-click `Project Dolly.xcodeproj` to open in Xcode

### Step 2: Clean Old References
1. In Project Navigator (left sidebar), you'll see **many red files** (missing references)
2. Select all red files → Right-click → **Delete**
3. Choose "**Remove References**" (not "Move to Trash")

### Step 3: Add New Folder Groups

Create folder groups matching the new structure:

#### **Architecture Group**
1. Right-click on `Project Dolly` (root) → New Group → Name it "Architecture"
2. Right-click "Architecture" → New Group → "Navigation"
3. Right-click "Architecture" → New Group → "State"  
4. Right-click "Architecture" → New Group → "Utilities"

#### **DesignSystem Group**
1. Right-click on `Project Dolly` (root) → New Group → "DesignSystem"
2. Right-click "DesignSystem" → New Group → "Tokens"
3. Right-click "DesignSystem" → New Group → "Icons"
4. Right-click "DesignSystem" → New Group → "Styles"
5. Right-click "DesignSystem" → New Group → "Utilities"

#### **Surfaces Group**
1. Right-click on `Project Dolly` (root) → New Group → "Surfaces"
2. Right-click "Surfaces" → New Group → "Home"
3. Right-click "Surfaces" → New Group → "Reels"
4. Right-click "Surfaces" → New Group → "Direct"
5. Right-click "Surfaces" → New Group → "Explore"
6. Right-click "Surfaces" → New Group → "Profile"

#### **Components Group**
1. Right-click on `Project Dolly` (root) → New Group → "Components"
2. Right-click "Components" → New Group → "FeedPosts"
3. Right-click "Components" → New Group → "Ads"
4. Right-click "Components" → New Group → "StoryTray"
5. Right-click "Components" → New Group → "IFUs"
6. Right-click "Components" → New Group → "Sheets"
7. Right-click "Components" → New Group → "Shared"

#### **Models Group**
1. Right-click on `Project Dolly` (root) → New Group → "Models"
2. Right-click "Models" → New Group → "User"
3. Right-click "Models" → New Group → "Post"
4. Right-click "Models" → New Group → "Comment"
5. Right-click "Models" → New Group → "Share"

### Step 4: Add Files to Groups

Now add files to each group:

#### **Architecture/Navigation/**
- Right-click → Add Files → Select:
  - `RootTabView.swift`
  - `IGTabBar.swift`
  - `IGPageScrollView.swift`
  - `IGNavigationBarModifier.swift`
- ✅ Check "Copy items if needed" = **NO**
- ✅ Check "Add to targets: Project Dolly" = **YES**

#### **Architecture/State/**
- Add `IGAppState.swift`

#### **Architecture/Utilities/**
- Add `NavigationBarConfigurator.swift`
- Add `ScrollViewOffsetReader.swift`

#### **DesignSystem/Tokens/**
- Add `Colors.swift`
- Add `Spacing.swift`
- Add `Sizing.swift`
- Add `Typography.swift`
- Add `Animation.swift`
- Add `CornerRadius.swift`

#### **DesignSystem/Icons/**
- Add `IGIcons.swift`

#### **DesignSystem/Styles/**
- Add `IGButtonStyle.swift`

#### **DesignSystem/Utilities/**
- Add `BundleImage.swift`

#### **Surfaces/Home/**
- Add `HomeFeedScreen.swift`

#### **Surfaces/Reels/**
- Add `ReelsScreen.swift`

#### **Surfaces/Direct/**
- Add `DirectScreen.swift`

#### **Surfaces/Explore/**
- Add `ExploreScreen.swift`

#### **Surfaces/Profile/**
- Add `ProfileScreen.swift`

#### **Components/FeedPosts/**
- Add `PostCardView.swift`
- Add `VideoPlayerView.swift`

#### **Components/Ads/**
- Add `AdCTAButton.swift`

#### **Components/StoryTray/**
- Add `StoryTrayView.swift`

#### **Components/IFUs/**
- Add `SuggestedUsersUnit.swift`
- Add `ReelsInFeedUnit.swift`

#### **Components/Sheets/**
- Add `IGCommentsSheet.swift`
- Add `IGShareSheet.swift`

#### **Components/Shared/**
- Add `ContextualSubstring.swift`

#### **Models/User/**
- Add `IGUser.swift`

#### **Models/Post/**
- Add `IGPost.swift`

#### **Models/Comment/**
- Add `IGComment.swift`

#### **Models/Share/**
- Add `IGShareModels.swift`

#### **Models/ (root)**
- Add `IGMock.swift`

### Step 5: Build Project
1. Press `⌘ + B` to build
2. Fix any import errors that appear
3. Common fixes:
   - If files can't find each other, they might not be added to the target
   - Check: Select file → File Inspector → Target Membership → Check "Project Dolly"

### Step 6: Run App
1. Press `⌘ + R` to run
2. Test each tab to ensure functionality
3. Check for console errors

---

## 🐛 Troubleshooting

### "Cannot find 'IGColor' in scope"
- Ensure `Colors.swift` is added to the target
- Try: Clean Build Folder (⌘ + Shift + K) then rebuild

### "Cannot find 'IGSpacing' in scope"
- Ensure `Spacing.swift` is added to the target
- All token files must be included

### Files showing as red/missing
- The file path is wrong in Xcode
- Right-click → Show in Finder
- Remove reference and re-add from correct location

### Build succeeds but app crashes
- Check console for missing Resources (images, videos)
- Assets are still in `Resources/` folder - this is expected

---

## ✅ Success Checklist

- [ ] All groups created
- [ ] All files added to appropriate groups
- [ ] No red/missing files in Project Navigator
- [ ] Project builds successfully (⌘ + B)
- [ ] App runs without crashing (⌘ + R)
- [ ] All 5 tabs functional (Home, Reels, Direct, Explore, Profile)
- [ ] No console errors on launch

---

## 📞 If You Get Stuck

The backup folder has the complete working version:
`/Users/gabealves/Documents/Projects/X-Code/IG Sandbox/Project Dolly Backup/`

You can always:
1. Delete the current `Project Dolly` folder
2. Rename `Project Dolly Backup` to `Project Dolly`
3. Start over with the migration

---

**Estimated Time:** 15-30 minutes  
**Difficulty:** Medium  
**Reversible:** Yes (backup exists)

