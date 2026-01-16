const String napkinChapter16Content = r"""
# Chapter 16: Set Theory

Set theory is the foundation of mathematics. We explore axiomatic set theory, ordinals, cardinals, and the Continuum Hypothesis.

---

## 16.1 Zermelo-Fraenkel Axioms (ZFC)

The ZFC axioms are the standard foundation for mathematics:

1.  **Extensionality**: Sets with the same elements are equal.
2.  **Empty Set**: $\emptyset$ exists.
3.  **Pairing**: $\{a, b\}$ exists.
4.  **Union**: $\bigcup A$ exists.
5.  **Power Set**: $\mathcal{P}(A)$ exists.
6.  **Infinity**: An infinite set exists.
7.  **Separation**: $\{x \in A : \phi(x)\}$ exists.
8.  **Replacement**: Images of sets under definable functions are sets.
9.  **Foundation**: No infinite descending $\in$-chains.
10. **Choice** (C): Every collection of nonempty sets has a choice function.

---

## 16.2 Ordinals

**Definition**: An **ordinal** is a transitive set well-ordered by $\in$.

**Examples**:
*   $0 = \emptyset$
*   $1 = \{0\} = \{\emptyset\}$
*   $2 = \{0, 1\} = \{\emptyset, \{\emptyset\}\}$
*   $\omega = \{0, 1, 2, 3, \ldots\}$ (first infinite ordinal)
*   $\omega + 1 = \{0, 1, 2, \ldots, \omega\}$

**Successor**: $\alpha + 1 = \alpha \cup \{\alpha\}$

**Limit ordinal**: Not a successor (e.g., $\omega$, $\omega \cdot 2$)

> [!TIP]
> Use the **Ordinal Visualizer** to explore the ordinal hierarchy!

---

## 16.3 Cardinals

**Definition**: The **cardinality** $|A|$ is the "number of elements" of $A$.

**For finite sets**: $|A| = n$ means a bijection $A \leftrightarrow \{0, 1, \ldots, n-1\}$.

**For infinite sets**: $|A| = |B|$ means a bijection $A \leftrightarrow B$.

**Aleph numbers**:
*   $\aleph_0 = |\mathbb{N}|$ (countable infinity)
*   $\aleph_1$ = next larger cardinal
*   $\aleph_\alpha$ for ordinals $\alpha$

**Cantor's Theorem**: $|A| < |\mathcal{P}(A)|$ — no largest cardinal!

---

## 16.4 Cardinal Arithmetic

**Addition**: $|A| + |B| = |A \sqcup B|$

**Multiplication**: $|A| \cdot |B| = |A \times B|$

**Exponentiation**: $|A|^{|B|} = |A^B| = |\{f: B \to A\}|$

**Key result**: $2^{\aleph_0} = |\mathcal{P}(\mathbb{N})| = |\mathbb{R}|$ (continuum)

---

## 16.5 The Continuum Hypothesis

**CH**: There is no cardinal strictly between $\aleph_0$ and $2^{\aleph_0}$.

Equivalently: $2^{\aleph_0} = \aleph_1$.

**Gödel (1940)**: CH is consistent with ZFC (can't be disproved).

**Cohen (1963)**: $\neg$CH is consistent with ZFC (can't be proved).

Therefore: CH is **independent** of ZFC!

---

## 16.6 The Axiom of Choice

**AC**: Every collection of nonempty sets has a choice function.

**Equivalent statements**:
*   Zorn's Lemma
*   Well-Ordering Theorem
*   Every vector space has a basis

**Counterintuitive consequences**:
*   Banach-Tarski paradox
*   Non-measurable sets exist

**Without AC**: Many "natural" things fail (e.g., the reals might not be well-orderable).

---

## 16.7 Large Cardinals (Preview)

**Inaccessible cardinals**: Can't be reached from below by power set/union.

**Measurable cardinals**: Carry a non-trivial ultrafilter.

**Supercompact, huge, Woodin, ...**: Even larger!

**Why?**: Large cardinals give consistency strength — proving more theorems.

**Hierarchy**: The large cardinal hierarchy is a "ladder" of increasing logical power.
""";
