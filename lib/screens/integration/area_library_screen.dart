import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/animated_background.dart';
import '../../widgets/parameter_slider.dart';

/// Comprehensive 2D Area Library - All shapes via integration
class AreaLibraryScreen extends StatefulWidget {
  const AreaLibraryScreen({super.key});

  @override
  State<AreaLibraryScreen> createState() => _AreaLibraryScreenState();
}

class _AreaLibraryScreenState extends State<AreaLibraryScreen> {
  int _categoryIndex = 0;
  int _shapeIndex = 0;
  double _param1 = 2.0;
  final double _param2 = 1.5;
  bool _showRiemann = true;
  int _rectangles = 20;

  final List<_AreaCategory> _categories = [
    // Basic Shapes
    _AreaCategory(
      name: 'Basic Shapes',
      icon: '📐',
      color: AppTheme.accentPink,
      shapes: [
        _AreaShape(
          name: 'Circle',
          formula: 'A = πr²',
          integralSetup: '∫[-r,r] 2√(r²-x²) dx',
          explanation:
              'Integrate the height of the circle (2√(r²-x²)) across its diameter. Each vertical strip has width dx.',
          f: (x, r, _) => 2 * math.sqrt((r * r - x * x).clamp(0, 100)),
          bounds: (r, _) => [-r, r],
          area: (r, _) => math.pi * r * r,
        ),
        _AreaShape(
          name: 'Ellipse',
          formula: 'A = πab',
          integralSetup: '∫[-a,a] 2b√(1-x²/a²) dx',
          explanation:
              'Like a circle but stretched. Height at x is 2b√(1-(x/a)²). Semi-axes a (horizontal) and b (vertical).',
          f: (x, a, b) =>
              2 * b * math.sqrt((1 - (x * x) / (a * a)).clamp(0, 1)),
          bounds: (a, _) => [-a, a],
          area: (a, b) => math.pi * a * b,
        ),
        _AreaShape(
          name: 'Triangle',
          formula: 'A = (1/2)bh',
          integralSetup: '∫[0,b] h(1-x/b) dx',
          explanation:
              'Height decreases linearly from h to 0 as x goes from 0 to b. Area = integral of height.',
          f: (x, b, h) => h * (1 - x / b).clamp(0, 10),
          bounds: (b, _) => [0, b],
          area: (b, h) => 0.5 * b * h,
        ),
        _AreaShape(
          name: 'Rectangle',
          formula: 'A = wh',
          integralSetup: '∫[0,w] h dx = wh',
          explanation:
              'Constant height h across width w. Simplest integration case - height × width!',
          f: (x, w, h) => h,
          bounds: (w, _) => [0, w],
          area: (w, h) => w * h,
        ),
        _AreaShape(
          name: 'Trapezoid',
          formula: 'A = (1/2)(a+b)h',
          integralSetup: '∫[0,h] (a+(b-a)y/h) dy',
          explanation:
              'Parallel sides a and b with height h. Width changes linearly from a to b.',
          f: (x, a, b) => a + (b - a) * x / 2,
          bounds: (_, p2) => [0, 2],
          area: (a, b) => (a + b) * 2 / 2,
        ),
        _AreaShape(
          name: 'Semicircle',
          formula: 'A = (1/2)πr²',
          integralSetup: '∫[-r,r] √(r²-x²) dx',
          explanation:
              'Half of a circle. Integrate the upper arc from -r to r.',
          f: (x, r, _) => math.sqrt((r * r - x * x).clamp(0, 100)),
          bounds: (r, _) => [-r, r],
          area: (r, _) => 0.5 * math.pi * r * r,
        ),
      ],
    ),

    // Parabolas & Polynomials
    _AreaCategory(
      name: 'Parabolas',
      icon: '📈',
      color: AppTheme.accentCyan,
      shapes: [
        _AreaShape(
          name: 'Parabolic Segment',
          formula: 'A = (2/3)bh',
          integralSetup: '∫[-a,a] (h - x²h/a²) dx',
          explanation:
              'Area under parabola y = h(1-x²/a²). Archimedes discovered this is (2/3) of bounding rectangle!',
          f: (x, a, h) => (h * (1 - (x * x) / (a * a))).clamp(0, 10),
          bounds: (a, _) => [-a, a],
          area: (a, h) => (4 / 3) * a * h,
        ),
        _AreaShape(
          name: 'y = x²',
          formula: 'A = (1/3)a³',
          integralSetup: '∫[0,a] x² dx = a³/3',
          explanation:
              'Area under parabola from 0 to a. Power rule: ∫x² = x³/3.',
          f: (x, a, _) => x * x,
          bounds: (a, _) => [0, a],
          area: (a, _) => a * a * a / 3,
        ),
        _AreaShape(
          name: 'y = x³',
          formula: 'A = (1/4)a⁴',
          integralSetup: '∫[0,a] x³ dx = a⁴/4',
          explanation:
              'Cubic curve. Grows faster than parabola. Power rule: ∫x³ = x⁴/4.',
          f: (x, a, _) => x * x * x,
          bounds: (a, _) => [0, a],
          area: (a, _) => a * a * a * a / 4,
        ),
        _AreaShape(
          name: 'y = √x',
          formula: 'A = (2/3)a^(3/2)',
          integralSetup: '∫[0,a] √x dx = (2/3)x^(3/2)',
          explanation:
              'Square root function. Inverse of x². ∫x^(1/2) = (2/3)x^(3/2).',
          f: (x, a, _) => math.sqrt(x.clamp(0, 100)),
          bounds: (a, _) => [0, a],
          area: (a, _) => (2 / 3) * math.pow(a, 1.5),
        ),
        _AreaShape(
          name: 'Between Curves',
          formula: 'A = ∫(f-g)dx',
          integralSetup: '∫[0,1] (√x - x²) dx',
          explanation:
              'Area between y=√x and y=x². They intersect at x=0 and x=1. Area = ∫(top - bottom).',
          f: (x, _, p2) => math.sqrt(x.clamp(0, 100)) - x * x,
          bounds: (_, p2) => [0, 1],
          area: (_, p2) => 1 / 3, // (2/3 - 1/3) = 1/3
        ),
      ],
    ),

    // Trigonometric Areas
    _AreaCategory(
      name: 'Trig Areas',
      icon: '〰️',
      color: AppTheme.accentPurple,
      shapes: [
        _AreaShape(
          name: 'One Sine Arch',
          formula: 'A = 2',
          integralSetup: '∫[0,π] sin(x) dx = 2',
          explanation:
              'The area under one complete arch of sine from 0 to π equals exactly 2!',
          f: (x, _, p2) => math.sin(x).clamp(0, 10),
          bounds: (_, p2) => [0, math.pi],
          area: (_, p2) => 2.0,
        ),
        _AreaShape(
          name: 'Cosine Quarter',
          formula: 'A = 1',
          integralSetup: '∫[0,π/2] cos(x) dx = 1',
          explanation:
              'Quarter period of cosine. ∫cos = sin, and sin(π/2) - sin(0) = 1.',
          f: (x, _, p2) => math.cos(x).clamp(0, 10),
          bounds: (_, p2) => [0, math.pi / 2],
          area: (_, p2) => 1.0,
        ),
        _AreaShape(
          name: 'sin²(x)',
          formula: 'A = π/2',
          integralSetup: '∫[0,π] sin²(x) dx = π/2',
          explanation:
              'Use identity: sin²x = (1-cos2x)/2. Integral over one period = π/2.',
          f: (x, _, p2) => math.pow(math.sin(x), 2).toDouble(),
          bounds: (_, p2) => [0, math.pi],
          area: (_, p2) => math.pi / 2,
        ),
        _AreaShape(
          name: 'Sine Wave (A·sin)',
          formula: 'A = 2A',
          integralSetup: '∫[0,π] A·sin(x) dx = 2A',
          explanation:
              'Amplitude A scales everything. Area under one arch = 2×Amplitude.',
          f: (x, A, _) => A * math.sin(x).clamp(0, 10),
          bounds: (_, p2) => [0, math.pi],
          area: (A, _) => 2 * A,
        ),
      ],
    ),

    // Polar Curves
    _AreaCategory(
      name: 'Polar Curves',
      icon: '🌸',
      color: AppTheme.accentOrange,
      shapes: [
        _AreaShape(
          name: 'Cardioid',
          formula: 'A = (3/2)πa²',
          integralSetup: '(1/2)∫[0,2π] (a(1+cosθ))² dθ',
          explanation:
              'Heart-shaped curve r = a(1+cosθ). The area formula comes from polar integration.',
          f: (t, a, _) => a * (1 + math.cos(t)),
          bounds: (_, p2) => [0, 2 * math.pi],
          area: (a, _) => 1.5 * math.pi * a * a,
          isPolar: true,
        ),
        _AreaShape(
          name: 'Rose (4 petals)',
          formula: 'A = (1/2)πa²',
          integralSetup: '(1/2)∫[0,2π] (a·cos(2θ))² dθ',
          explanation:
              'r = a·cos(2θ) creates 4 petals. Each petal has area πa²/8.',
          f: (t, a, _) => a * math.cos(2 * t).abs(),
          bounds: (_, p2) => [0, 2 * math.pi],
          area: (a, _) => 0.5 * math.pi * a * a,
          isPolar: true,
        ),
        _AreaShape(
          name: 'Lemniscate',
          formula: 'A = a²',
          integralSetup: '(1/2)∫ a²cos(2θ) dθ',
          explanation:
              'Figure-8 curve: r² = a²cos(2θ). Area of both loops = a².',
          f: (t, a, _) {
            final cos2t = math.cos(2 * t);
            return cos2t > 0 ? a * math.sqrt(cos2t) : 0;
          },
          bounds: (_, p2) => [0, 2 * math.pi],
          area: (a, _) => a * a,
          isPolar: true,
        ),
        _AreaShape(
          name: 'Spiral Sector',
          formula: 'A = (1/6)a²θ³',
          integralSetup: '(1/2)∫[0,θ] (aφ)² dφ',
          explanation: 'Archimedean spiral r = aθ. Area swept from 0 to θ.',
          f: (t, a, _) => a * t / (2 * math.pi),
          bounds: (_, p2) => [0, 4 * math.pi],
          area: (a, _) => (1 / 6) * a * a * math.pow(4 * math.pi, 3) / 8,
          isPolar: true,
        ),
      ],
    ),

    // Exponential & Logarithmic
    _AreaCategory(
      name: 'Exp & Log',
      icon: '📊',
      color: AppTheme.accentGreen,
      shapes: [
        _AreaShape(
          name: 'y = eˣ',
          formula: 'A = e^a - 1',
          integralSetup: '∫[0,a] eˣ dx = eᵃ - 1',
          explanation:
              'Exponential grows without bound. ∫eˣ = eˣ. From 0 to a: eᵃ - e⁰ = eᵃ - 1.',
          f: (x, a, _) => math.exp(x),
          bounds: (a, _) => [0, a],
          area: (a, _) => math.exp(a) - 1,
        ),
        _AreaShape(
          name: 'y = e^(-x²)',
          formula: 'A = √π (infinite)',
          integralSetup: '∫[-∞,∞] e^(-x²) dx = √π',
          explanation:
              'Gaussian/bell curve. Even though it extends infinitely, total area = √π ≈ 1.77.',
          f: (x, _, p2) => math.exp(-x * x),
          bounds: (_, p2) => [-3, 3],
          area: (_, p2) =>
              math.sqrt(math.pi) * 0.9999, // Approximation for [-3,3]
        ),
        _AreaShape(
          name: 'y = ln(x)',
          formula: 'A = a·ln(a) - a + 1',
          integralSetup: '∫[1,a] ln(x) dx',
          explanation: 'Use integration by parts: ∫ln(x) = x·ln(x) - x.',
          f: (x, a, _) => x > 0.01 ? math.log(x) : -5,
          bounds: (_, p2) => [1, math.e],
          area: (_, p2) => 1.0, // ∫[1,e] ln(x) = e - e - (1 - 1) + 1 = 1
        ),
        _AreaShape(
          name: 'y = 1/x',
          formula: 'A = ln(b) - ln(a)',
          integralSetup: '∫[a,b] (1/x) dx = ln(b/a)',
          explanation:
              'The antiderivative of 1/x is ln|x|. Area from 1 to e equals 1.',
          f: (x, _, p2) => x > 0.1 ? 1 / x : 10,
          bounds: (_, p2) => [1, math.e * math.e],
          area: (_, p2) => 2.0, // ln(e²) = 2
        ),
      ],
    ),
  ];

