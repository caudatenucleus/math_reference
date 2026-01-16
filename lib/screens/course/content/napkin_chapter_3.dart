const String napkinChapter3Content = r"""
# Chapter 3: Linear Algebra

Linear algebra is the study of **vector spaces** and **linear maps**. It is arguably the most important subject in all of mathematics because it underlies nearly everything else: differential equations, optimization, quantum mechanics, machine learning, and more.

---

## 3.1 Fields: The Scalars
Before we talk about vectors, we need to talk about **scalars**. Scalars come from a **Field**.

**Definition**: A **Field** $F$ is a set where you can add, subtract, multiply, and divide (except by 0), and all the usual rules (commutativity, associativity, distributivity) hold.

**Examples:**
*   $\mathbb{R}$ (Real numbers) — the most common.
*   $\mathbb{Q}$ (Rational numbers) — fractions.
*   $\mathbb{C}$ (Complex numbers) — includes $i = \sqrt{-1}$.
*   $\mathbb{F}_p = \mathbb{Z}/p\mathbb{Z}$ (Integers modulo a prime $p$) — finite fields!

> [!NOTE]
> $\mathbb{Z}$ (integers) is NOT a field because you can't divide $1 \div 2$ and stay in $\mathbb{Z}$.

---

## 3.2 Vector Spaces
A **Vector Space** $V$ over a field $F$ is a set of "vectors" with two operations:
1.  **Vector Addition**: $v + w \in V$
2.  **Scalar Multiplication**: $c \cdot v \in V$ for $c \in F$

These must satisfy 8 axioms (associativity, commutativity, identity, inverses, distributivity, etc.).

**Standard Example**: $\mathbb{R}^n$ — column vectors of size $n$.
$$
\begin{pmatrix} 1 \\ 2 \\ 3 \end{pmatrix} \in \mathbb{R}^3
$$

**Weird Example**: The set of all polynomials $\mathbb{R}[x]$. You can add polynomials and scale them by real numbers!

**Even Weirder**: The set of all continuous functions $f: \mathbb{R} \to \mathbb{R}$. This is an **infinite-dimensional** vector space.

---

## 3.3 Span, Linear Independence, and Basis

**Definition**: The **span** of vectors $\{v_1, \ldots, v_k\}$ is the set of all linear combinations:
$$
\text{span}(v_1, \ldots, v_k) = \{c_1 v_1 + \cdots + c_k v_k \mid c_i \in F\}
$$

**Definition**: Vectors $\{v_1, \ldots, v_k\}$ are **linearly independent** if no vector is in the span of the others. Equivalently:
$$
c_1 v_1 + \cdots + c_k v_k = 0 \implies c_1 = \cdots = c_k = 0
$$

**Definition**: A **basis** of $V$ is a set of vectors that is:
1.  Linearly independent (no redundancy).
2.  Spans all of $V$ (complete coverage).

**Theorem**: Every basis of a finite-dimensional vector space has the **same size**. This number is called the **dimension** of $V$, denoted $\dim V$.

> [!TIP]
> In $\mathbb{R}^2$, any two non-parallel vectors form a basis. Use the **Basis Visualizer** to drag two vectors and see how they span the plane!

---

## 3.4 Linear Maps and Matrices

**Definition**: A function $T: V \to W$ is a **linear map** (or linear transformation) if:
1.  $T(v_1 + v_2) = T(v_1) + T(v_2)$ (preserves addition)
2.  $T(c \cdot v) = c \cdot T(v)$ (preserves scaling)

**Key Insight**: Once you pick a basis for $V$ and $W$, every linear map can be represented by a **matrix**.

If $V = \mathbb{R}^n$ and $W = \mathbb{R}^m$, then $T$ corresponds to an $m \times n$ matrix $A$, and $T(v) = Av$.

**Matrix Multiplication = Composition of Maps**:
If $T: U \to V$ has matrix $A$ and $S: V \to W$ has matrix $B$, then $S \circ T$ has matrix $BA$.

> [!TIP]
> Use the **Transformation Visualizer** below to see a 2×2 matrix in action. Drag the sliders to change the matrix entries and watch how the grid (the space itself) warps!

---

## 3.5 Eigenvalues and Eigenvectors

This is one of the most important concepts in all of mathematics.

**Definition**: Let $T: V \to V$ be a linear map (same domain and codomain). A nonzero vector $v$ is an **eigenvector** of $T$ if:
$$
T(v) = \lambda v
$$
for some scalar $\lambda \in F$. The scalar $\lambda$ is called the **eigenvalue**.

**Intuition**: Eigenvectors are "fixed directions" — $T$ doesn't rotate them, it only scales them by $\lambda$.

**How to Find Eigenvalues**:
1.  Write $T$ as a matrix $A$.
2.  Solve $\det(A - \lambda I) = 0$ for $\lambda$. This is the **characteristic polynomial**.
3.  For each eigenvalue $\lambda$, solve $(A - \lambda I)v = 0$ to find eigenvectors.

**Example**: Let $A = \begin{pmatrix} 2 & 1 \\ 0 & 3 \end{pmatrix}$.
The characteristic polynomial is $(2 - \lambda)(3 - \lambda) = 0$, so $\lambda = 2$ or $\lambda = 3$.

> [!IMPORTANT]
> Use the **Eigen Visualizer** below! Drag the matrix entries and watch the eigenvectors (shown as colored arrows) stay fixed in direction while the rest of space rotates and stretches.

---

## 3.6 Determinants

The **determinant** of a square matrix $A$ is a single number that captures important geometric information.

**Definition (2×2 case)**:
$$
\det \begin{pmatrix} a & b \\ c & d \end{pmatrix} = ad - bc
$$

**Geometric Meaning**: The determinant measures the **signed area scaling factor** of the transformation.
*   $|\det A| = $ factor by which areas are multiplied.
*   $\det A < 0$ means the transformation **flips orientation** (mirror image).
*   $\det A = 0$ means the transformation **collapses** the space to a lower dimension (not invertible).

**Properties**:
*   $\det(AB) = \det(A) \det(B)$
*   $\det(A^{-1}) = 1 / \det(A)$
*   $\det(A^T) = \det(A)$

> [!TIP]
> Use the **Determinant Visualizer** to see how a 2×2 matrix scales area. Watch the unit square transform and see the determinant value update in real-time!

---

## 3.7 Inner Products and Orthogonality

An **inner product** on a vector space $V$ is a way to measure angles and lengths.

**Definition**: An inner product $\langle \cdot, \cdot \rangle: V \times V \to F$ satisfies:
1.  $\langle v, v \rangle \geq 0$, and $= 0$ iff $v = 0$.
2.  $\langle u, v \rangle = \overline{\langle v, u \rangle}$ (conjugate symmetry).
3.  $\langle au + bw, v \rangle = a\langle u, v \rangle + b\langle w, v \rangle$ (linearity).

**Standard Inner Product on $\mathbb{R}^n$**:
$$
\langle u, v \rangle = u_1 v_1 + u_2 v_2 + \cdots + u_n v_n = u^T v
$$

**Norm (Length)**: $\|v\| = \sqrt{\langle v, v \rangle}$

**Orthogonality**: $u \perp v$ means $\langle u, v \rangle = 0$.

**Orthonormal Basis**: A basis where all vectors have length 1 and are pairwise orthogonal.

**Gram-Schmidt Process**: An algorithm to turn any basis into an orthonormal basis.

> [!TIP]
> Use the **Gram-Schmidt Visualizer** to see orthogonalization in action. Start with two non-orthogonal vectors and watch them become perpendicular!

---

## 3.8 The Spectral Theorem (Teaser)

For **symmetric** matrices ($A = A^T$), something magical happens:
1.  All eigenvalues are **real**.
2.  Eigenvectors for different eigenvalues are **orthogonal**.
3.  We can write $A = Q \Lambda Q^T$ where $Q$ is orthogonal and $\Lambda$ is diagonal.

This is the **Spectral Theorem**, and it's the foundation of Principal Component Analysis (PCA), quantum mechanics, and much more.
""";
