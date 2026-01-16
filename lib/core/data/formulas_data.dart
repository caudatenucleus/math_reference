import '../models/formula.dart';

/// Complete database of formulas organized by category
class FormulasData {
  static const List<FormulaCategory> categories = [
    trigonometryCategory,
    radicalsCategory,
    exponentialCategory,
    hyperbolicCategory,
    integrationCategory,
    gamesCategory,
  ];

  // =====================
  // TRIGONOMETRY
  // =====================
  static const trigonometryCategory = FormulaCategory(
    id: 'trigonometry',
    name: 'Trigonometry',
    description: 'Explore the unit circle, waves, and periodic functions',
    icon: '📐',
    formulas: [
      Formula(
        id: 'sin2_integral',
        category: 'trigonometry',
        latex: r'\int \sin^2 u \, du = \frac{u}{2} - \frac{\sin 2u}{4} + C',
        description: 'Integral of sine squared',
        hint: 'Uses the power reduction formula',
      ),
      Formula(
        id: 'cos2_integral',
        category: 'trigonometry',
        latex: r'\int \cos^2 u \, du = \frac{u}{2} + \frac{\sin 2u}{4} + C',
        description: 'Integral of cosine squared',
      ),
      Formula(
        id: 'tan2_integral',
        category: 'trigonometry',
        latex: r'\int \tan^2 u \, du = \tan u - u + C',
        description: 'Integral of tangent squared',
      ),
      Formula(
        id: 'sin3_integral',
        category: 'trigonometry',
        latex: r'\int \sin^3 u \, du = -\frac{1}{3}(2 + \sin^2 u)\cos u + C',
        description: 'Integral of sine cubed',
      ),
      Formula(
        id: 'cos3_integral',
        category: 'trigonometry',
        latex: r'\int \cos^3 u \, du = \frac{1}{3}(2 + \cos^2 u)\sin u + C',
        description: 'Integral of cosine cubed',
      ),
      Formula(
        id: 'sin_cos_product',
        category: 'trigonometry',
        latex:
            r'\int \sin au \cos bu \, du = -\frac{\cos(a-b)u}{2(a-b)} - \frac{\cos(a+b)u}{2(a+b)} + C',
        description: 'Product of sine and cosine with different frequencies',
      ),
      Formula(
        id: 'u_sin_integral',
        category: 'trigonometry',
        latex: r'\int u \sin u \, du = \sin u - u \cos u + C',
        description: 'Integration by parts with u and sine',
      ),
      Formula(
        id: 'u_cos_integral',
        category: 'trigonometry',
        latex: r'\int u \cos u \, du = \cos u + u \sin u + C',
        description: 'Integration by parts with u and cosine',
      ),
    ],
  );

  // =====================
  // RADICALS (Square Roots)
  // =====================
  static const radicalsCategory = FormulaCategory(
    id: 'radicals',
    name: 'Radical Forms',
    description: 'Geometric interpretations of square root expressions',
    icon: '√',
    formulas: [
      Formula(
        id: 'sqrt_a2_u2',
        category: 'radicals',
        latex:
            r'\int \sqrt{a^2 - u^2} \, du = \frac{u}{2}\sqrt{a^2 - u^2} + \frac{a^2}{2}\sin^{-1}\frac{u}{a} + C',
        description: 'Square root of a² - u² (semicircle area)',
        hint: 'Represents the area under a semicircle - this is geometric!',
        parameters: {'a': 1.0, 'visualType': 'circle'},
      ),
      Formula(
        id: 'sqrt_u2_a2',
        category: 'radicals',
        latex:
            r'\int \sqrt{u^2 - a^2} \, du = \frac{u}{2}\sqrt{u^2 - a^2} - \frac{a^2}{2}\ln|u + \sqrt{u^2 - a^2}| + C',
        description: 'Square root of u² - a² (hyperbola)',
        hint: 'Related to hyperbolic functions',
        parameters: {'a': 1.0, 'visualType': 'hyperbola'},
      ),
      Formula(
        id: 'sqrt_u2_plus_a2',
        category: 'radicals',
        latex:
            r'\int \sqrt{u^2 + a^2} \, du = \frac{u}{2}\sqrt{u^2 + a^2} + \frac{a^2}{2}\ln|u + \sqrt{u^2 + a^2}| + C',
        description: 'Square root of u² + a²',
        parameters: {'a': 1.0},
      ),
      Formula(
        id: 'sqrt_2au_u2',
        category: 'radicals',
        latex:
            r'\int \sqrt{2au - u^2} \, du = \frac{u-a}{2}\sqrt{2au - u^2} + \frac{a^2}{2}\cos^{-1}\frac{a-u}{a} + C',
        description: 'Square root of 2au - u²',
        hint: 'This is a shifted circle!',
      ),
      Formula(
        id: 'one_over_sqrt_a2_u2',
        category: 'radicals',
        latex:
            r'\int \frac{1}{\sqrt{a^2 - u^2}} \, du = \sin^{-1}\frac{u}{a} + C',
        description: 'Inverse of sqrt(a² - u²)',
        hint: 'This gives us the arcsine function!',
      ),
    ],
  );

