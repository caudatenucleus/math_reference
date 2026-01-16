const String napkinChapter11Content = r"""
# Chapter 11: Differential Geometry

Differential geometry studies curved spaces using calculus. It's the mathematical foundation of General Relativity.

---

## 11.1 Smooth Manifolds

**Definition**: An **$n$-manifold** is a topological space that locally looks like $\mathbb{R}^n$.

**Examples**:
*   $\mathbb{R}^n$ itself.
*   The sphere $S^2 \subset \mathbb{R}^3$.
*   The torus $T^2 = S^1 \times S^1$.

**Charts and Atlases**:
*   A **chart** is a homeomorphism $\phi: U \to V$ where $U \subseteq M$ and $V \subseteq \mathbb{R}^n$.
*   An **atlas** is a collection of charts covering $M$.
*   A manifold is **smooth** if transition maps are smooth.

---

## 11.2 Tangent Spaces

At each point $p$ of a manifold, there's a **tangent space** $T_p M$.

**Intuition**: Directions you can move starting from $p$.

**For surfaces in $\mathbb{R}^3$**: The tangent plane.

**Abstract definition**: Equivalence classes of curves through $p$, or derivations on smooth functions.

$$
T_p M \cong \mathbb{R}^n
$$

The collection of all tangent spaces forms the **tangent bundle** $TM$.

> [!TIP]
> Use the **Tangent Space Visualizer** to see tangent planes to surfaces!

---

## 11.3 Vector Fields

**Definition**: A **vector field** assigns a tangent vector to each point:
$$
X: M \to TM, \quad p \mapsto X_p \in T_p M
$$

**Example**: Wind velocity on Earth's surface.

**Integral curves**: Curves whose tangent is always $X$.

**Lie bracket**: $[X, Y] = XY - YX$ measures non-commutativity of flows.

---

## 11.4 Differential Forms

**Definition**: A **1-form** $\omega$ at $p$ is a linear map:
$$
\omega_p: T_p M \to \mathbb{R}
$$

**In coordinates**: $\omega = f_1 \, dx_1 + f_2 \, dx_2 + \cdots$

**$k$-forms**: Alternating multilinear maps on $k$ vectors.

**Exterior derivative**: $d: \Omega^k \to \Omega^{k+1}$ satisfies $d^2 = 0$.

---

## 11.5 Riemannian Metrics

**Definition**: A **Riemannian metric** $g$ assigns an inner product to each tangent space:
$$
g_p: T_p M \times T_p M \to \mathbb{R}
$$

**What it measures**:
*   **Length** of curves: $L(\gamma) = \int \sqrt{g(\dot\gamma, \dot\gamma)} \, dt$
*   **Angles** between vectors.
*   **Volume** of regions.

**Geodesics**: Shortest paths. On a sphere, geodesics are great circles.

---

## 11.6 Curvature

**Gaussian curvature** $K$: For surfaces, measures how curved space is at a point.
*   $K > 0$: Spherical (locally like a sphere).
*   $K = 0$: Flat (locally like a plane).
*   $K < 0$: Saddle-shaped (locally like a hyperbolic surface).

**Gauss's Theorema Egregium**: Gaussian curvature is an **intrinsic** property — you can measure it without embedding the surface in 3D!

**Riemann curvature tensor**: The full curvature for higher dimensions.

> [!IMPORTANT]
> Use the **Curvature Visualizer** to see parallel transport on curved surfaces!

---

## 11.7 Connections to Physics

**General Relativity**: Spacetime is a 4-dimensional Lorentzian manifold. Gravity is curvature!

**Einstein's equation**:
$$
R_{\mu\nu} - \frac{1}{2}Rg_{\mu\nu} = 8\pi G T_{\mu\nu}
$$

The left side is curvature. The right side is matter/energy.
""";
