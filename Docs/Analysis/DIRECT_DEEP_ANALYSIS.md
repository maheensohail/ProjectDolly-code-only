# Instagram Direct - Deep Component Analysis

## 🎯 Layout Overview

Direct/Messages screen shows a scrollable list of conversation threads.
- Header: "Direct messages" title + camera icon (top-right)
- Search bar: Sticky at top, "Search" placeholder
- Thread list: Scrollable with pull-to-refresh

## 📐 Navigation Bar

### Header
- Height: 44pt (standard iOS nav bar)
- Title: "Direct messages"
- Font: 18pt semibold (title font)
- Color: Primary text (adaptive)
- Padding: 16pt horizontal

### Camera Icon (Top-Right)
- Icon: camera
- Size: 24pt
- Color: Primary text
- Tap action: Opens camera for quick capture

## 🔍 Search Bar

### Container
- Position: Below nav bar, sticky on scroll
- Height: 36pt
- Background: Surface elevated (light gray / dark)
- Corner radius: 10pt
- Horizontal padding: 16pt (from screen edge)
- Vertical padding: 8pt top, 0pt bottom

### Search Field
- Icon: magnifyingglass, 16pt
- Placeholder: "Search"
- Font: 14pt regular
- Color: Secondary text
- Icon-text gap: 8pt
- Text padding: 8pt horizontal inside field

## 📋 Thread List

### Thread Row
- Height: 72pt (comfortable tap target)
- Padding horizontal: 16pt
- Padding vertical: 8pt
- Background: Adaptive (tappable)

### Layout (Left to Right)
1. Avatar (left)
2. Text stack (center, expands)
3. Timestamp + indicator (right)

## 👤 Avatar

### Standard Avatar
- Size: 56pt diameter
- Corner radius: 1000pt (circular)
- Background: Surface emphasized (placeholder)
- Border: None (unless active/online)

### Online Indicator (Optional)
- Size: 14pt diameter
- Position: Bottom-right of avatar
- Background: Green (#44C553 or system green)
- Border: 2pt white (for contrast)

### Unread Badge (Optional)
- Position: Overlaps avatar (bottom-right area)
- Shows notification count
- Not typically shown on avatar itself

## 📝 Text Stack (Center)

### Username
- Font: 14pt semibold
- Color: Primary text
- Max lines: 1
- Truncation: Tail

### Message Preview
- Font: 14pt regular
- Color: Secondary text (if read) / Primary text (if unread and bold)
- Max lines: 1
- Truncation: Tail
- Format:
  - If you sent: "You: [message text]"
  - If they sent: "[message text]"
  - If unread: Bold weight

### Spacing
- Gap between username and preview: 2pt

## ⏱️ Right Side (Timestamp + Indicator)

### Timestamp
- Font: 12pt regular
- Color: Secondary text
- Format: Relative ("2m", "1h", "yesterday", "Mon")
- Alignment: Top-right

### Unread Indicator (Optional)
- Size: 8pt diameter
- Background: Primary button blue (#0095F6)
- Position: Below timestamp, right-aligned
- Shows only if thread has unread messages

## 📏 Exact Measurements Summary

**Navigation Bar**:
- Height: 44pt
- Title: 18pt semibold
- Camera icon: 24pt, right-aligned
- H-padding: 16pt

**Search Bar**:
- Height: 36pt
- Corner radius: 10pt
- Icon: 16pt magnifyingglass
- Placeholder: 14pt regular
- H-padding: 16pt (container), 8pt (inside field)
- V-padding: 8pt top

**Thread Row**:
- Height: 72pt
- H-padding: 16pt
- V-padding: 8pt
- Avatar: 56pt diameter
- Avatar-to-text gap: 12pt
- Username: 14pt semibold
- Preview: 14pt regular (or semibold if unread)
- Username-preview gap: 2pt
- Timestamp: 12pt regular
- Unread dot: 8pt diameter, #0095F6
- Online indicator: 14pt green, 2pt white border

## 🎨 Colors

**Light Mode**:
- Background: #FFFFFF
- Search bg: #EFEFEF
- Text primary: #000000
- Text secondary: #8E8E8E
- Unread dot: #0095F6
- Online: #44C553

**Dark Mode**:
- Background: #000000
- Search bg: #262626
- Text primary: #FAFAFA
- Text secondary: rgba(255,255,255,0.5)
- Unread dot: #0095F6
- Online: #44C553

## 🎬 Interactions

### Thread Tap
- Scale: 0.97 (subtle press)
- Duration: 150ms ease-out
- Action: Opens conversation

### Search Focus
- Keyboard appears
- Cancel button appears (right side)
- Recent searches shown (if any)

### Pull-to-Refresh
- Standard iOS refresh control
- Fetches new messages

## 📱 iOS Implementation Notes

### Navigation
```swift
NavigationStack {
    VStack(spacing: 0) {
        // Search bar (sticky)
        SearchBar()
            .padding(.horizontal, 16)
            .padding(.top, 8)
        
        // Thread list
        List {
            ForEach(threads) { thread in
                ThreadRow(thread: thread)
            }
        }
        .listStyle(.plain)
    }
    .navigationTitle("Direct messages")
    .toolbar {
        ToolbarItem(placement: .topBarTrailing) {
            Button { } label: {
                Image(systemName: "camera")
                    .font(.system(size: 24))
            }
        }
    }
}
```

### Thread Row
```swift
HStack(spacing: 12) {  // 12pt avatar-to-text gap
    // Avatar (56pt)
    ZStack(alignment: .bottomTrailing) {
        Circle()
            .fill(IGColor.surfaceEmphasized)
            .frame(width: 56, height: 56)
        
        // Online indicator (if online)
        Circle()
            .fill(.green)
            .frame(width: 14, height: 14)
            .overlay(
                Circle().stroke(.white, lineWidth: 2)
            )
    }
    
    // Text stack
    VStack(alignment: .leading, spacing: 2) {  // 2pt gap
        Text(username)
            .font(.system(size: 14, weight: .semibold))
        Text(preview)
            .font(.system(size: 14, weight: unread ? .semibold : .regular))
            .foregroundStyle(IGColor.textSecondary)
    }
    
    Spacer()
    
    // Right side
    VStack(alignment: .trailing, spacing: 4) {
        Text(timestamp)
            .font(.system(size: 12))
            .foregroundStyle(IGColor.textSecondary)
        
        if unread {
            Circle()
                .fill(Color(hex: "0095F6"))
                .frame(width: 8, height: 8)
        }
    }
}
.padding(.horizontal, 16)
.padding(.vertical, 8)
.frame(height: 72)
```

## ✅ Implementation Checklist

- [ ] Navigation bar: 44pt, 18pt title, 24pt camera icon
- [ ] Search bar: 36pt height, 10pt radius, 16pt icon, 14pt text
- [ ] Search padding: 16pt h-container, 8pt inside, 8pt top
- [ ] Thread row: 72pt height, 16pt h-padding, 8pt v-padding
- [ ] Avatar: 56pt diameter
- [ ] Avatar-text gap: 12pt
- [ ] Username: 14pt semibold
- [ ] Preview: 14pt regular (or semibold if unread)
- [ ] Username-preview gap: 2pt
- [ ] Timestamp: 12pt regular, secondary color
- [ ] Unread dot: 8pt diameter, #0095F6
- [ ] Online indicator: 14pt green, 2pt white border
- [ ] Press animation: 0.97 scale, 150ms