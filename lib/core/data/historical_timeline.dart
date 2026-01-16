// Antigravity Math Engine - Historical Timeline Data
// 15,000 years of mathematical discovery from Ishango Bone to Unified Theory

/// A node in the mathematical timeline representing a key discovery
class MathNode {
  final String id;
  final int year; // Negative = BC
  final String mathematician;
  final String discovery;
  final String description;
  final List<String> prerequisites;
  final String? differentialEquation;
  final String era;
  final String erasureImpact;
  final List<String> modernApplications;

  const MathNode({
    required this.id,
    required this.year,
    required this.mathematician,
    required this.discovery,
    required this.description,
    required this.prerequisites,
    this.differentialEquation,
    required this.era,
    required this.erasureImpact,
    required this.modernApplications,
  });

  String get yearDisplay {
    if (year < 0) return '${-year} BC';
    return '$year AD';
  }
}

/// The complete historical timeline of mathematics
class HistoricalTimeline {
  static const List<MathNode> nodes = [
    // ═══════════════════════════════════════════════════════════════
    // ERA 1: ANCIENT ROOTS (-20,000 to 500 AD)
    // ═══════════════════════════════════════════════════════════════
    MathNode(
      id: 'ishango_bone',
      year: -20000,
      mathematician: 'Unknown (Ishango)',
      discovery: 'Tally Marks & Prime Sequences',
      description:
          'The Ishango bone contains the earliest known evidence of '
          'mathematical thinking - tally marks that may represent prime numbers. '
          'This is humanity\'s first step toward abstract reasoning.',
      prerequisites: [],
      era: 'Ancient Roots',
      erasureImpact:
          'Without counting, there is no commerce, no calendar, no civilization.',
      modernApplications: ['Cryptography', 'Computer Science', 'Number Theory'],
    ),

    MathNode(
      id: 'babylonian_base60',
      year: -1800,
      mathematician: 'Babylonian Scribes',
      discovery: 'Base-60 Number System',
      description:
          'The Babylonians invented a positional number system using base 60. '
          'This is why we have 60 seconds in a minute and 360 degrees in a circle.',
      prerequisites: ['ishango_bone'],
      era: 'Ancient Roots',
      erasureImpact: 'No standardized time measurement, no precise astronomy.',
      modernApplications: ['Timekeeping', 'Navigation', 'Trigonometry'],
    ),

    MathNode(
      id: 'pythagorean_theorem',
      year: -570,
      mathematician: 'Pythagoras of Samos',
      discovery: 'a² + b² = c²',
      description:
          'The relationship between the sides of a right triangle. '
          'More than just geometry - this is the birth of mathematical proof.',
      prerequisites: ['babylonian_base60'],
      era: 'Ancient Roots',
      erasureImpact: 'No architecture, no surveying, no GPS triangulation.',
      modernApplications: ['GPS', 'Construction', 'Computer Graphics'],
    ),

    MathNode(
      id: 'archimedes_exhaustion',
      year: -250,
      mathematician: 'Archimedes of Syracuse',
      discovery: 'Method of Exhaustion (Proto-Calculus)',
      description:
          'By inscribing polygons with more and more sides, Archimedes '
          'calculated π to remarkable precision. This is the seed of integral calculus.',
      prerequisites: ['pythagorean_theorem'],
      era: 'Ancient Roots',
      erasureImpact:
          'No understanding of limits, curves, or areas under curves.',
      modernApplications: ['Calculus', 'Engineering', 'Physics'],
    ),

    MathNode(
      id: 'brahmagupta_zero',
      year: 628,
      mathematician: 'Brahmagupta',
      discovery: 'Zero as a Number',
      description:
          'Brahmagupta gave rules for arithmetic with zero and negative numbers. '
          'Zero is not just "nothing" - it is a number that can be operated on.',
      prerequisites: ['babylonian_base60'],
      era: 'Ancient Roots',
      erasureImpact:
          'No algebra, no computers (binary requires 0), no calculus.',
      modernApplications: ['All of Computing', 'Algebra', 'Calculus'],
    ),

    // ═══════════════════════════════════════════════════════════════
    // ERA 2: THE CALCULUS EXPLOSION (1600 - 1900)
    // ═══════════════════════════════════════════════════════════════
    MathNode(
      id: 'newton_fluxions',
      year: 1666,
      mathematician: 'Isaac Newton',
      discovery: 'Fluxions (Derivatives)',
      description:
          'Newton invented calculus to describe motion. His "fluxions" '
          'are what we now call derivatives - the mathematics of instantaneous change.',
      prerequisites: ['archimedes_exhaustion', 'brahmagupta_zero'],
      differentialEquation: 'dy/dx = f\'(x)',
      era: 'Calculus Explosion',
      erasureImpact: 'No rockets, no bridges, no understanding of motion.',
      modernApplications: [
        'Physics',
        'Engineering',
        'Economics',
        'All of Science',
      ],
    ),

    MathNode(
      id: 'leibniz_notation',
      year: 1684,
      mathematician: 'Gottfried Wilhelm Leibniz',
      discovery: 'Modern Calculus Notation (∫, dx)',
      description:
          'Leibniz developed the notation we still use today: the integral '
          'sign ∫, dx, dy. His notation made calculus teachable and practical.',
      prerequisites: ['newton_fluxions'],
      differentialEquation: '∫f(x)dx = F(x) + C',
      era: 'Calculus Explosion',
      erasureImpact: 'Calculus would remain an esoteric tool for geniuses.',
      modernApplications: ['All Modern Math Education', 'Symbolic Computation'],
    ),

    MathNode(
      id: 'euler_e',
      year: 1748,
      mathematician: 'Leonhard Euler',
      discovery: 'e^(iπ) + 1 = 0 (Euler\'s Identity)',
      description:
          'The most beautiful equation in mathematics, connecting five '
          'fundamental constants: e, i, π, 1, and 0. Euler unified algebra, '
          'geometry, and calculus in a single breathtaking formula.',
      prerequisites: ['leibniz_notation'],
      differentialEquation: 'dy/dx = y (where y = eˣ)',
      era: 'Calculus Explosion',
      erasureImpact:
          'No complex analysis, no signal processing, no quantum mechanics.',
      modernApplications: [
        'Electrical Engineering',
        'Quantum Physics',
        'Signal Processing',
      ],
    ),

    MathNode(
      id: 'maxwell_equations',
      year: 1865,
      mathematician: 'James Clerk Maxwell',
      discovery: 'Maxwell\'s Equations (Electromagnetism)',
      description:
          'Four differential equations that describe all of electricity, '
          'magnetism, and light. These equations predicted radio waves before '
          'anyone knew they existed.',
      prerequisites: ['euler_e'],
      differentialEquation: '∇ × E = -∂B/∂t',
      era: 'Calculus Explosion',
      erasureImpact:
          'No electricity, no radio, no internet, no modern civilization.',
      modernApplications: [
        'All Electronics',
        'WiFi',
        'Medical Imaging',
        'Power Grid',
      ],
    ),

    // ═══════════════════════════════════════════════════════════════
    // ERA 3: THE MODERN ERA (1900 - 2000)
    // ═══════════════════════════════════════════════════════════════
    MathNode(
      id: 'einstein_relativity',
      year: 1905,
      mathematician: 'Albert Einstein',
      discovery: 'E = mc² (Special Relativity)',
      description:
          'Mass and energy are equivalent. Space and time are one fabric. '
          'The speed of light is the universal speed limit. These insights '
          'revolutionized our understanding of the universe.',
      prerequisites: ['maxwell_equations'],
      differentialEquation: 'Gμν = 8πG/c⁴ Tμν',
      era: 'Modern Era',
      erasureImpact:
          'No nuclear power, no GPS (requires relativistic correction).',
      modernApplications: ['GPS', 'Nuclear Energy', 'Particle Physics'],
    ),

    MathNode(
      id: 'schrodinger_equation',
      year: 1926,
      mathematician: 'Erwin Schrödinger',
      discovery: 'Quantum Wave Equation',
      description:
          'The fundamental equation of quantum mechanics. It describes '
          'how the quantum state of a physical system changes over time.',
      prerequisites: ['einstein_relativity', 'euler_e'],
      differentialEquation: 'iℏ ∂Ψ/∂t = ĤΨ',
      era: 'Modern Era',
      erasureImpact: 'No semiconductors, no computers, no modern chemistry.',
      modernApplications: [
        'Semiconductors',
        'Lasers',
        'MRI',
        'All Electronics',
      ],
    ),

    MathNode(
      id: 'turing_machine',
      year: 1936,
      mathematician: 'Alan Turing',
      discovery: 'Universal Computing Machine',
      description:
          'Turing proved that a simple machine reading and writing symbols '
          'on a tape can compute anything that is computable. This is the '
          'theoretical foundation of all computers.',
      prerequisites: ['brahmagupta_zero'],
      era: 'Modern Era',
      erasureImpact: 'No computers, no internet, no smartphones, no AI.',
      modernApplications: ['All of Computing', 'AI', 'Cryptography'],
    ),

    MathNode(
      id: 'chaos_theory',
      year: 1963,
      mathematician: 'Edward Lorenz',
      discovery: 'Chaos Theory (Butterfly Effect)',
      description:
          'Tiny changes in initial conditions can lead to vastly different '
          'outcomes. Weather is unpredictable not because it\'s random, but because '
          'it\'s extremely sensitive to initial conditions.',
      prerequisites: ['schrodinger_equation'],
      differentialEquation: 'dx/dt = σ(y-x), dy/dt = x(ρ-z)-y, dz/dt = xy-βz',
      era: 'Modern Era',
      erasureImpact:
          'No understanding of complex systems, poor weather prediction.',
      modernApplications: [
        'Weather Forecasting',
        'Stock Markets',
        'Population Dynamics',
      ],
    ),

    // ═══════════════════════════════════════════════════════════════
    // ERA 4: THE DISCOVERY FRONTIER (2000 - Future)
    // ═══════════════════════════════════════════════════════════════
    MathNode(
      id: 'navier_stokes',
      year: 2000, // Millennium Problem
      mathematician: 'Clay Mathematics Institute',
      discovery: 'Navier-Stokes Existence (Unsolved)',
      description:
          'One of the Millennium Prize Problems. We use these equations '
          'for everything from airplane design to blood flow, but we don\'t know '
          'if smooth solutions always exist.',
      prerequisites: ['maxwell_equations', 'chaos_theory'],
      differentialEquation: 'ρ(∂v/∂t + v·∇v) = -∇p + μ∇²v + f',
      era: 'Discovery Frontier',
      erasureImpact: 'Less efficient aircraft, poor fluid simulations.',
      modernApplications: ['Aerospace', 'Climate Science', 'Medicine'],
    ),

    MathNode(
      id: 'unified_theory',
      year: 2050, // Future
      mathematician: 'Unknown (Future)',
      discovery: 'Unified Field Theory (Gravity + Quantum)',
      description:
          'The holy grail of physics: a single mathematical framework '
          'that unites gravity (general relativity) with quantum mechanics. '
          'This would explain everything from the Big Bang to black holes.',
      prerequisites: [
        'einstein_relativity',
        'schrodinger_equation',
        'navier_stokes',
      ],
      differentialEquation: '???',
      era: 'Discovery Frontier',
      erasureImpact:
          'Cannot be erased - it hasn\'t been discovered yet. YOUR MISSION.',
      modernApplications: [
        'Quantum Gravity',
        'Time Travel?',
        'The Ultimate Answer',
      ],
    ),
  ];

  /// Get all nodes in chronological order
  static List<MathNode> get chronological =>
      List.from(nodes)..sort((a, b) => a.year.compareTo(b.year));

  /// Get nodes by era
  static List<MathNode> byEra(String era) =>
      nodes.where((n) => n.era == era).toList();

  /// Get a node by ID
  static MathNode? getNode(String id) {
    try {
      return nodes.firstWhere((n) => n.id == id);
    } catch (_) {
      return null;
    }
  }

  /// Get all unique eras
  static List<String> get eras => [
    'Ancient Roots',
    'Calculus Explosion',
    'Modern Era',
    'Discovery Frontier',
  ];

  /// Get prerequisites recursively
  static List<MathNode> getPrerequisiteChain(String nodeId) {
    final result = <MathNode>[];
    final node = getNode(nodeId);
    if (node == null) return result;

    for (final prereqId in node.prerequisites) {
      result.addAll(getPrerequisiteChain(prereqId));
      final prereq = getNode(prereqId);
      if (prereq != null && !result.contains(prereq)) {
        result.add(prereq);
      }
    }
    return result;
  }
}
