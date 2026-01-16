import 'package:flutter/material.dart';
import '../models/lesson.dart';
import '../theme/app_theme.dart';

/// Complete database of ALL lessons covering PDF + handwritten notes
class LessonsData {
  // ==================== TRIGONOMETRY LESSONS ====================

  static const unitCircleLesson = Lesson(
    id: 'unit_circle',
    title: 'The Unit Circle',
    subtitle: 'Foundation of all trigonometry',
    icon: Icons.circle_outlined,
    color: AppTheme.accentCyan,
    estimatedMinutes: 8,
    steps: [
      LessonStep(
        title: 'Why a Circle?',
        type: LessonStepType.explanation,
        content:
            '''Imagine you're on a Ferris wheel. As it rotates, your position traces a circle.

The horizontal distance from center = how far left/right you are
The vertical distance from center = how high/low you are

These distances ARE cosine and sine!''',
      ),
      LessonStep(
        title: 'Why Radius = 1?',
        type: LessonStepType.insight,
        content: '''We use radius = 1 because it makes everything simple:

• x-coordinate directly equals cos(θ)
• y-coordinate directly equals sin(θ)

No division or multiplication needed!''',
        latex: r'\cos\theta = x, \quad \sin\theta = y',
      ),
      LessonStep(
        title: 'Try It: Explore the Circle',
        type: LessonStepType.visualization,
        content:
            'Drag the slider to move the point around the circle. Watch how sin and cos change!',
        interactiveWidget: 'unit_circle',
      ),
      LessonStep(
        title: 'The Pythagorean Identity',
        type: LessonStepType.insight,
        content: '''Every point creates a right triangle:
• Horizontal leg = cos(θ)
• Vertical leg = sin(θ)
• Hypotenuse = 1

By Pythagorean theorem:''',
        latex: r'\sin^2\theta + \cos^2\theta = 1',
      ),
      LessonStep(
        title: 'SOH CAH TOA',
        type: LessonStepType.insight,
        content: '''Memory trick for right triangles:

SOH: Sin = Opposite / Hypotenuse
CAH: Cos = Adjacent / Hypotenuse
TOA: Tan = Opposite / Adjacent''',
      ),
      LessonStep(
        title: 'Test Your Understanding',
        type: LessonStepType.challenge,
        content: '',
        challenge: ChallengeQuestion(
          question: 'At θ = 90°, what are sin(θ) and cos(θ)?',
          options: [
            'sin=0, cos=1',
            'sin=1, cos=0',
            'sin=1, cos=1',
            'sin=0.5, cos=0.5',
          ],
          correctIndex: 1,
          explanation:
              'At 90° (top of circle), you\'re at the highest point (sin=1) and directly above center (cos=0)!',
        ),
      ),
    ],
  );

  static const trigIdentitiesLesson = Lesson(
    id: 'trig_identities',
    title: 'Trig Identities',
    subtitle: 'Essential formulas for simplification',
    icon: Icons.balance,
    color: AppTheme.accentPurple,
    estimatedMinutes: 12,
    steps: [
      LessonStep(
        title: 'Pythagorean Identities',
        type: LessonStepType.insight,
        content: '''From sin²θ + cos²θ = 1, divide to get two more:

Divide by cos²θ → 1 + tan²θ = sec²θ
Divide by sin²θ → 1 + cot²θ = csc²θ''',
        latex: r'\sin^2\theta + \cos^2\theta = 1',
      ),
      LessonStep(
        title: 'Double Angle Formulas',
        type: LessonStepType.insight,
        content: 'What happens when you double the angle?',
        latex: r'\sin(2\theta) = 2\sin\theta\cos\theta',
      ),
      LessonStep(
        title: 'More Double Angle',
        type: LessonStepType.insight,
        content: '''Cosine has THREE forms (choose based on what you have):''',
        latex:
            r'\cos(2\theta) = \cos^2\theta - \sin^2\theta = 2\cos^2\theta - 1 = 1 - 2\sin^2\theta',
      ),
      LessonStep(
        title: 'Sum & Difference',
        type: LessonStepType.insight,
        content: 'For combining angles:',
        latex: r'\sin(x \pm y) = \sin x \cos y \pm \cos x \sin y',
      ),
      LessonStep(
        title: 'Test Your Understanding',
        type: LessonStepType.challenge,
        content: '',
        challenge: ChallengeQuestion(
          question: 'If sin(θ) = 0.6 and cos(θ) = 0.8, what is sin(2θ)?',
          options: ['1.2', '0.96', '0.48', '1.0'],
          correctIndex: 1,
          explanation: 'sin(2θ) = 2·sin(θ)·cos(θ) = 2 × 0.6 × 0.8 = 0.96',
        ),
      ),
    ],
  );

