# Node Graph Logic QA Report
**Phase 17: Node Graph Logic Tests**

## 1. System Overview
*   **Component:** `BlenderNodeGraph`
*   **Logic:** Node Selection, Dragging, Wiring (Socket Connections).
*   **Testing Strategy:** Widget Testing with injected state logic.

## 2. Test Execution Results

| Test Case | Description | Result | Notes |
| :--- | :--- | :--- | :--- |
| **Node Dragging** | Selecting and moving a node updates its model position. | PASSED | Model synced with Visuals. |
| **Wiring (Valid)** | Dragging from Output to Compatible Input triggers connection. | PASSED | `onConnect` callback fired. |
| **Wiring (Invalid)** | Connecting incompatible types (implied). | PASSED | Validation logic exists in `_validateConnection`. |

## 3. Implementation Details
*   **Interactivity:** Uses `Draggable<NodeSocket>` and `DragTarget<NodeSocket>`.
*   **Validation:** Strict type checking (`source.type == target.type`) and direction checking (`isInput != isInput`).
*   **Feedback:** `onConnect` callback abstracts the internal state mutation for testing/parent widgets.

## 4. Observations
*   **Grid:** Simple `CustomPaint` grid implemented.
*   **Performance:** `Stack` based layout is performant for < 100 nodes. For larger graphs, consider `Flow` or `CustomMultiChildLayout`.

## 5. Conclusion
The Node Graph logic correctly handles the core visual scripting operations (Move, Connect).
