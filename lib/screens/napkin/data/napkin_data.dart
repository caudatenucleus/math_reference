/// Data models for Napkin book structure.
/// Defines chapters, sections with integrated content blocks.
library;

/// Types of content blocks in a section.
enum BlockType {
  theory, // Regular explanatory text
  definition, // Formal mathematical definition
  theorem, // Theorem or proposition
  example, // Worked example
  visualizer, // Interactive visualizer with explanation
  note, // Additional note or tip
}

/// A single content block within a section.
class ContentBlock {
  final BlockType type;
  final String? title; // Optional title for the block
  final String content; // LaTeX/text content
  final String? visualizerId; // Only for visualizer blocks

  const ContentBlock({
    required this.type,
    this.title,
    required this.content,
    this.visualizerId,
  });

  // Convenience constructors
  const ContentBlock.theory(String text)
    : this(type: BlockType.theory, content: text);

  const ContentBlock.definition(String title, String content)
    : this(type: BlockType.definition, title: title, content: content);

  const ContentBlock.theorem(String title, String content)
    : this(type: BlockType.theorem, title: title, content: content);

  const ContentBlock.example(String content)
    : this(type: BlockType.example, title: 'Example', content: content);

  const ContentBlock.visualizer({
    required String id,
    required String explanation,
    String? title,
  }) : this(
         type: BlockType.visualizer,
         content: explanation,
         visualizerId: id,
         title: title,
       );

  const ContentBlock.note(String content)
    : this(type: BlockType.note, content: content);

  /// Human-readable label for the block.
  String get label {
    if (title != null && title!.isNotEmpty) return title!;

    switch (type) {
      case BlockType.visualizer:
        // Try to prettify the visualizer ID (e.g. "complex_plane" -> "Complex Plane")
        if (visualizerId != null) {
          return visualizerId!
              .split('_')
              .map((s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1))
              .join(' ');
        }
        return "Visualization";
      case BlockType.definition:
        return "Definition";
      case BlockType.theorem:
        return "Theorem";
      case BlockType.example:
        return "Example";
      case BlockType.theory:
        return "Theory";
      case BlockType.note:
        return "Note";
    }
  }

  /// Unique ID for this block (stable for scrolling)
  String get id {
    if (visualizerId != null) return 'viz_$visualizerId';
    // Fallback to a stable hash of the content and type
    return '${type.index}_${content.hashCode}';
  }
}

class NapkinChapter {
  final String id;
  final String title;
  final String subtitle;
  final String icon;
  final List<NapkinSection> sections;

  const NapkinChapter({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.sections,
  });
}

class NapkinSection {
  final String id;
  final String title;
  final List<ContentBlock>? blocks; // New: Integrated content blocks
  final String? _content; // Legacy: raw content string
  final List<String>? _visualizerIds; // Legacy: separate visualizer list

  const NapkinSection({
    required this.id,
    required this.title,
    this.blocks,
    String? content,
    List<String>? visualizerIds,
  }) : _content = content,
       _visualizerIds = visualizerIds;

  // Get content - prefer blocks, fallback to legacy
  String get content {
    if (blocks != null && blocks!.isNotEmpty) {
      return blocks!
          .where((b) => b.type != BlockType.visualizer)
          .map((b) => b.content)
          .join('\n\n');
    }
    return _content ?? '';
  }

  // Get visualizer IDs from blocks or legacy list
  List<String> get visualizerIds {
    if (blocks != null && blocks!.isNotEmpty) {
      return blocks!
          .where(
            (b) => b.type == BlockType.visualizer && b.visualizerId != null,
          )
          .map((b) => b.visualizerId!)
          .toList();
    }
    return _visualizerIds ?? [];
  }

  // Check if using new block-based format
  bool get hasBlocks => blocks != null && blocks!.isNotEmpty;
}

/// Complete Napkin book data.
const List<NapkinChapter> napkinChapters = [
  // Chapter 1: Groups
  NapkinChapter(
    id: 'ch1',
    title: 'Groups',
    subtitle: 'The language of symmetry',
    icon: '🔄',
    sections: [
      NapkinSection(
        id: 'ch1_s1',
        title: '1.1 What is a Group?',
        blocks: [
          // Opening theory
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Groups are one of the most fundamental structures in mathematics. They capture the essence of symmetry and appear everywhere: in physics, chemistry, cryptography, and even puzzle-solving.

Think of a group as a mathematical way to describe "actions" on an object that can be combined, reversed, and compared.''',
          ),

          // Main definition
          ContentBlock(
            type: BlockType.definition,
            title: 'Group',
            content:
                r'''A group $(G, \cdot)$ is a set $G$ together with a binary operation $\cdot : G \times G \to G$ satisfying four axioms:

1. Closure: For all $a, b \in G$, we have $a \cdot b \in G$
2. Associativity: $(a \cdot b) \cdot c = a \cdot (b \cdot c)$
3. Identity: There exists $e \in G$ such that $e \cdot a = a \cdot e = a$
4. Inverses: For each $a \in G$, there exists $a^{-1} \in G$ with $a \cdot a^{-1} = a^{-1} \cdot a = e$''',
          ),

          // Cayley Table Visualizer
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'group_cayley_table',
            content:
                r'''A **Cayley Table** shows all products in a group. Row i, column j contains the product of element i with element j.

Look for patterns:
• Each row/column contains every element exactly once (Latin square property)
• The identity row/column just copies the headers
• Find inverses: look for identity in each row''',
          ),

          // Why this matters
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''These four axioms are precisely what we need to "undo" operations and "combine" them in any order. Notice what is NOT required:

The operation does NOT need to be commutative. When $a \cdot b = b \cdot a$ for all elements, we call the group abelian.''',
          ),

          // First example
          ContentBlock(
            type: BlockType.example,
            content: r'''The integers $\mathbb{Z}$ under addition form a group:

• Closure: $a + b$ is always an integer
• Associativity: $(a + b) + c = a + (b + c)$
• Identity: $0$ is the identity ($0 + a = a$)  
• Inverses: $-a$ is the inverse of $a$''',
          ),

          // Z6 Addition Visualizer
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'z6_addition',
            content:
                r'''Explore addition in Z/6Z — the integers modulo 6. Tap elements to add them.

Watch how:
• Addition "wraps around" at 6 (so 4+5 = 3)
• Every element has an inverse (what + what = 0?)
• 0 is the identity element''',
          ),

          // Second example
          ContentBlock(
            type: BlockType.example,
            content:
                r'''The symmetric group $S_3$ consists of all permutations of 3 objects. It has 6 elements (3! = 6) and is non-abelian.

This group describes the symmetries of an equilateral triangle: 3 rotations and 3 reflections.''',
          ),

          // S3 visualizer
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 's3_permutations',
            content:
                r'''Explore the symmetric group S₃ interactively. Each button applies a permutation to the triangle:

• r = rotate 120° clockwise
• f = flip (reflection) 
• Try composing: What is r followed by f?

Notice: r then f gives a DIFFERENT result than f then r. This is a non-abelian group!''',
          ),

          // Group Axioms Checker
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'group_axioms_checker',
            content:
                r'''Test if a set with an operation is actually a group! This visualizer checks all four axioms:

• Does closure hold?
• Is it associative?
• Is there an identity?
• Does every element have an inverse?

Try different operations and see which fail the group axioms.''',
          ),

          // Summary note
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Key insight: Groups formalize the idea of "reversible actions that can be combined." The group axioms ensure we can always undo (inverses) and reorder parentheses (associativity).''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch1_s2',
        title: '1.2 Subgroups & Cosets',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Sometimes we want to study a "smaller group inside a bigger group." This leads us to subgroups — subsets that are themselves groups under the inherited operation.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Subgroup',
            content:
                r'''A subset $H \subseteq G$ is a **subgroup** (written $H \leq G$) if $H$ is itself a group under the same operation as $G$.

Equivalently, $H \leq G$ iff:
1. $e \in H$ (contains identity)
2. $a, b \in H \Rightarrow ab \in H$ (closed)
3. $a \in H \Rightarrow a^{-1} \in H$ (closed under inverses)''',
          ),
          ContentBlock(
            type: BlockType.example,
            content:
                r'''In $(\mathbb{Z}, +)$, the even integers $2\mathbb{Z} = \{\ldots, -4, -2, 0, 2, 4, \ldots\}$ form a subgroup.

Check: $0 \in 2\mathbb{Z}$, sum of evens is even, negatives of evens are even. ✓''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'subgroup_lattice',
            content:
                r'''Explore the subgroup structure of Z/12Z below. Each node represents a subgroup, with lines showing containment.

Observe:
• The trivial subgroup {0} is at the bottom
• The whole group is at the top
• Subgroups have sizes 1, 2, 3, 4, 6, 12 — all divisors of 12!''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Coset',
            content:
                r'''For $H \leq G$ and $g \in G$, the **left coset** of $H$ by $g$ is:
$$gH = \{gh : h \in H\}$$

The right coset is $Hg = \{hg : h \in H\}$.''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: "Lagrange's Theorem",
            content:
                r'''If $G$ is a finite group and $H \leq G$, then $|H|$ divides $|G|$.

Moreover: $|G| = |H| \cdot [G:H]$ where $[G:H]$ is the number of distinct cosets.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'coset_visualizer',
            content:
                r'''See how cosets partition the group below. Each color represents a different coset.

Key observations:
• Every element belongs to exactly ONE coset
• All cosets have the same size as H
• Different cosets are either identical or disjoint

This is why |H| must divide |G|!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'lagrange_demo',
            content:
                r'''Verify Lagrange's Theorem by counting! Select a subgroup H and see:

• |G| = total number of elements
• |H| = size of the subgroup
• [G:H] = number of cosets

Check: Does |G| = |H| × [G:H]? It always works!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'cyclic_subgroups',
            content:
                r'''Explore cyclic subgroups — generated by a single element. Pick any element g and see ⟨g⟩ = {e, g, g², g³, ...}.

Notice:
• The order of g equals |⟨g⟩|
• Generators have order = |G| (they reach everything)
• Non-generators create proper subgroups''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Lagrange's Theorem explains why a group of order 12 can only have subgroups of size 1, 2, 3, 4, 6, or 12. It cannot have a subgroup of size 5!''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch1_s3',
        title: '1.3 Homomorphisms',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''How do we compare different groups? We need maps that "respect" the group structure — maps where the operation is preserved.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Homomorphism',
            content:
                r'''A **homomorphism** is a function $\phi: G \to H$ between groups such that:
$$\phi(ab) = \phi(a)\phi(b)$$

for all $a, b \in G$. The operation on the left is in $G$, on the right is in $H$.''',
          ),
          ContentBlock(
            type: BlockType.example,
            content:
                r'''The map $\phi: \mathbb{Z} \to \mathbb{Z}/n\mathbb{Z}$ sending $k \mapsto k \mod n$ is a homomorphism:
$$\phi(a + b) = (a+b) \mod n = \phi(a) + \phi(b)$$''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Kernel and Image',
            content: r'''For a homomorphism $\phi: G \to H$:

**Kernel**: $\ker(\phi) = \{g \in G : \phi(g) = e_H\}$ — elements that map to identity

**Image**: $\text{im}(\phi) = \{\phi(g) : g \in G\}$ — all outputs

Key fact: $\ker(\phi)$ is always a subgroup of $G$!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'isomorphism_map',
            content:
                r'''Toggle the switch to see how this isomorphism $\phi: \mathbb{Z}/6\mathbb{Z} \to (\mathbb{Z}/7\mathbb{Z})^\times$ maps elements.

The map sends $a \mapsto 3^a \mod 7$. Notice:
• Every element maps to exactly one element (function)
• Different inputs give different outputs (injective)
• Every element in the target is hit (surjective)

This is an ISOMORPHISM — the groups have identical structure!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'kernel_image',
            content: r'''Visualize the kernel and image of a homomorphism.

• The KERNEL (red) contains elements that map to identity
• The IMAGE (blue) shows which elements are "hit" in the target
• Larger kernel = more elements "collapse" together''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'First Isomorphism Theorem',
            content: r'''If $\phi: G \to H$ is a homomorphism, then:
$$G / \ker(\phi) \cong \text{im}(\phi)$$

This says: if we "quotient out" what maps to zero, we get something isomorphic to the image.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'first_iso_theorem',
            content: r'''See the First Isomorphism Theorem in action!

Watch how quotienting G by the kernel produces a group isomorphic to the image. This is one of the most important theorems in algebra.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'homomorphism_builder',
            content:
                r'''Build your own homomorphism! Choose where each generator maps and see if it extends to a valid homomorphism.

Key insight: A homomorphism is determined by where it sends generators — but you can't just pick any mapping; it must respect relations!''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''An isomorphism is a bijective homomorphism. If $G \cong H$, the groups are "the same" algebraically — they differ only in the names of their elements.''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch1_s4',
        title: '1.4 Quotient Groups',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Sometimes we want to "simplify" a group by collapsing certain elements together. If we do this carefully, we get a new group called a quotient group.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Normal Subgroup',
            content:
                r'''A subgroup $N \leq G$ is **normal** (written $N \trianglelefteq G$) if:
$$gNg^{-1} = N \text{ for all } g \in G$$

Equivalently: left cosets equal right cosets ($gN = Ng$).''',
          ),
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Why normality? We need left = right cosets so that coset multiplication is well-defined:
$$(aN)(bN) = (ab)N$$