  // ==================== LIMITS LESSON (FROM NOTES) ====================

  static const limitsLesson = Lesson(
    id: 'limits',
    title: 'Understanding Limits',
    subtitle: 'The foundation of calculus',
    icon: Icons.trending_flat,
    color: AppTheme.accentOrange,
    estimatedMinutes: 15,
    steps: [
      LessonStep(
        title: 'What Is a Limit?',
        type: LessonStepType.explanation,
        content:
            '''A limit asks: "What value does f(x) APPROACH as x gets closer to some number a?"

Key insight: We care about what happens NEAR a, not AT a.

The function might not even be defined at a!''',
      ),
      LessonStep(
        title: 'Limit Notation',
        type: LessonStepType.insight,
        content:
            '''Read this as: "The limit of f(x) as x approaches a equals L"''',
        latex: r'\lim_{x \to a} f(x) = L',
      ),
      LessonStep(
        title: 'Limit Laws',
        type: LessonStepType.insight,
        content: '''You can break limits apart:

• lim[f(x) + g(x)] = lim f(x) + lim g(x)
• lim[f(x) · g(x)] = lim f(x) · lim g(x)
• lim[f(x) / g(x)] = lim f(x) / lim g(x) (if denom ≠ 0)''',
      ),
      LessonStep(
        title: 'Limits at Infinity',
        type: LessonStepType.insight,
        content: '''As x → ∞, divide by highest power of x:

For rational functions, compare degrees:
• deg(num) < deg(denom) → limit = 0
• deg(num) = deg(denom) → limit = leading coeff ratio
• deg(num) > deg(denom) → limit = ±∞''',
      ),
      LessonStep(
        title: 'Important Limits',
        type: LessonStepType.insight,
        content: 'These show up everywhere:',
        latex:
            r'\lim_{x \to 0} \frac{\sin x}{x} = 1, \quad \lim_{x \to 0} \frac{1-\cos x}{x} = 0',
      ),
      LessonStep(
        title: "L'Hôpital's Rule",
        type: LessonStepType.insight,
        content: '''For 0/0 or ∞/∞ forms, take derivatives:''',
        latex:
            r"\lim_{x \to a} \frac{f(x)}{g(x)} = \lim_{x \to a} \frac{f'(x)}{g'(x)}",
      ),
      LessonStep(
        title: 'Test Your Understanding',
        type: LessonStepType.challenge,
        content: '',
        challenge: ChallengeQuestion(
          question: 'What is lim(x→0) sin(x)/x?',
          options: ['0', '1', '∞', 'Does not exist'],
          correctIndex: 1,
          explanation:
              'This famous limit equals 1. You can verify with L\'Hôpital: d/dx[sin x]/d/dx[x] = cos(0)/1 = 1',
        ),
      ),
    ],
  );

  // ==================== DERIVATIVES LESSON ====================

