# Instagram Reels - Deep Component Analysis

## 🎯 Reference Analysis

From image references and web inspection:
- Device: iPhone (375×812 pt logical)
- Layout: Full-screen vertical pager
- Meta info: Bottom-left (avatar, username, follow, caption, audio)
- UFI: Bottom-right vertical stack (like, comment, share, more, audio thumb)

## 📐 Reels Layout Specs

### Full-Screen Container
- Width: 100% viewport width
- Height: 100% viewport height
- Background: Black (#000000)
- Content: Full-bleed video/image

### Bottom Gradient Overlay
- Position: Bottom 30-40% of screen
- Gradient: linear-gradient(180deg, transparent 0%, rgba(0,0,0,0.6) 100%)
- Purpose: Text readability over video

### Meta Information (Bottom-Left)

#### Layout
- Position: Bottom-left corner
- Padding from bottom: 100pt (above tab bar ~49pt + safe area)
- Padding from left: 12pt
- Padding from right: 60pt (space for UFI)
- Max width: ~80% of screen width

#### Avatar
- Size: 32pt diameter
- Border: 1.5pt solid white
- Gap to username: 8pt

#### Username Row
- Username font: 14pt semibold
- Username color: White (#FFFFFF)
- Follow button (if not following):
  - Font: 14pt semibold
  - Color: White
  - Padding: 6pt vertical, 12pt horizontal
  - Border: 1.5pt solid white
  - Border radius: 6pt
  - Gap from username: 8pt

#### Caption
- Font: 14pt regular
- Color: White (#FFFFFF)
- Line height: 18pt
- Max lines: 2 (with "more" expansion)
- Top gap: 8pt

#### Audio Info
- Icon: music.note, 12pt
- Font: 13pt regular
- Color: White (#FFFFFF)
- Top gap: 8pt
- Layout: Icon + text (truncated with marquee)

### User Feedback Interface (Bottom-Right)

#### Layout
- Position: Bottom-right corner
- Padding from bottom: 100pt (aligned with meta)
- Padding from right: 12pt
- Vertical stack spacing: 24pt

#### Action Items (Top to Bottom)

**1. Like Button**
- Icon size: 28pt
- Icon: heart / heart.fill
- Color: White (unfilled) / #ED4956 (filled)
- Count font: 13pt semibold
- Count color: White
- Count top gap: 4pt
- Animation: Double-tap on video OR button tap

**2. Comment Button**
- Icon size: 28pt
- Icon: bubble.right
- Color: White
- Count font: 13pt semibold
- Count color: White
- Count top gap: 4pt

**3. Share Button**
- Icon size: 28pt
- Icon: paperplane
- Color: White
- Label: "Share" (optional, sometimes count)
- Label font: 13pt semibold
- Label color: White
- Label top gap: 4pt

**4. More Options**
- Icon size: 20pt
- Icon: ellipsis
- Color: White

**5. Audio Thumbnail**
- Size: 32pt × 32pt square
- Border radius: 6pt
- Border: 1.5pt solid white (optional)
- Spinning animation: continuous rotation
- Background: Album art or gradient

### Interaction States

#### Tap Interactions
- Button press: 0.9 scale, 150ms ease-out (faster than feed)
- Video double-tap: Heart burst animation at tap location
- Heart animation: 0 → 1.2 → 1.0 scale, 400ms spring

#### Vertical Swipe
- Gesture: Pan vertical
- Threshold: 50pt drag or velocity > 300pt/s
- Animation: Spring (response 0.35, damping 0.8)
- Direction: Up = next reel, Down = previous reel

#### Video Playback
- Autoplay: When reel enters viewport
- Loop: Seamless
- Mute toggle: Tap on video (once)
- Pause: Long press (optional)

## 🎨 Color Palette (Reels Always Dark)

```
Background: #000000 (pure black)
Overlay gradient: linear-gradient(180deg, transparent, rgba(0,0,0,0.6))
Text: #FFFFFF (pure white)
Like (filled): #ED4956 (Instagram red)
Border/Stroke: #FFFFFF (white, 1.5pt)
```

## 📏 Exact Measurements Summary

**Meta Info (Bottom-Left)**:
- Bottom: 100pt (above safe area)
- Left: 12pt
- Right: 60pt (space for UFI)
- Avatar: 32pt, 1.5pt white border, 8pt gap
- Username: 14pt semibold white
- Follow: 14pt semibold, 6pt v-pad, 12pt h-pad, 1.5pt border, 6pt radius
- Caption: 14pt regular white, 18pt line-height, 8pt top gap
- Audio: 12pt icon, 13pt text white, 8pt top gap

**UFI (Bottom-Right)**:
- Bottom: 100pt (aligned with meta)
- Right: 12pt
- Vertical spacing: 24pt
- Like icon: 28pt
- Comment icon: 28pt
- Share icon: 28pt
- More icon: 20pt
- Audio thumb: 32pt square, 6pt radius
- Count/label: 13pt semibold white, 4pt top gap

**Interactions**:
- Press scale: 0.9 (more aggressive than feed)
- Press duration: 150ms ease-out
- Heart animation: 400ms spring
- Swipe threshold: 50pt or 300pt/s velocity
- Spring: response 0.35, damping 0.8

## 🎬 Animation Details

### Like Animation
```swift
// Double-tap heart burst
scale: 0 → 1.2 → 1.0
duration: 400ms
timing: spring(response: 0.35, damping: 0.7)
opacity: 0 → 1 → 0
```

### Audio Thumbnail Rotation
```swift
// Continuous spin
angle: 0° → 360° (repeat)
duration: 3s
timing: linear
repeat: forever
```

### Page Transition
```swift
// Vertical swipe between reels
offset: 0 → ±screen height
duration: automatic (gesture-driven)
timing: spring(response: 0.35, damping: 0.8)
```

## 📱 iOS Implementation Notes

### Layout
- Use `GeometryReader` for full-screen sizing
- `TabView` with `.tabViewStyle(.page(indexDisplayMode: .never))`
- Vertical axis: `.vertical`
- Individual reels: `ReelCardView`

### Overlay Gradient
```swift
LinearGradient(
    stops: [
        .init(color: .clear, location: 0.0),
        .init(color: .black.opacity(0.6), location: 1.0)
    ],
    startPoint: .top,
    endPoint: .bottom
)
```

### Meta Stack
```swift
VStack(alignment: .leading, spacing: 8) {
    HStack(spacing: 8) {
        Circle() // 32pt avatar with 1.5pt white stroke
        Text() // 14pt semibold white
        Button() // Follow if needed
    }
    Text() // Caption, 14pt white
    HStack(spacing: 4) {
        Image(systemName: "music.note") // 12pt
        Text() // Audio, 13pt white
    }
}
.padding(.leading, 12)
.padding(.bottom, 100)
```

### UFI Stack
```swift
VStack(spacing: 24) {
    // Like (28pt icon + count)
    // Comment (28pt icon + count)
    // Share (28pt icon + label)
    // More (20pt icon)
    // Audio thumb (32pt, 6pt radius, rotating)
}
.padding(.trailing, 12)
.padding(.bottom, 100)
```

## ✅ Implementation Checklist

- [ ] Full-screen container (100% width × height)
- [ ] Black background (#000000)
- [ ] Bottom gradient overlay (transparent → rgba(0,0,0,0.6))
- [ ] Meta info: 32pt avatar, 14pt username, 14pt caption, 13pt audio
- [ ] Meta spacing: 8pt gaps, 100pt bottom, 12pt left
- [ ] UFI: 28pt like/comment/share, 20pt more, 32pt audio thumb
- [ ] UFI spacing: 24pt vertical, 100pt bottom, 12pt right
- [ ] Like color: #ED4956 when filled
- [ ] All text white (#FFFFFF)
- [ ] Press animation: 0.9 scale, 150ms
- [ ] Like animation: 400ms spring
- [ ] Audio rotation: 3s linear continuous
- [ ] Vertical swipe: spring(0.35, 0.8)