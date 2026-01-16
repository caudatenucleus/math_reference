const String napkinChapter6Content = r"""
# Chapter 6: More on Groups

In Chapter 1, we learned the basics of groups. Now we go deeper: quotient groups, homomorphisms, group actions, and the powerful Sylow theorems.

---

## 6.1 Normal Subgroups

Not all subgroups are created equal. Some are "better behaved" than others.

**Definition**: A subgroup $N \subseteq G$ is **normal** if for every $g \in G$:
$$
gNg^{-1} = N
$$
We write $N \trianglelefteq G$.

**Equivalent definition**: $gN = Ng$ for all $g$ (left and right cosets are the same).

**Examples**:
*   In any abelian group, EVERY subgroup is normal (because $gng^{-1} = n$).
*   The center $Z(G) = \{z \in G : zg = gz \text{ for all } g\}$ is always normal.
*   In $S_n$, the alternating group $A_n$ (even permutations) is normal.

**Non-example**: In $S_3$, the subgroup $H = \{e, (12)\}$ is NOT normal.

> [!TIP]
> Use the **Normal Subgroup Visualizer** to check which subgroups of small groups are normal!

---

## 6.2 Quotient Groups

If $N$ is a normal subgroup of $G$, we can "divide" $G$ by $N$.

**Definition**: The **quotient group** $G/N$ has:
*   Elements: the cosets $gN$ for $g \in G$.
*   Operation: $(g_1 N)(g_2 N) = (g_1 g_2)N$.

This is well-defined ONLY if $N$ is normal. (Otherwise, coset multiplication is ambiguous!)

**Example**: $\mathbb{Z}/n\mathbb{Z}$ — we've seen this before! Here $N = n\mathbb{Z}$.

**Example**: $S_3 / A_3 \cong \mathbb{Z}/2\mathbb{Z}$ — there are only two cosets: even permutations and odd permutations.

**Key Insight**: $|G/N| = |G|/|N|$ (when $G$ is finite).

> [!TIP]
> Use the **Quotient Group Visualizer** to see how cosets "collapse" into single elements!

---

## 6.3 Homomorphisms

**Definition**: A **homomorphism** $\phi: G \to H$ between groups is a function that preserves the operation:
$$
\phi(g_1 g_2) = \phi(g_1) \phi(g_2)
$$

**Properties**:
*   $\phi(1_G) = 1_H$ (identity maps to identity).
*   $\phi(g^{-1}) = \phi(g)^{-1}$ (inverses map to inverses).

**Definition**: The **kernel** of $\phi$ is:
$$
\ker(\phi) = \{g \in G : \phi(g) = 1_H\}
$$

**Fundamental Theorem**: $\ker(\phi)$ is always a normal subgroup of $G$.

**First Isomorphism Theorem**: If $\phi: G \to H$ is a homomorphism, then:
$$
G / \ker(\phi) \cong \text{im}(\phi)
$$

This is one of the most important theorems in group theory!

---

## 6.4 Group Actions

Groups become truly powerful when they ACT on things.

**Definition**: A **group action** of $G$ on a set $X$ is a function $G \times X \to X$, written $(g, x) \mapsto g \cdot x$, such that:
1.  $1 \cdot x = x$ for all $x$.
2.  $(gh) \cdot x = g \cdot (h \cdot x)$ for all $g, h \in G$ and $x \in X$.

**Examples**:
*   $S_n$ acts on $\{1, 2, \ldots, n\}$ by permuting elements.
*   $GL_n(\mathbb{R})$ acts on $\mathbb{R}^n$ by matrix multiplication.
*   Any group $G$ acts on itself by left multiplication: $g \cdot h = gh$.

**Definition**: The **orbit** of $x$ is $G \cdot x = \{g \cdot x : g \in G\}$.

**Definition**: The **stabilizer** of $x$ is $G_x = \{g \in G : g \cdot x = x\}$.

**Orbit-Stabilizer Theorem**: For finite groups:
$$
|G| = |G \cdot x| \cdot |G_x|
$$

> [!IMPORTANT]
> Use the **Group Action Visualizer** to see orbits and stabilizers in action!

---

## 6.5 The Sylow Theorems

These theorems are incredibly useful for classifying finite groups.

**Definition**: Let $|G| = p^n m$ where $p \nmid m$. A **Sylow $p$-subgroup** is a subgroup of order $p^n$.

**Sylow's Theorems**:
1.  **Existence**: Sylow $p$-subgroups always exist.
2.  **Conjugacy**: All Sylow $p$-subgroups are conjugate to each other.
3.  **Counting**: The number $n_p$ of Sylow $p$-subgroups satisfies:
    *   $n_p \equiv 1 \pmod{p}$
    *   $n_p$ divides $m$

**Example**: $|G| = 12 = 2^2 \cdot 3$.
*   Sylow 2-subgroups have order 4. The number $n_2$ divides 3 and $n_2 \equiv 1 \pmod{2}$. So $n_2 \in \{1, 3\}$.
*   Sylow 3-subgroups have order 3. The number $n_3$ divides 4 and $n_3 \equiv 1 \pmod{3}$. So $n_3 \in \{1, 4\}$.

**Application**: If $n_p = 1$, the unique Sylow $p$-subgroup is normal!

---

## 6.6 Simple Groups (Teaser)

**Definition**: A group $G$ is **simple** if its only normal subgroups are $\{1\}$ and $G$ itself.

Simple groups are the "atoms" of group theory — every finite group can be built from simple groups (Jordan-Hölder theorem).

**Examples of simple groups**:
*   $\mathbb{Z}/p\mathbb{Z}$ for prime $p$.
*   $A_n$ for $n \geq 5$ (alternating groups).
*   The Monster group — the largest sporadic simple group with approximately $8 \times 10^{53}$ elements!

The **Classification of Finite Simple Groups** is one of the greatest achievements of 20th-century mathematics, spanning thousands of pages across hundreds of papers.
""";
