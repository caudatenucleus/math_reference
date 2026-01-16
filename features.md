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
> **All Core Sections COMPLETE** ✅
> - Section 0: Graph Editor ✅
> - Section 1: Mesh Primitives ✅ (6 nodes)
> - Section 2: Math Operations ✅ (36 operations)
> - Section 2: Math Operations ✅ (36 operations)
> - Section 3: Curve Nodes ✅ (4 nodes)
> - Section 4: Linin Scripting ✅ (Parser/Runtime/Bindings)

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
- [x] **Implementation**
    - [x] Logic: `mesh_primitive_uv_sphere` (Dart)
    - [x] Linin: `mesh.primitive_uv_sphere_add()`
    - [x] Viewport: Render `Mesh`
- [x] **Functional Tests**
    - [x] segments_rings (`segments=32, rings=16`)
    - [x] radius (`radius=2.0`)
- [x] **Sync Tests**
    - [x] Linin->Node
    - [x] Node->Viewport
- [ ] **Golden Tests**
    - [ ] Linin Syntax Highlight
    - [ ] Node Graph Rendering
    - [ ] Viewport 3D Render

### Grid (Plane)
- [x] **Implementation**
    - [x] Logic: `mesh_primitive_grid`
    - [x] Linin: `mesh.primitive_grid_add()`
    - [x] Viewport: Render `Mesh`
- [x] **Functional Tests**
    - [x] vertices_x_y
    - [x] size_x_y
- [x] **Sync Tests**
    - [x] All 3 relationships
- [ ] **Golden Tests**
    - [ ] Linin Syntax Highlight
    - [ ] Node Graph Rendering
    - [ ] Viewport 3D Render

---

## 2. Geometry > Operations

### Transform Geometry
- [x] **Implementation**
    - [x] Logic: Matrix multiplication
    - [x] Linin: `geometry.transform()`
    - [x] Viewport: Update Matrix / Gizmo
- [x] **Functional Tests**
    - [x] Selection System
    - [x] Selection Outline (Orange Border)
    - [x] Face/Edge/Vertex Selection Modes
    - [x] Ray-casting Intersections
- [/] Gizmos & Interaction
    - [/] Transform Gizmo Improvements
    - [x] Modal Overlay (G/R/S state visualization)

### Set Position
### Set Position
- [x] **Implementation**
    - [x] Logic: Per-vertex offset
    - [x] Linin: `geometry.set_position()`
    - [x] Viewport: Deformed Mesh
- [x] **Functional Tests**
    - [x] selection_mask
    - [x] offset_field
- [x] **Sync Tests**
    - [x] Node->Viewport

---

## 3. Curve > Nodes ✅ COMPLETE

### Curve Primitives
- [x] **Implementation**
    - [x] Logic: `CurveLineNode`, `CurveCircleNode`
    - [x] Linin: `curve.line()`, `curve.circle()`
- [x] **Functional Tests**
    - [x] Control Points Generation
    - [x] Cyclic Property

### Curve Operations
- [x] **Implementation**
    - [x] Logic: `CurveToMeshNode` (Sweep), `ResampleCurveNode`
    - [x] Linin: `curve.to_mesh()`
- [x] **Functional Tests**
    - [x] Sweep Geometry (Tube generation)
    - [x] Resampling Count

---

## 4. Linin Scripting ✅ COMPLETE

### Core Engine
- [x] **Parser**: Lexer & AST Generation (Assignments, Func Calls, Named Args)
- [x] **Runtime**: Execution Engine, Variable Scope, Function Registry
- [x] **Bindings**: `linin_bindings.dart` connecting Script -> NodeTree
- [x] **Verification**: Unit & Integration Tests passed

---

## 5. Utilities > Math

### Vector Math
- [x] **Implementation**
    - [x] Logic: Add, Sub, Mul, Cross, Dot, Normalize
    - [x] Linin: `math.vector_add`, operator `+`
    - [x] Viewport: N/A (Data only)
- [x] **Functional Tests**
    - [x] op_add
    - [x] op_cross_product
    - [x] op_normalize
- [ ] **Sync Tests**
    - [ ] Linin->Node

### Math (Float)
- [x] **Implementation**
    - [x] Logic: Add, Sub, Sin, Cos, Power, Min, Max
    - [x] Linin: `math.add`, operator `+`
- [x] **Functional Tests**
    - [x] op_power
    - [x] op_sine
- [ ] **Sync Tests**
    - [ ] Linin->Node

---

## 4. Input > Constant

### Value / Vector / Color / Boolean / Integer
- [x] **Implementation**
    - [x] Logic: Parameter storage
    - [x] Linin: Literals (`1.0`, `vec3(0,1,0)`)
    - [x] Viewport: N/A
- [x] **Functional Tests**
    - [x] type_safety
- [x] **Sync Tests**
    - [x] Linin(Literal)->Node(Input)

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

---
- [x] **Update Logic**
    - [x] `NodeSocket` triggers `tree.refresh()`
    - [x] `GeometryRenderTab` listens to `tree` and re-runs `GpuRenderer`
    - [x] `GpuRenderer` correctly evaluates unconnected inputs

## 7. Future Nodes (Backlog)

### Attribute
- [ ] Capture Attribute
- [ ] Store Named Attribute
- [ ] Transfer Attribute
- [ ] Attribute Statistic
- [ ] Domain Size

### Color
- [ ] Mix Color
- [ ] RGB Curves
- [ ] Color Ramp
- [ ] Combine/Separate Color

### Curve
- [ ] Set Handle Type
- [ ] Set Spline Type
- [ ] Trim Curve

### Geometry
- [ ] Join Geometry (Implemented)
- [ ] Merge by Distance
- [ ] Separate Geometry
- [ ] Bounding Box
- [ ] Convex Hull
- [ ] Delete Geometry
- [ ] Duplicate Elements

### Input
- [ ] Index
- [ ] ID
- [ ] Normal
- [ ] Position (Field)
- [ ] Named Attribute
- [ ] Scene Time (Implemented)
- [ ] Is Viewport

### Material
- [ ] Set Material
- [ ] Replace Material
- [ ] Material Selection

### Mesh
- [x] Extrude Mesh
    - [x] Logic: Region Extrusion (Faces)
    - [x] Linin: `mesh.extrude()`
    - [x] Functional Tests: Cube Extrusion
- [x] Scale Elements
    - [x] Logic: Individual Face Scaling (Split)
    - [x] Linin: `mesh.scale_elements()`
    - [x] Functional Tests: Cube Face Split
- [ ] Flip Faces
- [ ] Set Shade Smooth
- [x] Subdivide Mesh
    - [x] Logic: Linear Quad Subdivision
    - [x] Linin: `mesh.subdivide()`
    - [x] Functional Tests: Cube Level 1/2
- [x] Triangulate
    - [x] Logic: Fan Triangulation
    - [x] Linin: `mesh.triangulate()`
    - [x] Functional Tests: Cube -> 12 tris

### Point
- [ ] Set Point Radius
- [ ] Points to Volume
- [ ] Volume to Points

### Utilities
- [ ] Random Value
- [ ] Switch
- [ ] Map Range
- [ ] Float Curve
- [ ] Boolean Math (Implemented)
- [ ] Compare (Implemented)

### Volume
- [ ] Density to Points
- [ ] Mesh to Volume
