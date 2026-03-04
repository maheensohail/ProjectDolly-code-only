# Assets Directory

All visual assets for Project Dolly, organized by type and purpose.

## 📁 Folder Structure

### **Avatars/** (93 files)
User profile avatars used across the app
- Format: `avatar_N.png` with @2x, @3x variants
- Size: 150×150pt (base)
- Usage: User profiles, story tray, post headers
- Special: `avatar_empty.png` for placeholder users

### **Profile photos/** (135 files)
Profile photos for notifications and Phil's integration
- Format: Various (`Handle=username`, `phil.li`, `FB profile photo`, etc.)
- Size: 44×44pt typical
- Usage: Notification cells, face piles, profile indicators
- Includes: @2x, @3x variants

### **Thumbnail photos/** (54 files)
Thumbnails for posts, stories, and notifications
- Format: Various (`thumbnail`, `Type=Landscape`, `Mixed media`, etc.)
- Size: 36×49pt (notification thumbnails)
- Usage: Right addon in notifications, story previews
- Includes: @2x, @3x variants

### **Photos/** (19 files)
Full-size feed post images
- Format: High-res JPG/PNG
- Usage: Main feed posts, carousel images
- Content: Lifestyle, nature, fashion, food photography

### **Videos/** (39 files)
Video content for reels and stories
- Format: MP4, MOV, QT
- Usage: Reels player, video posts, story segments
- Examples: `skateboard.mp4`, `wings.mov`, `forest.mp4`

### **Icons/** (293 files)
UI icons and interface elements
- Format: PNG, PDF (vector)
- Size: 24×24pt standard (with @2x, @3x)
- Usage: Navigation, actions, status indicators
- Categories:
  - Navigation: `home`, `explore`, `reels`, `direct`, `profile`
  - Actions: `heart`, `comment`, `share`, `save`, `more`
  - Story: `Ring`, `Ring-grey`, `ring-live`
  - Camera: `flash`, `settings`, `camera-pano`, `multiselect`
  - Special: `chevron`, `close`, `verified-badge`

### **Stories/** (69 files)
Story content images
- Format: PNG
- Size: Full-screen vertical (1170×2532px typical)
- Usage: Stories viewer segments
- Content: Various imagery for story playback

### **SelfProfile/** (15 files)
Images for the self/user profile grid
- Format: PNG
- Usage: Profile tab photo grid
- Content: User's own posted content

### **Carousels/** (9 files)
Multi-image carousel post content
- Format: JPG
- Naming: `carousel0-a`, `carousel0-b`, `Carousel1_a`, etc.
- Usage: Swipeable carousel posts in feed

### **AlbumArt/** (17 files)
Music album covers for audio integration
- Format: JPEG, PNG, WEBP, AVIF
- Artists: Drake, Taylor Swift, Olivia Rodrigo, Nirvana, etc.
- Usage: Audio attribution in reels and stories

### **Ads/** (15 files)
Sponsored content assets
- Brands: Nike, Apple, Converse, Club Monaco
- Types: Brand logos (account images), ad content, video ads
- Format: JPG, PNG, SVG, MP4
- Usage: Ad carousels, sponsored posts

### **Gallery Media/** (10 files)
Camera gallery grid images
- Format: PNG (`DATA-IGtoolkit-imageXXX`)
- Usage: Gallery selection screen in camera
- Source: Leonard's design system toolkit

## 🎨 Naming Conventions

### Standard Pattern
```
asset_name.png          # 1x (base)
asset_name@2x.png       # 2x (Retina)
asset_name@3x.png       # 3x (Super Retina)
```

### Special Patterns

**Avatars:**
```
avatar_1.png, avatar_2.png, ...
avatar_empty.png (placeholder)
avatar_olivia rodrigo.png (celebrity)
```

**Profile Photos (Phil's system):**
```
Handle=username.png
phil.li.png, phil1.li.png, ...
FB profile photo.png
spam.png
```

**Thumbnails:**
```
thumbnail.png, thumbnail 2.png, thumbnail 3.png
Type=Landscape.png, Type=Square.png
Mixed media.png
Video.png
Photo (iOS).png
```

**Icons:**
```
heart.png, heart-white.png, heart_filled_24.png
comment.png, comment-dark.png, comment-light.png
Ring.png, Ring-grey.png, ring-live.png
```

**Carousels:**
```
carousel0-a.jpg, carousel0-b.jpg, carousel0-c.jpg
Carousel1_a.jpg, Carousel1_b.jpg, ...
```

**Videos:**
```
skateboard.mp4
wings.mov
forest.mp4
cooking.mp4
```

## 📏 Size Guidelines

### Icons
- **Small**: 16pt (`IGSize.iconSmall`)
- **Medium**: 20pt (`IGSize.iconMedium`)
- **Large**: 24pt (`IGSize.iconLarge`) - **Most common**

### Profile Images
- **Story Pog**: 78pt (avatar)
- **Story Ring**: 92pt (gradient ring)
- **Notification Profile**: 44pt
- **Face Pile**: 28pt (overlapping)
- **Post Header**: 32pt

### Thumbnails
- **Notification**: 36×49pt (portrait ratio)
- **Story Preview**: 90×160pt
- **Reels Thumbnail**: 158×281pt

### Feed Images
- **Width**: Screen width (393pt on iPhone 15 Pro)
- **Aspect**: Various (1:1, 4:5, 16:9, etc.)

## 🔄 Asset Loading

### In Code

**SwiftUI (via BundleImage):**
```swift
BundleImage("avatar_1", folder: .avatars)
```

**UIKit (direct):**
```swift
UIImage(named: "avatar_1")
```

**Video:**
```swift
NSDataAsset(name: "skateboard")
```

### Asset Folders in Code
```swift
enum AssetFolder: String {
    case avatars = "Avatars"
    case photos = "Photos"
    case videos = "Videos"
    case icons = "Icons"
    case stories = "Stories"
    case profilePhotos = "Profile photos"
    case thumbnailPhotos = "Thumbnail photos"
    case selfProfile = "SelfProfile"
    case albumArt = "AlbumArt"
    case ads = "Ads"
    case carousels = "Carousels"
    case galleryMedia = "Gallery Media"
}
```

## ⚠️ Important Notes

1. **@2x and @3x**: Always provide all variants for sharp rendering on all devices
2. **File Names**: No spaces in icon names (use hyphens: `heart-white.png`)
3. **Format**: PNG for transparency (icons, UI), JPG for photos, MP4 for video
4. **Optimization**: Images should be optimized for mobile (reasonable file size)
5. **Unique Names**: Assets must have unique names within the bundle

## 🧹 Maintenance

**Adding New Assets:**
1. Place in appropriate folder
2. Include @2x, @3x variants
3. Follow naming conventions
4. Update this README if adding new patterns

**Removing Assets:**
1. Search codebase for usage: `grep -r "asset_name"`
2. Remove all variants (@1x, @2x, @3x)
3. Clean build folder

**Checking for Unused:**
```bash
# List all assets
find Assets -type f -name "*.png" | sed 's/@[23]x//g' | sort -u

# Search for usage in code
grep -r "asset_name" Project\ Dolly/
```

---

**Total Assets**: ~800+ files across all folders
**Total Size**: ~200MB (estimated)

