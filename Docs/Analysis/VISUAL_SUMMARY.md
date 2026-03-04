# Instagram Visual Specs Summary (from Web Scrape + Image References)

## ✅ CORRECT Tab Order (from Image References)
**Home → Reels → Direct → Search/Explore → Profile**

## Key Measurements (from screenshots @3x scale)

### Reference Images: 1125×2436 px (@3x)
- **Logical points**: 375×812 pt
- **Convert**: px ÷ 3 = pt

### Common Spacing (px → pt)
- 12px = 4pt
- 16px = 5.33pt (use 6pt)
- 20px = 6.67pt (use 7pt)
- 24px = 8pt
- 32px = 10.67pt (use 11pt)
- 40px = 13.33pt (use 13pt)
- 48px = 16pt

### Border Radius (from web)
- Small: 4px
- Medium: 8px-12px
- Large: 16px
- Circular: 1000px (or 50%)

### Font Sizes (estimated from image reference)
- Caption: 11-12pt
- Body: 13-14pt
- Username: 14pt semibold
- Wordmark: 20pt (Instagram script)

### Tab Bar (from Home image)
- Height: ~49pt (iOS standard)
- Icon size: 22-24pt
- Spacing: even distribution, full-width tap targets

### Story Tray (from Home image)
- Avatar ring: ~66pt diameter
- Gap between items: 12-16pt
- Username below: 11pt caption

### Post Card (from Home image)
- Header padding: 12pt vertical, 16pt horizontal
- Avatar: 32pt
- Username: 14pt semibold
- Media: Full width edge-to-edge
- Action icons: 22-24pt
- Action row padding: 12pt top, 8pt bottom, 16pt sides
- Caption: 14pt body
- Timestamp: 11pt caption, gray

## Colors (Light Mode - from Home image)
- Background: #FFFFFF (white)
- Text Primary: #000000 (black)
- Text Secondary: #8E8E8E (gray)
- Divider: #DBDBDB (light gray)
- Icon: #000000 (black)

## Colors (Dark Mode - from scraped web)
- Background: #000000 (black)
- Surface: #000000 (black)
- Surface Elevated: #1D1F1F
- Text Primary: #FAFAFA
- Text Secondary: rgba(255,255,255,0.5)
- Divider: rgba(255,255,255,0.15)

## Action Items
- ✅ Tab order fixed to Home → Reels → Direct → Explore → Profile
- ✅ Light/dark mode color assets created
- ⏳ Need to verify all paddings match image reference
- ⏳ Need to adjust font sizes to match reference more closely
