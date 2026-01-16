const String napkinChapter10Content = r"""
# Chapter 10: Measure Theory

Measure theory extends the notion of "length" and "area" to much more general settings. It's the foundation of modern probability and integration.

---

## 10.1 The Problem with Length

We want to assign a "size" to subsets of $\mathbb{R}$.

**Requirements**:
1.  Intervals should have length $b - a$.
2.  $m(A \cup B) = m(A) + m(B)$ if $A \cap B = \emptyset$.
3.  Translation invariance: $m(A + x) = m(A)$.

**Bad News**: There is NO function satisfying all these for ALL subsets of $\mathbb{R}$! (Vitali set)

**Solution**: Restrict to "nice" sets called **measurable sets**.

---

## 10.2 σ-Algebras

**Definition**: A **σ-algebra** on a set $X$ is a collection $\mathcal{M}$ of subsets satisfying:
1.  $X \in \mathcal{M}$.
2.  If $A \in \mathcal{M}$, then $A^c \in \mathcal{M}$ (closed under complements).
3.  If $A_1, A_2, \ldots \in \mathcal{M}$, then $\bigcup_{n=1}^{\infty} A_n \in \mathcal{M}$ (closed under countable unions).

**The Borel σ-algebra**: The smallest σ-algebra containing all open sets.

---

## 10.3 Measures

**Definition**: A **measure** on $(X, \mathcal{M})$ is a function $\mu: \mathcal{M} \to [0, \infty]$ satisfying:
1.  $\mu(\emptyset) = 0$.
2.  **Countable additivity**: $\mu\left(\bigcup_{n=1}^{\infty} A_n\right) = \sum_{n=1}^{\infty} \mu(A_n)$ for disjoint sets.

**Lebesgue Measure**: The unique measure on $\mathbb{R}$ that:
*   Assigns length $b - a$ to intervals $[a, b]$.
*   Is translation invariant.

**Key result**: Every interval, every open/closed set, and "most" sets you encounter are Lebesgue measurable.

---

## 10.4 Measurable Functions

**Definition**: $f: X \to \mathbb{R}$ is **measurable** if:
$$
f^{-1}((a, \infty)) = \{x \in X : f(x) > a\} \in \mathcal{M}
$$
for all $a \in \mathbb{R}$.

**Intuition**: Preimages of "nice" sets are measurable.

**Simple functions**: $\phi = \sum c_k \chi_{E_k}$ (finite linear combinations of indicator functions).

---

## 10.5 The Lebesgue Integral

**For simple functions**:
$$
\int \phi \, d\mu = \sum c_k \mu(E_k)
$$

**For non-negative functions**:
$$
\int f \, d\mu = \sup \left\{ \int \phi \, d\mu : 0 \leq \phi \leq f, \phi \text{ simple} \right\}
$$

**For general functions**: Split into positive and negative parts.

**Why Lebesgue?**:
*   More functions are integrable.
*   Better convergence theorems (Dominated Convergence, Monotone Convergence).
*   Foundation for probability theory.

---

## 10.6 Convergence Theorems

**Monotone Convergence**: If $f_n \uparrow f$ (increasing), then:
$$
\int f_n \, d\mu \uparrow \int f \, d\mu
$$

**Dominated Convergence**: If $f_n \to f$ pointwise and $|f_n| \leq g$ with $\int g < \infty$:
$$
\int f_n \, d\mu \to \int f \, d\mu
$$

**Fatou's Lemma**:
$$
\int \liminf f_n \leq \liminf \int f_n
$$

---

## 10.7 Null Sets and Almost Everywhere

**Definition**: A set $N$ has **measure zero** if $\mu(N) = 0$.

**Definition**: A property holds **almost everywhere (a.e.)** if it fails only on a null set.

**Example**: The rationals $\mathbb{Q}$ have measure zero in $\mathbb{R}$.

**Theorem**: If $f = g$ a.e., then $\int f = \int g$.
""";