  static const derivativesLesson = Lesson(
    id: 'derivatives',
    title: 'Understanding Derivatives',
    subtitle: 'The slope at every point',
    icon: Icons.timeline,
    color: AppTheme.accentGreen,
    estimatedMinutes: 12,
    steps: [
      LessonStep(
        title: 'The Speed Problem',
        type: LessonStepType.explanation,
        content: '''Your car's odometer shows total distance traveled.
Your speedometer shows how fast you're going RIGHT NOW.

How does the car calculate instant speed from distance?

This is exactly what derivatives do!''',
      ),
      LessonStep(
        title: 'Try It: Move Along the Curve',
        type: LessonStepType.visualization,
        content:
            'Drag the point along y = x². Watch how the tangent line'
            's slope (the derivative) changes!',
        interactiveWidget: 'derivative',
      ),
      LessonStep(
        title: 'Derivative Rules',
        type: LessonStepType.insight,
        content: '''Power Rule: d/dx[xⁿ] = n·xⁿ⁻¹
Constant Rule: d/dx[c] = 0
Sum Rule: d/dx[f+g] = f' + g'
Constant Multiple: d/dx[cf] = c·f\'''',
        latex: r'\frac{d}{dx}[x^n] = nx^{n-1}',
      ),
      LessonStep(
        title: 'Product Rule',
        type: LessonStepType.insight,
        content: 'For f(x)·g(x):',
        latex: r'\frac{d}{dx}[f \cdot g] = f\prime g + f g\prime',
      ),
      LessonStep(
        title: 'Quotient Rule',
        type: LessonStepType.insight,
        content: 'For f(x)/g(x) - remember "lo d-hi minus hi d-lo":',
        latex:
            r'\frac{d}{dx}\left[\frac{f}{g}\right] = \frac{g f\prime - f g\prime}{g^2}',
      ),
      LessonStep(
        title: 'Chain Rule',
        type: LessonStepType.insight,
        content: 'For composite functions f(g(x)):',
        latex: r'\frac{d}{dx}[f(g(x))] = f\prime(g(x)) \cdot g\prime(x)',
      ),
      LessonStep(
        title: 'Test Your Understanding',
        type: LessonStepType.challenge,
        content: '',
        challenge: ChallengeQuestion(
          question:
              'At a maximum or minimum of a curve, the derivative equals:',
          options: ['1', '-1', '0', 'Undefined'],
          correctIndex: 2,
          explanation:
              'At max/min, the tangent line is horizontal (flat), so slope = 0!',
        ),
      ),
    ],
  );

  // ==================== INTEGRATION LESSON ====================

  static const integrationLesson = Lesson(
    id: 'integration',
    title: 'Understanding Integration',
    subtitle: 'Adding up infinitely small pieces',
    icon: Icons.show_chart,
    color: AppTheme.accentPink,
    estimatedMinutes: 15,
    steps: [
      LessonStep(
        title: 'The Area Problem',
        type: LessonStepType.explanation,
        content: '''How do you find the area under a CURVED line?

For rectangles: length × width
For triangles: ½ × base × height
For curves: ???

The answer: break it into tiny rectangles!''',
      ),
      LessonStep(
        title: 'Try It: Riemann Sums',
        type: LessonStepType.visualization,
        content:
            'Increase the number of rectangles. Watch how the approximation gets better!',
        interactiveWidget: 'riemann_sums',
      ),
      LessonStep(
        title: 'Properties of Integrals',
        type: LessonStepType.insight,
        content: '''Key properties:
• ∫[f + g]dx = ∫f dx + ∫g dx
• ∫cf dx = c∫f dx
• ∫ᵃᵇf dx = -∫ᵇᵃf dx
• ∫ᵃᵇf dx + ∫ᵇᶜf dx = ∫ᵃᶜf dx''',
      ),
      LessonStep(
        title: 'Fundamental Theorem',
        type: LessonStepType.insight,
        content: '''Integration is the REVERSE of differentiation!

If F'(x) = f(x), then:''',
        latex: r'\int_a^b f(x)\,dx = F(b) - F(a)',
      ),
      LessonStep(
        title: 'Basic Integrals',
        type: LessonStepType.insight,
        content: '''Memorize these:
• ∫xⁿ dx = xⁿ⁺¹/(n+1) + C
• ∫eˣ dx = eˣ + C
• ∫1/x dx = ln|x| + C
• ∫sin x dx = -cos x + C
• ∫cos x dx = sin x + C''',
      ),
      LessonStep(
        title: 'Test Your Understanding',
        type: LessonStepType.challenge,
        content: '',
        challenge: ChallengeQuestion(
          question: 'What is ∫2x dx?',
          options: ['2', 'x', 'x² + C', '2x² + C'],
          correctIndex: 2,
          explanation:
              'Since d/dx[x²] = 2x, the antiderivative of 2x is x² + C',
        ),
      ),
    ],
  );

