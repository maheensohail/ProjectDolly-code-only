# Architecture & Specs Synthesis

This document consolidates the project’s current reference sources:
- Image References (authoritative for IA order, layout fidelity)
- Extracted PDF specs (IG Design System, IG Navigation)
- IGSandbox (SwiftUI) reference (structure, behaviors)

## Information Architecture
- Tabs (prioritize Image References): Home → Explore → Reels → Direct (IGD) → Profile
- Swipeable tabs with custom tab bar; reselection → scroll-to-top on Home
- Create on Home (top-left), centered wordmark

## Device & Canvas
- Detected screenshots: 1125×2436 px (likely 3× scale iPhone 11/12/13/14 non‑Pro)
- Convert screenshot pixel spacing to points by dividing by 3 when needed

## Navigation & Chrome (from Reels Second Navigation.pdf; Image refs win on conflicts)
- Outer margins: 12–16 pt
- Header alignment: centered logo; back-scroll adds chevron
- Badging timing: entries at 1s; potential resolves at 4s or 10s (see approaches)
- Avatar size: 32 pt with 1 pt stroke (tertiary); common icon ~20–22 pt
- Example paddings: 4–9.5 pt ranges; common 6–8 pt
- Colors: #000, #FFF; BG thin material iOS; example blur/opacity 2B3036 / 60%

## Cross-Referenced Artifacts
- Specs: Docs/Analysis/CROSSREF_SPECS.md, .json
- Image OCR and summaries: Docs/Extracted/Image References/*, Docs/Analysis/per_doc/*
- IGSandbox references: Docs/References/IGSandbox_All.swift, IGSandbox_README.md

## Implementation Notes
- Prefer tokens (spacing/typography/color) via DesignSystem.swift; avoid magic numbers
- Define header heights, tab bar item sizes, and paddings in points; keep device-agnostic, then adjust per scale
- For conflicts in tab order, top nav glyphs, and architecture, follow Image References

