# Instagram Profile - Deep Component Analysis

## 🎯 Layout Overview

Profile shows user info, stats, and content grid.
- Header: Avatar, stats (posts/followers/following), name, bio
- Action buttons: Edit Profile / Follow
- Tab switcher: Posts grid / Reels grid / Tagged
- Content: Grid matching Explore layout

## 👤 Profile Header

### Avatar
- Size: 86pt diameter (larger than other avatars)
- Position: Top-left, 16pt from edges
- Border: Optional story ring (2pt gradient if unseen story)
- Tap action: View profile picture / stories

### Stats Row
- Position: Right of avatar, aligned to top
- Layout: 3 equal columns (Posts / Followers / Following)
- Horizontal spacing: Equal distribution
- Vertical alignment: Center

#### Each Stat
- Count: 16pt bold (emphasized)
- Label: 13pt regular
- Color: Primary text (count), Secondary text (label)
- Spacing: 2pt between count and label
- Tappable: Opens respective view

### Name & Bio
- Position: Below avatar, full width
- Top gap: 12pt
- Horizontal padding: 16pt

#### Name
- Font: 14pt semibold
- Color: Primary text
- Max lines: 1

#### Bio
- Font: 14pt regular
- Color: Primary text
- Max lines: Unlimited (expandable)
- Line spacing: Normal
- Links: Tappable, blue color

### Action Buttons
- Position: Below bio
- Top gap: 12pt
- Layout: Horizontal stack

#### Edit Profile (Your Profile)
- Width: Full width (or split if multiple buttons)
- Height: 32pt
- Font: 14pt semibold
- Background: Surface elevated (light gray / dark)
- Border: 1pt subtle line
- Corner radius: 8pt
- Text color: Primary text

#### Follow Button (Others' Profiles)
- Width: Full width
- Height: 32pt
- Font: 14pt semibold
- Background: Primary blue (#0095F6)
- Text color: White
- Corner radius: 8pt

## 📊 Tab Switcher

### Container
- Position: Below action buttons, sticky on scroll
- Height: 44pt
- Background: Adaptive
- Border bottom: 0.5pt divider

### Tabs
- Count: 3 (Posts grid / Reels grid / Tagged)
- Layout: Equal width distribution

#### Each Tab
- Icon: 24pt (grid, play.rectangle, person.crop.square)
- Active: Primary text
- Inactive: Secondary text (60% opacity)
- Active indicator: 1pt line at bottom, primary text color

## 📐 Content Grid

### Layout
- Same as Explore: 3 columns, 2pt spacing
- Edge-to-edge
- Square tiles (1:1 aspect ratio)

## 📏 Exact Measurements Summary

**Avatar**:
- Size: 86pt diameter
- Padding: 16pt from edges
- Story ring: 2pt gradient (if unseen)

**Stats**:
- Position: Right of avatar, top-aligned
- Count: 16pt bold
- Label: 13pt regular
- Count-label gap: 2pt
- Column spacing: Equal distribution

**Name & Bio**:
- Top gap: 12pt (below avatar)
- H-padding: 16pt
- Name: 14pt semibold
- Bio: 14pt regular

**Action Buttons**:
- Height: 32pt
- Font: 14pt semibold
- Corner radius: 8pt
- Border: 1pt (Edit Profile)
- Top gap: 12pt
- H-padding: 16pt

**Tab Switcher**:
- Height: 44pt
- Icon size: 24pt
- Active indicator: 1pt bottom line
- Border bottom: 0.5pt divider

**Grid**:
- Same as Explore: 3 columns, 2pt spacing, square tiles

## 🎨 Colors

**Light Mode**:
- Background: #FFFFFF
- Stats text: #000000 (count), #8E8E8E (label)
- Button bg: #EFEFEF (Edit), #0095F6 (Follow)
- Tab active: #000000
- Tab inactive: rgba(0,0,0,0.6)

**Dark Mode**:
- Background: #000000
- Stats text: #FAFAFA (count), rgba(255,255,255,0.5) (label)
- Button bg: #262626 (Edit), #0095F6 (Follow)
- Tab active: #FAFAFA
- Tab inactive: rgba(255,255,255,0.6)

## 🎬 Interactions

### Avatar Tap
- Opens profile picture viewer
- Or story viewer if stories available

### Stat Tap
- Posts: Scrolls to grid
- Followers: Opens followers list
- Following: Opens following list

### Button Press
- Scale: 0.97
- Duration: 150ms ease-out

### Tab Switch
- Animation: Smooth
- Active indicator slides
- Content crossfades

## 📱 iOS Implementation Notes

### Profile Header
```swift
VStack(alignment: .leading, spacing: 12) {
    HStack(alignment: .top, spacing: 16) {
        // Avatar (86pt)
        Circle()
            .fill(IGColor.surfaceEmphasized)
            .frame(width: 86, height: 86)
        
        // Stats (3 columns)
        HStack(spacing: 0) {
            StatView(count: "42", label: "Posts")
            StatView(count: "1.2K", label: "Followers")
            StatView(count: "324", label: "Following")
        }
    }
    .padding(.horizontal, 16)
    
    VStack(alignment: .leading, spacing: 4) {
        Text("Name")
            .font(.system(size: 14, weight: .semibold))
        Text("Bio text here...")
            .font(.system(size: 14))
    }
    .padding(.horizontal, 16)
    
    Button("Edit Profile") { }
        .frame(height: 32)
        .frame(maxWidth: .infinity)
        .background(IGColor.surfaceElevated)
        .cornerRadius(8)
        .padding(.horizontal, 16)
}
```

### Stat View
```swift
VStack(spacing: 2) {  // 2pt gap
    Text(count)
        .font(.system(size: 16, weight: .bold))
    Text(label)
        .font(.system(size: 13))
        .foregroundStyle(IGColor.textSecondary)
}
.frame(maxWidth: .infinity)
```

### Tab Switcher
```swift
HStack(spacing: 0) {
    ForEach(tabs) { tab in
        Button {
            selectedTab = tab
        } label: {
            Image(systemName: tab.icon)
                .font(.system(size: 24))
                .foregroundStyle(
                    selectedTab == tab ? IGColor.textPrimary : IGColor.textSecondary
                )
                .frame(maxWidth: .infinity)
                .frame(height: 44)
                .overlay(alignment: .bottom) {
                    if selectedTab == tab {
                        Rectangle()
                            .fill(IGColor.textPrimary)
                            .frame(height: 1)
                    }
                }
        }
    }
}
.overlay(alignment: .bottom) {
    Rectangle()
        .fill(IGColor.lineDivider)
        .frame(height: 0.5)
}
```

## ✅ Implementation Checklist

- [ ] Avatar: 86pt diameter, 16pt padding
- [ ] Stats: 16pt bold count, 13pt label, 2pt gap
- [ ] Stats layout: 3 equal columns, right of avatar
- [ ] Name: 14pt semibold, 16pt h-padding
- [ ] Bio: 14pt regular, 16pt h-padding
- [ ] Buttons: 32pt height, 8pt radius, 14pt text
- [ ] Top gaps: 12pt (name, buttons)
- [ ] Tab switcher: 44pt height, 24pt icons
- [ ] Active tab: 1pt bottom indicator
- [ ] Grid: 3 columns, 2pt spacing (same as Explore)