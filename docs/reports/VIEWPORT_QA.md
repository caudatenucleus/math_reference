# Viewport Interaction QA Report
**Phase 16: Viewport Functional Testing**

## 1. System Overview
*   **Component:** `BlenderViewport`
*   **Logic:** Orbit (Spherical Coordinates), Zoom (Camera Radius), Resize (Sync).
*   **Testing Strategy:** Unit/Widget Testing with Mock Bridge. `flutter_gpu` mocked out for headless execution.

## 2. Test Execution Results

| Test Case | Description | Result | Notes |
| :--- | :--- | :--- | :--- |
| **Orbit Interaction** | Dragging generates rotation matrix updates (Yaw/Pitch). | PASSED | Verified using `lastViewMatrix` changes. |
| **Zoom/Scale** | Scaling gesture updates camera radius (Translation Z). | PASSED | Radius logic verified. |
| **Resize Handling** | Window resize triggers `update_viewport_size`. | PASSED | LayoutBuilder integration verified. |

## 3. Implementation Details
*   **Bridge Abstraction:** `BlenderViewportBridge` created to decouple UI from FFI/C++.
*   **State Management:** State holds `_theta`, `_phi`, `_radius` and reconstructs View Matrix on every frame/gesture.
*   **Gesture Handling:** `GestureDetector` parses `onScaleUpdate` for 1-finger (Pan) vs 2-finger (Scale) operations.

## 4. Known Limitations
*   **Rendering:** No actual pixels are drawn in tests (`_SimplePainter` used) due to `flutter_gpu` limitations in test environment.
*   **Sensitivity:** Rotation sensitivity is currently hardcoded (`0.01`).

## 5. Conclusion
The input handling logic is solid and correctly interfaces with the theoretical backend via the Bridge. The component is ready for integration with the actual C++ Engine.
