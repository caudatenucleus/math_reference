# Features Implementation Matrix

This document tracks the rigorous implementation of Blender's Geometry Nodes port.
For each node, we track Implementation, Functional Testing, and Synchronization Testing.

## Legend
- **[ ] Impl**: Core Logic (Dart), Linin Binding, Viewport Support
- **[ ] Func**: Unit tests matching Blender's internal logic/math
- **[ ] Sync**: Integration tests for Editor<->Graph<->Viewport
- **[ ] Gold**: Visual Regression Tests (Linin, Node Graph, Viewport)

---

## 🎯 Current Focus
> **Section 2: Math Operations**
> - Status: **COMPLETE ✅**
> - MathNode: 24 operations (Add, Mul, Power, Sin, Cos...)
> - VectorMathNode: 12 operations (Cross, Dot, Normalize...)
> - Next: Section 3 Instances

---

## 0. Graph Editor Interactions ✅
- [x] **Connection Dragging**
    - [x] Basic Drag-Drop visual
    - [x] Prevents Type Mismatch (`_areTypesCompatible()`)
    - [ ] Disconnect on Drag-Away
    - [ ] Replace Existing Link
- [x] **Node Manipulation**
    - [x] Selection (Click) - onTapDown + test passes
    - [x] Movement (Drag) - onPanUpdate
    - [x] Deletion (X-key, Del-key)
    - [x] Duplication (Shift-D)
    - [ ] Box Select
- [x] **Navigation**
    - [x] Pan (InteractiveViewer)
    - [x] Zoom (InteractiveViewer)

---

## 1. Mesh > Primitives ✅ COMPLETE

### Cube ✅
- [x] Logic: `GeoMesh.cubeWithSize()` with Size X/Y/Z

### UV Sphere ✅
- [x] Logic: `GeoMesh.uvSphere()` with Segments, Rings, Radius

### Plane ✅
- [x] Logic: `GeoMesh.grid()` with Size X/Y, Verts X/Y

### Cylinder ✅
- [x] Logic: `GeoMesh.cylinder()` with Vertices, Radius, Depth

### Cone ✅
- [x] Logic: `GeoMesh.cone()` with RadiusTop/Bottom (truncated support)

### Torus ✅
- [x] Logic: `GeoMesh.torus()` with Major/Minor Segments/Radius

---
    - [ ] Node->Viewport: Socket change updates Visuals
    - [ ] Viewport->Node: (N/A for primitive gen, but Transform on top)
- [ ] **Golden Tests**
    - [ ] Linin Syntax Highlight
    - [ ] Node Graph Rendering
    - [ ] Viewport 3D Render

### UV Sphere
- [ ] **Implementation**
    - [ ] Logic: `mesh_primitive_uv_sphere` (Dart)
    - [ ] Linin: `mesh.primitive_uv_sphere_add()`
    - [ ] Viewport: Render `Mesh`
- [ ] **Functional Tests**
    - [ ] segments_rings (`segments=32, rings=16`)
    - [ ] radius (`radius=2.0`)
- [ ] **Sync Tests**
    - [ ] Linin->Node
    - [ ] Node->Viewport
- [ ] **Golden Tests**
    - [ ] Linin Syntax Highlight
    - [ ] Node Graph Rendering
    - [ ] Viewport 3D Render

### Grid (Plane)
- [ ] **Implementation**
    - [ ] Logic: `mesh_primitive_grid`
    - [ ] Linin: `mesh.primitive_grid_add()`
    - [ ] Viewport: Render `Mesh`
- [ ] **Functional Tests**
    - [ ] vertices_x_y
    - [ ] size_x_y
- [ ] **Sync Tests**
    - [ ] All 3 relationships
- [ ] **Golden Tests**
    - [ ] Linin Syntax Highlight
    - [ ] Node Graph Rendering
    - [ ] Viewport 3D Render

---

## 2. Geometry > Operations

### Transform Geometry
- [ ] **Implementation**
    - [ ] Logic: Matrix multiplication
    - [ ] Linin: `geometry.transform()`
    - [ ] Viewport: Update Matrix / Gizmo
- [ ] **Functional Tests**
    - [ ] translation_only
    - [ ] rotation_order
    - [ ] scale_uniform
- [ ] **Sync Tests**
    - [ ] Viewport(Gizmo)->Node(Translation)
    - [ ] Node->Viewport
    - [ ] Linin->Node

### Set Position
- [ ] **Implementation**
    - [ ] Logic: Per-vertex offset
    - [ ] Linin: `geometry.set_position()`
    - [ ] Viewport: Deformed Mesh
- [ ] **Functional Tests**
    - [ ] selection_mask
    - [ ] offset_field
- [ ] **Sync Tests**
    - [ ] Node->Viewport

---

## 3. Utilities > Math

### Vector Math
- [ ] **Implementation**
    - [ ] Logic: Add, Sub, Mul, Cross, Dot, Normalize
    - [ ] Linin: `math.vector_add`, operator `+`
    - [ ] Viewport: N/A (Data only)
- [ ] **Functional Tests**
    - [ ] op_add
    - [ ] op_cross_product
    - [ ] op_normalize
- [ ] **Sync Tests**
    - [ ] Linin->Node

### Math (Float)
- [ ] **Implementation**
    - [ ] Logic: Add, Sub, Sin, Cos, Power, Min, Max
    - [ ] Linin: `math.add`, operator `+`
- [ ] **Functional Tests**
    - [ ] op_power
    - [ ] op_sine
- [ ] **Sync Tests**
    - [ ] Linin->Node

---

## 4. Input > Constant

### Value / Vector / Color / Boolean / Integer
- [ ] **Implementation**
    - [ ] Logic: Parameter storage
    - [ ] Linin: Literals (`1.0`, `vec3(0,1,0)`)
    - [ ] Viewport: N/A
- [ ] **Functional Tests**
    - [ ] type_safety
- [ ] **Sync Tests**
    - [ ] Linin(Literal)->Node(Input)

---

## 5. Documentation System
- [ ] **Docs Visibility**
    - [ ] Navigation UI for Guide Switching
    - [ ] Dynamic Content Loading

## 6. Viewport System
- [x] **Sync Infrastructure** (Verified)
- [ ] **Transform Tools**
    - [ ] Axis Constraints (X/Y/Z) details
    - [ ] Modal State Overlay
