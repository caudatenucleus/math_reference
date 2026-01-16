# Geometry Nodes User Guide 📘

Welcome to the **Geometry Nodes Engine**, a procedural content generation tool for creating complex 3D models and simulations. This guide covers everything from basic navigation to advanced node workflows.

---

## 1. Getting Started

### The Interface
The editor is divided into three main areas:

1.  **3D Viewport (Left)**: Your real-time preview window.
    *   **Orbit**: `Alt + Left Drag`
    *   **Pan**: `Alt + Shift + Left Drag`
    *   **Zoom**: `Scroll Wheel`
    *   **Toggle Overlay**: Click the "Performance" icon to see FPS and Primitive counts.

2.  **Node Graph (Center)**: The logic canvas.
    *   Nodes represent operations.
    *   Links represent data flow.
    *   Data flows from **Left (Inputs)** to **Right (Outputs)**.

3.  **Attribute Inspector (Right)**: Property editor.
    *   Select any node to view its inputs.
    *   Edit values directly without connecting external nodes.
    *   See the raw data type of sockets.

### Basic Workflow
1.  **Add a Node**: Press `Shift + A` to open the search palette. Type "Cube" and press Enter.
2.  **Connect output**: Drag from the **Geometry** dot on the *Cube* node.
3.  **Connect input**: Drop onto the **Geometry** dot of the *Group Output* node.
4.  **Result**: A cube appears in the viewport!

---

## 2. Shortcuts & Navigation

| Category | Shortcut | Action |
| :--- | :--- | :--- |
| **General** | `Shift + A` | **Add Node** (Fuzzy Search Palette) |
| | `Ctrl + Z` | Undo |
| | `Ctrl + Shift + Z` | Redo |
| **Graph** | `Middle Mouse` | Pan the Graph Canvas |
| | `Scroll Wheel` | Zoom In/Out |
| | `Left Click` | Select Node |
| | `Drag Node` | Move Node |
| | `Delete` | Delete Selected Node (Coming Soon) |
| **Viewport** | `Alt + Drag` | Orbit View |
| | `Alt + Shift + Drag` | Pan View |
| | `F` | Focus Selected Object (Coming Soon) |

---

## 3. Node Reference

### 🧊 Geometry Primitives
Generate base meshes.
*   **Cube**: Standard 1x1x1 cube.
*   **Grid**: Flat plane with adjustable subdivisions (Vertices X/Y).
*   **UV Sphere**: Sphere with Latitude/Longitude segments.
*   **Curve Line**: Simple poly-line between two points.
*   **Curve Circle**: Closed circular spline.

### 📐 Transformation
Modify position, rotation, and scale.
*   **Transform**: Apply static translation, rotation, and scale.
*   **Set Position**: deform geometry using Fields (e.g., Noise).
    *   *Inputs*: `Geometry`, `Offset` (Vector Field).
*   **Deform**: Simple modifiers like Bend, Twist, and Taper.

### 🌿 Instancing & Scattering
create thousands of copies efficiently.
*   **Distribute Points on Faces**: Generate points on the surface of a mesh.
    *   *Modes*: Random, Poisson Disk (Non-overlapping).
*   **Instance on Points**: Place a mesh (Instance) on every point.
*   **Realize Instances**: Convert instances into real geometry (required for deforming instances).
*   **Join Geometry**: Merge multiple geometry streams into one.

### 🔢 Fields & Math
Lazy-evaluated functions applied per-element (vertex/point).
*   **Math**: Float operations (Add, Subtract, Multiply, Min, Max).
*   **Vector Math**: Vector operations (Add, Cross, Dot, Normalize).
*   **Combine XYZ**: Create a Vector from 3 Floats.
*   **Noise Texture**: Generate Perlin noise based on position.
*   **Physics Modifier**: Simulate gravity and velocity over time.
*   **Scene Time**: Get the current `Frame` or `Seconds` for animation.

---

## 4. Common Workflows

### 🌳 Scattering Grassy Terrain
1.  **Grid Node**: High resolution (Vertices X/Y = 100).
2.  **Set Position**: Use **Noise Texture** -> **Combine XYZ** (Z only) -> **Offset** to create hills.
3.  **Distribute Points on Faces**: Connect the deformed grid. Set density high.
4.  **Instance on Points**:
    *   *Points*: From Distribute node.
    *   *Instance*: A simple **Curve Line** (Grass blade).
    *   *Rotation*: Randomize slightly.
5.  **Join Geometry**: Combine the Terrain Grid and the Grass Instances.
6.  **Output**: Connect to Group Output.

### 🌊 Animated Waves
1.  **Grid Node**: Resolution 50x50.
2.  **Set Position**:
    *   Connect **Generic Math** (Add) to **Offset**.
    *   **Math Input A**: **Position** (Field).
    *   **Math Input B**: **Scene Time** (Seconds) -> **Math** (Multiply speed).
    *   Pass this time-shifted coordinate into **Noise Texture**.
3.  **Result**: The noise pattern moves over time, creating "ripples".

---

## 5. Troubleshooting

### ❓ "My Mesh is Pink/Invisible"
*   **Check Output**: Is the node chain connected to `Group Output`?
*   **Check Realize**: If deforming instances, you MUST use `Realize Instances` first.
*   **Values**: Check if `Scale` is 0.0 or `Density` is 0.

### ❓ "Performance is Slow"
*   **Primitive Count**: Check the overlay. >100k triangles can slow down the software renderer.
*   **Grid Resolution**: Lower the `Vertices X/Y` on your Grid node.
*   **Scatter Density**: Reduce density in `Distribute Points`.

### ❓ "Undo Didn't Work"
*   Undo tracks: Add, Remove, Move, Link, and Inspector changes.
*   Viewport camera movement is NOT undone (it's separate).

---

*Need more help? Check `geometry_nodes_design_doc.md` for architectural details.*
