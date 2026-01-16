# Geometry Nodes Engine: Technical Design Document
> **Version**: 2.0
> **Status**: PRODUCTION
> **Scope**: Architecture, Data Model, Evaluation, and Rendering

## 1. Overview
The Geometry Nodes Engine is a high-performance procedural geometry generation system. It enables non-destructive, node-based modeling, allowing users to define complex 3D geometry operations that can be evaluated in real-time.

### 1.1 Goal
Provide a flexible, optimized, and extensible foundation for procedural content generation within the Antigravity ecosystem, capable of handling thousands of primitives with sub-16ms evaluation times.

### 1.2 Key Features
*   **Procedural Workflow**: B-Rep mesh manipulation via visual graph.
*   **Data-Oriented Design**: Utilizes `Float32List` and SIMD-optimized structures for geometry processing.
*   **Dynamic Evaluation**: Pull-based evaluation with support for caching and iterative zones (Repeat/Simulation).
*   **Serialization**: JSON persistence for graphs.
*   **Undo/Redo**: Robust history system using the Command Pattern.

---

## 2. Data Architecture (`GeometryContext.dart`)

The system relies on a strictly typed, efficient geometry payload.

### 2.1 Primitives
| Type | Description | Memory Layout |
| :--- | :--- | :--- |
| **`GeoMesh`** | Boundary Representation Mesh | `vertices` (Float32List, 3N), `colors` (Int32List, N), `faces` (List<GeoFace>) |
| **`GeoPoints`** | Point Cloud with Attributes | `positions` (List<Vector3>), `attributes` (Map<String, List>) |
| **`GeoInstances`** | Lightweight Instancing | `referenceMesh` (GeoMesh), `transforms` (List<Matrix4>) |
| **`Field<T>`** | Abstract Attribute Field | Function `(index, context) -> T` for lazy evaluation |

### 2.2 GeometryNode Structure
All nodes extend `GeometryNode` and must implement `execute()`.
```dart
abstract class GeometryNode {
  final String id;
  String name;
  Offset position;
  final List<NodeSocket> inputs;
  final List<NodeSocket> outputs;
  
  // The core logic function
  Future<dynamic> execute(Map<String, dynamic> inputs, EvaluationContext context);
  
  // State restoration
  Map<String, dynamic> toJson();
  void restoreState(Map<String, dynamic> json);
}
```

### 2.3 Evaluation Context
Passed through the `execute` chain to maintain state.
*   **`frame`**: Current animation frame (int).
*   **`time`**: Current time in seconds (double).
*   **`cache`**: Ephemeral storage for optimization `(NodeID -> Result)`.
*   **`simulationState`**: Persistent storage for Simulation Zones across frames.

---

## 3. Evaluation Engine (`NodeEvaluator`)

The evaluator uses a **Pull-Based** system. When the `Group Output` node is requested, it recursively "pulls" data from its input dependencies.

### 3.1 Execution Flow
1.  **Request**: Viewport requests evaluation of `GroupOutputNode`.
2.  **Recursion**: `NodeEvaluator.evaluateNode(node)` is called.
3.  **Dependency Resolution**:
    *   Iterate `node.inputs`.
    *   Find connected link for each input.
    *   Recursively call `evaluateNode(connectedNode)`.
    *   **Cache Check**: If `(node.id, contextHash)` exists in cache, return immediately.
4.  **Execution**: Call `node.execute(inputs, context)`.
5.  **Multi-Output**: Node returns `Map<String, dynamic>`.
6.  **Extraction**: The specific requested socket value is extracted and returned.

### 3.2 Iterative Zones (Repeat / Simulation)
Handling loops in a graph requires special flow control.
*   **Structure**: `ZoneInputNode` -> [Internal Graph] -> `ZoneOutputNode`.
*   **Repeat Zone**:
    *   Evaluator detects `RepeatZoneNode`.
    *   Loops `N` times, feeding the output of iteration `i` into the input of iteration `i+1`.
*   **Simulation Zone**:
    *   Stores result in `context.simulationState`.
    *   On Frame `F+1`, reads input from `simulationState[ZoneID]`.

---

## 4. Serialization Schema (`JSON`)

Graphs are persisted as JSON files.

