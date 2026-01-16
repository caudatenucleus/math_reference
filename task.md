# Task Checklist

## 🎯 Current Focus
**Section 5: Viewport Enhancements** - Starting Selection Outline

---

## Section 0: Graph Editor ✅ COMPLETE
- [x] Node Selection (onTapDown, test passes)
- [x] Type Mismatch Prevention
- [x] Node Deletion (X/Del)
- [x] Node Duplication (Shift-D)
- [x] Pan/Zoom (InteractiveViewer)

---

## Section 2: Geometry Operations & Backlog [COMPLETED]
- [x] **Set Position Node**
    - [x] Logic & Linin Binding
    - [x] Functional Tests (geometry_ops_test)
- [x] **Math / Vector Math / Value Nodes**
    - [x] Logic & Linin Binding
    - [x] Functional Tests (math_ops_test)
- [x] **Synchronization**
    - [x] Linin Interpreter Refactor
    - [x] Linin Sync Tests (linin_sync_test)

- [x] **UVSphereNode**
    - [x] Proper spherical geometry (Grid-based with poles)
    - [x] Inputs: Segments, Rings, Radius
    - [x] UV coordinates (Added 'UV Map' socket)
- [x] **PlaneNode**
    - [x] Subdivided grid (GeoMesh.grid)
    - [x] Size X/Y, Verts X/Y inputs
    - [x] UV coordinates (Added 'UV Map' socket)
- [x] **CylinderNode**
    - [x] Separate vertices for Side vs Caps (UV seam handling)
    - [x] Unwrapped Side UVs, Planar Cap UVs
    - [x] UV coordinates (Added 'UV Map' socket)
- [x] **ConeNode**
    - [x] Separate vertices for Side vs Caps (UV seam handling)
    - [x] Apex singularity handling (radiusTop = 0)
    - [x] UV coordinates (Added 'UV Map' socket)
- [x] **TorusNode**
    - [x] Unwrap UVs (Major/Minor segments)
    - [x] Correct seam handling (vertices duplication)
    - [x] UV coordinates (Added 'UV Map' socket)

---

## Section 3: Curve Nodes
- [x] **Curve Primitive Nodes**
    - [x] `CurveLineNode` (Start/End)
    - [x] `CurveCircleNode` (Radius, Resolution)
    - [x] Test Verification
- [x] **Curve Operations**
    - [x] `CurveToMeshNode` (Sweep profile)
    - [x] `ResampleCurveNode` (Count/Length)
    - [x] Test Verification

---

## Section 4: Linin Scripting Language
- [x] **Parser**
    - [x] Lexer (Tokenization)
    - [x] Parser (AST Generation)
    - [x] Unit Tests
- [x] **Runtime**
    - [x] Interpreter / Execution Engine
    - [x] Variable Scope & Environment
    - [x] Function Registry (Bindings to Nodes)
- [x] **Integration**
    - [x] Node Graph Sync (AST -> NodeTree)
    - [x] Integration Tests

---

## Section 5: Viewport Enhancements
- [ ] **Selection System**
    - [ ] Selection Outline (Orange Border)
    - [ ] Face/Edge/Vertex Selection Modes
- [ ] **Gizmos & Interaction**
    - [ ] Transform Gizmo Improvements (Axis Constraints)
    - [ ] Modal Overlay (G/R/S state visualization)

## Deferred Items
- [ ] Box Select
- [ ] G-key modal movement
- [ ] Frame Selected / View All
