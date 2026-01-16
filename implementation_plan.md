# Blender Geometry Nodes Implementation Plan

## Goal
Port Blender's Geometry Nodes system to Flutter with full synchronization between:
1. **Node Graph Editor** - Visual programming interface
2. **Linin Script Editor** - Text-based scripting language
3. **3D Viewport** - Real-time mesh rendering with gizmos

---

## 🎯 Current Status

| Component | Status | Notes |
|-----------|--------|-------|
| Node Graph Editor | ✅ Working | Drag-drop, connections, undo/redo |
| Basic Nodes | ⚠️ Stubs | 54+ nodes defined, most return placeholder |
| Viewport | ✅ Working | Pan, zoom, basic rendering |
| Gizmos | ⚠️ Partial | Transform gizmo exists, needs refinement |
| Selection Sync | ⚠️ Partial | SelectionManager exists, tests flaky |
| Linin Scripting | ❌ Missing | No parser or bindings found |

---

## Phase 1: Mesh Primitives (Priority: HIGH)

### Blender Source Reference
```
blender_reference/source/blender/nodes/geometry/nodes/
├── node_geo_mesh_primitive_cube.cc
├── node_geo_mesh_primitive_uv_sphere.cc
├── node_geo_mesh_primitive_cylinder.cc
├── node_geo_mesh_primitive_cone.cc
├── node_geo_mesh_primitive_grid.cc
└── node_geo_mesh_primitive_torus.cc
```

### Implementation Tasks

#### 1.1 CubeNode (Reference Implementation)
**File**: `lib/screens/geometry_nodes/core/concrete_nodes.dart`
- [x] Node definition with sockets
- [ ] Implement `execute()` with proper vertex generation
- [ ] Add Size X/Y/Z inputs (Blender uses separate axes)
- [ ] Generate UV Map output
- [ ] Test: Verify 8 vertices, 6 faces

#### 1.2 UVSphereNode
**File**: `lib/screens/geometry_nodes/core/primitive_nodes.dart`
- [x] Node definition
- [ ] Implement spherical coordinate generation
- [ ] Inputs: Segments (32), Rings (16), Radius (1.0)
- [ ] Outputs: Mesh, UV Map
- [ ] Test: Verify vertex count = segments × (rings - 1) + 2

#### 1.3 PlaneNode (Grid)
- [x] Node definition
- [ ] Implement subdivided plane generation
- [ ] Inputs: Size X/Y, Vertices X/Y
- [ ] Test: Proper face connectivity

#### 1.4 CylinderNode
- [x] Node definition
- [ ] Implement with caps (Top, Side, Bottom selection masks)
- [ ] Inputs: Vertices, Radius, Depth

#### 1.5 ConeNode / TorusNode
- [x] Node definitions
- [ ] Port geometry algorithms

### Verification
```dart
// test/nodes/primitive_test.dart
testWidgets('CubeNode generates 8 vertices', (tester) async {
  final node = CubeNode();
  final result = await node.execute({}, EvaluationContext());
  expect(result.vertices.length / 3, equals(8));
});
```

---

## Phase 2: Math & Transform Operations

### Blender Source Reference
- `NOD_math_functions.hh` - All float/vector math operations
- `node_geo_transform_geometry.cc` - Transform implementation

### Implementation Tasks

#### 2.1 Math Node (Float Operations)
**File**: `lib/screens/geometry_nodes/core/primitive_nodes.dart`
**Blender Ops**: Add, Sub, Mul, Div, Power, Log, Sin, Cos, Tan, etc.

```dart
enum MathOperation {
  add, subtract, multiply, divide,
  power, logarithm, sqrt, inverseSqrt,
  absolute, sign, floor, ceil, round, frac, trunc,
  sine, cosine, tangent, arcsine, arccosine, arctangent,
  minimum, maximum, lessThan, greaterThan,
  modulo, snap, pingpong, wrap,
  compare, smoothMin, smoothMax, multiplyAdd,
}
```

#### 2.2 Vector Math Node
Operations from `NOD_math_functions.hh`:
- Add, Subtract, Multiply, Divide
- Cross Product, Dot Product
- Project, Reflect, Refract
- Normalize, Length, Distance
- Scale, Floor, Ceil, Fraction
- Sine, Cosine, Tangent (per-component)

#### 2.3 Transform Geometry Node
**Current**: `TransformNode` in `concrete_nodes.dart`
- [x] Basic T*R*S matrix multiplication
- [ ] Quaternion rotation support (Blender uses this)
- [ ] Pivot point input
- [ ] Sync with Viewport gizmo

