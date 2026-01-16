const String napkinChapter13Content = r"""
# Chapter 13: Algebraic Topology

Algebraic topology uses algebra (groups, rings, modules) to study topological spaces. The key idea: assign algebraic invariants to spaces that are preserved under homeomorphism.

---

## 13.1 Motivation: Why Algebra?

**Problem**: How do we prove $S^2$ is not homeomorphic to $T^2$ (torus)?

**Idea**: Assign a group to each space such that homeomorphic spaces have isomorphic groups. If the groups differ, the spaces can't be homeomorphic!

**The algebraic invariants**:
*   $\pi_1(X)$: Fundamental group (loops)
*   $H_n(X)$: Homology groups (holes)
*   $\pi_n(X)$: Higher homotopy groups

---

## 13.2 Homotopy

**Definition**: Two maps $f, g: X \to Y$ are **homotopic** ($f \simeq g$) if there exists a continuous:
$$
H: X \times [0,1] \to Y
$$
with $H(x, 0) = f(x)$ and $H(x, 1) = g(x)$.

**Homotopy equivalence**: $X \simeq Y$ if there exist $f: X \to Y$ and $g: Y \to X$ with $g \circ f \simeq \text{id}_X$ and $f \circ g \simeq \text{id}_Y$.

**Example**: A disk is homotopy equivalent to a point (just shrink it!).

---

## 13.3 The Fundamental Group (Review)

$$
\pi_1(X, x_0) = \{\text{loops at } x_0\} / \text{homotopy}
$$

**Examples**:
*   $\pi_1(\mathbb{R}^n) = 0$ (contractible)
*   $\pi_1(S^1) = \mathbb{Z}$
*   $\pi_1(S^n) = 0$ for $n \geq 2$
*   $\pi_1(T^2) = \mathbb{Z}^2$

**van Kampen Theorem**: Computes $\pi_1$ of a space from pieces.

---

## 13.4 Homology

Homology assigns a sequence of abelian groups $H_0, H_1, H_2, \ldots$ to each space.

**Intuition**:
*   $H_0$ counts connected components.
*   $H_1$ counts "1-dimensional holes" (loops that don't bound disks).
*   $H_2$ counts "2-dimensional holes" (voids).

**Singular Homology**: Built from continuous maps $\Delta^n \to X$ (singular simplices).

**Example**: For the torus $T^2$:
*   $H_0 = \mathbb{Z}$ (connected)
*   $H_1 = \mathbb{Z}^2$ (two independent loops)
*   $H_2 = \mathbb{Z}$ (one void)

> [!TIP]
> Use the **Homology Visualizer** to see holes in simplicial complexes!

---

## 13.5 Simplicial Complexes

**Definition**: A **simplicial complex** is built from simplices (points, edges, triangles, tetrahedra, ...) glued along faces.

**Chain complex**: 
$$
\cdots \to C_2 \xrightarrow{\partial_2} C_1 \xrightarrow{\partial_1} C_0 \to 0
$$
where $\partial^2 = 0$ (boundary of a boundary is empty).

**Homology**: $H_n = \ker(\partial_n) / \text{im}(\partial_{n+1})$

---

## 13.6 Exact Sequences

**Definition**: A sequence $\cdots \to A \xrightarrow{f} B \xrightarrow{g} C \to \cdots$ is **exact** if $\text{im}(f) = \ker(g)$.

**Short exact sequence**: $0 \to A \to B \to C \to 0$

**Long exact sequence of a pair**: For $A \subseteq X$:
$$
\cdots \to H_n(A) \to H_n(X) \to H_n(X, A) \to H_{n-1}(A) \to \cdots
$$

---

## 13.7 Cohomology (Preview)

**Cohomology** is the "dual" of homology.

$$
H^n(X; R) = \text{Hom}(H_n(X), R)
$$

**Cup product**: Makes $H^*(X)$ into a ring.

**Poincaré duality**: For closed orientable $n$-manifolds:
$$
H^k(M) \cong H_{n-k}(M)
$$
""";