  // ==================== INTEGRATION TECHNIQUES (FROM NOTES) ====================

  static const integrationTechniquesLesson = Lesson(
    id: 'integration_techniques',
    title: 'Integration Techniques',
    subtitle: 'U-sub, by parts, partial fractions',
    icon: Icons.build,
    color: AppTheme.accentPurple,
    estimatedMinutes: 18,
    steps: [
      LessonStep(
        title: 'U-Substitution',
        type: LessonStepType.explanation,
        content: '''When you see a function AND its derivative, use u-sub!

Steps:
1. Pick u = inner function
2. Find du = derivative of u
3. Rewrite integral in terms of u
4. Integrate, then substitute back''',
        latex: r'\int f(g(x)) \cdot g\prime(x)\,dx = \int f(u)\,du',
      ),
      LessonStep(
        title: 'Integration by Parts',
        type: LessonStepType.insight,
        content: '''Use when you have a PRODUCT of functions.

LIATE rule for choosing u:
L - Logs
I - Inverse trig
A - Algebraic (polynomials)
T - Trig
E - Exponential''',
        latex: r'\int u\,dv = uv - \int v\,du',
      ),
      LessonStep(
        title: 'Trig Substitution',
        type: LessonStepType.insight,
        content: '''For radicals, use trig subs:

• √(a² - x²) → let x = a·sin(θ)
• √(a² + x²) → let x = a·tan(θ)
• √(x² - a²) → let x = a·sec(θ)''',
      ),
      LessonStep(
        title: 'Partial Fractions',
        type: LessonStepType.insight,
        content: '''For rational functions P(x)/Q(x):

1. If deg(P) ≥ deg(Q), do long division first
2. Factor Q(x) completely
3. Write as sum of simpler fractions
4. Solve for coefficients''',
      ),
      LessonStep(
        title: 'Test Your Understanding',
        type: LessonStepType.challenge,
        content: '',
        challenge: ChallengeQuestion(
          question: 'For ∫x·eˣ dx, which integration technique is best?',
          options: [
            'U-substitution',
            'By parts',
            'Partial fractions',
            'Trig sub',
          ],
          correctIndex: 1,
          explanation:
              'x·eˣ is a product. By LIATE: u = x (Algebraic), dv = eˣ dx. Use by parts!',
        ),
      ),
    ],
  );

  // ==================== VOLUMES OF SOLIDS (FROM NOTES) ====================

  static const volumesOfSolidsLesson = Lesson(
    id: 'volumes_solids',
    title: 'Volumes of Solids',
    subtitle: 'Disc, washer, and shell methods',
    icon: Icons.view_in_ar,
    color: AppTheme.accentCyan,
    estimatedMinutes: 15,
    steps: [
      LessonStep(
        title: 'Revolution = 3D Shape',
        type: LessonStepType.explanation,
        content: '''Spin a 2D region around an axis → get a 3D solid!

Think of it like a pottery wheel: spin clay around the center and you get a bowl or vase.

We can calculate the exact volume!''',
      ),
      LessonStep(
        title: 'Disc Method',
        type: LessonStepType.insight,
        content: '''Revolving around x-axis:

Each cross-section is a DISC (filled circle).
Area of disc = πr² where r = f(x)''',
        latex: r'V = \pi \int_a^b [f(x)]^2\,dx',
      ),
      LessonStep(
        title: 'Washer Method',
        type: LessonStepType.insight,
        content: '''When there's a hole in the middle:

Subtract inner radius from outer radius:''',
        latex: r'V = \pi \int_a^b \left([R(x)]^2 - [r(x)]^2\right)\,dx',
      ),
      LessonStep(
        title: 'Shell Method',
        type: LessonStepType.insight,
        content: '''Sometimes cylindrical shells are easier:

Think of hollow cylinders stacked together.''',
        latex: r'V = 2\pi \int_a^b x \cdot f(x)\,dx',
      ),
      LessonStep(
        title: 'When to Use Which',
        type: LessonStepType.insight,
        content:
            '''• Disc/Washer: When rotating perpendicular to slicing direction
• Shell: When rotating parallel to slicing direction

Choose the method that gives simpler integrals!''',
      ),
      LessonStep(
        title: 'Test Your Understanding',
        type: LessonStepType.challenge,
        content: '',
        challenge: ChallengeQuestion(
          question:
              'To find the volume of a sphere using calculus, you would rotate what shape?',
          options: ['A rectangle', 'A triangle', 'A semicircle', 'A parabola'],
          correctIndex: 2,
          explanation:
              'Rotating a semicircle around its diameter creates a sphere! V = (4/3)πr³',
        ),
      ),
    ],
  );

