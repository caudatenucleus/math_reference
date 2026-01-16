const String napkinChapter14Content = r"""
# Chapter 14: Algebraic Number Theory

Algebraic number theory studies integers in more general settings — algebraic integers in number fields.

---

## 14.1 Number Fields

**Definition**: A **number field** $K$ is a finite extension of $\mathbb{Q}$.

**Examples**:
*   $\mathbb{Q}(\sqrt{2}) = \{a + b\sqrt{2} : a, b \in \mathbb{Q}\}$
*   $\mathbb{Q}(\sqrt{-1}) = \mathbb{Q}(i)$ — the Gaussian rationals
*   $\mathbb{Q}(\zeta_n)$ — cyclotomic fields

**Degree**: $[K : \mathbb{Q}]$ is the dimension of $K$ as a $\mathbb{Q}$-vector space.

---

## 14.2 Algebraic Integers

**Definition**: $\alpha \in K$ is an **algebraic integer** if it satisfies a monic polynomial with $\mathbb{Z}$ coefficients.

**Ring of Integers**: $\mathcal{O}_K$ = all algebraic integers in $K$.

**Examples**:
*   $\mathcal{O}_{\mathbb{Q}} = \mathbb{Z}$
*   $\mathcal{O}_{\mathbb{Q}(i)} = \mathbb{Z}[i]$ (Gaussian integers)
*   $\mathcal{O}_{\mathbb{Q}(\sqrt{-5})} = \mathbb{Z}[\sqrt{-5}]$

> [!TIP]
> Use the **Gaussian Integers Visualizer** to explore $\mathbb{Z}[i]$ as a lattice in the complex plane!

---

## 14.3 Unique Factorization (and its Failure!)

**In $\mathbb{Z}$**: Every integer factors uniquely into primes.

**In $\mathbb{Z}[\sqrt{-5}]$**: Unique factorization FAILS!
$$
6 = 2 \cdot 3 = (1 + \sqrt{-5})(1 - \sqrt{-5})
$$
Both factorizations are into irreducibles!

**Solution**: Factor into **prime ideals** instead of elements.

---

## 14.4 Ideals in $\mathcal{O}_K$

**Theorem** (Dedekind): In $\mathcal{O}_K$, every nonzero ideal factors uniquely into prime ideals.

**Example**: In $\mathbb{Z}[\sqrt{-5}]$:
*   $(2) = \mathfrak{p}_2^2$
*   $(3) = \mathfrak{p}_3 \cdot \mathfrak{p}_3'$
*   Both $(2)$ and $(3)$ are not prime ideals — they "split" or "ramify".

---

## 14.5 The Class Group

**Definition**: The **class group** $\text{Cl}(K)$ measures the failure of unique factorization.

$$
\text{Cl}(K) = \{\text{fractional ideals}\} / \{\text{principal ideals}\}
$$

**Class number**: $h_K = |\text{Cl}(K)|$
*   $h_K = 1$ iff $\mathcal{O}_K$ is a UFD.

**Examples**:
*   $h_{\mathbb{Q}(i)} = 1$ (Gaussian integers are a UFD!)
*   $h_{\mathbb{Q}(\sqrt{-5})} = 2$

---

## 14.6 The Unit Group

**Units** in $\mathcal{O}_K$: Elements with multiplicative inverses.

**Dirichlet's Unit Theorem**: 
$$
\mathcal{O}_K^\times \cong \mathbb{Z}^{r+s-1} \times \mu_K
$$
where $r$ = real embeddings, $s$ = pairs of complex embeddings, $\mu_K$ = roots of unity.

**Example**: In $\mathbb{Z}[\sqrt{2}]$, the fundamental unit is $1 + \sqrt{2}$.

---

## 14.7 Splitting of Primes

For a prime $p \in \mathbb{Z}$ and a number field $K$:
*   **Splits**: $(p) = \mathfrak{p}_1 \cdots \mathfrak{p}_g$ with distinct primes.
*   **Ramifies**: Some $\mathfrak{p}_i$ appears with exponent $> 1$.
*   **Inert**: $(p)$ remains prime in $\mathcal{O}_K$.

**Example** (in $\mathbb{Z}[i]$):
*   $2$ ramifies: $(2) = (1+i)^2$
*   $5$ splits: $(5) = (2+i)(2-i)$
*   $3$ is inert: $(3)$ stays prime
""";
