# Design Philosophy & Guiding Principles

> **Save this document permanently. Refer to it in all future development.**

---

## Core Philosophy

### Understanding Through Intuition
- **Dead simple metaphorical explanations** first
- **Intuitive explanations** that create beautiful understanding
- Formal rigor **alongside** intuition, never replacing it

### Everything is Labeled
- Every concept, word, formula, visualization is a labeled object
- Labels enable **cross-referencing** and **navigation**
- Even words like "converges" are clickable → jumps to Convergence section

---

## Working Ethic

### Understanding Through Intuitive Visualization
> We provide visualization tools for **every label** out there.

- Multiple visualizations per concept
- Each visualization explained thoroughly
- Types of visualizations:
  1. **Graphical** - 2D/3D graphs, plots
  2. **Geometrical** - Shapes, transforms, constructions
  3. **Simulations** - Dynamic, physics-based, interactive

---

## Content Hierarchy

```
Subject (e.g., Analysis)
  └── Section (e.g., Convergence)
       └── Blocks:
           ├── Introduction
           ├── General Explanation
           ├── Definition
           ├── Axiom
           ├── Theorem
           ├── Proposition
           ├── Corollary
           ├── Lemma
           ├── Insight
           ├── Intuition
           ├── Example
           ├── Formula
           ├── Proof
           └── Interactive Visualization
```

---

## Label System Requirements

### Label Categories
1. **Object Type** - Definition, Theorem, Axiom, etc.
2. **Proper Noun** - "Fundamental Theorem of Calculus"
3. **Subject** - Which subject it belongs to
4. **Section** - Which section it belongs to
5. **Cross-references** - Other concepts it uses
6. **Researchers** - Historical figures who invented/discovered it
7. **Time Period** - When it was developed
8. **Awards** - Nobel Prize, Fields Medal associations
9. **Problems** - Hilbert Problems, Millennium Problems
10. **User-created** - Custom user labels

### Label Display Rules
- Subject labels: **Fully displayed**
- Section labels: **Fully displayed**
- Block labels: **Expandable next to title**
- Cross-reference labels: **Show when using external knowledge**
- All labels: **Color-coded by category**

### Label Interaction
- **Clicking any label** → navigates to that label's filtered results
- **Label Search** → always accessible
- **Mix & exclude** labels for custom filtering
- Quick access: All Visualizations, All Formulas, All Definitions, etc.

---

## Visualization Requirements

### Every Visualization Must Have
- ✅ **Reset button** - Returns to initial state
- ✅ **Fullscreen option** - Expands to fill screen
- ✅ **Parameter toggles** - In fullscreen mode
- ✅ **Smooth animations** - Spring physics, no jank

### Gesture Requirements
- ❌ NO fast swipe - Replace with **grab-and-drag**
- ✅ **Follow mouse/finger** naturally
- ✅ **Pinch and pan** for zooming
- ✅ **Scroll pass-through** - Page scrolls over graphs
- ✅ All movements smooth with momentum

---

## Mathematical Icons

### Subject/Section Icons
- **Custom mathematical animations** that represent the concept
- Example: Analysis → ε-δ limit animation, integral filling
- Example: Fractals → Mandelbrot zoom
- **Clickable** → expands to fullscreen interactive
- **Have their own labels**

---

## Navigation Requirements

### Home Screen
- Quick Label Filters: Visualizations, Formulas, Definitions
- Subject grid with animated icons
- Label Search always at top
- File browser (IntelliJ-style tree)

### Breadcrumbs
- Show current location at all times
- Format: `Subject > Section > Block`
- Clickable at each level

### File Browser
- IntelliJ IDE-style tree navigation
- User can create folders (which are labels)
- Saved Labels section

---

## User Features

### Custom Labels
- Create, edit, delete labels
- Color coding
- Assign to any content
- Save to folders
- Export/import

---

## Text Rendering Requirements

> CAUTION: These have been problematic. Double-check every implementation.

### LaTeX
- Must render properly in ALL block types
- Test with complex formulas

### Bold Text
- **Never show `**` in rendered output**
- Parse markdown correctly

### Clickable Concepts
- Words referencing other concepts are links
- Format: `[[label:concept_id|display text]]`

---

## Content Richness Principle

> **Never remove existing content.**

- Merge all scattered content into the new structure
- Every existing chapter, section, visualizer → migrated
- Add labels to enhance, not replace

---

## Quality Standards

### For Visualizations
- Professional, polished appearance
- Smooth 60fps animations
- Intuitive controls
- Educational value clear

### For Content
- Rigorous but accessible
- Multiple explanation styles
- Complete label coverage
- Historical context

---

*Last updated: 2026-01-08*