### 4.1 File Format
```json
{
  "version": 1,
  "nodes": [
    {
      "id": "node_123",
      "type": "CubeNode",
      "name": "Cube",
      "position": {"dx": 100.0, "dy": 200.0},
      "inputs": {
        "size_x": 2.0,  // Socket ID -> Default Value
        "size_y": 2.0
      },
      "data": {} // Node-specific extra data
    }
  ],
  "links": [
    {
      "id": "link_abc",
      "fromNodeId": "node_123",
      "fromSocketId": "out_geo",
      "toNodeId": "node_456",
      "toSocketId": "in_geo"
    }
  ]
}
```
### 4.2 Deserialization Strategy
*   **ID Remapping**: Loaded nodes are assigned *new* IDs to prevent conflicts if imported into existing graphs.
*   **Link Restoration**: Links are rebuilt using a map of `OldID -> NewID`.

---

## 5. UI & Interaction (`NodeGraphEditor`)

The Editor provides a canvas for graph manipulation.

### 5.1 Rendering (`CustomPainter`)
*   **Grid**: Infinite background grid drawn based on `viewportController` translation/scale.
*   **Connections**: cubic Bezier curves drawn between sockets.
    *   *Optimization*: Only draw lines within the viewport bounds (culling).
*   **Nodes**: Flutter Widgets (`Stack` > `Positioned`) for accessibility and interaction.

### 5.2 Interaction Logic
*   **Pan/Zoom**: Handled by `InteractiveViewer`.
*   **Selection**: Tap to select, Shift+Tap to multi-select (Roadmap).
*   **Drag & Drop**:
    *   `GestureDetector` on Node Headers.
    *   Updates `node.position`.
    *   Triggers `MoveNodeCommand` on `panEnd` (for Undo history).
*   **Linking**:
    *   Drag from Socket -> `NodeGraphController` tracks "Draft Connection".
    *   Release on Target Socket -> Validates types -> Adds Link.

---

## 6. Undo/Redo System

Implemented via the **Command Pattern** to ensure determinism.

### 6.1 Architecture
*   **`Command` Interface**: `execute()` and `undo()`.
*   **`NodeUndoManager`**: Maintains `List<Command> undoStack`.

### 6.2 Commands Implemented
| Command | Action | Undo Action |
| :--- | :--- | :--- |
| **`AddNodeCommand`** | Adds node to `tree.nodes`. | Removes node from `tree.nodes`. |
| **`RemoveNodeCommand`** | Removes node & connected links. | Restores node & re-adds links. |
| **`AddLinkCommand`** | Adds `NodeLink`. | Removes `NodeLink`. |
| **`MoveNodeCommand`** | Sets new position. | Restores old position. |
| **`ModifySocketCommand`** | Updates socket value. | Restores old socket value. |

---

## 7. Rendering Pipeline (Viewport)

Visualizing the result of `GroupOutput`.

1.  **Evaluation**: `NodeEvaluator` returns `GeoMesh`.
2.  **Painter (`GeometryPainter`)**:
    *   **Painters Algorithm**: Sorts faces by depth (Z-distance to camera).
    *   **Projection**: 3D World Space -> 2D Screen Space using `Matrix4.perspective`.
    *   **Rasterization**: `canvas.drawVertices` (fastest method in Flutter software rendering).
3.  **Future (GPU)**:
    *   Upload `Float32List` directly to generic GPU buffers.
    *   Use Fragment Shaders for lighting/materials.

---

## 8. Extensibility Guide

How to add a new Node:

1.  **Create Class**: Extend `GeometryNode` in `core/concrete_nodes.dart` or `core/advanced_nodes.dart`.
2.  **Define Sockets**: In constructor, define `inputs` and `outputs` with unique string IDs.
3.  **Implement Execute**: Write the logic in `execute()`. Use `inputs['socket_id']` to get data.
4.  **Register**: Add to `NodeRegistry.registerAll()` in `core/serialization.dart`.
5.  **UI**: (Optional) If node needs custom UI, add to `_NodeWidgetState`.

---

## 9. Common Issues & Debugging

*   **"Missing Socket ID"**: Ensure `execute` uses the exact IDs defined in `NodeSocket`.
*   **"Evaluation Loop"**: Check for recursive links (Cycle detection is WIP).
*   **"Type Cast Error"**: Ensure `getField<T>` matches the expected type (e.g., Vector3 vs default Float).
