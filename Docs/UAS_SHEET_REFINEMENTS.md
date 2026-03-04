# UAS Account Tag Sheet Refinements

## Changes Made

### 1. Sheet Header Standardization ✅
- **Centered alignment**: Title now centered instead of left-aligned
- **Font**: Updated to `IGTypography.body1Bold` (14pt semibold) for consistency
- **Close button removed**: No X button in the navigation bar, matching Instagram's pattern
- **Applied to all sheets**: Comments sheet also updated to use body1Bold font

### 2. Account Item UI ✅
**Updated Layout:**
- **Avatar**: 44pt circular, tappable for profile navigation (future)
- **Username**: body1Bold, with optional verification badge
- **Display name**: Updated to `IGTypography.body1` (14pt regular) in secondary color
- **Follow button**: Added on right edge
  - Text: "Follow"
  - Font: body1Bold
  - Padding: 16pt horizontal, 7pt vertical
  - Background: surfaceEmphasized
  - Corner radius: 8pt
  - Uses `.igPress` button style for interaction

**Interaction:**
- Avatar and username/display name area tappable separately
- Follow button on right edge
- Removed chevron indicator

### 3. Mock Data Distribution ✅
**Updated from:**
- 50% = 1 tag
- 25% = 2 tags
- 15% = 3 tags
- 10% = 4 tags

**Updated to:**
- 45% = 2 tags
- 35% = 3 tags
- 20% = 4 tags

**Result:** All tagged posts now show 2-4 accounts, better exemplifying the feature

### 4. Conditional Sheet Height ✅
**Formula:**
```swift
headerHeight (60pt) + (itemCount × 60pt) + padding (20pt)
```

**Capped at:** 45% of screen height (~350-400pt on iPhone)

**Behavior:**
- 2 items: ~200pt
- 3 items: ~260pt  
- 4 items: ~320pt
- Maximum: ~45% viewport

**Implementation:**
- Added `calculateUASSheetHeight(itemCount:)` helper function
- Updated presentation detent to `.height(calculated)`
- Includes `.large` as alternative detent for user expansion

### 5. Sheet Structure Improvements ✅
**Removed:**
- `NavigationView` wrapper
- Toolbar with close button
- Unnecessary navigation chrome

**Simplified to:**
- ZStack with background
- VStack with header + ScrollView
- Clean, focused content presentation

## Visual Hierarchy

```
┌─────────────────────────────────┐
│      In this post               │  ← Centered, body1Bold
├─────────────────────────────────┤
│  ●  username ✓                  │
│     Display Name        Follow  │  ← 60pt row
├─────────────────────────────────┤
│  ●  username                    │
│     Display Name        Follow  │  ← 60pt row
├─────────────────────────────────┤
│  ●  username                    │
│     Display Name        Follow  │  ← 60pt row
└─────────────────────────────────┘
       ~260pt total height
```

## Typography Standardization

### Sheet Headers (All sheets now consistent):
- **UAS Sheet**: "In this post" - body1Bold, centered
- **Comments Sheet**: "Comments" - body1Bold, centered (with info button)
- **Share Sheet**: No header (search bar at top)

### Account Items:
- **Username**: body1Bold (14pt semibold)
- **Display Name**: body1 (14pt regular)
- **Follow Button**: body1Bold

## User Experience Flow

1. User taps account indicator on photo/carousel
2. Sheet slides up to conditional height (200-320pt)
3. Shows 2-4 tagged accounts with follow buttons
4. User can:
   - Tap avatar/username to view profile (future)
   - Tap Follow button to follow account
   - Swipe down to dismiss
   - Drag up to expand to full height

## Files Modified

1. **`Project Dolly/Components/Sheets/UASSheet.swift`**
   - Removed NavigationView and close button
   - Centered header with body1Bold
   - Updated account item layout with Follow button
   - Changed display name font to body1

2. **`Project Dolly/Models/IGMock.swift`**
   - Updated tag count distribution to favor 2-4 tags
   - Removed single tag option

3. **`Project Dolly/Components/FeedPosts/PostCardView.swift`**
   - Added `calculateUASSheetHeight()` helper function
   - Updated presentation detent to conditional height
   - Changed from `.medium` to calculated height

4. **`Project Dolly/Components/Sheets/IGCommentsSheet.swift`**
   - Standardized header font to body1Bold
   - Updated colors to use design tokens

## Testing Checklist

- ✅ Build successful
- ✅ Sheet header centered with body1Bold font
- ✅ No close button in navigation
- ✅ Account items show Follow button
- ✅ Display name uses body1 font
- ✅ Sheet height adjusts based on 2-4 items
- ✅ Max height capped at ~45% viewport
- ✅ Comments sheet header also standardized

## Result

The UAS account tag sheet now matches Instagram's design patterns with:
- Consistent centered headers across all sheets
- Proper typography hierarchy
- Follow buttons for quick actions
- Conditional height for better content fit
- Clean, focused presentation without unnecessary chrome

