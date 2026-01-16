# Blender Protocol: API Reference

This document serves as the developer manual for interacting with the Blender Protocol engine, UI widgets, and tooling.

---

## 1. Core Engine API (`package:blender_flutter`)

The low-level bindings to the C++ engine. Most interactions here are mapped directly to native memory calls via FFI.

### `class BlenderEngine`
The static entry point for the system.

*   `static void init()`
    *   **Description:** Initialize the memory arena and symbol tables. Must be called before any other Blender operation.
    *   **Throws:** `EngineException` if the shared library cannot be loaded.

*   `static DirectEntity createEntity(String name)`
    *   **Description:** Allocates a new entity in the arena. Using "Direct" nomenclature for the Dart proxy of a `BlenderEntity`.
    *   **Parameters:** `name` - Unique identifier for debugging.
    *   **Returns:** A handle to the new entity.

### `class Blender` (Singleton)
Provides access to the global Blender database state (Mains).

*   `Blender.data`
    *   **Type:** `BlenderData`
    *   **Description:** Access to `meshes`, `objects`, `materials`, and `curves`. Equivalent to `bpy.data`.

*   `Blender.context`
    *   **Type:** `BlenderContext`
    *   **Description:** Access to the `active_object` and `selected_objects`. Equivalent to `bpy.context`.

### `class DirectEntity`
The primary object manipulated by scripts and the viewport. Wraps a C++ `BlenderEntity*`.

*   `void setTransform(Matrix4 matrix)`
    *   **Description:** Updates the Model Matrix (location/rotation/scale) of the entity in the C++ engine.
    *   **Performance:** Zero-copy update.

*   `void setScript(String lininCode)`
    *   **Description:** Hot-swaps the logic driving this entity. The engine will compile this Linin code to a C++ kernel immediately.
    *   **Parameters:** `lininCode` - The source code string.

*   `void dispose()`
    *   **Description:** Manually signals the engine that this handle is no longer needed. Note/Warning: The actual C++ arena memory is wiped every frame; this mostly clears Dart-side handles.

---

## 2. UI Widgets (`package:flutter_geometry_nodes`)

High-level Flutter widgets for building 3D tools.

### `class BlenderViewport`
A hardware-accelerated 3D view using `package:flutter_gpu`.

*   **Properties:**
    *   `BlenderEntity root`: The root entity to render (can be a parent of a scene graph).
    *   `int samples`: MSAA Sample count (default: 4).
    *   `bool enableInstancing`: Whether to use SSBO instancing for massive object counts.

*   **Methods:**
    *   `Future<Image> captureScreenshot()`: Returns the current frame as a generic Flutter `Image`.

### `class BlenderCodeEditor`
A syntax-aware editor for Linin scripts.

*   **Properties:**
    *   `TextEditingController controller`: Manages the text content.
    *   `Duration debounceDuration`: Time to wait after typing stops before triggering compilation (default: `50ms`).

### `class BlenderNodeGraph`
A node-based visual editor that compiles visual trees to Linin script.

*   **Callbacks:**
    *   `Function(String) onNodeConnect`: Triggered when links are changed. Returns the generated Linin snippet representing the new graph state.

---

## 3. Live Link Bridge

Tooling for connecting to an external Blender Desktop instance.

### `class LiveLinkServer`

*   `Future<void> startServer(int port)`
    *   **Description:** Starts a TCP listener on the specified port.
    *   **Usage:** `server.startServer(8080);`

*   `Stream<String> get scriptStream`
    *   **Description:** A stream of incoming Linin code chunks sent from the Blender Desktop plugin. Listen to this to auto-update entities.

---

## 4. Safety & Errors

### FFI Boundaries
The bridge layer implements strict safety checks.
*   **Null Safety:** Passing `null` where a `Pointer` is expected will trigger a Dart-side `ArgumentError` or a specific core engine log warning. It will **not** cause a segmentation fault (Safe FFI verified in Phase 6).
*   **Version Mismatch:** The engine checks header versions on init. If `libblender_core.so` is older than the Dart bindings, `init()` throws a `VersionMismatchException`.

### Threading
*   **Isolate Safety:**
    *   `DirectEntity` handles are **read-safe** across Isolates (the pointer address is effectively an integer).
    *   **Writing** (e.g., `setTransform`, `setScript`) should be synchronized or restricted to the main UI Isolate to avoid race conditions with the Render Thread.
    *   The C++ Engine uses a Double-Buffer state internally to allow the Render Thread to draw Frame N while the Logic Thread computes Frame N+1.
