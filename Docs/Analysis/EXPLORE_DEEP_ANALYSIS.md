# Instagram Explore - Deep Component Analysis

## 🎯 Layout Overview

Explore/Search shows a discovery grid of photos and videos.
- Header: Search bar (sticky)
- Grid: 3 columns, tight spacing
- Content: Mix of square and portrait tiles

## 🔍 Search Bar

### Container
- Position: Top of screen, sticky on scroll
- Height: 36pt
- Background: Surface elevated (light gray / dark)
- Corner radius: 10pt
- Horizontal margin: 16pt
- Top padding: 8pt
- Bottom padding: 8pt

### Search Field
- Icon: magnifyingglass, 16pt
- Placeholder: "Search"
- Font: 14pt regular
- Color: Secondary text
- Icon-text gap: 8pt
- Field padding: 8pt horizontal

## 📐 Grid Layout

### Container
- Columns: 3 (equal width)
- Column gap: 2pt (very tight, Instagram signature)
- Row gap: 2pt
- Padding: 0pt (edge-to-edge)

### Tile Sizing
- Column width: (screen width) / 3
- Standard tile: 1:1 aspect ratio (square)
- Portrait tile: 2:3 aspect ratio (occasionally)
- Mix pattern: Mostly square, occasional portrait for variety

### Grid Pattern
Instagram uses a mixed pattern:
```
Row 1: [Square] [Square] [Square]
Row 2: [Square] [Portrait spanning 2 rows] [Square]
Row 3: [Square] ↑ [Square]
Row 4: [Square] [Square] [Square]
```

For simplicity, we'll use all square tiles initially.

## 🎨 Tile Content

### Image/Video
- Full tile coverage
- Aspect fit (center crop)
- Background: Placeholder color

### Overlay Indicators (Optional)
- Video: Play icon (bottom-right), 16pt
- Carousel: Layers icon (top-right), 16pt
- Color: White with shadow for visibility

### Tap Target
- Full tile is tappable
- No press animation (grid browse UX)
- Action: Opens post detail

## 📏 Exact Measurements Summary

**Search Bar**:
- Height: 36pt
- Corner radius: 10pt
- Icon: 16pt magnifyingglass
- Placeholder: 14pt regular
- Horizontal margin: 16pt
- Top/bottom padding: 8pt
- Field padding: 8pt horizontal
- Icon-text gap: 8pt

**Grid**:
- Columns: 3
- Column gap: 2pt
- Row gap: 2pt
- Padding: 0pt (edge-to-edge)
- Tile aspect: 1:1 (square)
- Column width: screen width ÷ 3

**Indicators**:
- Video/carousel icon: 16pt
- Color: White
- Shadow: For contrast

## 🎨 Colors

**Light Mode**:
- Background: #FFFFFF
- Search bg: #EFEFEF
- Tile placeholder: #F5F5F5
- Text: #8E8E8E (placeholder)

**Dark Mode**:
- Background: #000000
- Search bg: #262626
- Tile placeholder: #1A1A1A
- Text: rgba(255,255,255,0.5)

## 🎬 Interactions

### Search Focus
- Keyboard appears
- Search history/suggestions shown
- Recent searches: List format
- Popular searches: Categories

### Tile Tap
- No scale animation (grid UX)
- Immediate navigation
- Action: Opens post detail view

### Scroll
- Search bar sticky
- Infinite scroll (pagination)
- Pull-to-refresh at top

## 📱 iOS Implementation Notes

### Search Bar
```swift
HStack(spacing: 8) {
    Image(systemName: "magnifyingglass")
        .font(.system(size: 16))
        .foregroundStyle(IGColor.textSecondary)
    
    TextField("Search", text: $searchText)
        .font(.system(size: 14))
}
.padding(.horizontal, 8)
.frame(height: 36)
.background(IGColor.surfaceElevated)
.cornerRadius(10)
.padding(.horizontal, 16)
.padding(.vertical, 8)
```

### Grid
```swift
ScrollView {
    LazyVGrid(
        columns: [
            GridItem(.flexible(), spacing: 2),
            GridItem(.flexible(), spacing: 2),
            GridItem(.flexible(), spacing: 2)
        ],
        spacing: 2  // Row spacing
    ) {
        ForEach(items) { item in
            Rectangle()
                .fill(IGColor.surfaceEmphasized)
                .aspectRatio(1, contentMode: .fit)
                .onTapGesture {
                    // Open post detail
                }
        }
    }
}
```

## ✅ Implementation Checklist

- [ ] Search bar: 36pt height, 10pt radius, 16pt icon, 14pt text
- [ ] Search padding: 16pt margin, 8pt v-padding, 8pt field padding
- [ ] Grid: 3 columns, 2pt spacing (both column and row)
- [ ] Tiles: Square (1:1 aspect ratio)
- [ ] Edge-to-edge: No horizontal padding on grid
- [ ] Tap: No press animation
- [ ] Scroll: Infinite with sticky search bar