  // ==================== SERIES & SEQUENCES (FROM NOTES) ====================

  static const seriesLesson = Lesson(
    id: 'series',
    title: 'Series & Sequences',
    subtitle: 'Infinite sums and convergence',
    icon: Icons.linear_scale,
    color: AppTheme.accentYellow,
    estimatedMinutes: 20,
    steps: [
      LessonStep(
        title: 'Sequences vs Series',
        type: LessonStepType.explanation,
        content: '''Sequence: A LIST of numbers (a₁, a₂, a₃, ...)
Series: The SUM of those numbers (a₁ + a₂ + a₃ + ...)

Key question: Does the infinite sum have a finite value?''',
      ),
      LessonStep(
        title: 'Convergent vs Divergent',
        type: LessonStepType.insight,
        content: '''CONVERGENT: The sequence/series approaches a finite limit
DIVERGENT: It grows forever or oscillates

Remember: Every BOUNDED, MONOTONE sequence CONVERGES!''',
      ),
      LessonStep(
        title: 'Geometric Series',
        type: LessonStepType.insight,
        content: '''Sum = a + ar + ar² + ar³ + ...

Converges if |r| < 1:''',
        latex: r'\sum_{n=0}^{\infty} ar^n = \frac{a}{1-r}, \quad |r| < 1',
      ),
      LessonStep(
        title: 'Convergence Tests',
        type: LessonStepType.insight,
        content: '''1. DIVERGENCE TEST: If lim aₙ ≠ 0, series diverges
2. INTEGRAL TEST: Compare to ∫f(x)dx
3. COMPARISON TEST: Compare to known series
4. RATIO TEST: lim |aₙ₊₁/aₙ| < 1 → converges
5. ROOT TEST: lim ⁿ√|aₙ| < 1 → converges''',
      ),
      LessonStep(
        title: 'Taylor Series',
        type: LessonStepType.insight,
        content:
            '''Any smooth function can be written as an infinite polynomial!''',
        latex: r'f(x) = \sum_{n=0}^{\infty} \frac{f^{(n)}(a)}{n!}(x-a)^n',
      ),
      LessonStep(
        title: 'Common Maclaurin Series',
        type: LessonStepType.insight,
        content: '''(Taylor at a=0):

eˣ = 1 + x + x²/2! + x³/3! + ...
sin x = x - x³/3! + x⁵/5! - ...
cos x = 1 - x²/2! + x⁴/4! - ...''',
      ),
      LessonStep(
        title: 'Test Your Understanding',
        type: LessonStepType.challenge,
        content: '',
        challenge: ChallengeQuestion(
          question: 'If lim(n→∞) aₙ = 5, what can you conclude about Σaₙ?',
          options: [
            'It converges to 5',
            'It converges',
            'It DIVERGES',
            'Need more info',
          ],
          correctIndex: 2,
          explanation:
              'Divergence test: If lim aₙ ≠ 0, the series MUST diverge. Here lim = 5 ≠ 0!',
        ),
      ),
    ],
  );

  // ==================== DIFFERENTIAL EQUATIONS (FROM NOTES) ====================