  _AreaShape get _currentShape =>
      _categories[_categoryIndex].shapes[_shapeIndex];

  @override
  Widget build(BuildContext context) {
    final category = _categories[_categoryIndex];
    final shape = _currentShape;
    final bounds = shape.bounds(_param1, _param2);
    final area = shape.area(_param1, _param2);

    return Scaffold(
      body: AnimatedBackground(
        category: 'integration',
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.cardDark.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.arrow_back,
                          color: AppTheme.textPrimary,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Area Library', style: AppTheme.headingSmall),
                          Text(
                            '2D Shapes via Integration',
                            style: AppTheme.bodyMedium.copyWith(fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    GestureDetector(
                      onTap: () => setState(() => _showRiemann = !_showRiemann),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _showRiemann
                              ? AppTheme.accentPink.withValues(alpha: 0.2)
                              : AppTheme.cardDark.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: _showRiemann
                                ? AppTheme.accentPink
                                : Colors.transparent,
                          ),
                        ),
                        child: Text(
                          'Riemann',
                          style: TextStyle(
                            color: _showRiemann
                                ? AppTheme.accentPink
                                : AppTheme.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Category tabs
              SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: _categories.length,
                  itemBuilder: (ctx, i) {
                    final cat = _categories[i];
                    final selected = i == _categoryIndex;
                    return GestureDetector(
                      onTap: () => setState(() {
                        _categoryIndex = i;
                        _shapeIndex = 0;
                      }),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? cat.color.withValues(alpha: 0.2)
                              : AppTheme.cardDark.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: selected ? cat.color : Colors.transparent,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              cat.icon,
                              style: const TextStyle(fontSize: 14),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              cat.name,
                              style: TextStyle(
                                color: selected
                                    ? cat.color
                                    : AppTheme.textSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 6),

              // Shape selector
              SizedBox(
                height: 32,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: category.shapes.length,
                  itemBuilder: (ctx, i) {
                    final s = category.shapes[i];
                    final selected = i == _shapeIndex;
                    return GestureDetector(
                      onTap: () => setState(() => _shapeIndex = i),
                      child: Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? category.color.withValues(alpha: 0.15)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                            color: selected
                                ? category.color
                                : AppTheme.textSecondary.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          s.name,
                          style: TextStyle(
                            color: selected
                                ? category.color
                                : AppTheme.textSecondary,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 10),

              // Visualization
              Expanded(
                flex: 3,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: AppTheme.glassCard(borderColor: category.color),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: CustomPaint(
                      painter: _Area2DPainter(
                        f: shape.f,
                        param1: _param1,
                        param2: _param2,
                        bounds: bounds,
                        color: category.color,
                        showRiemann: _showRiemann,
                        rectangles: _rectangles,
                        isPolar: shape.isPolar,
                      ),
                      size: Size.infinite,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // Info Card
              Expanded(
                flex: 2,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: AppTheme.glassCard(
                          borderColor: AppTheme.accentYellow,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.accentYellow.withValues(
                                      alpha: 0.2,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    shape.formula,
                                    style: AppTheme.mathFont.copyWith(
                                      fontSize: 13,
                                      color: AppTheme.accentYellow,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  'A ≈ ${area.toStringAsFixed(3)}',
                                  style: AppTheme.mathFont.copyWith(
                                    color: AppTheme.accentGreen,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Setup: ${shape.integralSetup}',
                              style: AppTheme.mathFont.copyWith(
                                fontSize: 11,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              shape.explanation,
                              style: AppTheme.bodyMedium.copyWith(fontSize: 10),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 10),

                      // Parameters
                      ParameterSlider(
                        label: 'Parameter 1',
                        value: _param1,
                        min: 0.5,
                        max: 3,
                        accentColor: category.color,
                        onChanged: (v) => setState(() => _param1 = v),
                      ),
                      const SizedBox(height: 6),
                      if (_showRiemann)
                        ParameterSlider(
                          label: 'Rectangles',
                          value: _rectangles.toDouble(),
                          min: 4,
                          max: 50,
                          divisions: 46,
                          accentColor: AppTheme.accentPink,
                          onChanged: (v) =>
                              setState(() => _rectangles = v.round()),
                        ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Data Classes
class _AreaCategory {
  final String name, icon;
  final Color color;
  final List<_AreaShape> shapes;
  const _AreaCategory({
    required this.name,
    required this.icon,
    required this.color,
    required this.shapes,
  });
}

class _AreaShape {
  final String name, formula, integralSetup, explanation;
  final double Function(double x, double p1, double p2) f;
  final List<double> Function(double p1, double p2) bounds;
  final double Function(double p1, double p2) area;
  final bool isPolar;
  const _AreaShape({
    required this.name,
    required this.formula,
    required this.integralSetup,
    required this.explanation,
    required this.f,
    required this.bounds,
    required this.area,
    this.isPolar = false,
  });
}

// Painter
class _Area2DPainter extends CustomPainter {
  final double Function(double, double, double) f;
  final double param1, param2;
  final List<double> bounds;
  final Color color;
  final bool showRiemann, isPolar;
  final int rectangles;

  _Area2DPainter({
    required this.f,
    required this.param1,
    required this.param2,
    required this.bounds,
    required this.color,
    required this.showRiemann,
    required this.rectangles,
    required this.isPolar,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (isPolar) {
      _paintPolar(canvas, size);
    } else {
      _paintCartesian(canvas, size);
    }
  }

  void _paintCartesian(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * 0.75;
    final a = bounds[0];
    final b = bounds[1];

    // Find max Y for scaling
    double maxY = 1;
    for (double x = a; x <= b; x += (b - a) / 50) {
      final y = f(x, param1, param2);
      if (y.isFinite && y > maxY) maxY = y;
    }

    final scaleX = (size.width - 40) / (b - a).abs().clamp(0.1, 100);
    final scaleY = (size.height * 0.6) / maxY.clamp(0.1, 100);

    double toSX(double x) => cx + (x - (a + b) / 2) * scaleX;
    double toSY(double y) => cy - y * scaleY;

    // Axes
    final axisPaint = Paint()
      ..color = AppTheme.textSecondary.withValues(alpha: 0.2)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(20, cy), Offset(size.width - 20, cy), axisPaint);
    canvas.drawLine(Offset(cx, 20), Offset(cx, size.height - 20), axisPaint);

    // Riemann rectangles
    if (showRiemann) {
      final dx = (b - a) / rectangles;
      for (int i = 0; i < rectangles; i++) {
        final x = a + (i + 0.5) * dx;
        final y = f(x, param1, param2);
        if (!y.isFinite || y < 0) continue;

        final r = Rect.fromLTRB(
          toSX(a + i * dx),
          toSY(y),
          toSX(a + (i + 1) * dx),
          cy,
        );
        canvas.drawRect(r, Paint()..color = color.withValues(alpha: 0.2));
        canvas.drawRect(
          r,
          Paint()
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 0.5,
        );
      }
    }

    // Fill area
    final fillPath = Path();
    fillPath.moveTo(toSX(a), cy);
    for (double x = a; x <= b; x += (b - a) / 100) {
      final y = f(x, param1, param2);
      if (y.isFinite) fillPath.lineTo(toSX(x), toSY(y.clamp(-100, 100)));
    }
    fillPath.lineTo(toSX(b), cy);
    fillPath.close();
    canvas.drawPath(fillPath, Paint()..color = color.withValues(alpha: 0.15));

    // Curve
    final curvePath = Path();
    bool started = false;
    for (double x = a; x <= b; x += (b - a) / 100) {
      final y = f(x, param1, param2);
      if (!y.isFinite) continue;
      if (!started) {
        curvePath.moveTo(toSX(x), toSY(y));
        started = true;
      } else {
        curvePath.lineTo(toSX(x), toSY(y));
      }
    }
    canvas.drawPath(
      curvePath,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
  }

  void _paintPolar(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // Find max r for scaling
    double maxR = 1;
    for (double t = bounds[0]; t <= bounds[1]; t += 0.1) {
      final r = f(t, param1, param2);
      if (r.isFinite && r > maxR) maxR = r;
    }
    final scale = math.min(size.width, size.height) * 0.35 / maxR;

    // Draw polar curve
    final path = Path();
    bool started = false;
    for (double t = bounds[0]; t <= bounds[1]; t += 0.02) {
      final r = f(t, param1, param2);
      if (!r.isFinite || r < 0) continue;
      final px = cx + r * scale * math.cos(t);
      final py = cy - r * scale * math.sin(t);
      if (!started) {
        path.moveTo(px, py);
        started = true;
      } else {
        path.lineTo(px, py);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.25));
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Radial lines for Riemann
    if (showRiemann) {
      final dt = (bounds[1] - bounds[0]) / rectangles;
      for (int i = 0; i < rectangles; i++) {
        final t = bounds[0] + i * dt;
        final r = f(t, param1, param2);
        if (!r.isFinite || r < 0) continue;
        final px = cx + r * scale * math.cos(t);
        final py = cy - r * scale * math.sin(t);
        canvas.drawLine(
          Offset(cx, cy),
          Offset(px, py),
          Paint()..color = color.withValues(alpha: 0.3),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _Area2DPainter old) =>
      old.param1 != param1 ||
      old.param2 != param2 ||
      old.rectangles != rectangles ||
      old.showRiemann != showRiemann;
}
