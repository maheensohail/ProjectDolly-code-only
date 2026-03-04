# Stories Viewer Merge Review Checklist

**Reviewer:** Base Template Team  
**Submitter:** Leonard Jung (Stories DRI)  
**Feature:** Stories Viewer Modal Experience

---

## 📋 Phase 1: Initial Review (Before Code Changes)

### **File Structure Check**
- [ ] All Stories files are in `Surfaces/Stories/` directory
- [ ] No files modified outside of `Surfaces/Stories/` (except approved integration points)
- [ ] Component files are properly separated (not one giant file)
- [ ] File names follow existing convention (PascalCase, descriptive)

### **Asset Check**
- [ ] Stories images in `Assets/Stories/` subdirectory
- [ ] Icons follow naming convention (`icon-name.png`, `@2x`, `@3x`)
- [ ] No duplicate assets from existing folders
- [ ] No assets in wrong directories

---

## 🎨 Phase 2: Design System Compliance

### **Colors**
- [ ] **NO hardcoded hex colors** (e.g., `Color(hex: "...")`)
- [ ] **NO Asset Catalog colors** (e.g., `Color("CustomColor")`)
- [ ] **ALL colors use IGColor tokens**
- [ ] If new colors needed, document them for design system addition

**Find violations:**
```swift
// ❌ BAD
Color(hex: "FFFFFF")
Color("MyColor")
Color(red: 1, green: 1, blue: 1)

// ✅ GOOD
IGColor.background
IGColor.textPrimary
```

---

### **Typography**
- [ ] **NO custom font definitions** (e.g., `.font(.system(size: X))`)
- [ ] **ALL text uses IGTypography tokens**
- [ ] Font sizes match existing tokens (or request new ones)

**Find violations:**
```swift
// ❌ BAD
.font(.system(size: 16, weight: .bold))
.font(.custom("SFPro", size: 14))

// ✅ GOOD
.font(IGTypography.body1Bold)
.font(IGTypography.heading1)
```

---

### **Spacing**
- [ ] **NO hardcoded padding/spacing** (e.g., `.padding(16)`)
- [ ] **ALL spacing uses IGSpacing tokens**
- [ ] Spacing values match existing tokens (or request new ones)

**Find violations:**
```swift
// ❌ BAD
.padding(16)
.padding(.horizontal, 20)
VStack(spacing: 12)

// ✅ GOOD
.padding(IGSpacing.large)
.padding(.horizontal, IGSpacing.xLarge)
VStack(spacing: IGSpacing.medium)
```

---

### **Sizing**
- [ ] **NO hardcoded frame sizes** for common elements
- [ ] **Avatars use IGSize.avatar tokens**
- [ ] **Icons use IGSize.icon tokens**
- [ ] **Buttons use IGSize.buttonHeight**

**Find violations:**
```swift
// ❌ BAD
.frame(width: 40, height: 40)  // avatar
.frame(width: 24, height: 24)  // icon

// ✅ GOOD
.frame(width: IGSize.avatarMedium, height: IGSize.avatarMedium)
.frame(width: IGSize.iconSize, height: IGSize.iconSize)
```

---

### **Animation**
- [ ] **NO hardcoded animation durations** (e.g., `.animation(.easeInOut(duration: 0.3))`)
- [ ] **ALL animations use IGAnimation tokens**
- [ ] Spring animations follow existing pattern

**Find violations:**
```swift
// ❌ BAD
.animation(.easeInOut(duration: 0.3))
withAnimation(.linear(duration: 0.2))

// ✅ GOOD
.animation(.easeInOut(duration: IGAnimation.standard), value: state)
withAnimation(.easeInOut(duration: IGAnimation.fastOut))
```

---

### **Corner Radius**
- [ ] **NO hardcoded corner radius** (e.g., `.cornerRadius(12)`)
- [ ] **ALL corner radius uses IGCornerRadius tokens**

**Find violations:**
```swift
// ❌ BAD
.cornerRadius(12)
.clipShape(RoundedRectangle(cornerRadius: 16))

// ✅ GOOD
.cornerRadius(IGCornerRadius.medium)
.clipShape(RoundedRectangle(cornerRadius: IGCornerRadius.large))
```

---

## 🏗️ Phase 3: Architecture Compliance

### **State Management**
- [ ] Uses existing `IGAppState` (via `@EnvironmentObject`)
- [ ] **NO new state managers** (e.g., `@StateObject private var viewModel`)
- [ ] **NO separate ObservableObject classes** (unless approved)
- [ ] State changes follow existing patterns

**Find violations:**
```swift
// ❌ BAD
@StateObject private var storiesViewModel = StoriesViewModel()
class StoriesManager: ObservableObject { ... }

// ✅ GOOD
@EnvironmentObject var app: IGAppState
// State added to IGAppState
```

