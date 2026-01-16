const String napkinChapter9Content = r"""
# Chapter 9: Calculus 101

You've seen calculus before. But now we'll do it *right* — with proper definitions of limits, continuity, and the Riemann integral.

---

## 9.1 Limits and Continuity (Revisited)

**Definition**: $\lim_{x \to a} f(x) = L$ means:
$$
\forall \epsilon > 0, \exists \delta > 0 : 0 < |x - a| < \delta \implies |f(x) - L| < \epsilon
$$

This is the famous **ε-δ definition**. It makes precise what "arbitrarily close" means.

**Definition**: $f$ is **continuous at $a$** if $\lim_{x \to a} f(x) = f(a)$.

**Continuity on compact sets**: If $f: [a,b] \to \mathbb{R}$ is continuous, then:
1.  $f$ attains its maximum and minimum (Extreme Value Theorem).
2.  $f$ takes every value between $f(a)$ and $f(b)$ (Intermediate Value Theorem).

> [!TIP]
> Use the **Epsilon-Delta Visualizer** to see how δ "responds" to ε!

---

## 9.2 Derivatives

**Definition**: The **derivative** of $f$ at $a$ is:
$$
f'(a) = \lim_{h \to 0} \frac{f(a+h) - f(a)}{h}
$$

**Geometric meaning**: Slope of the tangent line.

**Algebraic meaning**: Best linear approximation: $f(a+h) \approx f(a) + f'(a)h$.

**Rules**:
*   Product: $(fg)' = f'g + fg'$
*   Chain: $(f \circ g)' = (f' \circ g) \cdot g'$
*   Power: $(x^n)' = nx^{n-1}$

**Mean Value Theorem**: If $f$ is continuous on $[a,b]$ and differentiable on $(a,b)$, then:
$$
\exists c \in (a,b) : f'(c) = \frac{f(b) - f(a)}{b - a}
$$

> [!TIP]
> Use the **Derivative Visualizer** to see the tangent line move as you adjust the point!

---

## 9.3 The Riemann Integral

**Definition**: Partition $[a,b]$ into $n$ subintervals. The **Riemann sum** is:
$$
\sum_{i=1}^{n} f(x_i^*) \Delta x_i
$$

**Definition**: $f$ is **Riemann integrable** if the Riemann sums converge to a limit as the partition gets finer.

**Theorem**: Every continuous function on $[a,b]$ is Riemann integrable.

**Fundamental Theorem of Calculus**:
1.  If $F(x) = \int_a^x f(t) \, dt$, then $F'(x) = f(x)$.
2.  $\int_a^b f(x) \, dx = F(b) - F(a)$ where $F' = f$.

> [!IMPORTANT]
> Use the **Riemann Sum Visualizer** to see how rectangles approximate area!

---

## 9.4 Taylor Series

**Idea**: Approximate $f$ by a polynomial near $x = a$.

**Taylor Series**:
$$
f(x) = \sum_{n=0}^{\infty} \frac{f^{(n)}(a)}{n!}(x-a)^n
$$

**Examples**:
*   $e^x = 1 + x + \frac{x^2}{2!} + \frac{x^3}{3!} + \cdots$
*   $\sin x = x - \frac{x^3}{3!} + \frac{x^5}{5!} - \cdots$
*   $\cos x = 1 - \frac{x^2}{2!} + \frac{x^4}{4!} - \cdots$

**Convergence**: Not all functions equal their Taylor series everywhere! (e.g., $e^{-1/x^2}$)

> [!TIP]
> Use the **Taylor Series Visualizer** to see how adding more terms improves the approximation!

---

## 9.5 Multivariable Calculus (Preview)

**Partial Derivatives**: For $f(x, y)$:
$$
\frac{\partial f}{\partial x} = \lim_{h \to 0} \frac{f(x+h, y) - f(x, y)}{h}
$$

**Gradient**: $\nabla f = \left( \frac{\partial f}{\partial x}, \frac{\partial f}{\partial y} \right)$ points in direction of steepest ascent.

**Critical Points**: $\nabla f = 0$ at local maxima, minima, and saddle points.

**Chain Rule**: $(f \circ g)'(t) = \nabla f(g(t)) \cdot g'(t)$

---

## 9.6 Differential Equations (Preview)

**ODE**: An equation involving a function and its derivatives.

**Example**: $y' = ky$ has solution $y = Ce^{kt}$ (exponential growth/decay).

**Example**: $y'' + y = 0$ has solution $y = A\cos x + B\sin x$ (oscillation).

**Existence & Uniqueness**: Under mild conditions (Lipschitz), ODEs have unique solutions.
""";
