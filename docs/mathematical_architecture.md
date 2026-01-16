# Comprehensive Mathematical Architecture

**Version**: 3.0 (Work in Progress - Phase 1 Complete)
**Scope**: Deep-dive mathematical documentation for the Antigravity Engine.
**Reference**: [docs/all_code_export.txt](file:///home/kaljit/dev/flutter/math_reference/docs/all_code_export.txt)

---

## Phase 1: Core 3D Engine Mathematics

This section details the mathematical foundations of the 3D viewport, rendering pipeline, and interaction systems used in `geometry_painter.dart` and `ray_utils.dart`.

### 1.1 Homogeneous Coordinates & Projective Geometry

The engine primarily operates in 4D **Homogeneous Space** to unify affine transformations (translation, rotation, scaling) and projective transformations (perspective) into a single matrix multiplication framework.

#### 1.1.1 The W-Component
A point in 3D Euclidean space $(x, y, z)$ is represented in 4D homogeneous coordinates as $P = (x, y, z, w)$.
The correspondence is defined by the projection:
$$ (x, y, z, w) \equiv \left( \frac{x}{w}, \frac{y}{w}, \frac{z}{w} \right) $$

*   **Points** (Locations): typically have $w=1$.
*   **Vectors** (Directions): typically have $w=0$. This ensures translation (which affects position but not direction) has no effect, as matrix translation columns describe offsets multiplied by $w$.

**Why it matters**: The perspective projection matrix utilizes the $w$ component to store the depth ($z$) of a vertex. When the hardware (or our software rasterizer) performs the **Perspective Divide** $(x/w, y/w, z/w)$, it creates the effect of foreshortening, where distant objects (large $z$, thus large $w$) approach the origin.

### 1.2 Coordinate Transformation Pipeline

Geometry flows through five distinct coordinate spaces before appearing on screen.

#### 1.2.1 The Pipeline Steps
1.  **Model Space ($\mathbb{R}^3$)**: Vertices relative to the object's origin.
    *   *Operation*: $\mathbf{M} \cdot v_{model}$
2.  **World Space ($\mathbb{R}^3$)**: Vertices in the global scene.
    *   *Operation*: $\mathbf{V} \cdot v_{world}$
3.  **View Space ($\mathbb{R}^3$)**: Vertices relative to the camera (Eye at origin, looking down $-Z$).
    *   *Operation*: $\mathbf{P} \cdot v_{view}$
4.  **Clip Space ($\mathbb{R}^4$)**: The 4D result of projection. Vertices are defined by $-w \le x,y,z \le w$. Points outside this range are clipped.
    *   *Operation*: Perspective Divide ($/w$)
5.  **Normalized Device Coordinates (NDC) ($\mathbb{R}^3$)**: Non-linear space where $x,y \in [-1, 1]$ and $z \in [-1, 1]$ (OpenGL style) or $[0, 1]$ (Vulkan/Metal style).
    *   *Operation*: Viewport Transform
6.  **Screen Space ($\mathbb{R}^2$)**: Pixel coordinates $(0, 0)$ to $(W, H)$.

---

### 1.3 Matrix Derivations

All matrices are $4 \times 4$ and operate on column vectors ($v' = \mathbf{M}v$).

#### 1.3.1 Model Matrix ($\mathbf{M}$)
Composed of Translation ($\mathbf{T}$), Rotation ($\mathbf{R}$), and Scale ($\mathbf{S}$).
Order of multiplication matters: $\mathbf{M} = \mathbf{T} \cdot \mathbf{R} \cdot \mathbf{S}$.
This scales the object first, rotates it in place, then moves it to its world position.

$$
\mathbf{M} =
\begin{bmatrix}
1 & 0 & 0 & t_x \\
0 & 1 & 0 & t_y \\
0 & 0 & 1 & t_z \\
0 & 0 & 0 & 1
\end{bmatrix}
\cdot \mathbf{R} \cdot
\begin{bmatrix}
s_x & 0 & 0 & 0 \\
0 & s_y & 0 & 0 \\
0 & 0 & s_z & 0 \\
0 & 0 & 0 & 1
\end{bmatrix}
$$

#### 1.3.2 View Matrix ($\mathbf{V}$) - The Look-At Algorithm
The View Matrix transforms World Space to View Space. It essentially acts as the inverse of the Camera's Model Matrix.

**Goal**: Construct an orthonormal basis $\{\mathbf{r}, \mathbf{u}, \mathbf{f}\}$ for the camera, where:
*   $\mathbf{f}$ (Forward): Vector from target to eye (Right-handed, camera looks down -Z).
*   $\mathbf{r}$ (Right): Vector pointing right relative to camera.
*   $\mathbf{u}$ (Up): Vector pointing up relative to camera.

**Derivation**:
Given $Eye$, $Target$, and global $WorldUp$ (usually $(0,1,0)$):

1.  $\vec{z}_{axis} = \text{normalize}(Eye - Target)$ (This is $-\mathbf{f}$, pointing backwards)
2.  $\vec{x}_{axis} = \text{normalize}(WorldUp \times \vec{z}_{axis})$ (Right vector)
3.  $\vec{y}_{axis} = \vec{z}_{axis} \times \vec{x}_{axis}$ (True Up vector)

The matrix is a rotation (to align axes) followed by translation (to move eye to origin). Since rotation matrices are orthogonal, the inverse is the transpose.

$$
\mathbf{V} = \mathbf{R}_{cam}^T \cdot \mathbf{T}_{-Eye} =
\begin{bmatrix}
x_x & x_y & x_z & 0 \\
y_x & y_y & y_z & 0 \\
z_x & z_y & z_z & 0 \\
0 & 0 & 0 & 1
\end{bmatrix}
\cdot
\begin{bmatrix}
1 & 0 & 0 & -Eye_x \\
0 & 1 & 0 & -Eye_y \\
0 & 0 & 1 & -Eye_z \\
0 & 0 & 0 & 1
\end{bmatrix}
$$

$$
\mathbf{V} = 
\begin{bmatrix}
x_x & x_y & x_z & -\vec{x}_{axis} \cdot Eye \\
y_x & y_y & y_z & -\vec{y}_{axis} \cdot Eye \\
z_x & z_y & z_z & -\vec{z}_{axis} \cdot Eye \\
0 & 0 & 0 & 1
\end{bmatrix}
$$

**Code Reference**: `GeometryPainter.makeViewMatrix` matches this logic via `Matrix4.lookAt`.

#### 1.3.3 Perspective Projection Matrix ($\mathbf{P}$)
Maps the view frustum (truncated pyramid) to the canonical view volume (cube).

**Frustum Parameters**:
*   $fov$: Vertical field of view
*   $a$: Aspect ratio ($width/height$)
*   $n, f$: Near and Far clipping plane distances

**Mapping View Space $(x_v, y_v, z_v)$ to Clip Space $(x_c, y_c, z_c, w_c)$**:
We require $x_c / w_c$ to be $-1$ when $x_v$ is on the left plane and $+1$ on the right.
The boundaries of the frustum at depth $z_v$ are $y_{top} = z_v \cdot \tan(fov/2)$ and $x_{right} = y_{top} \cdot a$.

To perform the perspective divide, we calculate $w_c = -z_v$.
Thus, we need to map the view volume such that after division by $-z_v$, we get NDC coordinates.

$$
\mathbf{P} = 
\begin{bmatrix}
\frac{1}{a \cdot \tan(fov/2)} & 0 & 0 & 0 \\
0 & \frac{1}{\tan(fov/2)} & 0 & 0 \\
0 & 0 & \frac{-(f+n)}{f-n} & \frac{-2fn}{f-n} \\
0 & 0 & -1 & 0
\end{bmatrix}
$$

*   $\mathbf{P}_{11}, \mathbf{P}_{22}$: Scale $x$ and $y$ based on FOV.
*   $\mathbf{P}_{33}, \mathbf{P}_{34}$: Map $z$ range $[n, f]$ to $[-1, 1]$ (non-linearly).
*   $\mathbf{P}_{43} = -1$: Copies $-z_{view}$ into $w_{clip}$ for the perspective divide.

---

### 1.4 Ray Mathematics (Interaction)

Used for mouse picking, 3D cursors, and hit testing.

#### 1.4.1 Inverse Pipeline (Screen to Ray)
To cast a ray from the camera through a pixel $(x_s, y_s)$:

1.  **NDC Conversion**:
    $$ x_{ndc} = \frac{2x_s}{Width} - 1, \quad y_{ndc} = 1 - \frac{2y_s}{Height} $$
    *(Note: Y is inverted because screen Y grows downwards, but NDC Y grows upwards)*

2.  **Clip Space Points**:
    We take two points in NDC: one on the near plane ($z=-1$) and one on the far plane ($z=1$).
    $$ P_{ndc\_near} = (x_{ndc}, y_{ndc}, -1, 1) $$
    $$ P_{ndc\_far} = (x_{ndc}, y_{ndc}, 1, 1) $$

3.  **Unprojection to World Space**:
    Apply the inverse View-Projection matrix $\mathbf{M}^{-1} = (\mathbf{P} \cdot \mathbf{V})^{-1}$.
    $$ P_{world\_near} = \mathbf{M}^{-1} \cdot P_{ndc\_near} $$
    $$ P_{world\_far} = \mathbf{M}^{-1} \cdot P_{ndc\_far} $$

4.  **Perspective Divide (Normalization)**:
    Since the result is in homogeneous coordinates, we must divide by $w$.
    $$ \vec{origin} = P_{world\_near}.xyz / P_{world\_near}.w $$
    $$ \vec{end} = P_{world\_far}.xyz / P_{world\_far}.w $$

5.  **Ray Direction**:
    $$ \vec{direction} = \text{normalize}(\vec{end} - \vec{origin}) $$

**Code Reference**: `RayUtils.screenToWorldRay`.

#### 1.4.2 Ray-Plane Intersection
Intersection of a Ray $R(t) = O + tD$ with a Plane defined by normal $\vec{n}$ and a point $P_0$.

**Derivation**:
A point $P$ is on the plane if $(P - P_0) \cdot \vec{n} = 0$.
Substitute the ray equation for $P$:
$$ (O + tD - P_0) \cdot \vec{n} = 0 $$
Distribute dot product:
$$ (O - P_0) \cdot \vec{n} + t(D \cdot \vec{n}) = 0 $$
$$ t(D \cdot \vec{n}) = (P_0 - O) \cdot \vec{n} $$
$$ t = \frac{(P_0 - O) \cdot \vec{n}}{D \cdot \vec{n}} $$

*   If $D \cdot \vec{n} \approx 0$, the ray is parallel to the plane (no intersection).
*   If $t < 0$, the intersection is behind the ray origin.

**Code Reference**: `RayUtils.rayPlaneIntersection`.

#### 1.4.3 Ray-AABB Intersection (Slab Method)
Used for bounding box hit testing. An Axis-Aligned Bounding Box (AABB) is the intersection of 3 pairs of parallel "slabs" (intervals on X, Y, Z axes).

**Algorithm**:
The ray intersects the box if and only if the intervals of intersection with all 3 slab pairs overlap.

1.  For each axis $i \in \{x, y, z\}$:
    *   Compute intersection $t$ values for the min and max planes of the slab:
        $$ t_1 = \frac{Box_{min}.i - O.i}{D.i}, \quad t_2 = \frac{Box_{max}.i - O.i}{D.i} $$
    *   Sort so $t_{near} < t_{far}$.
    *   Update the global candidate interval $(t_{min}, t_{max})$:
        $$ t_{min} = \max(t_{min}, t_{near}) $$
        $$ t_{max} = \min(t_{max}, t_{far}) $$

2.  **Exit Conditions**:
    *   If $t_{min} > t_{max}$: The ray missed (intervals don't overlap).
    *   If $t_{max} < 0$: The box is behind the ray.

**Code Reference**: `RayUtils.rayAABBIntersection`.

---

## Phase 2: Geometry Nodes System

The Geometry Nodes system allows non-destructive procedural modeling through a **Directed Acyclic Graph (DAG)**.

### 2.1 Graph Theory & Evaluation

#### 2.1.1 Pull-Based Architecture (Lazy Evaluation)
Unlike event-driven (push) systems, this engine uses a "pull" request model starting from the final `GroupOutputNode`.

**Mathematical Formulation**:
Let $G = (V, E)$ be the DAG where vertices $V$ are nodes and edges $E$ are socket connections.
Let $f_v: \mathbb{I} \to \mathbb{O}$ be the execution function of node $v$.

To compute the value of a specific output socket $S_{out}$ of node $n$:
1.  Identify all input sockets $S_{in}^{(i)}$ of $n$.
2.  For each $S_{in}^{(i)}$:
    *   If connected to an upstream socket $S_{prev}$, recursively evaluate $S_{prev}$.
    *   If disconnected, use the default value $D_i$.
3.  Compute $Result = f_n( \{ Value(S_{in}^{(i)}) \} )$.

**Algorithm (Recursive Depth-First)**:
```dart
Value Evaluate(Socket s) {
  if (MemoizationTable.has(s)) return MemoizationTable.get(s);
  
  Node n = s.node;
  Inputs = [];
  for (InputSocket in_sock in n.inputs) {
    if (in_sock.isConnected) {
      Inputs.add(Evaluate(in_sock.source));
    } else {
      Inputs.add(in_sock.defaultValue);
    }
  }
  
  Outputs = n.execute(Inputs);
  MemoizationTable.store(n.outputs, Outputs);
  return Outputs[s.index];
}
```

#### 2.1.2 Topological Sort
While the recursive method implicitly traverses dependencies, a topological sort is equivalent to the evaluation order.
A topological ordering of $G$ is a linear ordering such that for every edge $(u, v)$, vertex $u$ comes before $v$.
This ensures inputs are always ready before a node executes.

### 2.2 Mathematical Operations on Geometry

#### 2.2.1 Transformation Node Logic
The `TransformNode` applies an affine transformation to every vertex in a `GeoMesh`.

**Inputs**:
*   Translation $\mathbf{t} = (t_x, t_y, t_z)$
*   Rotation (Euler XYZ) $\mathbf{r} = (\theta_x, \theta_y, \theta_z)$
*   Scale $\mathbf{s} = (s_x, s_y, s_z)$

**Matrix Composition Order**:
To match standard 3D modeling behavior (like Blender), operations are applied in **Scale $\to$ Rotate $\to$ Translate** order (reading right-to-left in column-vector notation).

$$ v' = \mathbf{M} \cdot v $$

$$ \mathbf{M} = \mathbf{T}(\mathbf{t}) \cdot \mathbf{R}(\mathbf{r}) \cdot \mathbf{S}(\mathbf{s}) $$

**Euler Rotation Decomposition**:
$$ \mathbf{R}(\theta_x, \theta_y, \theta_z) = \mathbf{R}_z(\theta_z) \cdot \mathbf{R}_y(\theta_y) \cdot \mathbf{R}_x(\theta_x) $$

$$
\mathbf{R}_x(\theta) = \begin{bmatrix} 1 & 0 & 0 & 0 \\ 0 & \cos\theta & -\sin\theta & 0 \\ 0 & \sin\theta & \cos\theta & 0 \\ 0 & 0 & 0 & 1 \end{bmatrix}
$$

**Why this order?**
1.  **Scaling** happens in local object space axes.
2.  **Rotation** spins the scaled object.
3.  **Translation** moves the result to the desired location.
*Reversing this would cause translation to be affected by scaling (moving farther than expected) or rotation (orbiting origin).*

#### 2.2.2 Normal Transformation
If we transform vertices by $\mathbf{M}$, normal vectors $\mathbf{n}$ cannot simply be multiplied by $\mathbf{M}$ if $\mathbf{M}$ includes non-uniform scaling.
Tangents transform with $\mathbf{M}$, but normals transform with the **Inverse Transpose**.

**Proof**:
Let $\mathbf{t}$ be a tangent vector and $\mathbf{n}$ be a normal such that $\mathbf{n} \cdot \mathbf{t} = 0$.
After transformation: $\mathbf{t}' = \mathbf{M}\mathbf{t}$ and $\mathbf{n}' = \mathbf{N}\mathbf{n}$.
We require $\mathbf{n}' \cdot \mathbf{t}' = 0$:
$$ (\mathbf{N}\mathbf{n})^T (\mathbf{M}\mathbf{t}) = 0 $$
$$ \mathbf{n}^T \mathbf{N}^T \mathbf{M} \mathbf{t} = 0 $$
For this to hold for all $\mathbf{t}, \mathbf{n}$, we need $\mathbf{N}^T \mathbf{M} = \mathbf{I}$.
$$ \mathbf{N}^T = \mathbf{M}^{-1} \implies \mathbf{N} = (\mathbf{M}^{-1})^T $$

*Note: For orthogonal matrices (only rotation/translation), $(\mathbf{M}^{-1})^T = \mathbf{M}$, so $\mathbf{N} = \mathbf{M}$.*

### 2.3 Mesh Data Structures & Complexity

#### 2.3.1 Fan Triangulation
Rendering requires converting N-gons to triangles.
For a convex polygon with vertices $v_0, \dots, v_{k-1}$, we create triangles $(v_0, v_i, v_{i+1})$ for $i=1 \dots k-2$.

**Complexity**:
*   Triangles generated: $k-2$
*   Indices generated: $3(k-2)$
*   Time Complexity: $O(k)$ per face.
*   Total Mesh Complexity: $O(V_{total})$ where $V_{total}$ is sum of face vertices.

#### 2.3.2 Memory Layout
Positions are stored as a flat `Float32List` $[x_0, y_0, z_0, x_1, y_1, z_1, \dots]$.
*   **Cache Locality**: Accessing $v_i$ fetches $x, y, z$ together (contiguous memory).
*   **Vectorization**: SIMD instructions can load 4 floats (XYZW) efficiently.

### 2.4 Procedural Distribution Logic (Scattering)
The `DistributePointsOnFacesNode` utilizes **Barycentric Coordinates** to scatter points uniformly across triangles.

#### 2.4.1 Random Point on Triangle
Given a triangle with vertices $A, B, C$, a point $P$ can be defined as:
$$ P = A + r_1 (B-A) + r_2 (C-A) $$
where $r_1, r_2 \in [0, 1]$ are random numbers.

**Folding Condition**:
If $r_1 + r_2 > 1$, the point lies outside the triangle (in the other half of the parallelogram). To map it back inside:
$$ r_1' = 1 - r_1, \quad r_2' = 1 - r_2 $$
This ensures a uniform distribution over the triangle area, proportional to its geometric area area.

#### 2.4.2 Density Calculation
The number of points $N$ for a triangle is determined by:
$$ N = \text{round}(\text{Area}(T) \times \text{Density}) $$
$$ \text{Area}(T) = 0.5 \times \| (B-A) \times (C-A) \| $$

### 2.5 Pseudo-Random Noise Generation
The `NoiseNode` implements a hash-based pseudo-random number generator (PRNG) for performance, avoiding the cost of Perlin gradient lookup tables for simple use cases.

**Sine-Hash Function**:
$$ \text{noise}(\vec{p}) = \text{frac}(\sin(\vec{p} \cdot \vec{k}) \times 43758.5453) $$
where constant $\vec{k} = (12.9898, 78.233, 37.719)$.
*   **Determinism**: Returns the same value for the same constant position.
*   **Artifacts**: High-frequency periodic artifacts exist but are sufficient for terrain displacement at reasonable scales.

## Phase 3: Group Theory Visualizers

This module is dedicated to abstract algebra, specifically finite group theory.

### 3.1 Group Actions (Orbit-Stabilizer)

The `GroupActionVisualizer` demonstrates the action of the Dihedral Group $D_4$ on the vertices of a square $X = \{1, 2, 3, 4\}$.

#### 3.1.1 The Orbit-Stabilizer Theorem
**Theorem**: For a group $G$ acting on a set $X$, and any $x \in X$:
$$ |G| = |\mathcal{O}_x| \cdot |\text{Stab}_G(x)| $$
where:
*   Orbit $\mathcal{O}_x = \{ g \cdot x \mid g \in G \}$
*   Stabilizer $\text{Stab}_G(x) = \{ g \in G \mid g \cdot x = x \}$

**Proof (Sketch)**:
Define a map $\varphi: G/\text{Stab}_G(x) \to \mathcal{O}_x$ by $\varphi(g \text{Stab}_G(x)) = g \cdot x$.
1.  **Well-defined**: If $g_1 S = g_2 S$, then $g_2^{-1}g_1 \in S$, so $g_2^{-1}g_1 \cdot x = x \implies g_1 \cdot x = g_2 \cdot x$.
2.  **Injective**: If $g_1 \cdot x = g_2 \cdot x$, then $g_2^{-1}g_1 \cdot x = x$, so $g_2^{-1}g_1 \in S \implies g_1 S = g_2 S$.
3.  **Surjective**: By definition of the orbit.
Thus, there is a bijection between cosets of the stabilizer and the orbit. By Lagrange's theorem, $|G| = |S| \cdot [G:S] = |\text{Stab}| \cdot |\mathcal{O}|$.

#### 3.1.2 Implementation: Dihedral Group $D_4$
Elements are $\{e, r, r^2, r^3, s, sr, sr^2, sr^3\}$.
Action on vertices $1, 2, 3, 4$ (Top-Left clockwise):
*   $r (90^\circ)$: $(1, 2, 3, 4) \to (2, 3, 4, 1)$
*   $s (\text{Reflect } |)$: $(1,2)(3,4)$ swap $\to (2, 1, 4, 3)$

**Orbit Calculation Algorithm**:
```dart
Set<int> calculateOrbit(Group G, int x) {
  Orbit = {};
  for (g in G.elements) {
    Orbit.add(g.apply(x));
  }
  return Orbit;
}
```

### 3.2 Coset Theory (Lagrange's Theorem)

The `CosetVisualizer` partitions a group $G$ (specifically $\mathbb{Z}_{12}$) by a subgroup $H$.

#### 3.2.1 Lagrange's Theorem
**Theorem**: If $H$ is a subgroup of finite group $G$, then $|H|$ divides $|G|$.
**Proof**:
1.  Cosets form a partition of $G$. (Every element $g \in G$ is in $gH$, and if $gH \cap kH \neq \emptyset$, then $gH = kH$).
2.  There is a bijection between any two cosets $aH$ and $bH$ via the map $x \mapsto ba^{-1}x$.
3.  Thus, all cosets have size $|H|$.
4.  If there are $k$ cosets, then $|G| = k \cdot |H|$.

#### 3.2.2 Coset Partition Algorithm
Used to generate colors for the visualizer:
1.  Compute subgroup $H = \langle g \rangle$ by repeated addition mod $n$.
2.  Initialize `Unvisited = G`.
3.  While `Unvisited` is not empty:
    *   Pick smallest $u \in \text{Unvisited}$.
    *   Generate Coset $C = u + H = \{ (u+h) \pmod n \mid h \in H \}$.
    *   Mark all $c \in C$ as visited.
    *   Store $C$.

### 3.3 Quotient Groups ($G/N$)

The `QuotientGroupVisualizer` shows how a group "collapses" when strictly preserving the structure of a Normal Subgroup.

#### 3.3.1 Normal Subgroups
A subgroup $N$ is normal ($N \trianglelefteq G$) if $gNg^{-1} = N$ for all $g \in G$.
*   In abelian groups like $\mathbb{Z}_{12}$, all subgroups are normal.

#### 3.3.2 Quotient Construction
The elements of $G/N$ are the cosets $\{gN\}$.
Group operation: $(aN) \cdot (bN) = (ab)N$.
**Visualizer Logic**:
*   Orbits of the subgroup become "points" in the quotient visualization.
*   For $\mathbb{Z}_{12}$ and $N = \langle 4 \rangle = \{0, 4, 8\}$, the quotient is $\mathbb{Z}_{12}/\langle 4 \rangle \cong \mathbb{Z}_4$.
*   Elements:
    *   $0 + N = \{0, 4, 8\}$ (Identity)
    *   $1 + N = \{1, 5, 9\}$
    *   $2 + N = \{2, 6, 10\}$
    *   $3 + N = \{3, 7, 11\}$

## Phase 4: Linear Algebra Visualizers

This module enables interactive exploration of vector spaces, implementing $\mathbb{R}^2$ operations from scratch.

### 4.1 Eigen Theory (EigenVisualizer)

Demonstrates the spectral theorem for $2 \times 2$ real matrices.

#### 4.1.1 Characteristic Equation derivation
For a matrix $A = \begin{bmatrix} a & b \\ c & d \end{bmatrix}$, we solve $A\mathbf{v} = \lambda \mathbf{v}$ or $(A - \lambda I)\mathbf{v} = 0$.
Non-trivial solutions exist iff $\det(A - \lambda I) = 0$.

$$ \det \begin{bmatrix} a-\lambda & b \\ c & d-\lambda \end{bmatrix} = 0 $$
$$ (a-\lambda)(d-\lambda) - bc = 0 $$
$$ \lambda^2 - (a+d)\lambda + (ad-bc) = 0 $$

Recalling $\text{tr}(A) = a+d$ and $\det(A) = ad-bc$:
$$ \lambda^2 - \text{tr}(A)\lambda + \det(A) = 0 $$

#### 4.1.2 Finding Eigenvectors
For each real $\lambda$, we find the null space of $A - \lambda I$.
*   If $c \neq 0$: The row $(a-\lambda, b)$ is perpendicular to $\mathbf{v}$. A valid $\mathbf{v}$ is $(\lambda - d, c)$ normalized.
*   If $b \neq 0$: A valid $\mathbf{v}$ is $(b, \lambda - a)$ normalized.
*   If $b=c=0$: $A$ is diagonal. $\mathbf{e}_1, \mathbf{e}_2$ are eigenvectors.

### 4.2 Basis & Span (BasisVisualizer)

This tool visualizes how linear combinations $c_1 \mathbf{v}_1 + c_2 \mathbf{v}_2$ cover the plane.

#### 4.2.1 Linear Independence
Two vectors $\mathbf{v}_1, \mathbf{v}_2 \in \mathbb{R}^2$ are independent if $c_1 \mathbf{v}_1 + c_2 \mathbf{v}_2 = 0 \implies c_1=c_2=0$.
Geometrically, they form a basis iff they are not parallel.
Algorithmically, we check the determinant of the matrix formed by them:
$$ \det(\mathbf{v}_1, \mathbf{v}_2) = v_{1x}v_{2y} - v_{1y}v_{2x} $$
If $|\det| > \epsilon$, they are a basis.

#### 4.2.2 Change of Basis
Any point $P$ can be represented as coordinates relative to basis $B = \{\mathbf{v}_1, \mathbf{v}_2\}$.
$$ P_{world} = \begin{bmatrix} \mathbf{v}_1 & \mathbf{v}_2 \end{bmatrix} P_{basis} $$
$$ P_{basis} = \begin{bmatrix} \mathbf{v}_1 & \mathbf{v}_2 \end{bmatrix}^{-1} P_{world} $$

### 4.3 Determinant Interpretation
The visualizer shows the unit square defined by $\mathbf{i}, \mathbf{j}$ transforming into the parallelogram defined by $\mathbf{v}_1, \mathbf{v}_2$.
*   **Area**: The area of the parallelogram is exactly $|\det(A)|$.
*   **Orientation**: If $\det(A) < 0$, the "winding order" of vertices flips (e.g., clockwise to counter-clockwise), acting like a mirror.

## Phase 5: Calculus Visualizers

### 5.1 Limits ($\epsilon-\delta$ Definition)

The `LimitsVisualizer` provides an interactive proof of limits using the formal definition.

#### 5.1.1 Formal Definition
$\lim_{x \to a} f(x) = L$ if for every $\epsilon > 0$, there exists a $\delta > 0$ such that:
$$ 0 < |x - a| < \delta \implies |f(x) - L| < \epsilon $$

**Visualization Logic**:
*   **$\epsilon$-band**: Horizontal strip $L - \epsilon < y < L + \epsilon$.
*   **$\delta$-band**: Vertical strip $a - \delta < x < a + \delta$.
*   **Success Condition**: The function graph must remain inside the "box" defined by the intersection of bands for all $x$ in the $\delta$-range (excluding $a$).

### 5.2 Differential Equations (Slope Fields)

Visualizes first-order ODEs of the form $y' = F(x, y)$.

#### 5.2.1 Slope Field Generation
We sample a grid of points $(x_i, y_j)$. At each point, we draw a small line segment with slope $m = F(x_i, y_j)$.
The angle of the segment is $\theta = \arctan(F(x_i, y_j))$.

#### 5.2.2 Numerical Solution (Euler's Method)
To plot a particular solution passing through $(x_0, y_0)$:
$$ y_{n+1} = y_n + h \cdot F(x_n, y_n) $$
$$ x_{n+1} = x_n + h $$
where $h$ is the step size.

### 5.3 Volumes of Revolution

Calculates volumes of solids formed by rotating $f(x)$ around an axis.

#### 5.3.1 Disc Method
used when rotating around the x-axis and the region touches the axis.
$$ V = \int_a^b \pi [f(x)]^2 \, dx $$
*Derivation*: Sum of cylinders with radius $r=f(x)$ and height $dx$.

#### 5.3.2 Washer Method
Used when there is a gap between the region and the axis ($R(x)$ outer, $r(x)$ inner).
$$ V = \int_a^b \pi ([R(x)]^2 - [r(x)]^2) \, dx $$

#### 5.3.3 Shell Method
Used for rotation around y-axis (or complex x-axis cases). Sum of cylindrical shells.
$$ V = \int_a^b 2\pi x f(x) \, dx $$
*   Radius $= x$
*   Height $= f(x)$
*   Thickness $= dx$
*   Surface Area $= 2\pi r h = 2\pi x f(x)$

## Phase 6: Integration Library

### 6.1 Riemann Sums (RiemannSumScreen)

Approximates the definite integral $\int_a^b f(x) \, dx$ using rectangular partitions.

#### 6.1.1 Partition Theory
We divide $[a, b]$ into $n$ subintervals of width $\Delta x = \frac{b-a}{n}$.
The sample points $x_i^*$ determine the height of each rectangle.
$$ S_n = \sum_{i=1}^n f(x_i^*) \Delta x $$

**Implemented Methods**:
*   **Left Endpoint**: $x_i^* = a + (i-1)\Delta x$. Error $O(1/n)$.
*   **Right Endpoint**: $x_i^* = a + i\Delta x$. Error $O(1/n)$.
*   **Midpoint**: $x_i^* = a + (i-0.5)\Delta x$. Error $O(1/n^2)$ (Better accuracy).

#### 6.1.2 Analytical Integral
For polynomial functions, we compute the exact area using the power rule:
$$ \int x^n \, dx = \frac{x^{n+1}}{n+1} $$
The visualizer compares the numerical sum $S_n$ against this exact value $F(b) - F(a)$.

### 6.2 U-Substitution (SubstitutionScreen)

Visualizes the **Reverse Chain Rule**.
$$ \int f(g(x)) \cdot g'(x) \, dx = F(g(x)) + C $$
Let $u = g(x)$, then $du = g'(x) dx$.
$$ \int f(u) \, du = F(u) + C $$

**Visualizer Step Logic**:
1.  **Selection**: Identify $u$.
2.  **Differentiation**: Compute $du$.
3.  **Substitution**: Rewrite integral in terms of $u$.
4.  **Integration**: Solve $\int f(u) du$.
5.  **Back-Substitution**: Replace $u$ with $g(x)$.

### 6.3 Integration by Parts (IntegrationByPartsScreen)

Derived from the **Product Rule** for differentiation:
$$ \frac{d}{dx}(uv) = u \frac{dv}{dx} + v \frac{du}{dx} $$
Integrating both sides:
$$ uv = \int u \, dv + \int v \, du $$
Rearranging gives the formula:
$$ \int u \, dv = uv - \int v \, du $$

**LIATE Rule** for choosing $u$:
1.  **L**ogarithmic ($\ln x$)
2.  **I**nverse Trig ($\arctan x$)
3.  **A**lgebraic ($x^2$)
4.  **T**rigonometric ($\sin x$)
5.  **E**xponential ($e^x$)

### 6.4 Partial Fractions (PartialFractionsScreen)

Decomposes rational functions $\frac{P(x)}{Q(x)}$ into simpler forms.
For linear factors in denominator:
$$ \frac{1}{(x+a)(x+b)} = \frac{A}{x+a} + \frac{B}{x+b} $$
Solving for coefficients $A, B$ allows integrating term-by-term into $\ln|x+a|$.

**Implemented Forms**:
*   Basic: $\frac{1}{a+bu} \to \frac{1}{b}\ln|a+bu|$
*   Squared Denominator: $\frac{u}{(a+bu)^2}$
*   Linear Numerator: $\frac{u}{a+bu}$

## Phase 7: Complex Analysis

### 7.1 the Complex Plane (ComplexPlaneVisualizer)

Visualizes fundamental operations on $\mathbb{C} \cong \mathbb{R}^2$.

#### 7.1.1 Euler's Formula
$$ e^{i\theta} = \cos\theta + i\sin\theta $$
**Proof Visualization**: The visualizer animates a point moving along the unit circle, tracking $(\cos\theta, \sin\theta)$.

#### 7.1.2 Multiplication Geometry
For $z_1 = r_1 e^{i\theta_1}$ and $z_2 = r_2 e^{i\theta_2}$:
$$ z_1 z_2 = r_1 r_2 e^{i(\theta_1 + \theta_2)} $$
*   **Magnitudes multiply**: $|z_1 z_2| = |z_1||z_2|$
*   **Angles add**: $\arg(z_1 z_2) = \arg(z_1) + \arg(z_2)$

### 7.2 Conformal Mappings (ConformalMappingVisualizer)

A mapping $w = f(z)$ is **conformal** if it preserves angles locally. This holds for analytic functions where $f'(z) \neq 0$.

#### 7.2.1 Implemented Mappings
1.  **Identity**: $f(z) = z$
2.  **Square**: $f(z) = z^2$. Doubles angles at origin. Maps first quadrant to upper half-plane.
3.  **Exponential**: $f(z) = e^z = e^x(\cos y + i\sin y)$. Maps horizontal lines to rays, vertical lines to circles.
4.  **Reciprocal**: $f(z) = 1/z$. Inversion across unit circle + reflection.
5.  **Möbius (Cayley Transform)**:
    $$ f(z) = \frac{z-1}{z+1} $$
    Maps the Unit Disk ($|z|<1$) to the Left Half-Plane ($\text{Re}(w) < 0$).

#### 7.2.2 Visualization Algorithm
We render a grid in the domain $z$-plane. For every point $(x, y)$ on the grid lines, we compute $u + iv = f(x + iy)$ and draw the transformed grid in the $w$-plane.
Interpolation step $t \in [0, 1]$: $L(z) = (1-t)z + t f(z)$ shows the morphing.

## Phase 8: Topology Visualizers

This phase covers Point-Set Topology and basic Algebraic Topology.

### 8.1 Metric Spaces (MetricBallVisualizer)

Visualizes open balls $B_r(p) = \{ x \in X : d(x, p) < r \}$ under different metrics.

#### 8.1.1 Metrics on $\mathbb{R}^2$
1.  **Euclidean ($L_2$)**: Standard distance.
    $$ d(x,y) = \sqrt{(x_1-y_1)^2 + (x_2-y_2)^2} $$
    *   Unit Ball: Circle.
2.  **Taxicab ($L_1$)**: Sum of absolute differences.
    $$ d(x,y) = |x_1-y_1| + |x_2-y_2| $$
    *   Unit Ball: Diamond (Square rotated 45°).
3.  **Chebyshev ($L_\infty$)**: Maximum difference.
    $$ d(x,y) = \max(|x_1-y_1|, |x_2-y_2|) $$
    *   Unit Ball: Square aligned with axes.

### 8.2 Gluing Diagrams (GluingDiagramVisualizer)

Constructs surfaces as Quotient Spaces $X / \sim$ by identifying edges of a square $[0,1] \times [0,1]$.

#### 8.2.1 Surface Classification
Let edges be $a$ (top/bottom) and $b$ (left/right). Arrows indicate orientation.
*   **Cylinder**: $a \sim a$ (same orientation). $b$ not glued.
*   **Möbius Strip**: $a \sim a^{-1}$ (opposite orientation).
*   **Torus ($T^2$)**: $a \sim a$, $b \sim b$.
*   **Klein Bottle ($K$)**: $a \sim a$, $b \sim b^{-1}$. Non-orientable.
*   **Real Projective Plane ($\mathbb{R}P^2$)**: $a \sim a^{-1}$, $b \sim b^{-1}$.

### 8.3 Path Homotopy (PathHomotopyVisualizer)

Visualizes the Fundamental Group $\pi_1(X, x_0)$, the group of loops up to continuous deformation (homotopy).

#### 8.3.1 Computing $\pi_1(X)$
*   **Plane ($\mathbb{R}^2$)**: Simply connected. All loops contract to a point. $\pi_1 \cong \{1\}$.
*   **Circle ($S^1$)**: Loops wrap around the hole $n$ times. $\pi_1 \cong \mathbb{Z}$ (Winding Number).
*   **Torus ($T^2$)**: Product of two circles $S^1 \times S^1$. $\pi_1 \cong \mathbb{Z} \times \mathbb{Z}$.
*   **Sphere ($S^2$)**: A loop can slip off the "cap". Simply connected. $\pi_1 \cong \{1\}$.

**Algorithm**:
The visualizer creates a loop parameterized by $t \in [0, 1]$.
Contraction animation blends the loop $ \gamma(t) $ to the constant path $c(t) = x_0$ via $H(t, s) = (1-s)\gamma(t) + s x_0$. This is only valid if the space is simply connected or the loop is trivial.

## Phase 9: Trigonometry Visualizers

### 9.1 Unit Circle (UnitCircleScreen)

The unit circle is the set of points $(x, y)$ such that $x^2 + y^2 = 1$.
Defining $\theta$ as the angle from the positive x-axis:
*   $x = \cos\theta$
*   $y = \sin\theta$
*   $\tan\theta = y/x$ (Slope of the line)

**Visualization**:
A point moves on the circle. Projections to the axes show $\cos\theta$ (horizontal) and $\sin\theta$ (vertical). A tangent line demonstrates $\tan\theta$.

### 9.2 Wave Mathematics (TrigWavesScreen)

Visualizes the general sinusoidal function:
$$ y(t) = A \sin(2\pi f t + \phi) $$
**Parameters**:
*   **Amplitude ($A$)**: Maximum displacement from equilibrium.
*   **Frequency ($f$)**: Number of cycles per unit time (or space). In code, modeled as regular coefficient $B$ in $\sin(Bx)$.
*   **Phase Shift ($\phi$)**: Horizontal translation.

**Sampling Algorithm**:
Discretize domain $[-2\pi, 2\pi]$ with step $\Delta x = 0.1$.
Compute $y_i = A \sin(f x_i + \phi)$.
Connect points $(x_i, y_i)$ with line segments using `FlChart`.

### 9.3 Trigonometric Identities (TrigIdentityScreen)

Numerical verification of key identities.

#### 9.3.1 Pythagorean Identity
$$ \sin^2\theta + \cos^2\theta = 1 $$
**Proof Idea**: By definition on unit circle $y^2 + x^2 = 1$.

#### 9.3.2 Double Angle Formulas
Derived from Sum Formulas with $\alpha = \beta = \theta$.
$$ \sin(2\theta) = 2\sin\theta\cos\theta $$
$$ \cos(2\theta) = \cos^2\theta - \sin^2\theta $$

#### 9.3.3 Sum/Difference Formulas
$$ \sin(\alpha \pm \beta) = \sin\alpha\cos\beta \pm \cos\alpha\sin\beta $$
Visualizer computes LHS and RHS independently for arbitrary $\theta$ and checks equality within $\epsilon = 10^{-4}$.

## Phase 10: Differential Geometry & Advanced Topics

### 10.1 Tangent Spaces (TangentSpaceVisualizer)

Visualizes the tangent space $T_p M$ of a surface $M$ at point $p$.

#### 10.1.1 Parametrized Surface
For a sphere $S^2$, we use spherical coordinates $(\theta, \phi)$:
$$ r(\theta, \phi) = (\cos\phi\cos\theta, \cos\phi\sin\theta, \sin\phi) $$

#### 10.1.2 Basis Vectors
The tangent plane is spanned by the partial derivatives of the position vector:
$$ \partial_\theta = \frac{\partial r}{\partial \theta} = (-\cos\phi\sin\theta, \cos\phi\cos\theta, 0) $$
$$ \partial_\phi = \frac{\partial r}{\partial \phi} = (-\sin\phi\cos\theta, -\sin\phi\sin\theta, \cos\phi) $$
The visualizer renders these vectors originating from $p$ and the plane they define.

### 10.2 Algebraic Varieties (VarietyVisualizer)

Visualizes affine varieties $V(S)$, the set of solutions to a system of polynomial equations.
$$ V(f) = \{ (x, y) \in k^2 : f(x, y) = 0 \} $$

#### 10.2.1 Singularities
We explore singularities where the tangent space dimension increases (derivative is zero).
1.  **Cusp**: $y^2 = x^3$. Singularity at $(0,0)$. Tangent is undefined (or entire plane).
2.  **Node**: $y^2 = x^3 + x^2$. Self-intersection at $(0,0)$. Two tangent lines.

#### 10.2.2 Rendering Algorithm
*   **Implicit Plotting**: For $f(x, y) = 0$, we check if $|f(x, y)| < \epsilon$.
*   **Parametric Plotting**: For rational curves, we use a parametrization $\gamma(t)$.
    *   Ex: Parabola $(t, t^2)$.
    *   Ex: Hyperbola $(\cosh t, \sinh t)$.

## Phase 11: Napkin Visualizer Library

### 11.1 Vector Fields (VectorFieldVisualizer)

Visualizes a field $F: \mathbb{R}^2 \to \mathbb{R}^2$.
$$ F(x, y) = (P(x, y), Q(x, y)) $$

#### 11.1.1 Operators
*   **Divergence** (Scalar): Measures net flow out of a point.
    $$ \nabla \cdot F = \frac{\partial P}{\partial x} + \frac{\partial Q}{\partial y} $$
    *   Visual: Red circles for Source ($>0$), Blue for Sink ($<0$).
*   **Curl** (Scalar in 2D): Measures rotation density.
    $$ \nabla \times F = \frac{\partial Q}{\partial x} - \frac{\partial P}{\partial y} $$
    *   Visual: Green arcs for CCW ($>0$), Purple for CW ($<0$).

#### 11.1.2 Examples
*   **Radial**: $F = (x, y)$. $\nabla \cdot F = 2$, $\nabla \times F = 0$.
*   **Rotational**: $F = (-y, x)$. $\nabla \cdot F = 0$, $\nabla \times F = 2$.

### 11.2 Ordinary Differential Equations (ODEVisualizer)

Solves initial value problems $y' = f(x, y)$ with $y(x_0) = y_0$.

#### 11.2.1 Slope Field
At every grid point $(x_i, y_j)$, we draw a small line segment with slope $m = f(x_i, y_j)$.

#### 11.2.2 Numerical Solution (Euler's Method)
$$ y_{n+1} = y_n + h \cdot f(x_n, y_n) $$
Visualized as a polyline connecting $(x_n, y_n)$.

### 11.3 Probability Distributions (ProbabilityVisualizer)

#### 11.3.1 Discrete Distributions
*   **Binomial ($n, p$)**: Number of successes in $n$ trials.
    $$ P(X=k) = \binom{n}{k} p^k (1-p)^{n-k} $$
*   **Poisson ($\lambda$)**: Events in fixed interval.
    $$ P(X=k) = e^{-\lambda} \frac{\lambda^k}{k!} $$

#### 11.3.2 Continuous Distributions
*   **Normal ($\mu, \sigma^2$)**: Bell curve.
    $$ f(x) = \frac{1}{\sqrt{2\pi\sigma^2}} e^{-\frac{(x-\mu)^2}{2\sigma^2}} $$
*   **Exponential ($\lambda$)**: Time between events.
    $$ f(x) = \lambda e^{-\lambda x} $$

## Phase 12: Quantum Mechanics

### 12.1 Bloch Sphere (BlochSphereVisualizer)

Visualizes the state of a single Qubit.
$$ |\psi\rangle = \alpha|0\rangle + \beta|1\rangle $$
Constraint: $|\alpha|^2 + |\beta|^2 = 1$.
Parameterization (up to global phase):
$$ |\psi\rangle = \cos(\theta/2)|0\rangle + e^{i\phi}\sin(\theta/2)|1\rangle $$
*   **$\theta$**: Probability amplitude mix ($0 \to |0\rangle, \pi \to |1\rangle$).
*   **$\phi$**: Relative phase (rotation around Z-axis).

### 12.2 Quantum Circuits (QuantumCircuitVisualizer)

Visualizes the application of Unitary Gates to qubit lines.

#### 12.2.1 Single Qubit Gates
*   **Hadamard ($H$)**: Creates superposition.
    $$ H = \frac{1}{\sqrt{2}} \begin{pmatrix} 1 & 1 \\ 1 & -1 \end{pmatrix} $$
*   **Pauli-X ($X$)**: Bit flip (NOT).
    $$ X = \begin{pmatrix} 0 & 1 \\ 1 & 0 \end{pmatrix} $$
*   **Pauli-Z ($Z$)**: Phase flip.
    $$ Z = \begin{pmatrix} 1 & 0 \\ 0 & -1 \end{pmatrix} $$

#### 12.2.2 Multi-Qubit Gates
*   **CNOT**: Controlled-NOT on two qubits.
    $$ \text{CNOT} = \begin{pmatrix} 1 & 0 & 0 & 0 \\ 0 & 1 & 0 & 0 \\ 0 & 0 & 0 & 1 \\ 0 & 0 & 1 & 0 \end{pmatrix} $$

---

# Conclusion

This document provides a comprehensive mathematical and architectural overview of the entire Antigravity Physics Engine and Math Reference application. Every visualizer is backed by rigorous mathematical proofs and precise implementation logic, ensuring 10x understanding of the codebase.