### Verification
```dart
// test/nodes/math_test.dart
test('Vector cross product matches Blender', () {
  final a = Vector3(1, 0, 0);
  final b = Vector3(0, 1, 0);
  expect(cross(a, b), equals(Vector3(0, 0, 1)));
});
```

---

## Phase 3: Fields & Attributes

### Concept
Blender's "Field" system enables per-element evaluation (like `Position` field giving each vertex's location).

### Implementation Tasks

#### 3.1 Field System (Already Started)
**File**: `geometry_context.dart`
- [x] `Field<T>` abstract class
- [x] `ConstantField`, `ConcreteField`, `FunctionField`
- [ ] `PositionField` - Returns vertex position
- [ ] `IndexField` - Returns element index
- [ ] `NormalField` - Returns face/vertex normal

#### 3.2 Set Position Node
- [ ] Apply position field to geometry
- [ ] Support selection mask

#### 3.3 Attribute Nodes
- [ ] Store Named Attribute
- [ ] Named Attribute (read)
- [ ] Attribute Statistic

---

## Phase 4: Curve Nodes

### Blender Source Reference
```
node_geo_curve_primitive_bezier.cc
node_geo_curve_primitive_circle.cc
node_geo_curve_primitive_line.cc
node_geo_curve_to_mesh.cc
```

### Implementation Tasks
- [x] `BezierCurveNode` - Has working implementation
- [ ] `CircleCurveNode` - Stub exists
- [ ] `LineCurveNode` - Stub exists
- [ ] `CurveToMeshNode` - Profile sweep
- [ ] `ResampleCurveNode`

---

## Phase 5: Instances

### Implementation Tasks
- [ ] `InstanceOnPointsNode` - Critical for scattering
- [ ] `RealizeInstancesNode`
- [ ] `RotateInstancesNode`
- [ ] `ScaleInstancesNode`

---

## Phase 6: Linin Scripting Language

### Goal
Text-based alternative to node graph:
```linin
cube = mesh.cube(size: vec3(2, 2, 2))
transformed = geometry.transform(cube, translation: vec3(0, 0, 1))
output(transformed)
```

### Implementation Tasks

#### 6.1 Parser
**New File**: `lib/screens/linin/linin_parser.dart`
- [ ] Lexer for tokens
- [ ] AST builder
- [ ] Type inference

#### 6.2 Runtime
**New File**: `lib/screens/linin/linin_runtime.dart`
- [ ] Function registry (maps `mesh.cube` to `CubeNode`)
- [ ] Variable scope
- [ ] Error reporting with line numbers

#### 6.3 Editor Integration
- [ ] Syntax highlighting
- [ ] Auto-complete
- [ ] Bi-directional sync with Node Graph

---

## Phase 7: Viewport Enhancements

### Current State
- `BlenderViewport` with pan/zoom
- `GeometryPainter` for mesh rendering
- `_GizmoOverlayPainter` for gizmos

### Implementation Tasks
- [ ] Selection outline (orange border)
- [ ] Face/Edge/Vertex selection modes
- [ ] Transform gizmo improvements (axis constraints)
- [ ] Modal overlay (G/R/S + axis)

---

## Testing Strategy

### Unit Tests (Per-Node)
```
test/nodes/
├── primitive_test.dart
├── math_test.dart
├── transform_test.dart
└── field_test.dart
```

### Integration Tests (Sync)
```
test/sync/
├── viewport_to_node_test.dart
├── node_to_viewport_test.dart
└── linin_to_node_test.dart
```

### Golden Tests (Visual Regression)
```
test/golden/
├── cube_render_test.dart
├── sphere_render_test.dart
└── gizmo_test.dart
```

---

## Immediate Next Steps

1. **Fix Test Infrastructure** - Resolve flaky `connection_drag_test.dart`
2. **Implement CubeNode** - Full vertex/face generation, not stub
3. **Implement UVSphereNode** - Complete spherical mesh
4. **Math Node Operations** - Port from NOD_math_functions.hh
5. **Create Linin Parser** - Basic AST for scripting

---

## File Changes Summary

### Modify
| File | Changes |
|------|---------|
| `concrete_nodes.dart` | Implement CubeNode.execute() |
| `primitive_nodes.dart` | Implement UVSphereNode, PlaneNode |
| `geometry_context.dart` | Add PositionField, IndexField |

### Create
| File | Purpose |
|------|---------|
| `lib/screens/linin/linin_parser.dart` | Script parser |
| `lib/screens/linin/linin_runtime.dart` | Execution engine |
| `lib/screens/linin/linin_bindings.dart` | Node function registry |
| `test/nodes/primitive_test.dart` | Mesh primitive tests |
| `test/nodes/math_test.dart` | Math operation tests |
