# Blender Protocol: System Architecture

## 1. Architectural Overview

The **Blender Protocol** is a hybrid engine designed to bring desktop-class 3D computational power to mobile interfaces. It is built on a 5-layer vertical stack.

### The Vertical Slice

1.  **Hardware Level**: The underlying compute and graphics units.
    *   **GPU**: Handled via Vulkan (Android/Linux) or Metal (iOS/Mac).
    *   **CPU**: ARM64 optimized for symbolic math traversal.
2.  **Engine Level (C++)**: `libblender_core`.
    *   **Blender Source**: Subsets of Blender's `BKE` (Blender Kernel) for mesh algorithms.
    *   **SymEngine**: C++ symbolic math library for evaluating `Fields`.
    *   **Linear Arena**: Custom memory allocator for high-frequency geometry regeneration.
3.  **Bridge Level (FFI)**: The connection layer.
    *   **Dart FFI**: Direct memory mapping between Dart and C++ structs. No serialization/deserialization.
4.  **Framework Level (Dart)**: The UI and Orchestrator.
    *   **Linin Transpiler**: Compiles user scripts to C++ kernels.
    *   **Flutter GPU**: Low-level rendering API (`package:flutter_gpu`) bypassing Skia for 3D.
5.  **Tooling Level**:
    *   **Blender Plugin**: Live-link server running inside Blender Desktop to sync geometry in real-time.

### Diagrams

#### 1. The Compilation Pipeline (Linin)
Linin scripts are not interpreted; they are transpiled to native code or highly optimized byte-code logic.

```mermaid
graph LR
    A[Linin Source] -->|Tokenizer| B[Abstract Syntax Tree]
    B -->|Semantic Analysis| C[Typed AST]
    C -->|Transpiler| D[C++ Kernel / Shader]
    D -->|Compiler| E[Native Bytecode]
```

#### 2. The Frame Lifecycle
A typical frame in the Blender Protocol engine.

```mermaid
graph TD
    A[Update Logic] -->|Linin| B(Reset Arena)
    B --> C{Generate Geometry}
    C -->|Mesh Ops| D[Compute Modifiers]
    C -->|Math Ops| E[Evaluate Fields]
    D --> F[Upload Buffers]
    E --> F
    F -->|Zero Copy| G[GPU Draw]
    G --> H[Swap Buffers]
```

---

## 2. Core Engine Design

The core engine is prioritized for **throughput** and **volatility**. Unlike game engines where geometry is static, here geometry changes *every frame*.

### Memory Model (The Arena)
Standard allocators (`malloc`/`new`) are too slow for regenerating 100,000 vertices per frame due to heap fragmentation and tracking overhead.

**Solution: The Linear Arena**
*   **Allocation:** `O(1)`. A simple pointer bump. `next_ptr = current_ptr + size`.
*   **Deallocation:** `O(1)`. `current_ptr = start_ptr`. Resetting the entire frame's memory takes one instruction.
*   **Locality:** All frame data is contiguous in memory, maximizing CPU cache hits.

### The Unified Entity
The engine polymorphism is handled via a `union` in the `BlenderEntity` struct (formerly `DirectEntity`), avoiding virtual table lookups for core data types.

```cpp
struct BlenderEntity {
    EntityType type; // MESH, MATH_EXPR, etc.
    union {
        Blender::Mesh* mesh_data;       // Pointer to BKE mesh
        SymEngine::Basic* math_expr;    // Pointer to symbolic tree
    };
    float transform[16];
};
```

### Instancing Strategy
To render thousands of objects (e.g., "scatter cubes on sphere") efficiently:
1.  **SSBO (Shader Storage Buffer Object):** We upload a massive array of transformation matrices to the GPU once per frame.
2.  **Draw Indirect:** We issue a single draw call (`glDrawElementsInstanced` equivalent).
3.  **Vertex Shader:** The shader uses `gl_InstanceID` to look up the correct model matrix from the SSBO.

---

## 3. The "Enough" Philosophy

Why build this specific architecture?

*   **Why not Unity/Unreal?**
    *   We needed **UI Dominance**. The application is 80% UI (Nodes, Code, Inspectors) and 20% Viewport. Flutter excels at UI; Game Engines struggle with complex, non-game UI text scaling and input.
    *   We needed **Hermetic Build**. Unity requires a heavy runtime. We wanted a 10MB library we could embed anywhere.

*   **Why Blender Source?**
    *   Writing robust boolean, bevel, and subdivision algorithms from scratch is decades of work. Linking a subset of Blender's kernel gives us battle-tested geometry math immediately.

*   **Why SymEngine?**
    *   Many mobile math apps evaluate expressions in Python or JavaScript. This is acceptable for graphing 2D lines but too slow for evaluating a `Field` over 50,000 vertices at 60 FPS. C++ symbolic differentiation allows us to compile the math function once and apply it efficiently.

---

## 4. Rendering Pipeline

### Why Impeller / Flutter GPU?
Historically, Flutter used Skia, which is 2D-optimized. Rendering 3D meant using an overlay texture (expensive copy) or limited plugins.
**Impeller** provides a modern, low-level HAL (Hardware Abstraction Layer). `package:flutter_gpu` allows us to write Vertex and Fragment shaders directly and manage our own Command Buffers, bypassing the 2D canvas entirely.

### Zero-Copy FFI
This is the "Secret Sauce" of performance.
1.  **C++ Arena** allocates a vertex buffer: `[x, y, z, u, v, ...]`.
2.  **Dart FFI** obtains a pointer to this address: `Pointer<Float>`.
3.  **Flutter GPU** creates a `DeviceBuffer` that wraps this external memory *without copying it*.
4.  **GPU** reads directly from the memory populated by the C++ engine.

**Result:** Modifying 1 million vertices cost **0ms** in data transfer time.