  static const diffEqLesson = Lesson(
    id: 'diff_eq',
    title: 'Differential Equations',
    subtitle: 'Equations with derivatives',
    icon: Icons.swap_vert,
    color: AppTheme.accentGreen,
    estimatedMinutes: 18,
    steps: [
      LessonStep(
        title: 'What Is a Diff Eq?',
        type: LessonStepType.explanation,
        content: '''An equation containing derivatives!

Example: dy/dx = 2x (rate of change = 2x)

Solution: Find the function y(x) that satisfies this.
Answer: y = x² + C''',
      ),
      LessonStep(
        title: 'Separable Equations',
        type: LessonStepType.insight,
        content: '''If you can separate variables:

dy/dx = f(x)·g(y)

Then: ∫dy/g(y) = ∫f(x)dx''',
        latex: r'\frac{dy}{dx} = f(x) \cdot g(y)',
      ),
      LessonStep(
        title: 'First-Order Linear',
        type: LessonStepType.insight,
        content: '''Form: dy/dx + P(x)y = Q(x)

Multiply by integrating factor μ = e^∫P dx''',
        latex: r'\frac{dy}{dx} + P(x)y = Q(x)',
      ),
      LessonStep(
        title: 'Second-Order Linear',
        type: LessonStepType.insight,
        content: '''For y'' + by' + cy = 0:

1. Find characteristic equation: r² + br + c = 0
2. Solve for r₁, r₂
3. General solution depends on roots:
   • Real distinct: y = c₁e^(r₁x) + c₂e^(r₂x)
   • Real repeated: y = (c₁ + c₂x)e^(rx)
   • Complex: y = e^(αx)[c₁cos(βx) + c₂sin(βx)]''',
      ),
      LessonStep(
        title: 'Applications',
        type: LessonStepType.realWorld,
        content: '''Diff eqs model:

🌡️ Newton's cooling: dT/dt = -k(T - Tₐ)
📈 Population: dP/dt = kP
🔊 Vibrations: y'' + ω²y = 0
💊 Drug decay: dC/dt = -kC''',
      ),
      LessonStep(
        title: 'Test Your Understanding',
        type: LessonStepType.challenge,
        content: '',
        challenge: ChallengeQuestion(
          question: 'The solution to dy/dx = y is:',
          options: ['y = x', 'y = x²', 'y = eˣ', 'y = sin(x)'],
          correctIndex: 2,
          explanation:
              'y = eˣ because d/dx[eˣ] = eˣ = y. The only function equal to its own derivative!',
        ),
      ),
    ],
  );

  // ==================== EXPONENTIAL & HYPERBOLIC ====================

  static const exponentialLesson = Lesson(
    id: 'exponential',
    title: 'Exponential Functions',
    subtitle: 'Growth, decay, and the magic number e',
    icon: Icons.trending_up,
    color: AppTheme.accentGreen,
    estimatedMinutes: 12,
    steps: [
      LessonStep(
        title: 'Try It: Growth vs Decay',
        type: LessonStepType.visualization,
        content:
            'Adjust k: positive = growth, negative = decay. Watch how dramatically the curve changes!',
        interactiveWidget: 'exponential',
      ),
      LessonStep(
        title: 'Why e?',
        type: LessonStepType.insight,
        content: '''e ≈ 2.71828... is special because:

The derivative of eˣ is... eˣ itself!

No other function has this property.''',
        latex: r'\frac{d}{dx}[e^x] = e^x',
      ),
      LessonStep(
        title: 'Properties of e',
        type: LessonStepType.insight,
        content: '''Key properties:

• eˣ · eʸ = eˣ⁺ʸ
• (eˣ)ⁿ = eⁿˣ
• e⁰ = 1
• ln(eˣ) = x''',
      ),
      LessonStep(
        title: 'Test Your Understanding',
        type: LessonStepType.challenge,
        content: '',
        challenge: ChallengeQuestion(
          question:
              'A population halves every year. Is this k positive or negative?',
          options: ['Positive (growth)', 'Negative (decay)', 'Zero', 'Depends'],
          correctIndex: 1,
          explanation:
              'Halving = decay = negative k. P(t) = P₀e^(kt) with k < 0.',
        ),
      ),
    ],
  );

