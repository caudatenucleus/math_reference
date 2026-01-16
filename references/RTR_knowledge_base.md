# Real-Time Rendering Knowledge Base
*Based on Real-Time Rendering, 4th Edition (Akenine-Möller et al.)*

## Chapter 2: The Graphics Rendering Pipeline

The pipeline is the sequence of steps to generate a 2D image from a 3D scene.

### 1. Application Stage (CPU)
- **Responsibility**: Logic, physics, AI, animation, input handling.
- **Output**: Rendering primitives (points, lines, triangles) sent to Geometry stage.
- **Key Math**:
  - Updating camera (View Matrix).
  - Updating object positions (Model Matrix).
  - Handling user input (Raycasting, Intersection).

### 2. Geometry Processing (GPU)
Major substages:

#### a. Model & View Transform
- Vertices are transformed from **Model Space** to **World Space** (via Model Matrix).
- Then from **World Space** to **View Space** (Camera Space) (via View Matrix).
- **Notation**: `v_view = View * Model * v_model` (Column-major, post-multiplication).
- **Coordinate System**: RTR uses a **Right-Handed** system (Z comes out of screen, camera looks down -Z).

#### b. Vertex Shading
- Computing lighting/material properties at vertices.

#### c. Projection
- Transforms View Space to **Clip Space** (Homogeneous coordinates).
- **Perspective Projection**: Transforms viewing frustum into a unit cube (canonical view volume).
- Distant objects become smaller (w component increases).

#### d. Clipping
- Primitives outside the view volume are discarded.
- Primitives intersecting the boundary are clipped.

#### e. Screen Mapping
- Transforms from **Normalized Device Coordinates (NDC)** to **Window Coordinates**.
- **NDC**: typically [-1, 1] range for X, Y, Z.
- **Window Mapping** (for Y-down window logic like Flutter):
  ```
  x_screen = (x_ndc + 1) * width / 2 + x_origin
  y_screen = (1 - y_ndc) * height / 2 + y_origin  <-- Note the (1 - y) to flip Y axis
  ```

### 3. Rasterization (GPU)
- Finding which pixels (fragments) overlap with the geometric primitives.
- **Practical Implementation**:
  - Implemented `PerformanceOverlay` widget (FPS, eval time, primitive count).
  - Used `Stopwatch` for CPU-side evaluation timing.
  - Future: GPU-side queries for accurate render time.
- Interpolating vertex attributes (color, UVs) across the triangle.

### 4. Pixel Processing (GPU)
- **Pixel Shading**: Computing final color per pixel (texturing, lighting).
- **Merging**: Blending, Z-buffer testing (Visibility).

---

## Chapter 4: Transforms

### Matrix Conventions
- **Column-Major**: `vector_math` matches RTR.
- **Order**: `T * R * S` (Translate * Rotate * Scale).
- **Multiplication**: `Matrix * Vector`.

### Standard Rotation Matrices (Right-Handed)
Rotation by φ:
- **Rx(φ)**: Rotates Y into Z.
- **Ry(φ)**: Rotates Z into X.
- **Rz(φ)**: Rotates X into Y.

### Camera Basis Vectors
For a Right-Handed Camera looking at `Target` from `Position` with `WorldUp`:
1. **Forward** (ViewDir) = `(Target - Position).normalized` (Wait, this is usually -Z in View space, but +Z world vector).
   - Actually, View Matrix usually constructs a basis where -Z is forward.
2. **Right** = `ViewDir.cross(WorldUp).normalized` (if ViewDir is forward vector).
   - Check: `Forward(0,0,-1) x Up(0,1,0) = Right(1,0,0)`. Correct.
3. **Up** (CamUp) = `Right.cross(ViewDir).normalized`.

### Appendix: Flutter/Dart Implementation Notes
- **Library**: `vector_math` uses Column-Major, Right-Handed conventions.
- **View Matrix**: `makeViewMatrix` creates a RH view matrix.
- **Projection**: `makePerspectiveMatrix` creates a RH projection (usually maps near to -1 or 0, far to 1).
- **Canvas**: Flutter Canvas is Y-down (Top-Left 0,0).
  - Requires `(1 - ndcY)` mapping in `GeometryPainter`.