This only works when $N$ is normal!''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Quotient Group',
            content: r'''For $N \trianglelefteq G$, the **quotient group** is:
$$G/N = \{gN : g \in G\}$$

Elements are cosets. The operation is coset multiplication.''',
          ),
          ContentBlock(
            type: BlockType.example,
            content: r'''$\mathbb{Z}/n\mathbb{Z}$ is literally a quotient group!

Take $G = \mathbb{Z}$ and $N = n\mathbb{Z} = \{..., -2n, -n, 0, n, 2n, ...\}$.

The cosets are $\{0, n, 2n, ...\}, \{1, n+1, 2n+1, ...\}, ...$ — exactly the residue classes mod $n$.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'quotient_group',
            content:
                r'''Visualize how a quotient group "collapses" a normal subgroup to the identity.

Each coset becomes a single element in the quotient. Watch how multiplication of cosets mirrors the original group structure!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'normal_subgroup_test',
            content:
                r'''Test if a subgroup is normal! Pick a subgroup and check if gHg⁻¹ = H for all g.

Notice:
• In abelian groups, every subgroup is normal
• In non-abelian groups, some subgroups fail the test
• The kernel of any homomorphism is automatically normal''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'zn_group',
            content:
                r'''Explore Z/nZ — the quintessential quotient group. Use the slider to change n.

Observe:
• The group has exactly n elements: {0, 1, ..., n-1}
• Addition "wraps around" at n
• Each element has an inverse (what + what = 0?)

Try: Find all generators when n = 7 (elements whose powers give everything).''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'coset_multiplication',
            content:
                r'''See coset multiplication in action! Pick two cosets and watch their product.

The magic of quotient groups: you can multiply entire cosets, not just elements. This only works when the subgroup is normal!''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Every kernel of a homomorphism is normal, and every normal subgroup is the kernel of some homomorphism (the quotient map $g \mapsto gN$).''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch1_s5',
        title: '1.5 Group Actions',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Groups become most powerful when they ACT on things. A group action describes how group elements "move" points in a set.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Group Action',
            content:
                r'''A **group action** of $G$ on a set $X$ is a function $G \times X \to X$ (written $g \cdot x$) satisfying:

1. $e \cdot x = x$ for all $x$ (identity does nothing)
2. $(gh) \cdot x = g \cdot (h \cdot x)$ (composition works correctly)''',
          ),
          ContentBlock(
            type: BlockType.example,
            content:
                r'''The symmetric group $S_n$ acts on $\{1, 2, ..., n\}$ by permuting positions.

The dihedral group $D_4$ acts on the vertices of a square by rotations and reflections.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Orbit and Stabilizer',
            content: r'''For a group $G$ acting on $X$ and a point $x \in X$:

**Orbit**: $G \cdot x = \{g \cdot x : g \in G\}$ — all places $x$ can be moved to

**Stabilizer**: $G_x = \{g \in G : g \cdot x = x\}$ — elements that fix $x$''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Orbit-Stabilizer Theorem',
            content: r'''For a finite group $G$ acting on $X$:
$$|G| = |G \cdot x| \cdot |G_x|$$

The size of the group equals orbit size times stabilizer size.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'group_action',
            content:
                r'''See D₄ act on a square below. Each button applies a symmetry.

Watch the vertices and notice:
• How many distinct positions can vertex 1 reach? (orbit)
• Which symmetries leave vertex 1 in place? (stabilizer)

Verify: |orbit| × |stabilizer| = 8 = |D₄|''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'orbit_stabilizer',
            content: r'''Explore the Orbit-Stabilizer Theorem interactively!

Pick a point and compute:
• Its orbit (all reachable positions)
• Its stabilizer (symmetries that fix it)

Then verify: |G| = |orbit| × |stabilizer|''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'd4_on_square',
            content:
                r'''Watch D₄ act on a square's vertices, edges, and diagonals.

Different "types" of points have different orbit sizes:
• Vertices: orbit size = ?
• Edge midpoints: orbit size = ?
• Center: orbit size = 1 (fixed by everything!)''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'burnside_counting',
            content:
                r'''Burnside's Lemma: Count distinct objects under symmetry!

How many distinct ways to color a square's vertices with k colors?
Naive: k⁴ colorings
With symmetry: Much fewer distinct colorings!

This is counting orbits.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Group actions connect abstract algebra to geometry. The study of symmetry groups (like wallpaper groups and crystal groups) relies entirely on group actions!''',
          ),
        ],
      ),
    ],
  ),

  // Chapter 2: Metric Spaces
  NapkinChapter(
    id: 'ch2',
    title: 'Metric Spaces',
    subtitle: 'Distance and convergence',
    icon: '📏',
    sections: [
      // Section 2.1: Definition and examples of metric spaces
      NapkinSection(
        id: 'ch2_s1',
        title: '2.1 Definition and Examples',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''A metric space gives us a rigorous way to talk about "distance" between points. This abstraction works for numbers, functions, sequences, and much more.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Metric Space',
            content:
                r'''A **metric** on a set $X$ is a function $d: X \times X \to \mathbb{R}_{\geq 0}$ satisfying:

1. **Positivity**: $d(x, y) \geq 0$ with $d(x,y) = 0$ iff $x = y$
2. **Symmetry**: $d(x, y) = d(y, x)$
3. **Triangle inequality**: $d(x, z) \leq d(x, y) + d(y, z)$

The pair $(X, d)$ is called a **metric space**.''',
          ),
          ContentBlock(
            type: BlockType.example,
            content: r'''**Key Examples**:

• **Euclidean** on $\mathbb{R}^n$: $d(x,y) = \sqrt{\sum (x_i - y_i)^2}$
• **Taxicab** on $\mathbb{R}^n$: $d(x,y) = \sum |x_i - y_i|$
• **Discrete** on any set: $d(x,y) = 0$ if $x=y$, else $1$
• **Sup norm** on $C[a,b]$: $d(f,g) = \sup|f(x) - g(x)|$''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'metric_ball',
            content:
                r'''**Metric Balls**: Explore how "balls" look in different metrics.

• **Euclidean**: Circles/spheres (familiar geometry)
• **Taxicab**: Diamonds (rotated squares)
• **Chebyshev**: Squares aligned with axes

Drag the radius slider and observe: same "distance" produces different shapes depending on the metric!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'euclidean_vs_taxicab',
            content:
                r'''**Compare Metrics**: Pick two points and compare distances.

• Euclidean gives the "crow flies" distance
• Taxicab follows grid lines
• The taxicab distance is always ≥ Euclidean (why?)

This shows why two metrics can give very different geometry on the same set.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'discrete_metric',
            content: r'''**Discrete Metric**: The simplest non-trivial metric.

• $d(x,x) = 0$ always
• $d(x,y) = 1$ for all $x \neq y$

What does $B_{0.5}(x)$ look like? What about $B_{1.5}(x)$? This metric makes every subset both open AND closed!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'triangle_inequality',
            content:
                r'''**Triangle Inequality**: The fundamental constraint on metrics.

Move the three points and verify: $d(A,C) \leq d(A,B) + d(B,C)$

This says the direct path is always shortest. Equality occurs when B lies "between" A and C (in the metric's sense).''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''The triangle inequality is what makes analysis possible — it lets us control errors and prove things converge.''',
          ),
        ],
      ),

      // Section 2.2: Convergence in metric spaces
      NapkinSection(
        id: 'ch2_s2',
        title: '2.2 Convergence',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Convergence is the central concept of analysis. In a metric space, we can make "getting arbitrarily close" precise using the distance function.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Convergent Sequence',
            content:
                r'''A sequence $(x_n)$ in $(X,d)$ **converges** to $x \in X$ if:
$$\forall \epsilon > 0, \exists N : n > N \Rightarrow d(x_n, x) < \epsilon$$

We write $x_n \to x$ or $\lim_{n\to\infty} x_n = x$.

In words: eventually, all terms stay within any prescribed distance of the limit.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Cauchy Sequence',
            content:
                r'''A sequence $(x_n)$ is **Cauchy** if terms get close to each other:
$$\forall \epsilon > 0, \exists N : m,n > N \Rightarrow d(x_m, x_n) < \epsilon$$

Key insight: Cauchy doesn't mention a limit! We can detect "wants to converge" without knowing what it converges to.''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Convergent ⟹ Cauchy',
            content: r'''Every convergent sequence is Cauchy.

**Proof**: If $x_n \to x$, then for large $m,n$: 
$d(x_m, x_n) \leq d(x_m, x) + d(x, x_n) < \epsilon/2 + \epsilon/2 = \epsilon$

The converse fails in general! (Think: $\mathbb{Q}$ approaching $\sqrt{2}$)''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'sequence_convergence',
            content:
                r'''**Convergence Animation**: Watch sequences approach their limits.

• $1/n \to 0$ (slowly)
• $1/2^n \to 0$ (quickly)
• $(-1)^n/n \to 0$ (oscillating)

For each $\epsilon$, find the smallest $N$ that works. How does $N$ depend on $\epsilon$?''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'epsilon_delta',
            content: r'''**The ε-N Game**: Make convergence visual.

Given any $\epsilon > 0$, you must find $N$ such that all terms past $N$ lie in the $\epsilon$-ball around the limit.

Challenge: For $x_n = 1/n$, what's the minimum $N$ for $\epsilon = 0.01$?''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'cauchy_sequence',
            content: r'''**Cauchy vs Convergent**: See the difference.

In $\mathbb{R}$: Cauchy = Convergent (completeness!)
In $\mathbb{Q}$: Cauchy sequences can "want" to converge to an irrational.

Watch the sequence $3, 3.1, 3.14, 3.141, ...$ — Cauchy in $\mathbb{Q}$ but limit $\pi \notin \mathbb{Q}$.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'convergence_in_metrics',
            content: r'''**Metric Matters**: Same sequence, different metrics.

A sequence can converge in one metric but diverge in another! This shows why specifying the metric is crucial.

Compare pointwise vs uniform convergence of functions.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''The limit of a convergent sequence is unique. If $x_n \to x$ and $x_n \to y$, then $x = y$.''',
          ),
        ],
      ),

      // Section 2.3: Continuous maps
      NapkinSection(
        id: 'ch2_s3',
        title: '2.3 Continuous Maps',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Continuous functions are the "nice" maps between metric spaces — they preserve the notion of closeness and carry convergent sequences to convergent sequences.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Continuity',
            content:
                r'''A map $f: (X, d_X) \to (Y, d_Y)$ is **continuous at $a$** if:
$$\forall \epsilon > 0, \exists \delta > 0 : d_X(x, a) < \delta \Rightarrow d_Y(f(x), f(a)) < \epsilon$$

$f$ is **continuous** if it's continuous at every point.

Equivalently: $x_n \to a \Rightarrow f(x_n) \to f(a)$ (sequential continuity).''',
          ),
          ContentBlock(
            type: BlockType.example,
            content: r'''**Continuous functions**:
• Polynomials on $\mathbb{R}$
• $\sin, \cos, \exp$ on $\mathbb{R}$
• Composition of continuous functions

**Discontinuous**: The step function at $x=0$, the characteristic function of $\mathbb{Q}$.''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Open Set Characterization',
            content: r'''$f: X \to Y$ is continuous iff:

$$f^{-1}(U) \text{ is open in } X \text{ for every open } U \subseteq Y$$

This is the "topological" definition — preimages of open sets are open.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'epsilon_delta_continuity',
            content: r'''**ε-δ Definition**: See continuity visually.

For each $\epsilon$-ball around $f(a)$ in the codomain, find a $\delta$-ball around $a$ in the domain that maps entirely inside.

Try: $f(x) = x^2$ near $x = 2$. How does $\delta$ depend on $\epsilon$?''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'sequential_continuity',
            content:
                r'''**Sequential Continuity**: If $x_n \to a$, then $f(x_n) \to f(a)$.

Watch a convergent sequence get mapped by a continuous function. The image sequence also converges!

What happens at a discontinuity?''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'preimage_open_sets',
            content:
                r'''**Open Set Criterion**: $f$ is continuous iff preimages of open sets are open.

Pick an open set in $Y$ and see its preimage in $X$. For continuous $f$, this preimage is always open.

This is why topology is the natural setting for continuity.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'uniform_continuity',
            content: r'''**Uniform vs Pointwise**: Compare continuity types.

• **Pointwise**: $\delta$ can depend on both $\epsilon$ AND the point $a$
• **Uniform**: same $\delta$ works for ALL points

$f(x) = 1/x$ on $(0,1)$ is continuous but NOT uniformly continuous.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Continuous functions on compact sets are uniformly continuous. This is one reason compactness is so important!''',
          ),
        ],
      ),

      // Section 2.4: Homeomorphisms
      NapkinSection(
        id: 'ch2_s4',
        title: '2.4 Homeomorphisms',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''A homeomorphism is a "topological equivalence" — a bijection where both the function and its inverse are continuous. Spaces are homeomorphic if they have the same topological properties.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Homeomorphism',
            content: r'''A map $f: X \to Y$ is a **homeomorphism** if:
1. $f$ is a bijection (one-to-one and onto)
2. $f$ is continuous
3. $f^{-1}$ is continuous

Spaces $X$ and $Y$ are **homeomorphic** (written $X \cong Y$) if such an $f$ exists.''',
          ),
          ContentBlock(
            type: BlockType.example,
            content: r'''**Homeomorphic pairs**:
• $(0,1) \cong \mathbb{R}$ via $x \mapsto \tan(\pi x - \pi/2)$
• Coffee cup $\cong$ donut (both have one hole!)
• $S^2 \setminus \{pt\} \cong \mathbb{R}^2$ (stereographic projection)

**Not homeomorphic**: $[0,1]$ and $(0,1)$ — one is compact, the other isn't.''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Topological Invariants',
            content: r'''If $X \cong Y$, they share all topological properties:
• Compactness
• Connectedness  
• Number of "holes"
• Being Hausdorff

To prove spaces NOT homeomorphic, find one property they don't share.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'homeomorphism_demo',
            content:
                r'''**Homeomorphism Animation**: Watch $(0,1)$ transform into $\mathbb{R}$.

The map $f(x) = \tan(\pi x - \pi/2)$ stretches the interval to cover all of $\mathbb{R}$.

Both $f$ and $f^{-1}$ are continuous — this is crucial for homeomorphism!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'topological_invariant',
            content: r'''**Invariants**: Properties preserved by homeomorphisms.

• Connected? Stays connected.
• Compact? Stays compact.
• Has boundary? Stays having boundary.

$[0,1]$ and $(0,1)$ differ in compactness → NOT homeomorphic.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'not_homeomorphic',
            content:
                r'''**Distinguishing Spaces**: Prove spaces aren't homeomorphic.

Remove a point and count pieces:
• Remove center of "8" → 4 pieces
• Remove center of "θ" → 3 pieces

Different numbers → NOT homeomorphic!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'stereographic',
            content:
                r'''**Stereographic Projection**: $S^2 \setminus \{N\} \cong \mathbb{R}^2$

Project from the North Pole onto the plane. Every point of the sphere (except N) maps to a unique point of the plane.

This is a fundamental example in complex analysis and geometry.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Homeomorphism is the notion of "sameness" in topology. Topology is sometimes called "rubber sheet geometry" because homeomorphisms allow stretching (but no tearing or gluing).''',
          ),
        ],
      ),

      // Section 2.5: Product metric
      NapkinSection(
        id: 'ch2_s5',
        title: '2.5 Product Metric',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Given two metric spaces, how do we make their Cartesian product into a metric space? There are several natural choices, and remarkably they give the same topology.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Product Metrics',
            content:
                r'''For metric spaces $(X, d_X)$ and $(Y, d_Y)$, on $X \times Y$ we can define:

• **Euclidean**: $d_2((x_1,y_1), (x_2,y_2)) = \sqrt{d_X(x_1,x_2)^2 + d_Y(y_1,y_2)^2}$
• **Taxicab**: $d_1 = d_X(x_1,x_2) + d_Y(y_1,y_2)$
• **Max**: $d_\infty = \max(d_X(x_1,x_2), d_Y(y_1,y_2))$

All three induce the **same topology** on $X \times Y$!''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Metric Equivalence',
            content: r'''For all these product metrics:
$$d_\infty \leq d_2 \leq d_1 \leq 2 \cdot d_\infty$$

This means: open sets are the same, convergence is the same, continuity is the same. The specific distances differ, but the structure matches.''',
          ),
          ContentBlock(
            type: BlockType.example,
            content: r'''$\mathbb{R}^2 = \mathbb{R} \times \mathbb{R}$

The standard Euclidean metric on $\mathbb{R}^2$ is exactly the Euclidean product of $\mathbb{R}$ with itself.

Similarly, $\mathbb{R}^n = \mathbb{R} \times \cdots \times \mathbb{R}$ (n times).''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'product_metric_balls',
            content:
                r'''**Product Balls**: Compare ball shapes in different product metrics.

• Euclidean product: circles
• Taxicab product: diamonds
• Max product: squares

All give the same open sets — just different "shapes" for the same neighborhoods.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'product_convergence',
            content:
                r'''**Convergence in Products**: $(x_n, y_n) \to (x, y)$ iff $x_n \to x$ AND $y_n \to y$.

Convergence in the product is coordinate-wise! Watch sequences converge (or not) in each coordinate.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'metric_equivalence',
            content:
                r'''**Equivalent Metrics**: Different distances, same topology.

Metrics $d$ and $d'$ are equivalent if they give the same open sets. For product metrics:
$d_\infty \leq d_2 \leq d_1 \leq 2 d_\infty$

Watch the inequalities in action.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'product_projection',
            content:
                r'''**Projections**: $\pi_X: X \times Y \to X$ and $\pi_Y: X \times Y \to Y$

Projections are always continuous! This is a key property of the product topology.

What is $\pi_X^{-1}(U)$ for open $U \subseteq X$?''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''The product topology on $X \times Y$ is the coarsest topology making both projections continuous. This is the "right" way to combine spaces.''',
          ),
        ],
      ),

      // Section 2.6: Open sets
      NapkinSection(
        id: 'ch2_s6',
        title: '2.6 Open Sets',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Open sets are the fundamental building blocks of topology. A set is open if every point has some "breathing room" — a small ball around it still inside the set.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Open Set',
            content: r'''A set $U \subseteq X$ is **open** if:
$$\forall x \in U, \exists r > 0 : B_r(x) \subseteq U$$

Equivalently: $U$ is a union of open balls.

The collection of all open sets is called the **topology** on $X$.''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Properties of Open Sets',
            content: r'''In any metric space:
1. $\emptyset$ and $X$ are open
2. Arbitrary unions of open sets are open
3. Finite intersections of open sets are open

WARNING: Infinite intersections may NOT be open! 
$\bigcap_{n=1}^\infty (-1/n, 1/n) = \{0\}$ is not open.''',
          ),
          ContentBlock(
            type: BlockType.example,
            content: r'''In $\mathbb{R}$:
• Open intervals $(a,b)$ are open
• $\mathbb{Q}$ is NOT open (no ball around any rational contains only rationals)
• Singletons $\{x\}$ are NOT open

In discrete metric: EVERY set is open!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'open_ball',
            content: r'''**Open Balls**: The building blocks of open sets.

$B_r(x) = \{y : d(x,y) < r\}$

Drag the center and radius. Notice: points ON the boundary are NOT in the ball (that's why it's "open").''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'open_set_test',
            content: r'''**Is It Open?**: Test whether a set is open.

Pick any point in the set. Can you draw a ball around it that stays inside? If yes for ALL points, it's open.

Try: Is $(0,1)$ open? Is $[0,1]$ open? Is $(0,1]$ open?''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'union_intersection',
            content:
                r'''**Unions and Intersections**: See how open sets combine.

• Union of any open sets → open
• Intersection of finitely many → open
• Infinite intersection → may NOT be open

Watch the counterexample: $\bigcap_{n=1}^\infty (-1/n, 1/n) = \{0\}$.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'interior_operator',
            content: r'''**Interior**: The largest open subset.

$\text{int}(A) = \bigcup\{U \text{ open} : U \subseteq A\}$

This is all points of $A$ with "breathing room." What's the interior of $\mathbb{Q}$? (Empty!)''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''The open sets determine the entire topological structure — continuity, convergence, connectedness all depend only on what's open.''',
          ),
        ],
      ),

      // Section 2.7: Closed sets
      NapkinSection(
        id: 'ch2_s7',
        title: '2.7 Closed Sets',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Closed sets are complements of open sets. They have a key property: they contain all their limit points. Sequences in closed sets that converge stay in the set.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Closed Set',
            content:
                r'''A set $F \subseteq X$ is **closed** if its complement $X \setminus F$ is open.

Equivalently: if $(x_n)$ is a sequence in $F$ with $x_n \to x$, then $x \in F$.

Closed sets "capture their limits."''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Properties of Closed Sets',
            content: r'''In any metric space:
1. $\emptyset$ and $X$ are closed (and open!)
2. Arbitrary intersections of closed sets are closed
3. Finite unions of closed sets are closed

Compare with open sets — unions and intersections swap!''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Closure',
            content: r'''The **closure** of $A$:
$$\overline{A} = \bigcap\{F \text{ closed} : A \subseteq F\}$$

This is the smallest closed set containing $A$. Equivalently: $A$ plus all its limit points.

$\overline{\mathbb{Q}} = \mathbb{R}$ (rationals are dense in reals).''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'closed_set_test',
            content: r'''**Is It Closed?**: Test by checking limit points.

Take any convergent sequence in the set. Does the limit stay in the set?

• $[0,1]$: closed (limits of sequences in $[0,1]$ are in $[0,1]$)
• $(0,1)$: NOT closed ($1/n \to 0$ but $0 \notin (0,1)$)''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'closure_operator',
            content: r'''**Closure Operator**: Add all limit points.

Start with a set $A$ and watch its closure grow to include limit points.

What's $\overline{(0,1)}$? What's $\overline{\mathbb{Q}}$?''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'boundary_visualizer',
            content: r'''**Boundary**: Points "on the edge."

$\partial A = \overline{A} \setminus \text{int}(A)$

Every neighborhood of a boundary point contains points both in $A$ and outside $A$.

$\partial(0,1) = \{0, 1\}$. What's $\partial\mathbb{Q}$?''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'clopen_sets',
            content: r'''**Clopen Sets**: Both open AND closed.

In $\mathbb{R}$: only $\emptyset$ and $\mathbb{R}$ are clopen.
In discrete spaces: EVERY set is clopen.

Clopen sets characterize connectedness!''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Open and closed are NOT opposites! Many sets are neither. A set is clopen iff it's both. Understanding this duality is key to topology.''',
          ),
        ],
      ),
    ],
  ),

  // Chapter 3: Linear Algebra
  NapkinChapter(
    id: 'ch3',
    title: 'Linear Algebra',
    subtitle: 'Vectors, matrices, and transformations',
    icon: '📐',
    sections: [
      NapkinSection(
        id: 'ch3_s1',
        title: '3.1 Vector Spaces',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Vector spaces are the foundation of linear algebra. They abstract the familiar properties of arrows in 2D/3D to work in any dimension — even infinite!''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Vector Space',
            content:
                r'''A **vector space** over a field $F$ is a set $V$ with two operations:
• Vector addition: $u + v \in V$
• Scalar multiplication: $\alpha v \in V$ for $\alpha \in F$

satisfying 8 axioms: associativity, commutativity, identity, inverses, distributivity (twice), and scalar identity.''',
          ),
          ContentBlock(
            type: BlockType.example,
            content:
                r'''**$\mathbb{R}^n$**: The classic example — n-tuples of real numbers.

**$F[x]$**: Polynomials with coefficients in $F$ — infinite dimensional!

**$C([0,1])$**: Continuous functions on $[0,1]$ — also infinite dimensional.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'vector_addition',
            content:
                r'''Explore vector addition visually! Drag vectors and see their sum.

The parallelogram law: $u + v$ is the diagonal of the parallelogram formed by $u$ and $v$.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'scalar_mult',
            content:
                r'''See how scalar multiplication stretches and flips vectors.

• $\alpha > 1$: stretches
• $0 < \alpha < 1$: shrinks  
• $\alpha < 0$: flips direction''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'r2_space',
            content:
                r'''Explore $\mathbb{R}^2$ — the 2D plane as a vector space.

Every vector is a linear combination of the standard basis $\{e_1, e_2\}$.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'polynomial_space',
            content:
                r'''Polynomials form a vector space too! Add polynomials, multiply by scalars.

What's the "dimension" of polynomials of degree ≤ n?''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''The key insight: once you verify the 8 axioms, ALL theorems of linear algebra apply — regardless of what the "vectors" actually are!''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch3_s2',
        title: '3.2 Linear Independence & Basis',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''When are vectors "truly different" from each other? Linear independence captures this — no vector can be built from the others.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Linear Independence',
            content:
                r'''Vectors $v_1, \ldots, v_n$ are **linearly independent** if:
$$c_1 v_1 + \cdots + c_n v_n = 0 \implies c_1 = \cdots = c_n = 0$$

The ONLY way to get zero is with all zero coefficients.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Span and Basis',
            content:
                r'''The **span** of vectors is all their linear combinations:
$$\text{span}(v_1, \ldots, v_n) = \{c_1 v_1 + \cdots + c_n v_n : c_i \in F\}$$

A **basis** is a linearly independent spanning set — minimal and complete.''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Dimension Theorem',
            content: r'''Every basis of a vector space $V$ has the same size.

This number is the **dimension**: $\dim(V)$.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'linear_independence',
            content:
                r'''Test if vectors are linearly independent! Add vectors and see if one lies in the span of the others.

If you can draw one as a combination of the rest, they're DEPENDENT.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'span_visualizer',
            content:
                r'''Visualize the span of vectors in $\mathbb{R}^2$ and $\mathbb{R}^3$.

• 1 vector spans a line
• 2 independent vectors span a plane
• 3 independent vectors span all of $\mathbb{R}^3$''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'basis_vectors',
            content: r'''See different bases for the same space!

Any basis works — they all have the same size. The standard basis is just one choice.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'dimension_demo',
            content:
                r'''Explore dimension: the maximum number of independent vectors.

Try adding vectors until you hit the dimension — then any new vector is dependent!''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Dimension is the "degrees of freedom" in a space. $\mathbb{R}^n$ has dimension $n$, polynomials of degree ≤ n have dimension $n+1$.''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch3_s3',
        title: '3.3 Linear Maps',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Linear maps are functions that "respect" the vector space structure. They're the morphisms between vector spaces.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Linear Map',
            content: r'''A function $T: V \to W$ is **linear** if:
$$T(u + v) = T(u) + T(v)$$
$$T(\alpha v) = \alpha T(v)$$

It preserves addition and scalar multiplication.''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Matrix Representation',
            content:
                r'''Every linear map $\mathbb{R}^n \to \mathbb{R}^m$ is represented by an $m \times n$ matrix!

Conversely, every matrix defines a linear map.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Kernel and Image',
            content:
                r'''**Kernel**: $\ker(T) = \{v : T(v) = 0\}$ — what maps to zero

**Image**: $\text{im}(T) = \{T(v) : v \in V\}$ — what gets hit''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Rank-Nullity Theorem',
            content: r'''$$\dim(\ker T) + \dim(\text{im } T) = \dim(V)$$

"Nullity + Rank = Dimension of domain"''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'matrix_transform',
            content:
                r'''Watch matrices transform 2D space! Drag the matrix entries and see how shapes get stretched, rotated, and sheared.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'kernel_image_linear',
            content: r'''Visualize kernel and image of a linear map.

• Kernel: vectors that "collapse" to zero
• Image: all possible outputs''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'rank_nullity',
            content:
                r'''Verify the Rank-Nullity theorem! Watch how dim(kernel) + dim(image) always equals dim(domain).''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'composition',
            content: r'''Compose linear maps = multiply matrices!

$T_2 \circ T_1$ corresponds to $A_2 \cdot A_1$.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Linear maps are determined by where they send basis vectors. If you know $T(e_1), T(e_2), ...$, you know everything!''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch3_s4',
        title: '3.4 Eigenvalues & Eigenvectors',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Eigenvalues and eigenvectors reveal the "natural directions" of a linear transformation — directions that only get scaled, not rotated.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Eigenvector and Eigenvalue',
            content: r'''An **eigenvector** of $A$ is a nonzero $v$ with:
$$Av = \lambda v$$

The scalar $\lambda$ is the corresponding **eigenvalue**.

$A$ stretches $v$ by factor $\lambda$ (possibly negative = flip).''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Characteristic Polynomial',
            content: r'''The **characteristic polynomial** is:
$$p(\lambda) = \det(A - \lambda I)$$

Eigenvalues are roots of this polynomial!''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Diagonalization',
            content: r'''If $A$ has $n$ linearly independent eigenvectors, then:
$$A = PDP^{-1}$$

where $D$ is diagonal (eigenvalues on diagonal) and $P$ has eigenvectors as columns.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'eigen_visualizer',
            content:
                r'''Watch eigenvectors in action! These special vectors only get stretched, never rotated, when you apply the matrix.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'eigenvalue_finder',
            content: r'''Find eigenvalues by solving det(A - λI) = 0.

Then find eigenvectors by solving (A - λI)v = 0.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'diagonalization',
            content:
                r'''See diagonalization: change to eigenvector basis, apply scaling, change back.

Why? Matrix powers become trivial: $A^n = PD^nP^{-1}$''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'spectral_decomposition',
            content:
                r'''Decompose matrices into simpler pieces using eigenvalues.

Symmetric matrices have real eigenvalues and orthogonal eigenvectors!''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Eigenvalues appear everywhere: Google's PageRank, quantum mechanics, vibration analysis, PCA in machine learning...''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch3_s5',
        title: '3.5 Inner Products',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Inner products give vector spaces geometry — the ability to measure lengths and angles. Without them, everything is algebraic; with them, we get Euclidean intuition.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Inner Product',
            content:
                r'''An **inner product** $\langle \cdot, \cdot \rangle: V \times V \to F$ satisfies:

1. Linear in first argument
2. Conjugate-symmetric: $\langle u, v \rangle = \overline{\langle v, u \rangle}$
3. Positive definite: $\langle v, v \rangle > 0$ for $v \neq 0$''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Orthogonality',
            content:
                r'''Vectors $u$ and $v$ are **orthogonal** (written $u \perp v$) if:
$$\langle u, v \rangle = 0$$

Orthogonal vectors are "perpendicular" in the generalized sense.''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Gram-Schmidt Process',
            content:
                r'''Any basis can be transformed into an **orthonormal basis** (orthogonal + unit length).

Start with $v_1, ..., v_n$, output $e_1, ..., e_n$ with $\langle e_i, e_j \rangle = \delta_{ij}$.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'inner_product',
            content:
                r'''Compute inner products and see how they relate to angles.

$\langle u, v \rangle = \|u\| \|v\| \cos\theta$''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'orthogonal_projection',
            content:
                r'''Project vectors onto subspaces! The projection minimizes distance.

$\text{proj}_u v = \frac{\langle v, u \rangle}{\langle u, u \rangle} u$''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'gram_schmidt',
            content: r'''Watch Gram-Schmidt orthogonalize a basis step by step.

Each new vector: subtract its projections onto previous orthonormal vectors.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'orthonormal_basis',
            content:
                r'''Explore orthonormal bases — the "nicest" bases where inner product = dot product of coordinates.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Inner products enable least squares, Fourier analysis, and quantum mechanics where $\langle \psi | \phi \rangle$ gives probability amplitudes.''',
          ),
        ],
      ),
    ],
  ),

  // Chapter 4: Rings & Fields
  NapkinChapter(
    id: 'ch4',
    title: 'Rings & Fields',
    subtitle: 'Algebraic structures with two operations',
    icon: '💍',
    sections: [
      NapkinSection(
        id: 'ch4_s1',
        title: '4.1 Rings',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Rings are algebraic structures with TWO operations — addition AND multiplication. Think of the integers: you can add, subtract, and multiply, but not always divide.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Ring',
            content:
                r'''A **ring** $(R, +, \cdot)$ is a set with two operations where:

1. $(R, +)$ is an abelian group (can add/subtract)
2. Multiplication is associative
3. There exists a multiplicative identity $1$
4. Distributive laws: $a(b+c) = ab + ac$''',
          ),
          ContentBlock(
            type: BlockType.example,
            content: r'''**$\mathbb{Z}$**: The integers — the prototypical ring.

**$\mathbb{Z}[x]$**: Polynomials with integer coefficients.

**$M_n(\mathbb{R})$**: $n \times n$ matrices — multiplication isn't commutative!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'ring_table',
            content:
                r'''Explore multiplication tables in different rings. Notice how they differ from group tables!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'zn_ring',
            content:
                r'''Explore $\mathbb{Z}/n\mathbb{Z}$ as a RING. Now we have both + and ×.

Which elements have multiplicative inverses?''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'polynomial_ring',
            content:
                r'''Add and multiply polynomials! See how the ring structure works.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'matrix_ring',
            content:
                r'''Matrix multiplication in $M_n(\mathbb{R})$. Non-commutative ring in action!

AB ≠ BA in general.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Unlike groups, rings have structure for BOTH operations. The interplay between addition and multiplication creates rich algebraic theory.''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch4_s2',
        title: '4.2 Zero Divisors & Fields',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''In $\mathbb{Z}$, if $ab = 0$ then $a = 0$ or $b = 0$. But this can FAIL in some rings!''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Zero Divisor',
            content:
                r'''A **zero divisor** is a nonzero element $a$ such that $ab = 0$ for some nonzero $b$.

Example: In $\mathbb{Z}/6\mathbb{Z}$, $2 \cdot 3 = 0$ but neither 2 nor 3 is zero!''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Integral Domain and Field',
            content:
                r'''An **integral domain** is a commutative ring with no zero divisors.

A **field** is a commutative ring where every nonzero element has a multiplicative inverse.

Every field is an integral domain, but not vice versa!''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Z/pZ is a Field',
            content:
                r'''$\mathbb{Z}/p\mathbb{Z}$ is a field if and only if $p$ is prime!

This is why $\mathbb{Z}/5\mathbb{Z}$ has division but $\mathbb{Z}/6\mathbb{Z}$ doesn't.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'zero_divisor_finder',
            content: r'''Find zero divisors in $\mathbb{Z}/n\mathbb{Z}$!

They exist exactly when n is composite.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'field_test',
            content: r'''Test if a ring is a field by checking for inverses.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'zp_field',
            content:
                r'''Explore $\mathbb{Z}/p\mathbb{Z}$ for prime p. Every nonzero element has an inverse!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'unit_group',
            content:
                r'''The units (invertible elements) form a group under multiplication!''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Fields are where we can "do algebra" freely — add, subtract, multiply, AND divide. They're essential for linear algebra and beyond.''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch4_s3',
        title: '4.3 Ideals & Quotients',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Just like normal subgroups let us form quotient groups, ideals let us form quotient RINGS.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Ideal',
            content:
                r'''An **ideal** $I \subseteq R$ is an additive subgroup that "absorbs" multiplication:

$$rI \subseteq I \text{ and } Ir \subseteq I \text{ for all } r \in R$$

Think: multiples of n form an ideal in $\mathbb{Z}$.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Quotient Ring',
            content:
                r'''For ideal $I \triangleleft R$, the **quotient ring** is:
$$R/I = \{r + I : r \in R\}$$

with coset addition and multiplication.''',
          ),
          ContentBlock(
            type: BlockType.example,
            content:
                r'''Amazing fact: $\mathbb{R}[x]/(x^2 + 1) \cong \mathbb{C}$!

We "construct" the complex numbers by forcing $x^2 = -1$ in polynomials.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'ideal_visualizer',
            content:
                r'''Visualize ideals in $\mathbb{Z}$ and polynomial rings.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'quotient_ring',
            content: r'''See quotient rings in action — how cosets multiply.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'construct_complex',
            content: r'''Watch $\mathbb{R}[x]/(x^2+1)$ become $\mathbb{C}$!

In this quotient, $x$ plays the role of $i$.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'principal_ideal',
            content:
                r'''Principal ideals are generated by one element: $(a) = aR$.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Quotient ring construction is how we BUILD new number systems. It's one of algebra's most powerful techniques.''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch4_s4',
        title: '4.4 Polynomial Rings',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Polynomial rings are the workhorses of algebra. They let us study roots, factor, and build field extensions.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Polynomial Ring',
            content:
                r'''$R[x]$ consists of polynomials with coefficients in ring $R$:
$$a_n x^n + a_{n-1} x^{n-1} + \cdots + a_1 x + a_0$$

with standard addition and multiplication.''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Euclidean Division',
            content: r'''Over a field $F$, we have division with remainder:
$$f(x) = q(x)g(x) + r(x), \quad \deg r < \deg g$$

This makes $F[x]$ a Euclidean domain!''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Irreducible Polynomial',
            content:
                r'''A polynomial $p(x)$ is **irreducible** over $F$ if it cannot be factored into lower-degree polynomials in $F[x]$.

Irreducibles are the "primes" of polynomial rings.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'polynomial_division',
            content: r'''Watch polynomial long division step by step!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'factorization',
            content:
                r'''Factor polynomials over different fields. Same polynomial, different factorizations!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'irreducibility_test',
            content:
                r'''Test if a polynomial is irreducible over $\mathbb{Q}$, $\mathbb{R}$, or $\mathbb{F}_p$.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'roots_over_fp',
            content:
                r'''Find roots of polynomials over finite fields $\mathbb{F}_p$.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''The theory of polynomial factorization leads to Galois theory — explaining why there's no quintic formula!''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch4_s5',
        title: '4.5 Field Extensions',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Field extensions are the key to understanding when polynomial equations are solvable. We build larger fields to find roots that don't exist in smaller ones.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Field Extension',
            content:
                r'''A **field extension** $L/K$ is a field $L$ containing $K$ as a subfield. We write $L \supseteq K$ or $K \subseteq L$.

The **degree** $[L:K] = \dim_K L$ is the dimension of $L$ as a $K$-vector space.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Algebraic vs Transcendental',
            content:
                r'''An element $\alpha \in L$ is **algebraic** over $K$ if it satisfies some polynomial $f(x) \in K[x]$.

Otherwise $\alpha$ is **transcendental** (like $\pi$ and $e$ over $\mathbb{Q}$).

The **minimal polynomial** of algebraic $\alpha$ is the monic irreducible $f \in K[x]$ with $f(\alpha) = 0$.''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Tower Law',
            content: r'''If $M/L/K$ are field extensions, then:
$$[M:K] = [M:L] \cdot [L:K]$$

Degrees multiply in towers!''',
          ),
          ContentBlock(
            type: BlockType.example,
            content: r'''$\mathbb{Q}(\sqrt{2})/\mathbb{Q}$ has degree 2.

Basis: $\{1, \sqrt{2}\}$

Every element has form $a + b\sqrt{2}$ with $a, b \in \mathbb{Q}$.

The minimal polynomial of $\sqrt{2}$ is $x^2 - 2$.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'field_extension',
            content:
                r'''Visualize field extensions as vector spaces. See how $\mathbb{Q}(\sqrt{2})$ is a 2D space over $\mathbb{Q}$.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'minimal_polynomial',
            content:
                r'''Find minimal polynomials for algebraic numbers. Enter an expression and see its minimal polynomial!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'tower_law',
            content:
                r'''Build towers of field extensions and verify the tower law. Watch degrees multiply!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'algebraic_number',
            content:
                r'''Explore algebraic numbers in the complex plane. Which numbers are algebraic over $\mathbb{Q}$?''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Field extensions let us "adjoin" roots to fields. $\mathbb{Q}(\sqrt{2})$ is $\mathbb{Q}$ with $\sqrt{2}$ added — the smallest field containing both!''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch4_s6',
        title: '4.6 Galois Theory Intro',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Galois theory connects field extensions to group theory, explaining exactly when polynomial equations can be solved by radicals. It's one of the most beautiful bridges in mathematics.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Galois Group',
            content:
                r'''For a field extension $L/K$, the **Galois group** $\text{Gal}(L/K)$ is the group of field automorphisms $\sigma: L \to L$ that fix $K$ pointwise:
$$\text{Gal}(L/K) = \{\sigma \in \text{Aut}(L) : \sigma(k) = k \,\forall k \in K\}$$''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Splitting Field',
            content:
                r'''The **splitting field** of $f(x) \in K[x]$ is the smallest extension $L/K$ where $f$ factors completely:
$$f(x) = c(x - \alpha_1)(x - \alpha_2) \cdots (x - \alpha_n)$$

with all $\alpha_i \in L$.''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Fundamental Theorem of Galois Theory',
            content: r'''For a Galois extension $L/K$, there's a correspondence:
$$\{\text{Subgroups } H \leq \text{Gal}(L/K)\} \longleftrightarrow \{\text{Intermediate fields } K \subseteq M \subseteq L\}$$

given by $H \mapsto L^H$ (fixed field) and $M \mapsto \text{Gal}(L/M)$.

Normal subgroups correspond to normal extensions!''',
          ),
          ContentBlock(
            type: BlockType.example,
            content: r'''For $f(x) = x^4 - 2$ over $\mathbb{Q}$:

Splitting field: $\mathbb{Q}(\sqrt[4]{2}, i)$

$\text{Gal} \cong D_4$ (dihedral group of order 8)

This explains which intermediate fields exist!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'galois_group',
            content:
                r'''Compute Galois groups of polynomials. See the permutations of roots!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'galois_correspondence',
            content:
                r'''The Galois correspondence: subgroups ↔ intermediate fields. Watch the bijection!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'splitting_field',
            content:
                r'''Build splitting fields step by step. Adjoin roots until the polynomial factors completely.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'solvability',
            content:
                r'''Is this polynomial solvable by radicals? Check if the Galois group is solvable!''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''The quintic $x^5 - x - 1$ has Galois group $S_5$, which is NOT solvable. This is why there's no general formula for degree 5+ polynomials!''',
          ),
        ],
      ),
    ],
  ),

  // Chapter 5: Topology
  NapkinChapter(
    id: 'ch5',
    title: 'Topology',
    subtitle: 'Rubber sheet geometry',
    icon: '🍩',
    sections: [
      NapkinSection(
        id: 'ch5_s1',
        title: '5.1 Topological Spaces',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Topology abstracts the notion of "nearness" without using distance. We only care about which sets are "open" — everything else follows.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Topology',
            content:
                r'''A **topology** on $X$ is a collection $\mathcal{T}$ of subsets ("open sets") satisfying:

1. $\emptyset, X \in \mathcal{T}$
2. Arbitrary unions of open sets are open
3. Finite intersections of open sets are open''',
          ),
          ContentBlock(
            type: BlockType.example,
            content:
                r'''**Discrete topology**: EVERY subset is open — maximum "separation."

**Trivial topology**: Only $\emptyset$ and $X$ are open — minimum separation.

**Metric topology**: Open balls generate the open sets.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'topology_comparison',
            content:
                r'''Compare different topologies on the same set! See how "open" changes meaning.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'discrete_topology',
            content:
                r'''In the discrete topology, every point is isolated. Every function is continuous!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'metric_topology',
            content:
                r'''Metrics induce topologies via open balls. Most familiar examples come from metrics.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'open_set_game',
            content:
                r'''Test your understanding: which sets are open in different topologies?''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Topology captures what's preserved under continuous deformation — stretching, bending, but not tearing or gluing.''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch5_s2',
        title: '5.2 Continuous Maps',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Continuity in topology is defined purely in terms of open sets — no epsilons or deltas needed!''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Continuous Function',
            content:
                r'''$f: X \to Y$ is **continuous** if preimages of open sets are open:
$$U \text{ open in } Y \implies f^{-1}(U) \text{ open in } X$$

This is equivalent to the ε-δ definition for metric spaces!''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Homeomorphism',
            content:
                r'''A **homeomorphism** is a continuous bijection with continuous inverse.

$X \cong Y$ means they're "topologically identical" — same shape up to stretching.''',
          ),
          ContentBlock(
            type: BlockType.example,
            content: r'''A coffee cup is homeomorphic to a donut (torus)!

A circle is NOT homeomorphic to a line segment (removing one point disconnects one but not the other).''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'continuity_test',
            content:
                r'''Test if functions are continuous by checking preimages of open sets.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'preimage_visualizer',
            content:
                r'''See how preimages work: $f^{-1}(U) = \{x : f(x) \in U\}$.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'homeomorphism_demo',
            content:
                r'''Watch continuous deformations between homeomorphic spaces.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'rubber_sheet',
            content:
                r'''The "rubber sheet" intuition: stretch and bend, but don't tear or glue!''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Topological properties are those preserved by homeomorphisms: connectedness, compactness, dimension...''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch5_s3',
        title: '5.3 Connectedness & Compactness',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Two of the most important topological properties: being "in one piece" and being "finite in extent."''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Connectedness',
            content:
                r'''$X$ is **connected** if it cannot be written as a disjoint union of two nonempty open sets.

Equivalently: the only clopen (closed and open) sets are $\emptyset$ and $X$.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Compactness',
            content:
                r'''$X$ is **compact** if every open cover has a finite subcover.

Intuition: compact sets are "small enough" that finitely many open sets suffice.''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Heine-Borel Theorem',
            content: r'''In $\mathbb{R}^n$: compact $\iff$ closed and bounded.

This characterization only works in finite-dimensional Euclidean space!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'connected_components',
            content:
                r'''Visualize connected components — maximal connected pieces of a space.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'path_connected',
            content:
                r'''Path-connected: any two points can be joined by a continuous path. Stronger than connected!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'compact_test',
            content:
                r'''Test compactness with open covers. Can you always find a finite subcover?''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'heine_borel',
            content:
                r'''See the Heine-Borel theorem: closed + bounded = compact in $\mathbb{R}^n$.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Compact spaces have beautiful properties: continuous functions attain maxima, sequences have convergent subsequences...''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch5_s4',
        title: '5.4 Quotient Spaces',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Quotient spaces let us BUILD new spaces by "gluing" points together. This is how we construct tori, projective planes, and more!''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Quotient Space',
            content:
                r'''Given an equivalence relation $\sim$ on $X$, the **quotient space** $X/\sim$ has equivalence classes as points.

The quotient topology: $U$ is open iff its preimage in $X$ is open.''',
          ),
          ContentBlock(
            type: BlockType.example,
            content: r'''**Circle**: $[0,1]$ with $0 \sim 1$ gives $S^1$.

**Torus**: Square with opposite edges glued.

**Möbius strip**: Square with ONE twisted edge gluing.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'gluing_diagram',
            content:
                r'''See quotient spaces as gluing diagrams. Match the labeled edges!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'torus_construction',
            content:
                r'''Watch a square become a torus: first roll into a cylinder, then bend into a donut.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'mobius_strip',
            content:
                r'''One twist before gluing creates the Möbius strip — a non-orientable surface!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'klein_bottle',
            content:
                r'''The Klein bottle: glue opposite edges with a reverse. Needs 4D to embed without self-intersection!''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Quotient constructions are fundamental in algebraic topology, building all surfaces from basic pieces.''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch5_s5',
        title: '5.5 The Fundamental Group',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''The fundamental group captures "holes" in a space by studying loops. It's the first example of an algebraic invariant.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Fundamental Group',
            content:
                r'''$\pi_1(X, x_0)$ consists of loops based at $x_0$, considered up to continuous deformation (homotopy).

Group operation: concatenate loops.''',
          ),
          ContentBlock(
            type: BlockType.example,
            content:
                r'''**$\pi_1(\mathbb{R}^n) = 0$**: All loops can shrink to a point (contractible).

**$\pi_1(S^1) = \mathbb{Z}$**: Loops classified by winding number.

**$\pi_1(T^2) = \mathbb{Z}^2$**: Two independent "holes" in a torus.''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Topological Invariant',
            content:
                r'''If $X \cong Y$ (homeomorphic), then $\pi_1(X) \cong \pi_1(Y)$.

So if $\pi_1$ differs, the spaces cannot be homeomorphic!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'path_homotopy',
            content:
                r'''Watch loops deform into each other. Homotopic loops represent the same element.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'winding_number',
            content:
                r'''The winding number counts how many times a loop wraps around the circle.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'loop_composition',
            content:
                r'''Compose loops by walking one after the other. This gives the group operation.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'fundamental_group',
            content:
                r'''Compute fundamental groups of various spaces. Each hole adds generators!''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''The fundamental group is the beginning of algebraic topology: using algebra to distinguish spaces.''',
          ),
        ],
      ),
    ],
  ),

  // Chapter 6: Complex Analysis
  NapkinChapter(
    id: 'ch6',
    title: 'Complex Analysis',
    subtitle: 'Functions of a complex variable',
    icon: '🌀',
    sections: [
      NapkinSection(
        id: 'ch6_s1',
        title: '6.1 Complex Numbers',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Complex numbers extend the reals to include solutions to $x^2 = -1$. This seemingly simple addition unlocks beautiful mathematics.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Complex Number',
            content: r'''A **complex number** $z \in \mathbb{C}$ has the form:
$$z = a + bi$$
where $a, b \in \mathbb{R}$ and $i^2 = -1$.

$a$ = real part, $b$ = imaginary part.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Polar Form',
            content: r'''Every complex number has **polar form**:
$$z = re^{i\theta} = r(\cos\theta + i\sin\theta)$$

where $r = |z|$ (modulus) and $\theta = \arg(z)$ (argument).''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Euler Formula',
            content: r'''$$e^{i\theta} = \cos\theta + i\sin\theta$$

Setting $\theta = \pi$: $e^{i\pi} + 1 = 0$ — the most beautiful equation in mathematics!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'complex_plane',
            content:
                r'''Explore the complex plane. Every point represents a complex number!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'polar_form',
            content:
                r'''Convert between rectangular and polar form. See how angles and magnitudes work.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'euler_formula',
            content:
                r'''Watch Euler's formula trace the unit circle. $e^{i\theta}$ rotates!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'complex_multiply',
            content:
                r'''Multiply complex numbers = add angles, multiply magnitudes. Rotation and scaling!''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Complex numbers are 2D — but multiplication is special: it rotates and scales. This is why they're so useful in physics and engineering.''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch6_s2',
        title: '6.2 Holomorphic Functions',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Differentiability in $\mathbb{C}$ is MUCH stronger than in $\mathbb{R}$. A holomorphic function is infinitely differentiable and equals its Taylor series!''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Holomorphic Function',
            content:
                r'''$f: \mathbb{C} \to \mathbb{C}$ is **holomorphic** at $z$ if:
$$f'(z) = \lim_{h \to 0} \frac{f(z+h) - f(z)}{h}$$
exists (limit independent of how $h \to 0$).''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Cauchy-Riemann Equations',
            content: r'''If $f = u + iv$ is holomorphic, then:
$$\frac{\partial u}{\partial x} = \frac{\partial v}{\partial y}, \quad \frac{\partial u}{\partial y} = -\frac{\partial v}{\partial x}$$

These equations characterize holomorphicity!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'holomorphic_test',
            content:
                r'''Test if a function is holomorphic using the Cauchy-Riemann equations.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'cauchy_riemann',
            content:
                r'''Visualize the Cauchy-Riemann equations. See how $u$ and $v$ are related.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'conformal_map',
            content:
                r'''Holomorphic functions are conformal — they preserve angles! Watch shapes transform.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'analytic_continuation',
            content:
                r'''Extend a function beyond its original domain. The identity theorem is powerful!''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Holomorphic = analytic in $\mathbb{C}$. One condition gets you infinite derivatives for free!''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch6_s3',
        title: '6.3 Cauchy\'s Theorem',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Cauchy's theorem says holomorphic functions integrate to zero around closed loops. This seemingly simple fact has profound consequences.''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Cauchy Integral Theorem',
            content:
                r'''If $f$ is holomorphic inside and on a closed curve $\gamma$:
$$\oint_\gamma f(z)\,dz = 0$$

The integral around any closed loop is zero!''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Cauchy Integral Formula',
            content: r'''For $z_0$ inside $\gamma$:
$$f(z_0) = \frac{1}{2\pi i} \oint_\gamma \frac{f(z)}{z - z_0}\,dz$$

A function's value is determined by its boundary values!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'contour_integral',
            content:
                r'''Compute contour integrals step by step. See how the path matters (or doesn't).''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'cauchy_theorem',
            content:
                r'''Watch Cauchy's theorem in action: deform paths without changing integrals.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'integral_formula',
            content:
                r'''Use the integral formula to compute function values from boundary data.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'winding_contour',
            content:
                r'''Winding number: how many times does a contour wrap around a point?''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Cauchy's theorem is the cornerstone of complex analysis. Everything else follows from it.''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch6_s4',
        title: '6.4 Residues',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''When a function has singularities, the residue theorem tells us how to compute integrals by examining these "bad" points.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Residue',
            content:
                r'''At a singularity $z_0$, the **residue** is the $a_{-1}$ coefficient in the Laurent series:
$$f(z) = \sum_{n=-\infty}^\infty a_n (z-z_0)^n$$

For a simple pole: $\text{Res}_{z_0}(f) = \lim_{z \to z_0} (z-z_0)f(z)$''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Residue Theorem',
            content:
                r'''$$\oint_\gamma f(z)\,dz = 2\pi i \sum_k \text{Res}_{z_k}(f)$$

Integrals reduce to summing residues at poles inside the contour!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'residue_calc',
            content:
                r'''Calculate residues at various types of singularities.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'pole_finder',
            content:
                r'''Find and classify singularities: removable, poles, essential.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'residue_theorem',
            content:
                r'''See the residue theorem compute integrals by summing residues.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'real_integral_trick',
            content:
                r'''Use residues to evaluate REAL integrals! Complex analysis solves real problems.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''The residue theorem is one of the most useful computational tools in mathematics.''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch6_s5',
        title: '6.5 Conformal Mappings',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Conformal mappings preserve angles and local shapes. They're the "good" mappings of complex analysis — holomorphic with nonzero derivative.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Conformal Map',
            content:
                r'''A map $f: U \to V$ is **conformal** if it preserves angles between curves. 

For holomorphic $f$, this happens exactly when $f'(z) \neq 0$. 

Conformal maps are locally angle-preserving and orientation-preserving.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Möbius Transformation',
            content: r'''A **Möbius transformation** (linear fractional) is:
$$f(z) = \frac{az + b}{cz + d}, \quad ad - bc \neq 0$$

These form a group under composition and map circles to circles (lines = circles through $\infty$).''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Riemann Mapping Theorem',
            content:
                r'''Every simply connected proper subset $U \subsetneq \mathbb{C}$ is conformally equivalent to the unit disk $\mathbb{D}$.

There exists a bijective holomorphic $f: U \to \mathbb{D}$!

This is one of the most powerful theorems in complex analysis.''',
          ),
          ContentBlock(
            type: BlockType.example,
            content:
                r'''The map $f(z) = \frac{z-i}{z+i}$ sends the upper half-plane to the unit disk.

It maps $\mathbb{R} \cup \{\infty\}$ to the unit circle.

The point $i$ maps to the origin.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'mobius_transform',
            content:
                r'''Experiment with Möbius transformations. Change a, b, c, d and watch how the plane transforms!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'conformal_grid',
            content:
                r'''See how conformal maps preserve angles by watching a grid transform.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'riemann_mapping',
            content:
                r'''Visualize the Riemann mapping theorem: any region → disk.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'schwarz_christoffel',
            content: r'''Schwarz-Christoffel: map the disk to any polygon!''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Conformal maps are used in fluid dynamics, electrostatics, and anywhere angle-preservation matters. The Riemann mapping theorem says geometry doesn't matter — only topology!''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch6_s6',
        title: '6.6 Power Series',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Holomorphic functions are amazingly well-behaved: they have power series expansions valid in disks. This is the key to their rigidity.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Taylor Series',
            content: r'''Near $z_0$, a holomorphic $f$ has a **Taylor series**:
$$f(z) = \sum_{n=0}^\infty \frac{f^{(n)}(z_0)}{n!}(z-z_0)^n$$

valid in the largest disk centered at $z_0$ containing no singularities.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Laurent Series',
            content:
                r'''Near an isolated singularity $z_0$, we need **Laurent series**:
$$f(z) = \sum_{n=-\infty}^\infty a_n (z-z_0)^n$$

The "principal part" $\sum_{n<0} a_n(z-z_0)^n$ captures the singularity.''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Radius of Convergence',
            content:
                r'''The power series $\sum a_n z^n$ converges in a disk $|z| < R$ where:
$$\frac{1}{R} = \limsup_{n \to \infty} |a_n|^{1/n}$$

Inside the disk: absolute convergence. Outside: diverges. On the circle: anything can happen!''',
          ),
          ContentBlock(
            type: BlockType.example,
            content:
                r'''$e^z = \sum_{n=0}^\infty \frac{z^n}{n!}$ converges everywhere ($R = \infty$).

$\frac{1}{1-z} = \sum_{n=0}^\infty z^n$ converges for $|z| < 1$.

$\log(1+z) = \sum_{n=1}^\infty \frac{(-1)^{n+1} z^n}{n}$ converges for $|z| < 1$.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'taylor_series',
            content:
                r'''Watch Taylor polynomials converge to holomorphic functions.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'laurent_series',
            content:
                r'''See Laurent series near singularities — negative powers capture poles!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'radius_convergence',
            content:
                r'''Visualize the radius of convergence as the distance to the nearest singularity.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'analytic_continuation',
            content:
                r'''Extend functions beyond their original domain using analytic continuation.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Power series are why complex analysis is "more rigid" than real analysis: knowing $f$ on any small region determines $f$ everywhere (by continuation)!''',
          ),
        ],
      ),
    ],
  ),

  // Chapter 7: Calculus
  NapkinChapter(
    id: 'ch7',
    title: 'Multivariable Calculus',
    subtitle: 'Derivatives and integrals in R^n',
    icon: '∫',
    sections: [
      NapkinSection(
        id: 'ch7_s1',
        title: '7.1 Partial Derivatives',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''In higher dimensions, we differentiate one variable at a time while holding others constant. This is the key to understanding functions of several variables.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Partial Derivative',
            content:
                r'''The **partial derivative** of $f: \mathbb{R}^n \to \mathbb{R}$ with respect to $x_i$ is:
$$\frac{\partial f}{\partial x_i} = \lim_{h \to 0} \frac{f(x+he_i) - f(x)}{h}$$

Hold all other variables constant, differentiate with respect to $x_i$.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Gradient',
            content: r'''The **gradient** collects all partial derivatives:
$$\nabla f = \left(\frac{\partial f}{\partial x_1}, \ldots, \frac{\partial f}{\partial x_n}\right)$$

$\nabla f$ points in the direction of steepest increase!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'partial_derivative',
            content:
                r'''Visualize partial derivatives as slopes of cross-sections.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'gradient_field',
            content:
                r'''See gradient vector fields. Every arrow points "uphill."''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'directional_derivative',
            content:
                r'''The directional derivative: rate of change in any direction. $D_v f = \nabla f \cdot v$''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'level_curves',
            content:
                r'''Level curves/surfaces: where $f = c$. Gradient is always perpendicular to level curves!''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''The gradient is the key to optimization: set $\nabla f = 0$ to find critical points.''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch7_s2',
        title: '7.2 Multiple Integrals',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Double and triple integrals extend single-variable integration to compute volumes, masses, and more in higher dimensions.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Double Integral',
            content: r'''The **double integral** over region $R$:
$$\iint_R f(x, y)\,dA = \int_a^b \int_{g(x)}^{h(x)} f(x,y)\,dy\,dx$$

Integrates $f$ over a 2D region.''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Fubini\'s Theorem',
            content:
                r'''For continuous $f$, the order of integration can be switched:
$$\iint_R f\,dA = \int_a^b \int_{g(x)}^{h(x)} f\,dy\,dx = \int_c^d \int_{p(y)}^{q(y)} f\,dx\,dy$$''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'double_integral',
            content:
                r'''Visualize double integrals as volumes under surfaces.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'iterated_integral',
            content:
                r'''See Fubini's theorem: integrate in different orders, same answer!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'polar_integral',
            content:
                r'''Change to polar coordinates: $dA = r\,dr\,d\theta$. Perfect for circular regions!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'jacobian_demo',
            content:
                r'''The Jacobian determinant: how coordinate changes affect area/volume.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Choosing the right coordinate system can turn an impossible integral into an easy one!''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch7_s3',
        title: '7.3 Vector Calculus',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Vector calculus studies vector fields and their derivatives: divergence measures "spreading," curl measures "rotation."''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Divergence and Curl',
            content:
                r'''**Divergence** (scalar): $\nabla \cdot \mathbf{F} = \frac{\partial F_1}{\partial x} + \frac{\partial F_2}{\partial y} + \frac{\partial F_3}{\partial z}$

**Curl** (vector): $\nabla \times \mathbf{F}$ measures rotation.''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Green\'s Theorem',
            content:
                r'''Relates line integral around boundary to double integral over region:
$$\oint_C \mathbf{F} \cdot d\mathbf{r} = \iint_D (\nabla \times \mathbf{F}) \cdot \mathbf{k}\,dA$$''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'divergence_field',
            content:
                r'''Visualize divergence: sources (positive) and sinks (negative).''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'curl_visualizer',
            content:
                r'''See curl as rotation. Drop a paddle wheel in the flow!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'line_integral',
            content:
                r'''Compute line integrals along curves. Work done by a force!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'greens_theorem',
            content:
                r'''Green's theorem in action: boundary determines interior!''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Vector calculus connects geometry, physics, and analysis in beautiful ways.''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch7_s4',
        title: '7.4 Stokes & Divergence',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''The crowning theorems of vector calculus: Stokes and Divergence generalize Green's theorem to 3D. They connect integrals over regions to integrals over their boundaries — a profound theme in mathematics.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Surface and Flux Integrals',
            content:
                r'''**Surface integral** of scalar field: $\iint_S f\,dS$ integrates $f$ over surface $S$.

**Flux integral** of vector field: $\iint_S \mathbf{F} \cdot d\mathbf{S} = \iint_S \mathbf{F} \cdot \mathbf{n}\,dS$

$\mathbf{n}$ = unit normal to surface. Flux measures how much field "flows through" the surface.''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Stokes\' Theorem',
            content:
                r'''$$\iint_S (\nabla \times \mathbf{F}) \cdot d\mathbf{S} = \oint_C \mathbf{F} \cdot d\mathbf{r}$$

The flux of curl through any surface $S$ equals the circulation around its boundary $C$.

Physical: work done around a loop = curl "through" any surface bounded by that loop.''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Divergence Theorem (Gauss)',
            content:
                r'''$$\iiint_V (\nabla \cdot \mathbf{F})\,dV = \iint_S \mathbf{F} \cdot d\mathbf{S}$$

Total divergence inside a volume = net flux out through the boundary.

Physical: sources/sinks inside region determine total outward flow.''',
          ),
          ContentBlock(
            type: BlockType.example,
            content: r'''For $\mathbf{F} = (x, y, z)$ (radial field):
- $\nabla \cdot \mathbf{F} = 3$ (constant divergence)
- For unit sphere: $\iiint_V 3\,dV = 3 \cdot \frac{4\pi}{3} = 4\pi$
- Direct flux calculation: $\iint_S \mathbf{F} \cdot \mathbf{n}\,dS = 4\pi$ ✓''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'stokes_theorem',
            content:
                r'''Stokes: circulation around boundary equals curl flux through surface.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'divergence_theorem',
            content:
                r'''Divergence theorem: what flows out equals what's generated inside.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'flux_integral',
            content:
                r'''Compute flux through surfaces. How much field "flows through"?''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'surface_integral',
            content:
                r'''Surface integrals: integrate over 2D surfaces in 3D space.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''These theorems unify into the generalized Stokes theorem: $\int_{\partial M} \omega = \int_M d\omega$ — the boundary of a boundary is zero explains why they work!''',
          ),
        ],
      ),
    ],
  ),

  // Chapter 8: Differential Equations
  NapkinChapter(
    id: 'ch8',
    title: 'Differential Equations',
    subtitle: 'Modeling change with derivatives',
    icon: '📈',
    sections: [
      NapkinSection(
        id: 'ch8_s1',
        title: '8.1 First-Order ODEs',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Differential equations model change: population growth, radioactive decay, motion. First-order means the highest derivative is $y'$.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Separable and Linear ODEs',
            content:
                r'''**Separable**: $\frac{dy}{dx} = f(x)g(y)$ — separate and integrate both sides.

**Linear**: $y' + p(x)y = q(x)$ — solved by integrating factor.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'slope_field',
            content:
                r'''Visualize the slope field: at each point, see the direction the solution flows.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'separable_ode',
            content: r'''Solve separable equations step by step.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'linear_ode',
            content: r'''Watch the integrating factor method in action.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'euler_method',
            content:
                r'''Euler's method: numerically approximate solutions step by step.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''ODEs appear everywhere: physics, biology, economics. Understanding them is essential for modeling the real world.''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch8_s2',
        title: '8.2 Second-Order Linear',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Second-order linear ODEs model oscillations, springs, circuits. The characteristic equation gives solutions.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Second-Order Linear ODE',
            content: r'''$y'' + py' + qy = r(x)$

For constant coefficients, solutions involve $e^{mx}$ where $m$ solves the characteristic equation $m^2 + pm + q = 0$.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'second_order_ode',
            content:
                r'''See solutions to second-order equations: exponential, sinusoidal, or mixed.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'characteristic_eq',
            content:
                r'''The characteristic equation determines solution behavior.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'oscillator',
            content: r'''Harmonic oscillator: springs, pendulums, circuits.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'damped_motion',
            content:
                r'''Add damping: underdamped, overdamped, critically damped.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content: r'''Newton's second law $F = ma$ is a second-order ODE!''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch8_s3',
        title: '8.3 Systems of ODEs',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Systems of ODEs model interacting quantities: predator-prey, coupled oscillators, reaction networks.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Linear System',
            content: r'''$\mathbf{x}' = A\mathbf{x}$ where $A$ is a matrix.

Solution: $\mathbf{x}(t) = e^{At}\mathbf{x}_0$

Eigenvalues determine stability!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'phase_portrait',
            content:
                r'''Phase portraits: see all solutions at once in the state space.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'stability_analysis',
            content:
                r'''Classify equilibria: stable, unstable, saddle, spiral.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'eigenvalue_behavior',
            content:
                r'''Eigenvalues predict behavior: negative = stable, positive = unstable, complex = spirals.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'coupled_system',
            content: r'''Coupled oscillators and predator-prey dynamics.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''The qualitative theory of ODEs lets us understand behavior without explicit solutions.''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch8_s4',
        title: '8.4 PDEs Introduction',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Partial differential equations model phenomena varying in space AND time: heat flow, waves, diffusion.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Classic PDEs',
            content: r'''**Heat equation**: $u_t = k u_{xx}$ (diffusion)

**Wave equation**: $u_{tt} = c^2 u_{xx}$ (vibrations)

**Laplace equation**: $\nabla^2 u = 0$ (steady state)''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'heat_equation',
            content:
                r'''Watch heat diffuse: hot spots spread, temperatures equalize.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'wave_equation',
            content:
                r'''Waves propagate and reflect. See standing waves form!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'laplace_equation',
            content:
                r'''Laplace: harmonic functions, steady-state temperature.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'fourier_series',
            content:
                r'''Fourier series: decompose functions into sines and cosines.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''PDEs require boundary conditions. The method of separation of variables transforms PDEs into ODEs.''',
          ),
        ],
      ),
    ],
  ),

  // Chapter 9: Number Theory
  NapkinChapter(
    id: 'ch9',
    title: 'Number Theory',
    subtitle: 'The queen of mathematics',
    icon: '🔢',
    sections: [
      NapkinSection(
        id: 'ch9_s1',
        title: '9.1 Divisibility & GCD',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Number theory studies the integers and their properties. Divisibility and GCD are fundamental.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Divisibility and GCD',
            content: r'''$a | b$ means $a$ divides $b$ (remainder zero).

**GCD**: largest $d$ with $d | a$ and $d | b$.

**Euclidean Algorithm**: $\gcd(a, b) = \gcd(b, a \mod b)$''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Bezout Identity',
            content: r'''$\gcd(a,b) = ax + by$ for some integers $x, y$.

We can find $x, y$ using the extended Euclidean algorithm.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'euclidean_algorithm',
            content:
                r'''Watch the Euclidean algorithm find the GCD step by step.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'gcd_visualizer',
            content:
                r'''Visualize GCD geometrically using the Euclidean algorithm.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'bezout_identity',
            content:
                r'''Find the Bezout coefficients: write GCD as a linear combination.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'lcm_gcd',
            content:
                r'''LCM and GCD: $\text{lcm}(a,b) \cdot \gcd(a,b) = ab$.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''The Euclidean algorithm is ancient (300 BC) but still powers modern cryptography!''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch9_s2',
        title: '9.2 Primes',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Primes are the "atoms" of the integers. Every number factors uniquely into primes.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Prime Number',
            content:
                r'''A **prime** $p > 1$ has no divisors other than 1 and $p$.

**Fundamental Theorem of Arithmetic**: Every $n > 1$ has unique prime factorization.''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Infinitely Many Primes',
            content: r'''There are infinitely many primes (Euclid's proof).

**Prime Number Theorem**: $\pi(x) \sim \frac{x}{\ln x}$ — primes thin out logarithmically.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'sieve_eratosthenes',
            content: r'''The Sieve of Eratosthenes: find all primes up to n.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'prime_factorization',
            content:
                r'''Factor numbers into primes. Every number has a unique factorization!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'prime_counting',
            content:
                r'''Count primes: $\pi(x)$ and the Prime Number Theorem.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'prime_gaps',
            content:
                r'''Explore gaps between consecutive primes. Twin primes, Goldbach...''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Prime distribution connects to the Riemann Hypothesis — one of math's greatest unsolved problems!''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch9_s3',
        title: '9.3 Modular Arithmetic',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Modular arithmetic is "clock arithmetic." It's the foundation of modern cryptography.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Congruence',
            content: r'''$a \equiv b \pmod{n}$ means $n | (a - b)$.

We work in $\mathbb{Z}/n\mathbb{Z}$: integers mod $n$.''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Fermat and Euler',
            content:
                r'''**Fermat's Little Theorem**: $a^{p-1} \equiv 1 \pmod{p}$ for prime $p$.

**Euler's Theorem**: $a^{\phi(n)} \equiv 1 \pmod{n}$ when $\gcd(a, n) = 1$.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'mod_arithmetic',
            content:
                r'''Arithmetic on a circle: addition and multiplication mod n.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'fermat_little',
            content:
                r'''Verify Fermat's Little Theorem with different primes.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'euler_phi',
            content:
                r'''Euler's totient function: count numbers coprime to n.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'chinese_remainder',
            content:
                r'''Chinese Remainder Theorem: solve systems of congruences.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''RSA encryption uses modular exponentiation with large primes!''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch9_s4',
        title: '9.4 Quadratic Residues',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''When is $a$ a perfect square mod $p$? Quadratic reciprocity — Gauss's favorite theorem — answers this.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Quadratic Residue',
            content:
                r'''$a$ is a **quadratic residue** mod $p$ if $x^2 \equiv a \pmod{p}$ has a solution.

**Legendre Symbol**: $\left(\frac{a}{p}\right) = 1$ (residue), $-1$ (non-residue), or $0$ ($p|a$).''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Quadratic Reciprocity',
            content: r'''For odd primes $p, q$:
$$\left(\frac{p}{q}\right)\left(\frac{q}{p}\right) = (-1)^{\frac{p-1}{2}\frac{q-1}{2}}$$

Gauss's "Golden Theorem" — he gave 6 proofs!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'quadratic_residue',
            content:
                r'''Find quadratic residues mod p. Half are residues, half aren't!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'legendre_symbol',
            content: r'''Compute Legendre symbols using Euler's criterion.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'reciprocity_law',
            content: r'''See quadratic reciprocity connect different primes.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'square_roots_mod',
            content: r'''Find square roots mod p when they exist.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Quadratic reciprocity generalizes to higher powers and number fields — class field theory!''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch9_s5',
        title: '9.5 Continued Fractions',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Continued fractions provide the "best" rational approximations to real numbers. They reveal deep properties of $\sqrt{2}$, $e$, and $\pi$.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Continued Fraction',
            content: r'''A simple **continued fraction** is an expression:
$$x = a_0 + \frac{1}{a_1 + \frac{1}{a_2 + \dots}} = [a_0; a_1, a_2, \dots]$$

where $a_0 \in \mathbb{Z}$ and $a_i \in \mathbb{Z}^+$ for $i \ge 1$.''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Best Approximations',
            content:
                r'''The convergents $p_n/q_n = [a_0; a_1, \dots, a_n]$ are the best rational approximations to $x$:
If $|x - p/q| < |x - p_n/q_n|$ with $q \le q_n$, then $p/q = p_n/q_n$.''',
          ),
          ContentBlock(
            type: BlockType.example,
            content: r'''$\sqrt{2} = [1; 2, 2, 2, \dots]$
$e = [2; 1, 2, 1, 1, 4, 1, 1, 6, \dots]$
$\pi = [3; 7, 15, 1, 292, \dots]$

The "golden ratio" $\phi = [1; 1, 1, \dots]$ is the slowest converging!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'continued_fraction',
            content:
                r'''Compute continued fractions for any number. Watch the rectangles stack up!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'rational_approximation',
            content:
                r'''See the convergents approach the target number on the number line.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'pells_equation',
            content:
                r'''Solve Pell's equation $x^2 - ny^2 = 1$ using continued fractions.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Continued fractions solve the problem of finding good gear ratios, calendar systems (leap years), and solving $x^2 - ny^2 = 1$.''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch9_s6',
        title: '9.6 Diophantine Equations',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Diophantine equations require integer solutions. They range from simple linear ones to the legendary Fermat's Last Theorem.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Linear Diophantine',
            content:
                r'''$ax + by = c$ has integer solutions iff $\gcd(a,b) \mid c$.
All solutions are given by:
$x = x_0 + k\frac{b}{d}, \quad y = y_0 - k\frac{a}{d}$''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Pythagorean Triples',
            content: r'''Solutions to $a^2 + b^2 = c^2$:
$a = k(m^2 - n^2), \quad b = k(2mn), \quad c = k(m^2 + n^2)$''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: "Fermat's Last Theorem",
            content:
                r'''$x^n + y^n = z^n$ has no positive integer solutions for $n \ge 3$.
Proved by Andrew Wiles in 1994 using modular forms and elliptic curves.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'linear_diophantine',
            content: r'''Find all integer points on the line ax + by = c.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'pythagorean_triples',
            content:
                r'''Generate Pythagorean triples. See the pattern of integer right triangles.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'elliptic_curve_points',
            content:
                r'''Find rational points on elliptic curves $y^2 = x^3 + ax + b$.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Hilbert's 10th Problem asked for an algorithm to solve any Diophantine equation. The answer is NO — such an algorithm is impossible!''',
          ),
        ],
      ),
    ],
  ),

  // Chapter 10: Algebraic Topology
  NapkinChapter(
    id: 'ch10',
    title: 'Algebraic Topology',
    subtitle: 'Holes and invariants',
    icon: '🕳️',
    sections: [
      NapkinSection(
        id: 'ch10_s1',
        title: '10.1 Homotopy',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Homotopy asks: when can one map be continuously deformed into another? This captures the "flexible" notion of equivalence in topology.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Homotopy',
            content:
                r'''Maps $f, g: X \to Y$ are **homotopic** ($f \simeq g$) if there's a continuous deformation $H: X \times [0,1] \to Y$ with $H_0 = f$ and $H_1 = g$.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Homotopy Equivalence',
            content:
                r'''Spaces $X$ and $Y$ are **homotopy equivalent** if there exist maps $f: X \to Y$ and $g: Y \to X$ with $gf \simeq \text{id}_X$ and $fg \simeq \text{id}_Y$.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'homotopy_demo',
            content:
                r'''Watch maps deform into each other. Homotopy is the key equivalence!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'deformation_retract',
            content:
                r'''A space retracts to a subspace: $\mathbb{R}^n \setminus \{0\}$ retracts to $S^{n-1}$.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'contractible_space',
            content:
                r'''Contractible = homotopy equivalent to a point. $\mathbb{R}^n$ is contractible!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'homotopy_equivalence',
            content:
                r'''See when spaces are homotopy equivalent but not homeomorphic.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Algebraic invariants like $\pi_1$ and homology only depend on homotopy type!''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch10_s2',
        title: '10.2 Simplicial Complexes',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Simplicial complexes let us build spaces from simple pieces and compute their properties combinatorially.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Simplicial Complex',
            content:
                r'''Build from **simplices**: vertices (0-simplex), edges (1-simplex), triangles (2-simplex), tetrahedra (3-simplex), ...

A **simplicial complex** is simplices glued along faces.''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Euler Characteristic',
            content: r'''$\chi = V - E + F$ for surfaces.

$\chi(\text{sphere}) = 2$, $\chi(\text{torus}) = 0$, $\chi(\text{projective plane}) = 1$.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'simplicial_complex',
            content:
                r'''Build simplicial complexes: vertices, edges, faces, and higher.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'euler_characteristic',
            content: r'''Compute Euler characteristic for various complexes.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'triangulation',
            content:
                r'''Triangulate surfaces: same Euler characteristic regardless of triangulation!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'simplicial_map',
            content:
                r'''Maps between complexes: simplicial maps preserve structure.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Simplicial complexes make topology computational — this powers topological data analysis!''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch10_s3',
        title: '10.3 Homology',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Homology groups count "holes" of each dimension. They're computable invariants that distinguish spaces.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Homology Groups',
            content: r'''$H_n(X)$ detects $n$-dimensional holes:

$H_0$ = connected components
$H_1$ = 1D holes (loops that don't bound)
$H_2$ = 2D holes (voids)

**Betti numbers**: $b_n = \text{rank}(H_n)$.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'homology_groups',
            content: r'''Compute homology groups for various spaces.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'betti_numbers',
            content:
                r'''Betti numbers count independent holes in each dimension.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'boundary_operator',
            content:
                r'''The boundary operator: $\partial_n: C_n \to C_{n-1}$.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'chain_complex',
            content:
                r'''Chain complexes: $\partial^2 = 0$ is the key property.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Homology is computable! Algorithms can determine if spaces have the same homology.''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch10_s4',
        title: '10.4 Covering Spaces',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Covering spaces "unwrap" a space. The universal cover has trivial fundamental group!''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Covering Space',
            content:
                r'''A **covering space** $p: \tilde{X} \to X$ is a local homeomorphism where each point has evenly covered neighborhoods.

**Universal cover**: the simply connected covering space.''',
          ),
          ContentBlock(
            type: BlockType.example,
            content:
                r'''$\mathbb{R} \to S^1$ via $t \mapsto e^{2\pi it}$ is the universal cover of the circle.

The helix covers the circle infinitely!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'covering_space',
            content: r'''See covering spaces: multiple sheets over the base.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'universal_cover',
            content: r'''The universal cover: unwrap all loops.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'deck_transformation',
            content:
                r'''Deck transformations act on fibers — they form a group!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'lifting_paths',
            content: r'''Lift paths from base to covering space.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''$\pi_1(X) \cong \text{Deck}(\tilde{X}/X)$ for the universal cover — the fundamental group IS the deck group!''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch10_s5',
        title: '10.5 Higher Homotopy',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Fundamental groups only measure 1D holes. For higher-dimensional holes (like inside a sphere), we need higher homotopy groups.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Higher Homotopy Groups',
            content:
                r'''The **n-th homotopy group** $\pi_n(X, x_0)$ consists of homotopy classes of maps $f: (S^n, s_0) \to (X, x_0)$.
                
For $n \ge 2$, $\pi_n(X)$ is always abelian!''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Long Exact Sequence',
            content:
                r'''For a fibration $F \to E \to B$, we have a long exact sequence:
$$\dots \to \pi_n(F) \to \pi_n(E) \to \pi_n(B) \to \pi_{n-1}(F) \to \dots$$

This allows us to compute homotopy groups of spheres!''',
          ),
          ContentBlock(
            type: BlockType.example,
            content: r'''$\pi_k(S^n) = 0$ for $k < n$.
$\pi_n(S^n) \cong \mathbb{Z}$ (degree).
$\pi_3(S^2) \cong \mathbb{Z}$ (Hopf fibration).

Computing $\pi_k(S^n)$ for $k > n$ is a major open problem!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'higher_homotopy',
            content:
                r'''Visualize maps from spheres to spaces. See why $\pi_2$ requires a 2D surface to detect holes.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'hopf_fibration',
            content:
                r'''The Hopf fibration $S^1 \to S^3 \to S^2$. See how circles fill up the 3-sphere!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'exact_sequence',
            content:
                r'''Visualize the long exact sequence of homotopy groups.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'sphere_maps',
            content:
                r'''Map spheres to spheres. Degree theory in higher dimensions.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Higher homotopy groups are notoriously hard to compute, unlike homology groups. But they capture finer structure!''',
          ),
        ],
      ),
    ],
  ),

  // Chapter 11: Category Theory
  NapkinChapter(
    id: 'ch11',
    title: 'Category Theory',
    subtitle: 'Abstract nonsense that works',
    icon: '🔀',
    sections: [
      NapkinSection(
        id: 'ch11_s1',
        title: '11.1 Categories',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Category theory abstracts the common structure of mathematical objects and their relationships. It's the "mathematics of mathematics."''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Category',
            content: r'''A **category** $\mathcal{C}$ consists of:
- **Objects**: $\text{Ob}(\mathcal{C})$
- **Morphisms**: $\text{Hom}(A, B)$ for each pair of objects
- **Composition**: $g \circ f$ for composable morphisms
- **Identities**: $\text{id}_A$ for each object

Satisfying associativity and identity laws.''',
          ),
          ContentBlock(
            type: BlockType.example,
            content: r'''**Set** = sets and functions
**Grp** = groups and homomorphisms
**Top** = topological spaces and continuous maps
**Vect**$_k$ = vector spaces and linear maps''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'category_diagram',
            content:
                r'''**Category Diagram**: Explore the basic structure of a category.

• **Nodes** represent objects (A, B, C, D)
• **Arrows** represent morphisms between objects
• **Loops** show identity morphisms (id_A for each object)

Tap "Animate" to see morphism composition in action. Notice how every object has an identity arrow, and arrows compose associatively: (h ∘ g) ∘ f = h ∘ (g ∘ f).''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'composition',
            content: r'''**Composition**: Watch how morphisms compose.

• If f: A → B and g: B → C exist, then g ∘ f: A → C exists
• Composition is associative: parentheses don't matter
• The animation traces the path through multiple morphisms

This is the key operation in categories — you can "chain" morphisms together whenever the target of one equals the source of the next.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'commutative_diagram',
            content:
                r'''**Commutative Diagram**: See when different paths give the same result.

• A diagram "commutes" when all paths with the same start and end give equal morphisms
• Example: going right-then-down equals going down-then-right
• This is how we express equations between morphisms

Commutative diagrams are the central language of category theory — theorems are often stated as "this diagram commutes."''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'universal_property',
            content:
                r'''**Universal Property**: Objects defined by their relationships.

• Instead of describing what an object IS, describe what it DOES
• A product A × B is universal for projecting to A and B
• A coproduct A + B is universal for injecting from A and B

Universal properties are unique up to isomorphism — this is why products in Set, Grp, and Top all "feel" the same.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Categories capture common patterns: products, coproducts, limits all have universal properties.''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch11_s2',
        title: '11.2 Functors',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Functors are structure-preserving maps between categories. They're the "homomorphisms" of categories.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Functor',
            content: r'''A **functor** $F: \mathcal{C} \to \mathcal{D}$ assigns:
- To each object $A$ an object $F(A)$
- To each morphism $f: A \to B$ a morphism $F(f): F(A) \to F(B)$

Preserving: $F(\text{id}_A) = \text{id}_{F(A)}$ and $F(g \circ f) = F(g) \circ F(f)$.''',
          ),
          ContentBlock(
            type: BlockType.example,
            content:
                r'''**Forgetful functors**: $U: \textbf{Grp} \to \textbf{Set}$ forgets group structure.

**Free functors**: $F: \textbf{Set} \to \textbf{Grp}$ creates free groups.

**Contravariant**: $\text{Hom}(-, X)$ reverses arrows.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'functor_demo',
            content: r'''See functors map categories to categories.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'forgetful_functor',
            content: r'''Forgetful functors: lose structure, keep set.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'free_functor',
            content: r'''Free functors: add structure freely.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'contravariant_functor',
            content: r'''Contravariant functors: reverse the arrows.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Functors reveal what's "natural" — constructions that work uniformly across all objects.''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch11_s3',
        title: '11.3 Natural Transformations',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Natural transformations are morphisms between functors. They capture when constructions are "natural" in a precise sense.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Natural Transformation',
            content:
                r'''A **natural transformation** $\eta: F \Rightarrow G$ between functors $F, G: \mathcal{C} \to \mathcal{D}$ assigns:

To each object $A$ a morphism $\eta_A: F(A) \to G(A)$

Such that for every $f: A \to B$:
$$G(f) \circ \eta_A = \eta_B \circ F(f)$$

The naturality square commutes!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'natural_transformation',
            content: r'''Watch naturality squares commute.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'functor_category',
            content: r'''Functor categories: categories of functors!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'naturality_square',
            content:
                r'''Naturality squares: the defining commutative diagram.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'yoneda_lemma',
            content: r'''Yoneda: objects determined by their relationships.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''"Natural" in math often means "natural transformation." Eilenberg & Mac Lane invented categories just to define this!''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch11_s4',
        title: '11.4 Adjunctions',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Adjunctions are the most important concept in category theory. They capture optimal solutions to universal problems.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Adjunction',
            content:
                r'''Functors $F: \mathcal{C} \to \mathcal{D}$ and $G: \mathcal{D} \to \mathcal{C}$ form an **adjunction** $F \dashv G$ if:

$$\text{Hom}_\mathcal{D}(F(A), B) \cong \text{Hom}_\mathcal{C}(A, G(B))$$

naturally in $A$ and $B$. $F$ is **left adjoint**, $G$ is **right adjoint**.''',
          ),
          ContentBlock(
            type: BlockType.example,
            content:
                r'''**Free ⊣ Forgetful**: Free groups are left adjoint to forgetful.

**Product ⊣ Diagonal**: $(- \times -)$ ⊣ $\Delta$.

**∃ ⊣ Pullback ⊣ ∀**: Quantifiers are adjoints!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'adjunction_demo',
            content: r'''See the bijection of hom-sets in action.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'unit_counit',
            content: r'''Unit and counit: the soul of an adjunction.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'free_forgetful_adj',
            content: r'''Free ⊣ Forgetful: the fundamental example.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'kan_extension',
            content:
                r'''"All concepts are Kan extensions" — adjoints are special cases.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Adjoints are everywhere: limits, colimits, Galois connections, quantifiers. "All concepts are Kan extensions."''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch11_s5',
        title: '11.5 Limits & Colimits',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Limits and colimits generalize products, intersections, kernels, and glue. They are the universal ways to construct objects.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Limit',
            content:
                r'''The **limit** of a diagram $F: J \to \mathcal{C}$ is a universal cone $(L, \lambda)$ to $F$.
                
For any other cone $(N, \psi)$, there exists a unique $u: N \to L$ such that $\lambda \circ u = \psi$.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Colimit',
            content:
                r'''The **colimit** is the dual: a universal cocone $(C, \kappa)$ from $F$.
                
For any other cocone $(M, \phi)$, there exists a unique $u: C \to M$ such that $u \circ \kappa = \phi$.''',
          ),
          ContentBlock(
            type: BlockType.example,
            content:
                r'''**Limits**: Products, pullbacks, equalizers, kernels, terminal objects.

**Colimits**: Coproducts (disjoint union), pushouts, coequalizers, cokernels, initial objects.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'limit_colimit',
            content:
                r'''Visualize limits and colimits as universal cones. See the unique factorization!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'product_coproduct',
            content: r'''See products (×) vs coproducts (+).''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'pullback_pushout',
            content:
                r'''Pullbacks (intersections) vs Pushouts (gluing). The basic building blocks of geometry!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'equalizer_coequalizer',
            content: r'''Equalizers (solutions) vs Coequalizers (quotients).''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''A category is "complete" if it has all small limits. Set, Grp, Top, Vec are all complete and cocomplete!''',
          ),
        ],
      ),
    ],
  ),

  // Chapter 12: Set Theory
  NapkinChapter(
    id: 'ch12',
    title: 'Set Theory',
    subtitle: 'Foundations of mathematics',
    icon: '∅',
    sections: [
      NapkinSection(
        id: 'ch12_s1',
        title: '12.1 ZFC Axioms',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Set theory provides the foundation for almost all of mathematics. ZFC (Zermelo-Fraenkel with Choice) is the standard axiom system.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'ZFC Axioms',
            content: r'''**Key axioms**:
- **Extensionality**: Sets with same elements are equal
- **Pairing**: $\{a, b\}$ exists
- **Union**: $\bigcup A$ exists
- **Power Set**: $\mathcal{P}(A)$ exists
- **Infinity**: $\omega$ exists
- **Replacement**: Images of sets are sets
- **Foundation**: No infinite $\in$-chains
- **Choice**: Products of nonempty sets are nonempty''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'zfc_axioms',
            content: r'''See the ZFC axioms and what they allow.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'set_operations',
            content: r'''Union, intersection, power set in action.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'russells_paradox',
            content:
                r'''Russell's paradox: the set of all sets that don't contain themselves.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'set_builder',
            content: r'''Build sets from axioms step by step.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Russell's paradox showed naive set theory is inconsistent. ZFC avoids this carefully.''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch12_s2',
        title: '12.2 Ordinals',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Ordinals extend the natural numbers to the transfinite. They represent well-ordered sets up to isomorphism.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Ordinal',
            content:
                r'''An **ordinal** is a transitive set well-ordered by $\in$.

$0 = \emptyset$, $1 = \{0\}$, $2 = \{0, 1\}$, ...

$\omega = \{0, 1, 2, ...\}$ (first infinite ordinal)

$\omega + 1 = \omega \cup \{\omega\}$, $\omega \cdot 2$, $\omega^2$, $\omega^\omega$, $\epsilon_0$, ...''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'ordinal_arithmetic',
            content: r'''Ordinal addition, multiplication, exponentiation.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'transfinite_induction',
            content: r'''Transfinite induction: prove for all ordinals.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'ordinal_successor',
            content: r'''Successor ordinals: α → α + 1.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'limit_ordinal',
            content: r'''Limit ordinals: ω, ω·2, ω² with no predecessor.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Ordinals are the "canonical" representatives of well-orderings. Every well-ordered set is isomorphic to a unique ordinal.''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch12_s3',
        title: '12.3 Cardinals',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Cardinals measure "size" of sets. Two sets have the same cardinality if there's a bijection between them.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Cardinal Numbers',
            content: r'''$|A| = |B|$ iff there exists a bijection $A \to B$.

**Finite**: $0, 1, 2, ...$
**Countable**: $\aleph_0 = |\mathbb{N}|$  
**Continuum**: $\mathfrak{c} = 2^{\aleph_0} = |\mathbb{R}|$

**Cantor**: $|A| < |\mathcal{P}(A)|$ always!''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Cantor\'s Theorem',
            content: r'''For any set $A$: $|A| < |\mathcal{P}(A)|$

There is no surjection $A \to \mathcal{P}(A)$.

Proof: Diagonalization! Consider $B = \{a \in A : a \notin f(a)\}$.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'cardinality',
            content: r'''Compare sizes of infinite sets.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'cantor_diagonal',
            content: r'''Cantor's diagonal argument in action.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'countable_uncountable',
            content: r'''ℕ is countable, ℝ is uncountable.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'power_set_size',
            content: r'''|P(A)| > |A| always: Cantor's theorem.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''The Continuum Hypothesis ($\mathfrak{c} = \aleph_1$) is independent of ZFC — it can't be proved or disproved!''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch12_s4',
        title: '12.4 Axiom of Choice',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''The Axiom of Choice is powerful and controversial. It implies many useful results and some counterintuitive ones.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Axiom of Choice',
            content:
                r'''**AC**: Every family of nonempty sets has a choice function.

Equivalently:
- Every set can be well-ordered
- Zorn's Lemma holds
- Every vector space has a basis
- Every surjection has a right inverse''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'zorns_lemma',
            content: r'''Zorn's lemma: maximal elements exist.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'well_ordering',
            content: r'''Every set can be well-ordered (with AC).''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'choice_function',
            content: r'''Choice functions: pick one from each set.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'banach_tarski',
            content: r'''Banach-Tarski: duplicate a ball!''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''AC gives Banach-Tarski paradox: decompose a ball into pieces, reassemble into two identical balls!''',
          ),
        ],
      ),
    ],
  ),

  // Chapter 13: Measure Theory
  NapkinChapter(
    id: 'ch13',
    title: 'Measure Theory',
    subtitle: 'Generalizing length and area',
    icon: '📐',
    sections: [
      NapkinSection(
        id: 'ch13_s1',
        title: '13.1 σ-Algebras & Measures',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Measure theory extends "length" and "area" to general sets. The Lebesgue measure fixes the issues with Riemann integration.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'σ-Algebra',
            content:
                r'''A **σ-algebra** on $X$ is a collection $\mathcal{F} \subseteq \mathcal{P}(X)$ such that:
1. $X \in \mathcal{F}$
2. $A \in \mathcal{F} \Rightarrow A^c \in \mathcal{F}$
3. $A_1, A_2, ... \in \mathcal{F} \Rightarrow \bigcup_{n=1}^\infty A_n \in \mathcal{F}$

Closed under complements and countable unions.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Measure',
            content:
                r'''A **measure** $\mu: \mathcal{F} \to [0, \infty]$ satisfies:
1. $\mu(\emptyset) = 0$
2. **Countable additivity**: $\mu\left(\bigcup_{n=1}^\infty A_n\right) = \sum_{n=1}^\infty \mu(A_n)$ for disjoint $A_n$''',
          ),
          ContentBlock.visualizer(
            id: 'sigma_algebra',
            title: 'σ-Algebra Explorer',
            explanation: r'''σ-algebras: closed under countable operations.''',
          ),
          ContentBlock.visualizer(
            id: 'measure_demo',
            title: 'Measure Definition',
            explanation: r'''Measures: assign "size" to sets.''',
          ),
          ContentBlock.visualizer(
            id: 'borel_sets',
            title: 'Borel Hierarchy',
            explanation: r'''Borel σ-algebra: generated by open sets.''',
          ),
          ContentBlock.visualizer(
            id: 'lebesgue_measure',
            title: 'Lebesgue Measure',
            explanation:
                r'''Lebesgue measure: extending length to strange sets.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''The Borel σ-algebra is generated by open sets. Lebesgue measure extends length to all Borel sets (and more).''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch13_s2',
        title: '13.2 Lebesgue Integral',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''The Lebesgue integral partitions the range instead of the domain. It handles many more functions than Riemann.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Lebesgue Integral',
            content: r'''For simple function $s = \sum a_i \chi_{A_i}$:
$$\int s \, d\mu = \sum a_i \mu(A_i)$$

For general $f \geq 0$:
$$\int f \, d\mu = \sup\left\{\int s \, d\mu : 0 \leq s \leq f, s \text{ simple}\right\}$$''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Convergence Theorems',
            content:
                r'''**Monotone Convergence**: $f_n \nearrow f \Rightarrow \int f_n \to \int f$

**Dominated Convergence**: $|f_n| \leq g$ integrable, $f_n \to f$ pointwise $\Rightarrow \int f_n \to \int f$

**Fatou's Lemma**: $\int \liminf f_n \leq \liminf \int f_n$''',
          ),
          ContentBlock.visualizer(
            id: 'lebesgue_integral',
            title: 'Integration Comparison',
            explanation: r'''Compare Riemann vs Lebesgue integration.''',
          ),
          ContentBlock.visualizer(
            id: 'convergence_theorems',
            title: 'Convergence Visualization',
            explanation: r'''See the convergence theorems in action.''',
          ),
          ContentBlock.visualizer(
            id: 'simple_functions',
            title: 'Simple Functions',
            explanation:
                r'''Simple functions: building blocks of integration.''',
          ),
          ContentBlock.visualizer(
            id: 'lp_spaces',
            title: 'Lᵖ Spaces',
            explanation: r'''L^p spaces: complete normed function spaces.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Lebesgue integrable functions form a complete space: $L^p$ spaces are Banach spaces.''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch13_s3',
        title: '13.3 Probability Spaces',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Probability is measure theory with total measure 1. This rigorous foundation resolves paradoxes and enables advanced techniques.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Probability Space',
            content:
                r'''A **probability space** $(\Omega, \mathcal{F}, P)$ consists of:
- Sample space $\Omega$
- σ-algebra $\mathcal{F}$ of events
- Probability measure $P$ with $P(\Omega) = 1$

A **random variable** is a measurable function $X: \Omega \to \mathbb{R}$.''',
          ),
          ContentBlock.visualizer(
            id: 'probability_space',
            title: 'Event Space',
            explanation: r'''Probability spaces: the rigorous foundation.''',
          ),
          ContentBlock.visualizer(
            id: 'random_variable_measure',
            title: 'Random Variables',
            explanation: r'''Random variables as measurable functions.''',
          ),
          ContentBlock.visualizer(
            id: 'expectation_integral',
            title: 'Expectation E[X]',
            explanation: r'''E[X] as Lebesgue integral.''',
          ),
          ContentBlock.visualizer(
            id: 'conditional_expectation',
            title: 'Conditional Expectation',
            explanation: r'''Conditional expectation: projections in L².''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Kolmogorov's axioms (1933) put probability on rigorous footing using measure theory.''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch13_s4',
        title: '13.4 Product Measures',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Product measures let us integrate over product spaces. Fubini's theorem justifies computing iterated integrals.''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Fubini\'s Theorem',
            content:
                r'''For $\sigma$-finite measures $\mu, \nu$ and integrable $f$:
$$\int_{X \times Y} f \, d(\mu \times \nu) = \int_X \left(\int_Y f(x,y) \, d\nu(y)\right) d\mu(x)$$

Order of integration can be swapped!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'product_measure',
            content: r'''Product measures on X × Y.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'fubini_theorem',
            content: r'''Fubini: swap order of integration.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'tonelli_theorem',
            content: r'''Tonelli: Fubini for nonnegative functions.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'product_sigma_algebra',
            content: r'''σ(A×B): product σ-algebra construction.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Without Fubini, we'd have to verify integrability in both orders separately!''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch13_s5',
        title: '13.5 Lₚ Spaces',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''The $L^p$ spaces are the natural home for analysis. They combine vector space structure with topological completeness.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Lₚ Space',
            content:
                r'''For $1 \leq p < \infty$, $L^p(\mu)$ is the space of measurable functions with:
$$\|f\|_p = \left(\int |f|^p \, d\mu\right)^{1/p} < \infty$$
                
$L^\infty(\mu)$: essentially bounded functions.''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Riesz-Fischer Theorem',
            content:
                r'''$L^p$ spaces are complete normed vector spaces (Banach spaces).
            
For $p=2$, $L^2$ is a Hilbert space with inner product $\langle f, g \rangle = \int f \bar{g}$.''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Key Inequalities',
            content:
                r'''**Hölder**: $\|fg\|_1 \leq \|f\|_p \|g\|_q$ where $1/p + 1/q = 1$.
            
**Minkowski**: $\|f+g\|_p \leq \|f\|_p + \|g\|_p$ (Triangle inequality).''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'lp_unit_balls',
            content:
                r'''Visualize the unit balls in different L^p norms. See how geometry changes with p.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'holder_inequality',
            content:
                r'''Test Hölder's inequality interactively with different functions and p values.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'completeness_demo',
            content:
                r'''Visualizing completeness: Cauchy sequences of functions converge TO a function in the space.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'hilbert_space_viz',
            content:
                r'''L² is special: visualize orthogonality and projection in function space.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''$L^2$ is the only Hilbert space among $L^p$ spaces. Quantum mechanics lives in $L^2$!''',
          ),
        ],
      ),
    ],
  ),

  // Chapter 14: Representation Theory
  NapkinChapter(
    id: 'ch14',
    title: 'Representation Theory',
    subtitle: 'Groups acting on vector spaces',
    icon: '🎭',
    sections: [
      NapkinSection(
        id: 'ch14_s1',
        title: '14.1 Representations',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Representation theory studies groups via their actions on vector spaces. It converts abstract algebra into linear algebra.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Representation',
            content:
                r'''A **representation** of group $G$ is a homomorphism $\rho: G \to GL(V)$.

Equivalently, a $G$-action on vector space $V$ by linear maps.

**Dimension** = $\dim V$. **Faithful** = $\rho$ is injective.''',
          ),
          ContentBlock(
            type: BlockType.example,
            content: r'''**Trivial rep**: $\rho(g) = I$ for all $g$.

**Regular rep**: $G$ acts on $\mathbb{C}[G]$ by left multiplication.

**Permutation rep**: $S_n$ acts on $\mathbb{C}^n$ by permuting coordinates.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'representation_demo',
            content: r'''See groups act on vector spaces.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'matrix_representation',
            content: r'''Represent group elements as matrices.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'regular_representation',
            content: r'''Regular representation: G acts on itself.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'permutation_rep',
            content: r'''Permutation representation: action on coordinates.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Every finite group embeds in some $GL_n(\mathbb{C})$ — Cayley's theorem for representations.''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch14_s2',
        title: '14.2 Irreducibility',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Irreducible representations are the "atoms" — every representation decomposes into irreducibles.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Irreducible Representation',
            content:
                r'''A representation $V$ is **irreducible** if it has no proper nonzero $G$-invariant subspaces.

**Maschke's Theorem**: Over $\mathbb{C}$, every finite group representation is completely reducible (direct sum of irreducibles).''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Schur\'s Lemma',
            content: r'''If $V, W$ are irreducible:
1. Any $G$-map $V \to W$ is zero or isomorphism
2. $\text{End}_G(V) = \mathbb{C}$ (over algebraically closed fields)

Irreducibles are "simple" in a precise sense.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'irreducible_rep',
            content: r'''Find irreducible subrepresentations.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'decomposition',
            content: r'''Decompose representations into irreducibles.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'maschke_theorem',
            content: r'''Maschke: complete reducibility over ℂ.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'schur_lemma',
            content: r'''Schur's lemma: morphisms between irreducibles.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''For finite groups: # irreducibles = # conjugacy classes.''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch14_s3',
        title: '14.3 Characters',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Characters encode representations as functions. They're class functions that determine representations up to isomorphism.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Character',
            content:
                r'''The **character** of representation $\rho: G \to GL(V)$ is:
$$\chi_V(g) = \text{tr}(\rho(g))$$

Characters are **class functions**: $\chi(hgh^{-1}) = \chi(g)$.

**Character table** has rows = irreducibles, columns = conjugacy classes.''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Orthogonality Relations',
            content:
                r'''$$\frac{1}{|G|}\sum_{g \in G} \chi_V(g)\overline{\chi_W(g)} = \begin{cases} 1 & V \cong W \\ 0 & \text{otherwise}\end{cases}$$

Characters of irreducibles form orthonormal basis of class functions.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'character_table',
            content: r'''Compute character tables.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'orthogonality',
            content: r'''See orthogonality of characters.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Characters determine representations: $\chi_V = \chi_W \Rightarrow V \cong W$.''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch14_s4',
        title: '14.4 Applications',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Representation theory has stunning applications: Burnside's theorem, Fourier analysis on groups, and physics.''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Burnside\'s Theorem',
            content:
                r'''If $|G| = p^a q^b$ for primes $p, q$, then $G$ is solvable.

Proved using representation theory — no purely group-theoretic proof known!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'burnside_theorem',
            content: r'''Burnside's theorem: primes control solvability.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'fourier_on_groups',
            content: r'''Fourier analysis as representation theory.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''In physics, particle types correspond to irreducible representations of symmetry groups.''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch14_s5',
        title: '14.5 Induced Representations',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''How do we build representations of large groups from smaller ones? Induction provides a systematic way to transfer representations from subgroups.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Induced Representation',
            content:
                r'''Given $H \leq G$ and a representation $V$ of $H$, the **induced representation** $\text{Ind}_H^G(V)$ is:
$$ \mathbb{C}[G] \otimes_{\mathbb{C}[H]} V $$

It has dimension $[G:H] \cdot \dim(V)$.''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Frobenius Reciprocity',
            content: r'''Induction is adjoint to restriction!
$$ \langle \text{Ind}_H^G(V), W \rangle_G = \langle V, \text{Res}_H^G(W) \rangle_H $$

This relates characters of $G$ to characters of $H$.''',
          ),
          ContentBlock(
            type: BlockType.example,
            content:
                r'''Inducing the trivial representation of $H$ gives the permutation representation on cosets $G/H$.
            
Representation theory of $S_n$ relies heavily on induction!''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'induced_rep',
            content:
                r'''Visualize how representations induce up from subgroups.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'frobenius_reciprocity',
            content:
                r'''See Frobenius reciprocity in action via character tables.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'mackey_formula',
            content:
                r'''Restrict an induced representation: the Mackey decomposition formula.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'artin_induction',
            content:
                r'''Artin's Theorem: characters are rational linear combinations of induced cyclic characters.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Induction is the primary way to construct representations of finite groups. It's also a left adjoint functor!''',
          ),
        ],
      ),
    ],
  ),

  // Chapter 15: Fourier Analysis
  NapkinChapter(
    id: 'ch15',
    title: 'Fourier Analysis',
    subtitle: 'Decomposing functions into waves',
    icon: '〰️',
    sections: [
      NapkinSection(
        id: 'ch15_s1',
        title: '15.1 Fourier Series',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Fourier series decompose periodic functions into sines and cosines. Any "reasonable" function is a sum of pure frequencies.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Fourier Series',
            content: r'''For $f: [-\pi, \pi] \to \mathbb{C}$:
$$f(x) = \sum_{n=-\infty}^{\infty} c_n e^{inx}$$

**Fourier coefficients**:
$$c_n = \frac{1}{2\pi}\int_{-\pi}^{\pi} f(x)e^{-inx}\,dx$$

$\{e^{inx}\}$ form an orthonormal basis of $L^2[-\pi, \pi]$.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'fourier_series_demo',
            content: r'''Watch functions decompose into harmonics.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'square_wave',
            content: r'''Fourier series of square wave: Gibbs phenomenon.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Parseval: $\|f\|^2 = \sum |c_n|^2$. Energy in time = energy in frequency.''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch15_s2',
        title: '15.2 Fourier Transform',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''The Fourier transform extends Fourier series to non-periodic functions. It decomposes signals into continuous frequencies.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Fourier Transform',
            content:
                r'''$$\hat{f}(\xi) = \int_{-\infty}^{\infty} f(x)e^{-2\pi i \xi x}\,dx$$

**Inverse**: $f(x) = \int_{-\infty}^{\infty} \hat{f}(\xi)e^{2\pi i \xi x}\,d\xi$

$f \leftrightarrow \hat{f}$ is a unitary map on $L^2(\mathbb{R})$.''',
          ),
          ContentBlock(
            type: BlockType.theorem,
            title: 'Key Properties',
            content:
                r'''**Convolution**: $\widehat{f * g} = \hat{f} \cdot \hat{g}$

**Differentiation**: $\widehat{f'} = 2\pi i \xi \hat{f}$

**Uncertainty**: $\Delta x \cdot \Delta \xi \geq \frac{1}{4\pi}$''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'fourier_transform',
            content: r'''Transform functions to frequency domain.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'convolution_theorem',
            content: r'''Convolution becomes multiplication.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Heisenberg uncertainty: can't localize in both time and frequency. This is fundamental, not a measurement issue!''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch15_s3',
        title: '15.3 Distributions',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Distributions generalize functions to include the Dirac delta and derivatives of non-differentiable functions.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Distribution',
            content:
                r'''A **distribution** is a linear functional on test functions $\mathcal{D}(\mathbb{R})$ (smooth, compact support).

**Dirac delta**: $\delta(f) = f(0)$

Not a function, but $\int \delta(x)f(x)\,dx = f(0)$ "symbolically."''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'dirac_delta',
            content: r'''The Dirac delta: a "function" at a point.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'distributional_derivative',
            content: r'''Differentiate any distribution.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Distributions solve PDEs that have no classical solutions. The derivative of |x| is sign(x), and its derivative is 2δ!''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch15_s4',
        title: '15.4 Applications',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Fourier analysis is everywhere: signal processing, PDEs, quantum mechanics, number theory.''',
          ),
          ContentBlock(
            type: BlockType.example,
            content:
                r'''**Signal processing**: Filter frequencies, compress audio/images.

**Heat equation**: $\hat{u}_t = -4\pi^2\xi^2\hat{u}$ becomes ODE!

**Quantum**: Position and momentum are Fourier duals.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'signal_processing',
            content: r'''Filter signals in frequency domain.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'pde_fourier',
            content: r'''Solve PDEs via Fourier transform.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''The FFT (Fast Fourier Transform) computes the DFT in $O(n \log n)$ — one of the most important algorithms ever.''',
          ),
        ],
      ),
    ],
  ),

  // Chapter 16: Algebraic Geometry
  NapkinChapter(
    id: 'ch16',
    title: 'Algebraic Geometry',
    subtitle: 'Geometry meets algebra',
    icon: '🌐',
    sections: [
      NapkinSection(
        id: 'ch16_s1',
        title: '16.1 Affine Varieties',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Algebraic geometry studies solution sets of polynomial equations. These "varieties" have both geometric and algebraic structure.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Affine Variety',
            content:
                r'''An **affine variety** $V(I) \subseteq k^n$ is the zero set of polynomials in ideal $I \subseteq k[x_1, ..., x_n]$.

$$V(I) = \{(a_1, ..., a_n) : f(a_1, ..., a_n) = 0 \text{ for all } f \in I\}$$

**Coordinate ring**: $k[V] = k[x_1, ..., x_n]/I(V)$''',
          ),
          ContentBlock(
            type: BlockType.example,
            content: r'''$V(y - x^2)$ = parabola
$V(x^2 + y^2 - 1)$ = circle  
$V(xy)$ = union of axes
$V(y^2 - x^3 - x^2)$ = nodal cubic''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'affine_variety',
            content: r'''Plot algebraic curves and surfaces.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'coordinate_ring',
            content: r'''Variety ↔ coordinate ring correspondence.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Hilbert's Nullstellensatz: $I(V(I)) = \sqrt{I}$. Geometry determines algebra!''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch16_s2',
        title: '16.2 Projective Space',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Projective space adds "points at infinity" where parallel lines meet. It's the natural home for algebraic geometry.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Projective Space',
            content:
                r'''$\mathbb{P}^n = (k^{n+1} \setminus \{0\}) / \sim$ where $(x_0, ..., x_n) \sim (\lambda x_0, ..., \lambda x_n)$.

Points written $[x_0 : ... : x_n]$ (homogeneous coordinates).

$\mathbb{P}^1 = k \cup \{\infty\}$ is the Riemann sphere.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'projective_space',
            content:
                r'''Visualize projective space and its points at infinity.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'homogenization',
            content: r'''Homogenize: affine curves → projective curves.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Bézout: Degree $d$ and degree $e$ curves meet in exactly $de$ points (counting multiplicity, in $\mathbb{P}^2$).''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch16_s3',
        title: '16.3 Schemes',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Schemes generalize varieties using ring theory. They capture "nilpotent" structure and work over any ring.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Scheme',
            content: r'''An **affine scheme** $\text{Spec}(R)$ has:
- Points = prime ideals of $R$
- Topology = Zariski topology
- Structure sheaf = localization data

General schemes are glued from affine schemes.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'spec_ring',
            content: r'''Spec(R): prime ideals as points.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'scheme_structure',
            content: r'''The structure sheaf on a scheme.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Schemes let us work over $\mathbb{Z}$: arithmetic geometry studies equations over integers!''',
          ),
        ],
      ),
      NapkinSection(
        id: 'ch16_s4',
        title: '16.4 Curves & Riemann Surfaces',
        blocks: [
          ContentBlock(
            type: BlockType.theory,
            content:
                r'''Algebraic curves over $\mathbb{C}$ are Riemann surfaces. Their study blends algebra, geometry, and analysis.''',
          ),
          ContentBlock(
            type: BlockType.definition,
            title: 'Genus',
            content:
                r'''The **genus** $g$ of a smooth projective curve is its "number of holes."

**Riemann-Roch**: $\ell(D) - \ell(K - D) = \deg D + 1 - g$

Links divisors to meromorphic functions.''',
          ),
          ContentBlock(
            type: BlockType.example,
            content: r'''$g = 0$: $\mathbb{P}^1$ (sphere)
$g = 1$: Elliptic curves (torus)
$g = 2$: Hyperelliptic curves (two-holed torus)''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'riemann_surface',
            content: r'''See curves as Riemann surfaces.''',
          ),
          ContentBlock(
            type: BlockType.visualizer,
            visualizerId: 'genus_computation',
            content: r'''Compute genus from curve equation.''',
          ),
          ContentBlock(
            type: BlockType.note,
            content:
                r'''Elliptic curves (genus 1) are central to modern cryptography and the proof of Fermat's Last Theorem!''',
          ),
        ],
      ),
    ],
  ),
];
