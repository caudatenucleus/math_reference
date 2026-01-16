import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/animated_background.dart';
import '../../widgets/parameter_slider.dart';

/// Intuitive Series Visualizer - Build understanding from scratch with visual analogies
class SeriesVisualizerScreen extends StatefulWidget {
  const SeriesVisualizerScreen({super.key});

  @override
  State<SeriesVisualizerScreen> createState() => _SeriesVisualizerScreenState();
}

class _SeriesVisualizerScreenState extends State<SeriesVisualizerScreen>
    with SingleTickerProviderStateMixin {
  int _seriesIndex = 0;
  int _nTerms = 5;
  double _x = 0.5;
  int _viewMode = 0; // 0=Graphs, 1=Terms, 2=Visual
  late AnimationController _animController;
  bool _animating = false;

  final List<_Series> _seriesList = [
    // Geometric - easiest to understand intuitively
    _Series(
      name: 'Geometric',
      description: '1 + r + r² + r³ + ... = 1/(1-r)',
      intuition:
          'Like dividing a pizza: take half, then half of that, then half again...',
      icon: '🍕',
      actual: (r) => r.abs() < 1 ? 1 / (1 - r) : double.infinity,
      term: (r, n) => math.pow(r, n).toDouble(),
      termName: (n) => 'r^$n',
      convergesForAll: false,
      radiusOfConvergence: 1,
    ),
    _Series(
      name: 'Harmonic',
      description: '1 + 1/2 + 1/3 + 1/4 + ... → ∞',
      intuition:
          'DIVERGES! Adding 1/n forever grows without bound, just very slowly.',
      icon: '∞',
      actual: (_) => double.infinity,
      term: (_, n) => n == 0 ? 1 : 1 / n,
      termName: (n) => '1/$n',
      convergesForAll: false,
      radiusOfConvergence: 0,
    ),
    _Series(
      name: 'p-Series (p=2)',
      description: '1 + 1/4 + 1/9 + 1/16 + ... = π²/6',
      intuition:
          'CONVERGES! Squaring in denominator makes terms shrink fast enough.',
      icon: '✓',
      actual: (_) => math.pi * math.pi / 6,
      term: (_, n) => n == 0 ? 1 : 1 / (n * n),
      termName: (n) => '1/$n²',
      convergesForAll: true,
      radiusOfConvergence: double.infinity,
    ),
    _Series(
      name: 'Taylor: eˣ',
      description: 'eˣ = 1 + x + x²/2! + x³/3! + ...',
      intuition:
          'Factorial in denominator grows SO fast that this converges for ALL x!',
      icon: 'e',
      actual: (x) => math.exp(x),
      term: (x, n) => (math.pow(x, n) / _factorial(n)).toDouble(),
      termName: (n) => 'x^$n/$n!',
      convergesForAll: true,
      radiusOfConvergence: double.infinity,
    ),
    _Series(
      name: 'Taylor: sin(x)',
      description: 'sin(x) = x - x³/3! + x⁵/5! - ...',
      intuition: 'Alternating signs create wave pattern. Odd powers only!',
      icon: '∿',
      actual: (x) => math.sin(x),
      term: (x, n) {
        if (n % 2 == 0) return 0;
        final k = (n - 1) ~/ 2;
        return (math.pow(-1, k) * math.pow(x, n) / _factorial(n)).toDouble();
      },
      termName: (n) => n % 2 == 0 ? '0' : '(-1)^${(n - 1) ~/ 2}·x^$n/$n!',
      convergesForAll: true,
      radiusOfConvergence: double.infinity,
    ),
    _Series(
      name: 'Taylor: cos(x)',
      description: 'cos(x) = 1 - x²/2! + x⁴/4! - ...',
      intuition:
          'Like sin but with EVEN powers. Starts at 1, oscillates around.',
      icon: '∾',
      actual: (x) => math.cos(x),
      term: (x, n) => n % 2 == 1
          ? 0
          : (math.pow(-1, n ~/ 2) * math.pow(x, n) / _factorial(n)).toDouble(),
      termName: (n) => n % 2 == 1 ? '0' : '(-1)^${n ~/ 2}·x^$n/$n!',
      convergesForAll: true,
      radiusOfConvergence: double.infinity,
    ),
    _Series(
      name: 'Taylor: ln(1+x)',
      description: 'ln(1+x) = x - x²/2 + x³/3 - ...',
      intuition: 'Only works for -1 < x ≤ 1. Outside this, it DIVERGES!',
      icon: 'ln',
      actual: (x) => x > -1 ? math.log(1 + x) : double.nan,
      term: (x, n) =>
          n == 0 ? 0 : (math.pow(-1, n + 1) * math.pow(x, n) / n).toDouble(),
      termName: (n) => '(-1)^${n + 1}·x^$n/$n',
      convergesForAll: false,
      radiusOfConvergence: 1,
    ),
  ];

  static double _factorial(int n) {
    double result = 1;
    for (int i = 2; i <= n; i++) {
      result *= i;
    }
    return result;
  }

  double _partialSum(int n, double x) {
    double sum = 0;
    for (int i = 0; i <= n; i++) {
      sum += _seriesList[_seriesIndex].term(x, i);
    }
    return sum;
  }

  List<double> _getTerms(int n, double x) {
    return List.generate(n + 1, (i) => _seriesList[_seriesIndex].term(x, i));
  }

  @override
  void initState() {
    super.initState();
    _animController =
        AnimationController(vsync: this, duration: const Duration(seconds: 3))
          ..addListener(() {
            if (_animating) {
              setState(() {
                _nTerms = (1 + _animController.value * 19).round().clamp(1, 20);
              });
            }
          });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _toggleAnimation() {
    setState(() {
      _animating = !_animating;
      if (_animating) {
        _animController.repeat();
      } else {
        _animController.stop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final series = _seriesList[_seriesIndex];
    final actualValue = series.actual(_x);
    final approxValue = _partialSum(_nTerms, _x);
    final error = (actualValue - approxValue).abs();
    final terms = _getTerms(_nTerms, _x);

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
                          Text(
                            'Series from Scratch',
                            style: AppTheme.headingSmall,
                          ),
                          Text(
                            'Build intuition step-by-step',
                            style: AppTheme.bodyMedium.copyWith(fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        _animating ? Icons.pause : Icons.play_arrow,
                        color: AppTheme.accentCyan,
                      ),
                      onPressed: _toggleAnimation,
                    ),
                  ],
                ),
              ),

              // Series selector
              SizedBox(
                height: 45,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: _seriesList.length,
                  itemBuilder: (ctx, i) {
                    final s = _seriesList[i];
                    final selected = i == _seriesIndex;
                    return GestureDetector(
                      onTap: () => setState(() => _seriesIndex = i),
                      child: Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppTheme.accentPink.withValues(alpha: 0.2)
                              : AppTheme.cardDark.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: selected
                                ? AppTheme.accentPink
                                : Colors.transparent,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(s.icon, style: const TextStyle(fontSize: 16)),
                            const SizedBox(width: 4),
                            Text(
                              s.name,
                              style: TextStyle(
                                color: selected
                                    ? AppTheme.accentPink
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

              const SizedBox(height: 8),

              // View mode tabs
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _ModeTab(
                    label: 'Graphs',
                    icon: Icons.show_chart,
                    selected: _viewMode == 0,
                    onTap: () => setState(() => _viewMode = 0),
                  ),
                  const SizedBox(width: 8),
                  _ModeTab(
                    label: 'Terms',
                    icon: Icons.list,
                    selected: _viewMode == 1,
                    onTap: () => setState(() => _viewMode = 1),
                  ),
                  const SizedBox(width: 8),
                  _ModeTab(
                    label: 'Visual',
                    icon: Icons.pie_chart,
                    selected: _viewMode == 2,
                    onTap: () => setState(() => _viewMode = 2),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              // Main visualization area
              Expanded(
                flex: 3,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: AppTheme.glassCard(
                    borderColor: AppTheme.accentPink,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: _viewMode == 0
                        ? _GraphView(
                            series: series,
                            nTerms: _nTerms,
                            x: _x,
                            partialSum: _partialSum,
                          )
                        : _viewMode == 1
                        ? _TermsView(terms: terms, series: series, x: _x)
                        : _VisualView(
                            terms: terms,
                            series: series,
                            partialSum: _partialSum(_nTerms, _x),
                            actual: actualValue,
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // Partial sums graph (always visible)
              Expanded(
                flex: 2,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: AppTheme.glassCard(
                    borderColor: AppTheme.accentGreen,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: CustomPaint(
                      painter: _PartialSumsPainter(
                        partialSums: List.generate(
                          _nTerms + 1,
                          (n) => _partialSum(n, _x),
                        ),
                        actual: actualValue,
                        nTerms: _nTerms,
                      ),
                      size: Size.infinite,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // Info + Controls
              Expanded(
                flex: 2,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    children: [
                      // Intuition card
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.accentYellow.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Text(
                              series.icon,
                              style: const TextStyle(fontSize: 24),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    series.description,
                                    style: AppTheme.mathFont.copyWith(
                                      fontSize: 11,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    series.intuition,
                                    style: AppTheme.bodyMedium.copyWith(
                                      fontSize: 10,
                                      color: AppTheme.accentYellow,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 8),

                      // Values row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _ValueChip('n=$_nTerms', AppTheme.accentPink),
                          _ValueChip(
                            'S_n=${approxValue.isFinite ? approxValue.toStringAsFixed(4) : "∞"}',
                            AppTheme.accentCyan,
                          ),
                          _ValueChip(
                            'Actual=${actualValue.isFinite ? actualValue.toStringAsFixed(4) : "∞"}',
                            AppTheme.accentGreen,
                          ),
                          _ValueChip(
                            'Error=${error.isFinite ? error.toStringAsExponential(1) : "∞"}',
                            error < 0.01
                                ? AppTheme.accentGreen
                                : AppTheme.accentPink,
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // Sliders
                      ParameterSlider(
                        label: 'Terms (n)',
                        value: _nTerms.toDouble(),
                        min: 1,
                        max: 20,
                        divisions: 19,
                        accentColor: AppTheme.accentPink,
                        onChanged: (v) => setState(() => _nTerms = v.round()),
                      ),
                      const SizedBox(height: 4),
                      ParameterSlider(
                        label: 'x value',
                        value: _x,
                        min: series.convergesForAll ? -3 : -0.95,
                        max: series.convergesForAll ? 3 : 0.95,
                        accentColor: AppTheme.accentCyan,
                        onChanged: (v) => setState(() => _x = v),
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

// Helper Widgets
class _ModeTab extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  const _ModeTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? AppTheme.accentCyan.withValues(alpha: 0.2)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: selected
                ? AppTheme.accentCyan
                : AppTheme.textSecondary.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 14,
              color: selected ? AppTheme.accentCyan : AppTheme.textSecondary,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: selected ? AppTheme.accentCyan : AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ValueChip extends StatelessWidget {
  final String text;
  final Color color;
  const _ValueChip(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 9,
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

// Graph View - Shows actual vs approximation
class _GraphView extends StatelessWidget {
  final _Series series;
  final int nTerms;
  final double x;
  final double Function(int, double) partialSum;
  const _GraphView({
    required this.series,
    required this.nTerms,
    required this.x,
    required this.partialSum,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _FunctionGraphPainter(
        actual: series.actual,
        approximation: (xVal) => partialSum(nTerms, xVal),
        currentX: x,
        convergesForAll: series.convergesForAll,
        radius: series.radiusOfConvergence,
      ),
      size: Size.infinite,
    );
  }
}

// Terms View - Shows individual terms as bars
class _TermsView extends StatelessWidget {
  final List<double> terms;
  final _Series series;
  final double x;
  const _TermsView({
    required this.terms,
    required this.series,
    required this.x,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Column(
        children: [
          Text(
            'Individual Terms',
            style: AppTheme.headingSmall.copyWith(
              fontSize: 12,
              color: AppTheme.accentPink,
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: ListView.builder(
              itemCount: terms.length,
              itemBuilder: (ctx, i) {
                final t = terms[i];
                final maxAbs = terms.map((e) => e.abs()).fold(0.0, math.max);
                final width = maxAbs > 0
                    ? (t.abs() / maxAbs * 100).clamp(0.0, 100.0)
                    : 0.0;
                final isPositive = t >= 0;
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 25,
                        child: Text(
                          'a$i',
                          style: const TextStyle(
                            fontSize: 9,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Stack(
                          children: [
                            Container(
                              height: 16,
                              decoration: BoxDecoration(
                                color: AppTheme.cardDark.withValues(alpha: 0.3),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            Align(
                              alignment: isPositive
                                  ? Alignment.centerLeft
                                  : Alignment.centerRight,
                              child: Container(
                                height: 16,
                                width: width,
                                decoration: BoxDecoration(
                                  color: isPositive
                                      ? AppTheme.accentGreen.withValues(
                                          alpha: 0.6,
                                        )
                                      : AppTheme.accentPink.withValues(
                                          alpha: 0.6,
                                        ),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: 50,
                        child: Text(
                          t.toStringAsFixed(3),
                          style: const TextStyle(fontSize: 9),
                          textAlign: TextAlign.right,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Visual View - Pizza/Blocks analogy
class _VisualView extends StatelessWidget {
  final List<double> terms;
  final _Series series;
  final double partialSum;
  final double actual;
  const _VisualView({
    required this.terms,
    required this.series,
    required this.partialSum,
    required this.actual,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _PizzaPainter(
        terms: terms,
        partialSum: partialSum,
        actual: actual,
      ),
      size: Size.infinite,
    );
  }
}

// Painters
class _FunctionGraphPainter extends CustomPainter {
  final double Function(double) actual, approximation;
  final double currentX, radius;
  final bool convergesForAll;

  _FunctionGraphPainter({
    required this.actual,
    required this.approximation,
    required this.currentX,
    required this.convergesForAll,
    required this.radius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final scaleX = size.width / 8;
    final scaleY = size.height / 6;

    // Axes
    canvas.drawLine(
      Offset(0, cy),
      Offset(size.width, cy),
      Paint()..color = AppTheme.textSecondary.withValues(alpha: 0.2),
    );
    canvas.drawLine(
      Offset(cx, 0),
      Offset(cx, size.height),
      Paint()..color = AppTheme.textSecondary.withValues(alpha: 0.2),
    );

    // Actual function
    _drawFunction(
      canvas,
      size,
      actual,
      AppTheme.accentGreen,
      cx,
      cy,
      scaleX,
      scaleY,
      2,
    );

    // Approximation
    _drawFunction(
      canvas,
      size,
      approximation,
      AppTheme.accentCyan,
      cx,
      cy,
      scaleX,
      scaleY,
      2.5,
    );

    // Current point
    final px = cx + currentX * scaleX;
    final py = cy - approximation(currentX).clamp(-10, 10) * scaleY;
    canvas.drawCircle(Offset(px, py), 6, Paint()..color = AppTheme.textPrimary);

    // Legend
    _drawLegend(canvas, Offset(10, 10), 'Actual', AppTheme.accentGreen);
    _drawLegend(canvas, Offset(10, 25), 'Approx', AppTheme.accentCyan);
  }

  void _drawFunction(
    Canvas canvas,
    Size size,
    double Function(double) f,
    Color color,
    double cx,
    double cy,
    double sx,
    double sy,
    double strokeWidth,
  ) {
    final path = Path();
    bool started = false;
    for (double x = -4; x <= 4; x += 0.05) {
      final y = f(x);
      if (y.isFinite && y.abs() < 10) {
        final px = cx + x * sx;
        final py = cy - y * sy;
        if (px >= 0 && px <= size.width && py >= 0 && py <= size.height) {
          if (!started) {
            path.moveTo(px, py);
            started = true;
          } else {
            path.lineTo(px, py);
          }
        }
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = strokeWidth
        ..style = PaintingStyle.stroke,
    );
  }

  void _drawLegend(Canvas canvas, Offset pos, String text, Color color) {
    canvas.drawRect(
      Rect.fromLTWH(pos.dx, pos.dy, 10, 10),
      Paint()..color = color,
    );
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: AppTheme.textSecondary, fontSize: 9),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(pos.dx + 14, pos.dy));
  }

  @override
  bool shouldRepaint(covariant _FunctionGraphPainter old) =>
      old.currentX != currentX;
}

class _PartialSumsPainter extends CustomPainter {
  final List<double> partialSums;
  final double actual;
  final int nTerms;

  _PartialSumsPainter({
    required this.partialSums,
    required this.actual,
    required this.nTerms,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final padding = 30.0;
    final graphW = size.width - 2 * padding;
    final graphH = size.height - 2 * padding;

    // Find range
    double minY = actual.isFinite ? actual : 0;
    double maxY = actual.isFinite ? actual : 0;
    for (final s in partialSums) {
      if (s.isFinite) {
        if (s < minY) minY = s;
        if (s > maxY) maxY = s;
      }
    }
    if (minY == maxY) {
      minY -= 1;
      maxY += 1;
    }
    final rangeY = maxY - minY;
    minY -= rangeY * 0.1;
    maxY += rangeY * 0.1;

    // Axes
    canvas.drawLine(
      Offset(padding, size.height - padding),
      Offset(size.width - padding, size.height - padding),
      Paint()..color = AppTheme.textSecondary.withValues(alpha: 0.2),
    );
    canvas.drawLine(
      Offset(padding, padding),
      Offset(padding, size.height - padding),
      Paint()..color = AppTheme.textSecondary.withValues(alpha: 0.2),
    );

    // Title
    final titlePainter = TextPainter(
      text: TextSpan(
        text: 'Partial Sums S_n converging to limit',
        style: TextStyle(color: AppTheme.accentGreen, fontSize: 10),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    titlePainter.paint(canvas, Offset(padding + 5, 5));

    // Actual line
    if (actual.isFinite) {
      final y =
          size.height - padding - (actual - minY) / (maxY - minY) * graphH;
      canvas.drawLine(
        Offset(padding, y),
        Offset(size.width - padding, y),
        Paint()
          ..color = AppTheme.accentGreen
          ..strokeWidth = 1.5,
      );
    }

    // Partial sum points
    for (int i = 0; i < partialSums.length; i++) {
      final s = partialSums[i];
      if (!s.isFinite) continue;
      final x = padding + (i / nTerms) * graphW;
      final y = size.height - padding - (s - minY) / (maxY - minY) * graphH;
      canvas.drawCircle(Offset(x, y), 4, Paint()..color = AppTheme.accentCyan);
      if (i > 0) {
        final prevS = partialSums[i - 1];
        if (prevS.isFinite) {
          final prevX = padding + ((i - 1) / nTerms) * graphW;
          final prevY =
              size.height - padding - (prevS - minY) / (maxY - minY) * graphH;
          canvas.drawLine(
            Offset(prevX, prevY),
            Offset(x, y),
            Paint()
              ..color = AppTheme.accentCyan.withValues(alpha: 0.5)
              ..strokeWidth = 1,
          );
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PartialSumsPainter old) => old.nTerms != nTerms;
}

class _PizzaPainter extends CustomPainter {
  final List<double> terms;
  final double partialSum, actual;

  _PizzaPainter({
    required this.terms,
    required this.partialSum,
    required this.actual,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final radius = math.min(size.width, size.height) * 0.35;

    // If geometric-like, draw as stacking blocks
    double totalPositive = 0;
    for (final t in terms) {
      if (t > 0) totalPositive += t;
    }
    if (totalPositive <= 0) totalPositive = 1;

    double currentAngle = -math.pi / 2;
    for (int i = 0; i < terms.length; i++) {
      final t = terms[i];
      if (t.abs() < 0.001) continue;
      final sweep = (t.abs() / totalPositive) * 2 * math.pi;
      final color = HSLColor.fromAHSL(1, (i * 30) % 360, 0.7, 0.5).toColor();

      // Draw pie slice
      final path = Path()
        ..moveTo(cx, cy)
        ..arcTo(
          Rect.fromCircle(center: Offset(cx, cy), radius: radius),
          currentAngle,
          sweep,
          false,
        )
        ..close();
      canvas.drawPath(path, Paint()..color = color);
      canvas.drawPath(
        path,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );

      currentAngle += sweep;
    }

    // Center label
    final label = 'Sum = ${partialSum.toStringAsFixed(2)}';
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: AppTheme.mathFont.copyWith(fontSize: 12),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(cx - tp.width / 2, cy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant _PizzaPainter old) =>
      old.partialSum != partialSum;
}

// Data class
class _Series {
  final String name, description, intuition, icon;
  final double Function(double) actual;
  final double Function(double, int) term;
  final String Function(int) termName;
  final bool convergesForAll;
  final double radiusOfConvergence;

  const _Series({
    required this.name,
    required this.description,
    required this.intuition,
    required this.icon,
    required this.actual,
    required this.term,
    required this.termName,
    required this.convergesForAll,
    required this.radiusOfConvergence,
  });
}