  // =====================
  // EXPONENTIAL & LOGARITHMIC
  // =====================
  static const exponentialCategory = FormulaCategory(
    id: 'exponential',
    name: 'Exponential & Log',
    description: 'Growth, decay, and natural logarithms',
    icon: 'eˣ',
    formulas: [
      Formula(
        id: 'u_exp_integral',
        category: 'exponential',
        latex: r'\int u e^{au} \, du = \frac{1}{a}(au - 1)e^{au} + C',
        description: 'Product of u and exponential',
        hint: 'Integration by parts',
      ),
      Formula(
        id: 'exp_sin_integral',
        category: 'exponential',
        latex:
            r'\int e^{au} \sin bu \, du = \frac{e^{au}}{a^2+b^2}(a\sin bu - b\cos bu) + C',
        description: 'Exponential times sine (damped oscillation)',
        hint: 'Models damped mechanical oscillations',
        parameters: {'a': 0.5, 'b': 2.0},
      ),
      Formula(
        id: 'exp_cos_integral',
        category: 'exponential',
        latex:
            r'\int e^{au} \cos bu \, du = \frac{e^{au}}{a^2+b^2}(a\cos bu + b\sin bu) + C',
        description: 'Exponential times cosine',
        parameters: {'a': 0.5, 'b': 2.0},
      ),
      Formula(
        id: 'ln_integral',
        category: 'exponential',
        latex: r'\int \ln u \, du = u \ln u - u + C',
        description: 'Natural logarithm',
        hint: 'Integration by parts with dv = du',
      ),
      Formula(
        id: 'u_ln_integral',
        category: 'exponential',
        latex:
            r'\int u^n \ln u \, du = \frac{u^{n+1}}{(n+1)^2}[(n+1)\ln u - 1] + C',
        description: 'Power times logarithm',
      ),
    ],
  );

  // =====================
  // HYPERBOLIC FUNCTIONS
  // =====================
  static const hyperbolicCategory = FormulaCategory(
    id: 'hyperbolic',
    name: 'Hyperbolic',
    description: 'cosh, sinh, and the catenary curve',
    icon: '⌒',
    formulas: [
      Formula(
        id: 'sinh_integral',
        category: 'hyperbolic',
        latex: r'\int \sinh u \, du = \cosh u + C',
        description: 'Hyperbolic sine integral',
        hint: 'Similar to how ∫sin = -cos',
      ),
      Formula(
        id: 'cosh_integral',
        category: 'hyperbolic',
        latex: r'\int \cosh u \, du = \sinh u + C',
        description: 'Hyperbolic cosine integral',
        hint: 'Similar to how ∫cos = sin',
      ),
      Formula(
        id: 'tanh_integral',
        category: 'hyperbolic',
        latex: r'\int \tanh u \, du = \ln(\cosh u) + C',
        description: 'Hyperbolic tangent integral',
      ),
      Formula(
        id: 'sech2_integral',
        category: 'hyperbolic',
        latex: r'\int \text{sech}^2 u \, du = \tanh u + C',
        description: 'Hyperbolic secant squared',
        hint: 'Derivative of tanh is sech²',
      ),
      Formula(
        id: 'csch2_integral',
        category: 'hyperbolic',
        latex: r'\int \text{csch}^2 u \, du = -\coth u + C',
        description: 'Hyperbolic cosecant squared',
      ),
    ],
  );

  // =====================
  // INTEGRATION TECHNIQUES
  // =====================
  static const integrationCategory = FormulaCategory(
    id: 'integration',
    name: 'Integration',
    description: 'Visualize areas and learn integration techniques',
    icon: '∫',
    formulas: [
      Formula(
        id: 'power_rule',
        category: 'integration',
        latex: r'\int u^n \, du = \frac{u^{n+1}}{n+1} + C, \quad n \neq -1',
        description: 'Power rule for integration',
        hint: 'The most fundamental integration rule',
        parameters: {'n': 2.0},
      ),
      Formula(
        id: 'inverse_u',
        category: 'integration',
        latex: r'\int \frac{1}{u} \, du = \ln|u| + C',
        description: 'Integral of 1/u (natural log)',
        hint: 'Why n=-1 is special',
      ),
      Formula(
        id: 'substitution_general',
        category: 'integration',
        latex: r'\int f(g(x)) g^\prime(x) \, dx = \int f(u) \, du',
        description: 'Substitution method',
        hint: "Let u = g(x), then du = g'(x)dx",
      ),
      Formula(
        id: 'parts_rule',
        category: 'integration',
        latex: r'\int u \, dv = uv - \int v \, du',
        description: 'Integration by parts',
        hint: 'LIATE: Log, Inverse trig, Algebraic, Trig, Exponential',
      ),
    ],
  );

  // =====================
  // GAMES & QUIZZES
  // =====================
  static const gamesCategory = FormulaCategory(
    id: 'games',
    name: 'Games & Quiz',
    description: 'Test your knowledge with fun challenges',
    icon: '🎮',
    formulas: [], // Games don't have formulas, they use all categories
  );

  /// Get a category by ID
  static FormulaCategory? getCategoryById(String id) {
    try {
      return categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Get all formulas across all categories
  static List<Formula> getAllFormulas() {
    return categories.expand((c) => c.formulas).toList();
  }

  /// Get formulas by category ID
  static List<Formula> getFormulasByCategory(String categoryId) {
    return getCategoryById(categoryId)?.formulas ?? [];
  }
}
