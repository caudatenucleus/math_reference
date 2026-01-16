# Linin Language Specification

## Overview
**Linin** (Linin Is Not Just Nodes) is the scripting language for the **Blender Protocol** engine. It allows users to write low-level geometric manipulations and shader-like logic that compiles down to efficient C++ loop kernels and compute shaders.

Linin is designed to be:
*   **Implicitly Parallel:** Code is written as if it operates on a single vertex/instance, but executes over the entire domain.
*   **Math-First:** Operators and types are optimized for vector algebra and symbolic fields.
*   **Hermetic:** No external side effects; purely functional transformations of geometry data.

## 1. Type System

Linin supports a concise set of primitive types optimized for 3D graphics.

| Type | Description | C++ Equivalent |
| :--- | :--- | :--- |
| `scalar` | 32-bit floating point number. | `float` |
| `vec3` | 3D vector (x, y, z). | `float[3]` |
| `bool` | Boolean true/false. | `bool` |
| `Field<T>` | A symbolic function evaluated per-element. | `std::function<T(Context)>` |

### The `Field` Type
**Crucial Concept:** A `Field` is **not a value**. It is a recipe for computing a value at a specific point in the domains (e.g., vertex index, instance ID).
*   `3.14` is a `scalar` value.
*   `sin(pos.x)` results in a `Field<scalar>`, because `pos.x` varies per vertex.
*   The engine lazily evaluates Fields only when needed (e.g., during the "Render Packet" generation phase).

## 2. Implicit Iteration (The 'Shader' Model)

Linin adopts a shader-like execution model (SIMD-style thought process). There are no generic `for` loops exposed to the user for iterating over geometry.

### Vertex Processing
When you modify a mesh attribute, the compiler generates a C++ loop that iterates over all vertices.

**Linin Code:**
```linin
// "Move everything up by 1 unit"
mesh.pos += vec3(0, 1, 0);
```

**Compiled C++ Kernel (Conceptual):**
```cpp
void kernel_modify_pos(BlenderEntity* mesh) {
    int count = blender_mesh_get_vert_count(mesh);
    float* pos = blender_mesh_get_verts_ptr(mesh);
    
    // Auto-vectorized loop
    for (int i = 0; i < count; i++) {
        pos[i*3 + 1] += 1.0f; // y component
    }
}
```

### Contextual Variables
Implicit variables are available depending on the context:
*   `pos` (`vec3`): Current vertex position.
*   `normal` (`vec3`): Current vertex normal.
*   `uv` (`vec2`): Current texture coordinate.
*   `index` (`scalar`): Current element index (0 to N-1).
*   `time` (`scalar`): Global simulation time.

## 3. Operator Overloading

Operators in Linin behave differently depending on the operands.

### Arithmetic
Standard vector math applies.
*   `vec3 + vec3`: Component-wise addition.
*   `vec3 * scalar`: Uniform scaling.
*   `vec3 * vec3`: Component-wise multiplication (Hadamard product).

### Helper Overloads
*   `Field * scalar`: Scales the function's output.
*   `Mesh * Mesh`: **Boolean Intersection**. Computes the geometric intersection of two meshes.
*   `Mesh + Mesh`: **Boolean Union**. Merges two meshes.
*   `Mesh - Mesh`: **Boolean Difference**. Subtracts the second mesh from the first.

## 4. Standard Library

### Math
*   `sin(x)`, `cos(x)`, `tan(x)`: Trigonometry.
*   `atan2(y, x)`: Arc tangent.
*   `pow(x, y)`: Power.
*   `sqrt(x)`: Square root.
*   `abs(x)`: Absolute value.
*   `min(a, b)`, `max(a, b)`: Min/Max.

### Noise & Randomness
*   `noise(vec3)`: Perlin/Simplex noise field.
*   `voronoi(vec3)`: Voronoi cell noise.
*   `random(seed)`: Pseudorandom scalar [0, 1].

### Geometry
*   `extrude(mesh, amount)`: Extrudes faces along their normals.
*   `subdivide(mesh, levels)`: Catmull-Clark subdivision.
*   `merge_by_distance(mesh, distance)`: Weld vertices closer than `distance`.

## 5. Examples

### 1. Basic: Hello Cube
Create a simple cube and move it up.
```linin
mesh = primitive_cube();
mesh.pos += vec3(0, 1, 0);
output = mesh;
```

### 2. Parametric: Sine Grid
Create a flat grid and displace it with a sine wave.
```linin
mesh = primitive_grid(10, 10);
// 'pos.x' is a Field context variable
mesh.pos.z = sin(mesh.pos.x * 2.0);
output = mesh;
```

### 3. Instancing: Scatter on Sphere
Distribute 100 cubes on the surface of a sphere using indices for placement.
```linin
sphere = primitive_uv_sphere();
cubes = primitive_cube();

// 'instances' context allows logic per instance
on_points(sphere) {
    inst = instance(cubes);
    inst.pos = pos; // 'pos' comes from the sphere's vertex
    inst.scale = vec3(0.1);
    output += inst;
}
```