  static const hyperbolicLesson = Lesson(
    id: 'hyperbolic',
    title: 'Hyperbolic Functions',
    subtitle: 'sinh, cosh, and real-world curves',
    icon: Icons.architecture,
    color: AppTheme.accentOrange,
    estimatedMinutes: 10,
    steps: [
      LessonStep(
        title: 'The Definitions',
        type: LessonStepType.insight,
        content: '''sinh and cosh are built from eˣ:

sinh(x) = (eˣ - e⁻ˣ) / 2
cosh(x) = (eˣ + e⁻ˣ) / 2''',
        latex: r'\sinh x = \frac{e^x - e^{-x}}{2}',
      ),
      LessonStep(
        title: 'Key Identity',
        type: LessonStepType.insight,
        content: '''Just like sin²θ + cos²θ = 1, hyperbolic functions have:''',
        latex: r'\cosh^2 x - \sinh^2 x = 1',
      ),
      LessonStep(
        title: 'Derivatives',
        type: LessonStepType.insight,
        content: '''Beautiful symmetry:

d/dx[sinh x] = cosh x
d/dx[cosh x] = sinh x
d/dx[tanh x] = sech² x''',
      ),
      LessonStep(
        title: 'Test Your Understanding',
        type: LessonStepType.challenge,
        content: '',
        challenge: ChallengeQuestion(
          question: 'What is cosh(0)?',
          options: ['0', '1', '-1', 'e'],
          correctIndex: 1,
          explanation:
              'cosh(0) = (e⁰ + e⁰)/2 = (1+1)/2 = 1. Note: cosh(x) ≥ 1 always!',
        ),
      ),
    ],
  );

  // ==================== GEOMETRY & ALGEBRA ====================

  static const geometryLesson = Lesson(
    id: 'geometry',
    title: 'Geometry Formulas',
    subtitle: 'Areas, volumes, and shapes',
    icon: Icons.category,
    color: AppTheme.accentCyan,
    estimatedMinutes: 10,
    steps: [
      LessonStep(
        title: '2D Shapes',
        type: LessonStepType.explanation,
        content: '''Essential area formulas:

📐 Triangle: A = ½bh = ½ab·sin(θ)
⭕ Circle: A = πr², C = 2πr
🔶 Sector: A = ½r²θ (θ in radians)''',
      ),
      LessonStep(
        title: '3D Shapes',
        type: LessonStepType.insight,
        content: '''Volume formulas:

🔵 Sphere: V = (4/3)πr³, A = 4πr²
📦 Cylinder: V = πr²h
🔺 Cone: V = (1/3)πr²h''',
        latex: r'V = \frac{4}{3}\pi r^3',
      ),
      LessonStep(
        title: 'Test Your Understanding',
        type: LessonStepType.challenge,
        content: '',
        challenge: ChallengeQuestion(
          question: 'A sphere has radius 3. What is its volume?',
          options: ['36π', '27π', '36', '108'],
          correctIndex: 0,
          explanation: 'V = (4/3)πr³ = (4/3)π(27) = 36π',
        ),
      ),
    ],
  );

  static const algebraLesson = Lesson(
    id: 'algebra',
    title: 'Algebra Essentials',
    subtitle: 'Exponents, factoring, and formulas',
    icon: Icons.calculate,
    color: AppTheme.accentYellow,
    estimatedMinutes: 8,
    steps: [
      LessonStep(
        title: 'Exponent Rules',
        type: LessonStepType.explanation,
        content: '''Master these rules:

xᵐ · xⁿ = xᵐ⁺ⁿ (multiply → add)
xᵐ / xⁿ = xᵐ⁻ⁿ (divide → subtract)
(xᵐ)ⁿ = xᵐⁿ (power of power → multiply)
x⁻ⁿ = 1/xⁿ (negative → reciprocal)''',
      ),
      LessonStep(
        title: 'Factoring Patterns',
        type: LessonStepType.insight,
        content: '''Difference of squares:
x² - y² = (x+y)(x-y)

Sum/difference of cubes:
x³ + y³ = (x+y)(x²-xy+y²)
x³ - y³ = (x-y)(x²+xy+y²)''',
        latex: r'x^2 - y^2 = (x+y)(x-y)',
      ),
      LessonStep(
        title: 'Quadratic Formula',
        type: LessonStepType.insight,
        content: 'For ax² + bx + c = 0:',
        latex: r'x = \frac{-b \pm \sqrt{b^2 - 4ac}}{2a}',
      ),
      LessonStep(
        title: 'Test Your Understanding',
        type: LessonStepType.challenge,
        content: '',
        challenge: ChallengeQuestion(
          question: 'Factor: x² - 9',
          options: ['(x-3)²', '(x+3)²', '(x+3)(x-3)', '(x-9)(x+1)'],
          correctIndex: 2,
          explanation: 'Difference of squares: x² - 9 = x² - 3² = (x+3)(x-3)',
        ),
      ),
    ],
  );

