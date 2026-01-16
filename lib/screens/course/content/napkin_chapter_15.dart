const String napkinChapter15Content = r"""
# Chapter 15: Algebraic Geometry

Algebraic geometry studies solutions to polynomial equations — varieties — using tools from algebra.

---

## 15.1 Affine Varieties

**Definition**: An **affine variety** over a field $k$ is the solution set of polynomial equations:
$$
V(f_1, \ldots, f_m) = \{(x_1, \ldots, x_n) \in k^n : f_i(x) = 0 \text{ for all } i\}
$$

**Examples**:
*   $V(x^2 + y^2 - 1) \subseteq \mathbb{R}^2$: The unit circle.
*   $V(y^2 - x^3 - x) \subseteq \mathbb{C}^2$: An elliptic curve.
*   $V(xy) \subseteq k^2$: The union of coordinate axes.

---

## 15.2 The Zariski Topology

**Definition**: Closed sets are varieties. Open sets are complements of varieties.

This is very different from the usual topology:
*   A nonempty open set is "huge" — its complement is "thin".
*   Every two nonempty open sets intersect (in an irreducible space).

---

## 15.3 The Coordinate Ring

**Definition**: For a variety $V \subseteq k^n$:
$$
k[V] = k[x_1, \ldots, x_n] / I(V)
$$
where $I(V)$ = polynomials vanishing on $V$.

**Example**: For $V = V(y - x^2)$:
$$
k[V] = k[x, y] / (y - x^2) \cong k[x]
$$

**Key insight**: Geometry of $V$ ↔ Algebra of $k[V]$.

---

## 15.4 Hilbert's Nullstellensatz

**Theorem**: Over an algebraically closed field $k$:
$$
I(V(J)) = \sqrt{J}
$$
where $\sqrt{J} = \{f : f^n \in J \text{ for some } n\}$ is the radical.

**Consequence**: There's a bijection:
*   Radical ideals ↔ Varieties
*   Maximal ideals ↔ Points

---

## 15.5 Morphisms of Varieties

**Definition**: A **morphism** $\phi: V \to W$ is a map given by polynomials.

**Pullback**: Induces $\phi^*: k[W] \to k[V]$.

**Isomorphism**: Bijective morphism with polynomial inverse.

**Example**: The parabola $V(y - x^2)$ is isomorphic to $\mathbb{A}^1$ via $x \mapsto (x, x^2)$.

---

## 15.6 Projective Varieties

**Projective space**: $\mathbb{P}^n = (k^{n+1} \setminus \{0\}) / \sim$ where $(x_0 : \cdots : x_n) \sim (\lambda x_0 : \cdots : \lambda x_n)$.

**Projective variety**: Zero set of homogeneous polynomials.

**Why projective?**:
*   Compactness: Projective varieties are "complete".
*   All parallel lines meet at infinity.
*   Curves have better properties (e.g., Bezout's theorem).

**Bezout's Theorem**: Degree $d$ curve and degree $e$ curve intersect in exactly $de$ points (with multiplicity, in $\mathbb{P}^2$).

---

## 15.7 Schemes (Preview)

Modern algebraic geometry uses **schemes** instead of varieties.

**Idea**: Allow "nilpotent fuzz" — $(x^2)$ in $k[x]/(x^2)$ represents a "double point".

**Definition**: A scheme is a locally ringed space locally isomorphic to $\text{Spec}(A)$.

**Why schemes?**:
*   Handle intersections with multiplicity.
*   Work over any ring, not just fields.
*   Foundation for arithmetic geometry.
""";
