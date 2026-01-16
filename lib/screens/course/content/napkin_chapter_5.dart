const String napkinChapter5Content = r"""
# Chapter 5: Topology

Topology is often called "rubber sheet geometry." We study properties that are preserved under continuous deformations — stretching, bending, twisting — but NOT tearing or gluing (unless we explicitly say so).

---

## 5.1 Open Sets: The Foundation

In Chapter 2, we defined a **metric space** with a distance function. But topology generalizes this: instead of distances, we just declare which sets are "open."

**Definition**: A **topology** on a set $X$ is a collection $\mathcal{T}$ of subsets (called **open sets**) such that:
1.  $\emptyset$ and $X$ are open.
2.  Any union of open sets is open.
3.  Any **finite** intersection of open sets is open.

The pair $(X, \mathcal{T})$ is called a **topological space**.

**Example**: On $\mathbb{R}$, the "standard topology" has open intervals $(a, b)$ as basis. Any union of open intervals is open.

**Example**: The **discrete topology** on $X$ declares EVERY subset open. (Very "fine" — everything is separated.)

**Example**: The **trivial topology** only has $\{∅, X\}$ as open sets. (Very "coarse" — nothing is separated.)

---

## 5.2 Continuous Maps

In calculus, continuity was about $\epsilon$-$\delta$. In topology, it's simpler:

**Definition**: A function $f: X \to Y$ between topological spaces is **continuous** if:
$$
U \text{ open in } Y \implies f^{-1}(U) \text{ open in } X
$$

That's it! Preimages of open sets must be open.

**Intuition**: $f$ is continuous if it "doesn't tear" — nearby points in $X$ map to nearby points in $Y$.

---

## 5.3 Homeomorphisms

**Definition**: A **homeomorphism** is a bijection $f: X \to Y$ where both $f$ and $f^{-1}$ are continuous.

If a homeomorphism exists, we say $X$ and $Y$ are **homeomorphic** (topologically the same).

**Examples**:
*   $(0, 1) \cong \mathbb{R}$ (the open interval is homeomorphic to the entire real line!)
*   A coffee mug $\cong$ a donut (torus) — both have one hole.
*   A sphere $\ncong$ a torus — they have different numbers of holes.

**Key Insight**: Homeomorphism is an equivalence relation. We classify spaces "up to homeomorphism."

---

## 5.4 Quotient Topology: Gluing

This is where topology gets creative. We can construct new spaces by **gluing** parts of existing spaces together.

**Definition**: Given a space $X$ and an equivalence relation $\sim$, the **quotient space** $X / \sim$ has points $[x]$ (equivalence classes) and the topology where $U$ is open iff $\pi^{-1}(U)$ is open in $X$.

### Fundamental Polygons

Take a square $[0,1] \times [0,1]$. By gluing edges, we create:

| Gluing | Result |
|--------|--------|
| Left $\to$ Right (same direction) | **Cylinder** |
| Left $\to$ Right (opposite direction) | **Möbius Strip** |
| Both pairs same direction | **Torus** ($S^1 \times S^1$) |
| One pair same, one opposite | **Klein Bottle** |
| Both pairs opposite | **Real Projective Plane** $\mathbb{RP}^2$ |

> [!TIP]
> Use the **Gluing Diagram Visualizer** below to construct these surfaces!

---

## 5.5 Connectedness

**Definition**: A space $X$ is **connected** if it cannot be written as a disjoint union of two non-empty open sets.

**Intuition**: $X$ is "in one piece."

**Examples**:
*   $\mathbb{R}$ is connected.
*   $\mathbb{R} \setminus \{0\} = (-\infty, 0) \cup (0, \infty)$ is NOT connected.
*   Any interval $[a, b]$ is connected.

**Path-Connectedness**: $X$ is **path-connected** if any two points can be joined by a continuous path.

**Fact**: Path-connected $\implies$ Connected. (The converse is false for weird spaces.)

---

## 5.6 Compactness

**Definition**: A space $X$ is **compact** if every open cover has a finite subcover.

**Intuition**: Compact spaces are "small" in a topological sense — you can't escape to infinity.

**Heine-Borel Theorem**: In $\mathbb{R}^n$, a set is compact iff it is **closed and bounded**.

**Examples**:
*   $[0, 1]$ is compact (closed and bounded).
*   $(0, 1)$ is NOT compact (not closed — the sequence $1/n$ has no limit in $(0,1)$).
*   $\mathbb{R}$ is NOT compact (not bounded).

**Key Property**: Continuous images of compact sets are compact.

---

## 5.7 The Fundamental Group

This is where algebraic topology begins. We use **algebra** to study topology!

**Idea**: Consider loops in a space $X$ based at a point $x_0$. Two loops are "the same" if one can be continuously deformed into the other (this is called a **homotopy**).

**Definition**: The **fundamental group** $\pi_1(X, x_0)$ is the set of homotopy classes of loops at $x_0$, with multiplication = concatenation of loops.

**Examples**:
*   $\pi_1(\mathbb{R}^n) = \{1\}$ (trivial) — any loop can be shrunk to a point.
*   $\pi_1(S^1) = \mathbb{Z}$ — loops are classified by how many times they wind around.
*   $\pi_1(\text{Torus}) = \mathbb{Z} \times \mathbb{Z}$ — two independent "winding numbers."

**Key Theorem**: If $X \cong Y$ (homeomorphic), then $\pi_1(X) \cong \pi_1(Y)$.

This gives us an **invariant**: if two spaces have different fundamental groups, they cannot be homeomorphic!

> [!IMPORTANT]
> Use the **Path Homotopy Visualizer** below to drag loops on different surfaces and see if they can be shrunk to a point!

---

## 5.8 Covering Spaces (Teaser)

A **covering space** of $X$ is a space $\tilde{X}$ with a map $p: \tilde{X} \to X$ that is "locally a homeomorphism."

**Example**: The real line $\mathbb{R}$ covers $S^1$ via $p(t) = e^{2\pi i t}$.

Covering spaces are intimately connected to the fundamental group — in fact, there's a 1-1 correspondence between covers and subgroups of $\pi_1(X)$!
""";