  static const sqrtA2U2Lesson = Lesson(
    id: 'sqrt_a2_u2',
    title: '√(a² - u²) Forms',
    subtitle: 'The semicircle connection',
    icon: Icons.radio_button_checked,
    color: AppTheme.accentPurple,
    estimatedMinutes: 8,
    steps: [
      LessonStep(
        title: 'A Geometric Secret',
        type: LessonStepType.explanation,
        content: '''When you see √(a² - u²), don't panic!

This is the HEIGHT of a point on a semicircle with radius a.''',
      ),
      LessonStep(
        title: 'Try It: The Semicircle',
        type: LessonStepType.visualization,
        content:
            'Move u from -a to a. The green line shows √(a² - u²) - it traces a semicircle!',
        interactiveWidget: 'right_triangle',
      ),
      LessonStep(
        title: 'The Trig Substitution',
        type: LessonStepType.insight,
        content: '''To integrate these, use:

u = a·sin(θ)

Then: √(a² - u²) = a·cos(θ)

The radical disappears!''',
        latex: r'\sqrt{a^2 - a^2\sin^2\theta} = a\cos\theta',
      ),
    ],
  );

  // ==================== ALL LESSONS LIST ====================

  static const List<Lesson> allLessons = [
    // Fundamentals
    algebraLesson,
    geometryLesson,
    // Trigonometry
    unitCircleLesson,
    trigIdentitiesLesson,
    // Pre-Calculus
    limitsLesson,
    // Calculus
    derivativesLesson,
    integrationLesson,
    integrationTechniquesLesson,
    // Advanced Calculus
    volumesOfSolidsLesson,
    seriesLesson,
    diffEqLesson,
    // Special Functions
    sqrtA2U2Lesson,
    exponentialLesson,
    hyperbolicLesson,
  ];

  // ==================== LEARNING PATHS ====================

  static const List<LearningPath> learningPaths = [
    LearningPath(
      id: 'calc_1',
      title: 'Calculus 1 (MATH 1A)',
      description: 'Limits, derivatives, and basic integrals',
      lessonIds: ['limits', 'derivatives', 'integration', 'sqrt_a2_u2'],
      icon: Icons.functions,
      color: AppTheme.accentGreen,
    ),
    LearningPath(
      id: 'calc_2',
      title: 'Calculus 2 (MATH 1B)',
      description: 'Advanced integration, series, diff eq',
      lessonIds: [
        'integration_techniques',
        'volumes_solids',
        'series',
        'diff_eq',
      ],
      icon: Icons.auto_graph,
      color: AppTheme.accentPink,
    ),
    LearningPath(
      id: 'trig_mastery',
      title: 'Trigonometry Mastery',
      description: 'From unit circle to identities',
      lessonIds: ['unit_circle', 'trig_identities', 'hyperbolic'],
      icon: Icons.circle_outlined,
      color: AppTheme.accentCyan,
    ),
    LearningPath(
      id: 'foundations',
      title: 'Math Foundations',
      description: 'Algebra and geometry essentials',
      lessonIds: ['algebra', 'geometry', 'exponential'],
      icon: Icons.school,
      color: AppTheme.accentYellow,
    ),
  ];
}
