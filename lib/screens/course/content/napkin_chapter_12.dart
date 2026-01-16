const String napkinChapter12Content = r"""
# Chapter 12: Category Theory

Category theory is the "mathematics of mathematics" — it studies the structure of mathematical structures themselves.

---

## 12.1 What is a Category?

**Definition**: A **category** $\mathcal{C}$ consists of:
1.  A collection of **objects** $\text{ob}(\mathcal{C})$.
2.  For each pair of objects $A, B$, a set of **morphisms** $\text{Hom}(A, B)$.
3.  **Composition**: If $f: A \to B$ and $g: B \to C$, then $g \circ f: A \to C$.
4.  **Identity**: For each $A$, there's $\text{id}_A: A \to A$.

**Axioms**:
*   Associativity: $(h \circ g) \circ f = h \circ (g \circ f)$
*   Identity: $\text{id}_B \circ f = f = f \circ \text{id}_A$

---

## 12.2 Examples of Categories

| Category | Objects | Morphisms |
|----------|---------|-----------|
| **Set** | Sets | Functions |
| **Grp** | Groups | Homomorphisms |
| **Top** | Topological spaces | Continuous maps |
| **Vect_k** | Vector spaces over $k$ | Linear maps |
| **Ring** | Rings | Ring homomorphisms |

**Tip**: "Objects" don't have internal structure in category theory — only morphisms matter!

---

## 12.3 Isomorphisms

**Definition**: A morphism $f: A \to B$ is an **isomorphism** if there exists $g: B \to A$ with:
$$
g \circ f = \text{id}_A, \quad f \circ g = \text{id}_B
$$

In category theory, we say $A \cong B$ if an isomorphism exists.

**Philosophy**: Two objects are "the same" if they're isomorphic.

---

## 12.4 Functors

**Definition**: A **functor** $F: \mathcal{C} \to \mathcal{D}$ assigns:
*   To each object $A \in \mathcal{C}$, an object $F(A) \in \mathcal{D}$.
*   To each morphism $f: A \to B$, a morphism $F(f): F(A) \to F(B)$.

**Requirements**:
*   $F(\text{id}_A) = \text{id}_{F(A)}$
*   $F(g \circ f) = F(g) \circ F(f)$

**Examples**:
*   **Forgetful functor**: $U: \text{Grp} \to \text{Set}$ forgets the group structure.
*   **Free functor**: $F: \text{Set} \to \text{Grp}$ sends a set to the free group.
*   **Fundamental group**: $\pi_1: \text{Top}_* \to \text{Grp}$.

> [!TIP]
> Use the **Functor Visualizer** to see how functors map between categories!

---

## 12.5 Natural Transformations

**Definition**: Given functors $F, G: \mathcal{C} \to \mathcal{D}$, a **natural transformation** $\eta: F \Rightarrow G$ is a family of morphisms:
$$
\eta_A: F(A) \to G(A)
$$
such that for every $f: A \to B$:
$$
G(f) \circ \eta_A = \eta_B \circ F(f)
$$

**Diagram**:
```
F(A) --η_A--> G(A)
  |             |
F(f)          G(f)
  ↓             ↓
F(B) --η_B--> G(B)
```
The square commutes!

---

## 12.6 Universal Properties

Many constructions in math are characterized by **universal properties**.

**Product**: $A \times B$ is the unique object such that:
*   There exist projections $\pi_1: A \times B \to A$, $\pi_2: A \times B \to B$.
*   For any $X$ with maps to $A$ and $B$, there's a unique map $X \to A \times B$.

**Coproduct**: Dual notion — think disjoint union in Set.

**Initial/Terminal objects**:
*   **Initial**: Unique morphism TO every object.
*   **Terminal**: Unique morphism FROM every object.

---

## 12.7 Adjunctions

**Definition**: Functors $F: \mathcal{C} \to \mathcal{D}$ and $G: \mathcal{D} \to \mathcal{C}$ are **adjoint** if:
$$
\text{Hom}_\mathcal{D}(F(A), B) \cong \text{Hom}_\mathcal{C}(A, G(B))
$$
naturally in $A$ and $B$. We write $F \dashv G$.

**Examples**:
*   Free/Forgetful adjunction.
*   Tensor/Hom adjunction.

**Adjunctions are everywhere**: They capture the idea of "best approximation" from one category to another.
""";