---

### **File Organization**
- [ ] Files are in correct directory (`Surfaces/Stories/`)
- [ ] Each file has single responsibility
- [ ] File names match component names
- [ ] Proper header comments

**Required header format:**
```swift
//
//  ComponentName.swift
//  Project Dolly
//
//  Brief description of component purpose.
//
```

---

### **Navigation/Presentation**
- [ ] Stories viewer presented via `.fullScreenCover()` or `.sheet()`
- [ ] Uses existing presentation patterns
- [ ] Dismissal handled properly
- [ ] No custom navigation controllers

---

## 💻 Phase 4: Code Quality

### **SwiftUI Best Practices**
- [ ] **NO force unwraps** (except in safe contexts like mock data)
- [ ] Proper optional handling (`if let`, `guard let`)
- [ ] View extraction for complex layouts
- [ ] Proper use of `@State`, `@Binding`, `@EnvironmentObject`

**Find violations:**
```swift
// ❌ BAD
let user = users.first!
let image = UIImage(named: "photo")!

// ✅ GOOD
if let user = users.first { ... }
guard let image = UIImage(named: "photo") else { return }
```

---

### **Performance**
- [ ] LazyVStack/LazyHStack for scrolling content
- [ ] Proper use of `Equatable` for complex views
- [ ] No unnecessary state updates
- [ ] Video players properly cleaned up

---

### **Accessibility**
- [ ] Meaningful labels for controls
- [ ] VoiceOver support considered
- [ ] Tap targets at least 44x44pt

---

## 🧪 Phase 5: Testing

### **Manual Testing Checklist**
- [ ] Stories viewer opens from tray
- [ ] Tap to advance story
- [ ] Swipe to next/previous user
- [ ] Progress bars animate correctly
- [ ] Video playback works
- [ ] Dismissal works (swipe down, tap X)
- [ ] Handles edge cases (last story, first story)
- [ ] Dark mode support
- [ ] No console errors/warnings

---

## 🔧 Phase 6: Refactoring Plan

**After initial review, create refactoring tasks:**

### **Tokenization Tasks**
- [ ] List all hardcoded colors → Replace with IGColor
- [ ] List all hardcoded fonts → Replace with IGTypography
- [ ] List all hardcoded spacing → Replace with IGSpacing
- [ ] List all hardcoded sizes → Replace with IGSize
- [ ] List all hardcoded animations → Replace with IGAnimation

### **Architecture Tasks**
- [ ] Move state to IGAppState (if needed)
- [ ] Extract components to separate files
- [ ] Add proper file headers
- [ ] Organize assets properly

### **Code Quality Tasks**
- [ ] Remove force unwraps
- [ ] Add proper error handling
- [ ] Extract complex views
- [ ] Add comments for complex logic

---

## ✅ Phase 7: Final Approval

### **Before Merge:**
- [ ] All design tokens applied
- [ ] Architecture matches existing patterns
- [ ] No files modified outside Stories/ (except approved)
- [ ] Build succeeds with zero warnings
- [ ] Manual testing passed
- [ ] Code review approved

### **Merge Process:**
1. Create feature branch: `feature/stories-viewer`
2. Apply all refactoring changes
3. Test thoroughly
4. Create pull request with summary
5. Final review by base template team
6. Merge to main

---

## 📝 Review Notes Template

```markdown
## Stories Viewer Code Review

**Date:** [Date]
**Reviewer:** [Your Name]
**Status:** ⚠️ Needs Refactoring / ✅ Approved

### Design System Compliance
- Colors: [X violations found]
- Typography: [X violations found]
- Spacing: [X violations found]
- Sizing: [X violations found]
- Animation: [X violations found]

### Architecture Compliance
- State Management: [Issues]
- File Organization: [Issues]
- Navigation: [Issues]

### Code Quality
- Force Unwraps: [Count]
- Performance: [Issues]
- Accessibility: [Issues]

### Refactoring Required
1. [Task 1]
2. [Task 2]
3. [Task 3]

### Estimated Refactoring Time
[X hours]

### Next Steps
1. [Step 1]
2. [Step 2]
```

---

## 🎯 Success Criteria

Stories viewer merge is successful when:

✅ **Zero hardcoded values** - All design tokens used  
✅ **Architecture alignment** - Follows existing patterns  
✅ **File organization** - Properly structured  
✅ **Code quality** - Meets standards  
✅ **Functionality** - Works perfectly  
✅ **No regressions** - Existing features unaffected  

---

**Remember:** We're the base template. We dictate the architecture and design system. Leonard's code should adapt to our standards, not the other way around.

