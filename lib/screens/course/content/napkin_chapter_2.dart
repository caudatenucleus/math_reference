const String napkinChapter2Content = r"""
# Chapter 2: Metric Spaces

## 2.1 The Definition
The definition of a group is motivated by the idea of symmetry. The definition of a *metric space* is motivated by the idea of **distance**.

We want to formalize what it means to say "two points are close to each other".
A **metric space** is a pair \$(M, d)\$ where \$M\$ is a set of points, and \$d: M \\times M \\to \\mathbb{R}\$ is a function (called the **metric**) that takes two points and gives you a non-negative real number.

For this to be a "reasonable" notion of distance, it must satisfy three rules:
1.  **Identity**: \$d(x, y) = 0\$ if and only if \$x = y\$. (Distinct points are at a non-zero distance).
2.  **Symmetry**: \$d(x, y) = d(y, x)\$. (Distance from A to B is the same as B to A).
3.  **Triangle Inequality**: \$d(x, z) \\le d(x, y) + d(y, z)\$. (The direct path is always the shortest).

## 2.2 Examples of Metrics
### Euclidean Metric (Standard)
In $\mathbb{R}^2$, the standard distance is:
$$ d((x_1, y_1), (x_2, y_2)) = \\sqrt{(x_1 - x_2)^2 + (y_1 - y_2)^2} $$
This gives us the familiar circular "balls".

### Taxicab Metric (\$L_1\$)
Imagine a city grid. You can't walk diagonally through buildings.
$$ d((x_1, y_1), (x_2, y_2)) = |x_1 - x_2| + |y_1 - y_2| $$
Surprisingly, a "circle" in this metric looks like a diamond!

### Chebyshev Metric (\$L_\\infty\$)
Also known as the "Maximum" metric. It's like a King in chess.
$$ d((x_1, y_1), (x_2, y_2)) = \\max(|x_1 - x_2|, |y_1 - y_2|) $$
In this metric, a "circle" looks like a square!

> [!TIP]
> Use the **Metric Ball Visualizer** below to see these shapes yourself! Drag the center point and see how "circles" change shape based on the rule you choose.

## 2.3 Open Sets and Topology
The most important concept in metric spaces is the **Open Ball**.
$$ B_r(p) = \\{ x \\in M \\mid d(x, p) < r \\} $$
It's the set of all points strictly closer than \$r\$ to the center \$p\$.

We say a set \$U\$ is **open** if for every point in \$U\$, you can draw a tiny open ball around it that stays completely inside \$U\$.
Think of it as having "fuzzy edges" - on an open interval \$(0, 1)\$, you can get infinitely close to 1 (like 0.999...) but you never actually touch the boundary.

**Topology** is the study of these properties. Once we know which sets are "open", we can define continuity, connectedness, and compactness without needing the specific distance numbers anymore!

## 2.4 Convergence
A sequence \$(x_n)\$ **converges** to a limit \$x\$ if the distance \$d(x_n, x)\$ goes to 0 as \$n \\to \\infty\$.
$$ \\lim_{n \\to \\infty} d(x_n, x) = 0 $$

This seems standard, but remember: **distance depends on the metric!**
*   In the **Euclidean Metric**, the sequence \$1/n\$ gets closer and closer to 0. It converges.
*   In the **Discrete Metric**, the distance between *any* two distinct points is exactly 1. So $d(1/n, 0) = 1$ for all $n$. It never gets smaller! The sequence **does not converge**.

> [!NOTE]
> Check the **Sequence Convergence Visualizer** to see this in action. The Euclidean graph approaches 0, but the Discrete graph stays stuck at distance 1.

## 2.5 Completeness (A Teaser)
A **Cauchy Sequence** is a sequence where the terms get closer *to each other* as you go further out.
$$ d(x_n, x_m) < \\epsilon \\text{ for large } n, m $$

In the Real Numbers \$\mathbb{R}\$, every Cauchy sequence converges to a limit inside \$\mathbb{R}\$. We say \$\mathbb{R}\$ is **Complete**.
However, the Rational Numbers \$\mathbb{Q}\$ are **not** complete. You can have a sequence of rational numbers (like 3, 3.1, 3.14...) that gets closer to \$\pi\$, but since \$\pi\$ isn't in \$\mathbb{Q}\$, the sequence has "nowhere to land". It "falls off the edge" of the space!
""";
