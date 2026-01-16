const String napkinChapter7Content = r"""
# Chapter 7: Representation Theory

Representation theory studies groups through their **actions on vector spaces**. This connects abstract algebra to linear algebra, unlocking powerful computational tools.

---

## 7.1 What is a Representation?

**Definition**: A **representation** of a group $G$ on a vector space $V$ is a homomorphism:
$$
\rho: G \to GL(V)
$$
where $GL(V)$ is the group of invertible linear maps from $V$ to itself.

In other words, we assign to each group element $g$ an invertible matrix $\rho(g)$, such that:
$$
\rho(gh) = \rho(g)\rho(h)
$$

**Why do this?**
*   Groups are abstract. Matrices are concrete.
*   We can use linear algebra tools (eigenvalues, traces, etc.) to study groups.
*   Physics: Particles are classified by their representations under symmetry groups!

---

## 7.2 Examples of Representations

**Example 1**: The **trivial representation** of any group $G$ on $V = \mathbb{C}$ sends every element to the identity: $\rho(g) = 1$.

**Example 2**: The **standard representation** of $S_n$ on $\mathbb{C}^n$ permutes the basis vectors.
$$
\sigma \cdot e_i = e_{\sigma(i)}
$$

**Example 3**: For $G = \mathbb{Z}/n\mathbb{Z}$, let $\omega = e^{2\pi i/n}$. Then $\rho(k) = \omega^k$ defines a 1-dimensional representation.

**Example 4**: The **regular representation** of $G$ on $\mathbb{C}[G]$ (formal linear combinations of group elements) acts by left multiplication.

---

## 7.3 Reducibility and Irreducibility

**Definition**: A representation $(V, \rho)$ is **reducible** if there exists a proper subspace $W \subset V$ that is $G$-invariant (i.e., $\rho(g)W \subseteq W$ for all $g$).

If no such subspace exists, the representation is **irreducible** (or **simple**).

**Example**: The standard representation of $S_3$ on $\mathbb{C}^3$ is reducible. The subspace $W = \{(a,a,a) : a \in \mathbb{C}\}$ of constant vectors is invariant.

**Maschke's Theorem**: If $G$ is finite and we work over $\mathbb{C}$ (or any field whose characteristic doesn't divide $|G|$), then every representation is a **direct sum of irreducibles**.

---

## 7.4 Characters

**Definition**: The **character** of a representation $\rho$ is the function $\chi_\rho: G \to \mathbb{C}$ defined by:
$$
\chi_\rho(g) = \text{Tr}(\rho(g))
$$

**Key Properties**:
*   $\chi(1) = \dim V$ (the trace of the identity matrix).
*   $\chi$ is constant on conjugacy classes: $\chi(hgh^{-1}) = \chi(g)$.
*   Characters of irreducible representations form an orthonormal basis!

**Orthogonality Relations**:
$$
\frac{1}{|G|} \sum_{g \in G} \chi_\rho(g) \overline{\chi_\sigma(g)} = \begin{cases} 1 & \text{if } \rho \cong \sigma \\ 0 & \text{otherwise} \end{cases}
$$

---

## 7.5 The Character Table

For a finite group $G$, we can organize all irreducible characters into a **character table**:
*   Rows = irreducible representations.
*   Columns = conjugacy classes.
*   Entry = character value $\chi(g)$.

**Example**: Character table of $S_3$:

| Rep | e | (12) | (123) |
|-----|---|------|-------|
| Trivial | 1 | 1 | 1 |
| Sign | 1 | -1 | 1 |
| Standard | 2 | 0 | -1 |

The character table completely determines the representation theory of $G$!

> [!TIP]
> Use the **Character Table Visualizer** to explore character tables of small groups. Notice how the orthogonality relations work out!

---

## 7.6 Applications

**Physics**: The irreducible representations of:
*   $SO(3)$: Classify angular momentum states (s, p, d orbitals).
*   $SU(2)$: Classify spin states.
*   $SU(3)$: Classify quarks (Standard Model).

**Chemistry**: Molecular symmetries and spectroscopy.

**Number Theory**: The Langlands Program connects representations to number-theoretic objects.

**Coding Theory**: Error-correcting codes use representation theory for efficient encoding.
""";
