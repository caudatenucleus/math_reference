# 3D Viewport User Documentation

This document describes all 3D viewport functionality in the Math Reference application's Geometry Nodes viewer.

## Table of Contents
- [Navigation](#navigation)
- [View Gizmo](#view-gizmo)
- [Projection Modes](#projection-modes)
- [Keyboard Shortcuts](#keyboard-shortcuts)
- [Mouse Controls](#mouse-controls)
- [Trackpad/Touch Gestures](#trackpadtouch-gestures)
- [Future Features](#future-features)

---

## Navigation

The 3D viewport uses a spherical camera orbit system. The camera always looks at a target point and orbits around it.

### Orbit (Rotate View)
Orbiting rotates the camera around the center of the scene.

| Method | Control |
|--------|---------|
| Keyboard | `Numpad 2/4/6/8` |
| Mouse | `Alt + Left-click drag` |
| Gizmo | Drag on the view gizmo sphere |
| Trackpad | Two-finger drag |

- **Numpad 2**: Orbit down (increase theta)
- **Numpad 8**: Orbit up (decrease theta)
- **Numpad 4**: Orbit left (decrease phi)
- **Numpad 6**: Orbit right (increase phi)

### Pan (Move View)
Panning moves the camera target point, effectively sliding the entire scene.

| Method | Control |
|--------|---------|
| Keyboard | `Ctrl + Numpad 2/4/6/8` |
| Mouse | `Shift + Alt + Left-click drag` |
| Gizmo | Drag the Pan button (open_with icon) |

- **Ctrl+Numpad 2**: Pan down
- **Ctrl+Numpad 8**: Pan up
- **Ctrl+Numpad 4**: Pan left
- **Ctrl+Numpad 6**: Pan right

### Zoom
Zooming changes the distance from the camera to the target.

| Method | Control |
|--------|---------|
| Keyboard | `Numpad +/-` |
| Mouse | `Ctrl + Left-click drag` (vertical) |
| Scroll wheel | Vertical scroll |
| Gizmo | Drag the Zoom button (zoom_in icon) |
| Trackpad | Pinch gesture |

### Frame All / Reset View
| Method | Control |
|--------|---------|
| Keyboard | `Home` |
| Gizmo | Camera button (videocam icon) |

Resets the camera to the default 45° view with no pan offset.

---

## View Gizmo

The View Gizmo is located in the top-right corner of the viewport. It shows the current camera orientation and allows quick navigation.

### Gizmo Components
```
    [View Gizmo Sphere]  ← Shows X/Y/Z axes with numpad shortcuts
         |
    [Zoom Button]        ← Drag up/down to zoom
    [Pan Button]         ← Drag to pan
    [Camera Button]      ← Reset view
    [Projection Button]  ← Toggle perspective/orthographic
```

### Gizmo Sphere
- **Hover**: Shows a translucent sphere indicating the interactive area
- **Drag**: Orbits the view (same as Alt+drag)
- **Click Axis**: Snaps to that axis view (same as Numpad 1/3/7)

### Axis Labels
| Axis | Color | Numpad |
|------|-------|--------|
| X (Right) | Red | 3 |
| Y (Top) | Green | 7 |
| Z (Front) | Blue | 1 |

### View Alignment (Numpad Keys)
| Key | View | With Ctrl |
|-----|------|-----------|
| `Numpad 1` | Front (+Z) | Back (-Z) |
| `Numpad 3` | Right (+X) | Left (-X) |
| `Numpad 7` | Top (+Y) | Bottom (-Y) |
| `Numpad 9` | Opposite (180° rotation) | - |

---

## Projection Modes

The viewport supports two projection modes:

### Perspective Projection (Default)
- Distant objects appear smaller (natural human vision)
- Better for visualizing 3D depth
- Used for final renders

### Orthographic Projection
- Objects stay the same size regardless of distance
- Useful for technical/architectural work
- Easier to judge proportions and alignments

### Toggle Projection
| Method | Control |
|--------|---------|
| Keyboard | `Numpad 5` or `5` |
| Gizmo | Grid button (toggles icon) |

The current mode is shown in the top-left viewport info text:
- "User Perspective" or "User Orthographic"

---

## Keyboard Shortcuts

### View Navigation
| Key | Action |
|-----|--------|
| `Numpad 1` | Front view |
| `Ctrl+Numpad 1` | Back view |
| `Numpad 3` | Right view |
| `Ctrl+Numpad 3` | Left view |
| `Numpad 7` | Top view |
| `Ctrl+Numpad 7` | Bottom view |
| `Numpad 9` | Opposite view (180°) |
| `Numpad 5` | Toggle perspective/orthographic |
| `Numpad 2` | Orbit down |
| `Numpad 8` | Orbit up |
| `Numpad 4` | Orbit left |
| `Numpad 6` | Orbit right |
| `Numpad +` | Zoom in |
| `Numpad -` | Zoom out |
| `Home` | Frame all (reset view) |
| `Numpad .` | Center view |

### Mode Toggle
| Key | Action |
|-----|--------|
| `Tab` | Toggle Object/Edit mode |

### Key Repeat Acceleration
Holding navigation keys accelerates movement progressively (1x → 5x).

---

## Mouse Controls

| Modifier + Button | Action |
|-------------------|--------|
| `Alt + LMB drag` | Orbit |
| `Shift + Alt + LMB drag` | Pan |
| `Ctrl + LMB drag` | Zoom (vertical) |
| `Scroll wheel` | Zoom |

---

## Trackpad/Touch Gestures

| Gesture | Action |
|---------|--------|
| Two-finger drag | Orbit |
| Pinch | Zoom |

---

## Display Options

### Grid and Axes
The viewport shows:
- **Grid Floor**: White semi-transparent grid on the XZ plane
- **Positive Axes**: Thick colored lines (X=Red, Y=Green, Z=Blue)
- **Negative Axes**: Thin colored lines (same colors)

Toggle in the header dropdown menu.

### Render Modes
| Mode | Description |
|------|-------------|
| Solid | Gray gradient shading |
| Wireframe | White edge lines only |
| Rendered | Full vertex colors |
| Cyber | Neon glow effect |

---

## 3D Cursor

The 3D Cursor is a point in 3D space used for object placement and as a reference point for transformations.

### Placement
| Method | Control |
|--------|---------|
| Mouse | `Shift + Right-click` |

Click with `Shift + RMB` to place the cursor on the XZ plane (Y=0) at the clicked position.

### Visual
The 3D Cursor is displayed as:
- **Crosshair**: RGB colored axes (X=Red, Y=Green, Z=Blue)
- **Center circle**: White outline with red dot

---

## Object Selection

Click on objects to select/deselect them.

### Selection Controls
| Action | Control |
|--------|---------|
| Select/Deselect | `Left-click` on object |
| Deselect All | `Left-click` on empty space |

### Selection Visual
When selected, objects show:
- **Orange edge wireframe** (polygon edges, no diagonals)
- **Orange vertex dots** at each corner
- **Orange origin dot** at object center

---

## Transform Orientation

The Transform Orientation determines the alignment of transform gizmo axes. Select from the header dropdown.

| Orientation | Description |
|-------------|-------------|
| **Global** | World-aligned axes (X=Right, Y=Up, Z=Forward) |
| **Local** | Aligned to selected object's rotation |
| **Normal** | Z-axis aligned to surface normal (Edit Mode) |
| **Gimbal** | Shows rotation axis order for Euler modes |
| **View** | Aligned to current camera view |
| **Cursor** | Aligned to 3D cursor orientation |

---

## Transform Pivot Point

The Pivot Point determines the center of rotation/scaling. Select from the header dropdown.

| Pivot | Description |
|-------|-------------|
| **Bounding Box Center** | Center of selection's bounding box |
| **3D Cursor** | Uses 3D cursor position |
| **Individual Origins** | Each object transforms around its own origin |
| **Median Point** | Average position of all selected elements |
| **Active Element** | Uses the active (last selected) element |

---

## Local View

Local View isolates the selected object, hiding all other objects in the scene. This is useful for focusing on specific geometry without distractions.

### Toggle Local View
| Method | Control |
|--------|---------|
| Keyboard | `Numpad /` or `/` |

**Requirements:**
- An object must be **selected** to enter Local View
- Press again to exit Local View

### Visual Indicator
When in Local View, an **orange "LOCAL VIEW" badge** appears in the top-left viewport info.

---

## Snap Controls

Snap controls allow precise positioning of objects during transformation.

### Interface
- **Magnet Icon**: Toggle snapping on/off
- **Snap Mode Dropdown**: Select snapping target:
  - **Increment**: Snap to grid increments
  - **Vertex**: Snap to mesh vertices
  - **Edge**: Snap to mesh edges
  - **Face**: Snap to mesh faces
  - **Grid**: Snap to grid lines

**Note:** Currently, the UI controls are implemented. Actual snapping logic during transformation will be added in a future update.

---

---

## Cursor Warping (Linux Only)

When dragging gizmo buttons (Zoom/Pan), if the cursor reaches the screen edge, it will warp to the opposite edge for infinite drag. This requires a native build (not hot restart).

---

*Last updated: 2026-01-12*
