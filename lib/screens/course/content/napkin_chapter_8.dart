const String napkinChapter8Content = r"""
# Chapter 8: Complex Analysis

Complex analysis is one of the most beautiful areas of mathematics. We study functions of a complex variable, and the results are stunning: smoothness implies analyticity, and analytic functions are extremely rigid.

---

## 8.1 The Complex Numbers

**Definition**: The complex numbers $\mathbb{C} = \{a + bi : a, b \in \mathbb{R}\}$ where $i^2 = -1$.

**Geometric View**:
*   Real part $\text{Re}(z) = a$ is the x-coordinate.
*   Imaginary part $\text{Im}(z) = b$ is the y-coordinate.
*   Modulus $|z| = \sqrt{a^2 + b^2}$ is the distance from the origin.
*   Argument $\arg(z) = \theta$ is the angle from the positive real axis.

**Euler's Formula**: $e^{i\theta} = \cos\theta + i\sin\theta$

This connects exponentials to rotations! The unit circle is exactly $\{e^{i\theta} : \theta \in [0, 2\pi)\}$.

---

## 8.2 Holomorphic Functions

**Definition**: A function $f: \mathbb{C} \to \mathbb{C}$ is **holomorphic** (or analytic) at $z_0$ if the limit
$$
f'(z_0) = \lim_{h \to 0} \frac{f(z_0 + h) - f(z_0)}{h}
$$
exists. Here $h \in \mathbb{C}$, so $h \to 0$ from ALL directions!

This is a much stronger condition than real differentiability.

**Cauchy-Riemann Equations**: Write $f(x + iy) = u(x,y) + iv(x,y)$. Then $f$ is holomorphic iff:
$$
\frac{\partial u}{\partial x} = \frac{\partial v}{\partial y}, \quad \frac{\partial u}{\partial y} = -\frac{\partial v}{\partial x}
$$

**Key examples of holomorphic functions**:
*   Polynomials: $z^n$
*   Exponential: $e^z$
*   Trigonometric: $\sin z, \cos z$
*   Rational functions (except at poles)

**Non-example**: $f(z) = \bar{z}$ (complex conjugate) is NOT holomorphic.

---

## 8.3 Conformal Mappings

A **conformal map** is a holomorphic function with non-zero derivative. Conformal maps preserve **angles** between curves!

**Key Property**: If two curves meet at angle $\theta$, their images under a conformal map also meet at angle $\theta$.

**Examples**:
*   $f(z) = z^2$ doubles angles at the origin.
*   $f(z) = e^z$ maps horizontal lines to circles centered at 0.
*   $f(z) = 1/z$ (Möbius transformation) maps circles/lines to circles/lines.

> [!IMPORTANT]
> Use the **Conformal Mapping Visualizer** below to see how analytic functions warp the complex plane while preserving angles!

---

## 8.4 Contour Integration

Instead of integrating along the real line, we integrate along curves (contours) in $\mathbb{C}$.

**Definition**: For a curve $\gamma: [a,b] \to \mathbb{C}$:
$$
\int_\gamma f(z) \, dz = \int_a^b f(\gamma(t)) \gamma'(t) \, dt
$$

**Cauchy's Theorem**: If $f$ is holomorphic inside and on a closed contour $\gamma$:
$$
\oint_\gamma f(z) \, dz = 0
$$

This is remarkable — the integral only depends on the endpoints, not the path!

**Cauchy's Integral Formula**: If $f$ is holomorphic inside $\gamma$:
$$
f(z_0) = \frac{1}{2\pi i} \oint_\gamma \frac{f(z)}{z - z_0} \, dz
$$

The value at any interior point is determined by the values on the boundary!

---

## 8.5 Poles and the Residue Theorem

Not all functions are holomorphic everywhere. **Singularities** are points where $f$ blows up.

**Pole of order $n$**: $f(z) = \frac{g(z)}{(z - z_0)^n}$ where $g(z_0) \neq 0$.

**Residue**: The coefficient $a_{-1}$ in the Laurent series:
$$
f(z) = \sum_{n=-\infty}^{\infty} a_n (z - z_0)^n
$$

**Residue Theorem**: If $\gamma$ encloses poles $z_1, \ldots, z_k$:
$$
\oint_\gamma f(z) \, dz = 2\pi i \sum_{j=1}^{k} \text{Res}_{z_j}(f)
$$

This is incredibly useful for computing real integrals!

**Example**: To compute $\int_0^\infty \frac{dx}{1+x^2}$, we use a semicircular contour and find:
$$
\int_0^\infty \frac{dx}{1+x^2} = \frac{\pi}{2}
$$

---

## 8.6 Power Series and Analytic Continuation

**Theorem**: Every holomorphic function can be written as a **power series**:
$$
f(z) = \sum_{n=0}^{\infty} a_n (z - z_0)^n
$$
The series converges in the largest disk not containing a singularity.

**Analytic Continuation**: Sometimes we can "extend" a function beyond its original domain.

**Example**: The function $f(z) = \sum_{n=0}^{\infty} z^n$ only converges for $|z| < 1$, but $f(z) = \frac{1}{1-z}$ is defined (and holomorphic) for all $z \neq 1$.

**The Riemann Zeta Function**:
$$
\zeta(s) = \sum_{n=1}^{\infty} \frac{1}{n^s}
$$
converges for $\text{Re}(s) > 1$, but can be continued to all of $\mathbb{C}$ except $s = 1$.

The **Riemann Hypothesis** — that all non-trivial zeros of $\zeta$ have $\text{Re}(s) = 1/2$ — is one of the greatest unsolved problems in mathematics!
""";
