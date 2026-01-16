import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/animated_background.dart';
import '../../widgets/parameter_slider.dart';

/// Interactive hyperbola visualization for x²/a² - y²/b² = 1
class HyperbolaScreen extends StatefulWidget {
  const HyperbolaScreen({super.key});

  @override
  State<HyperbolaScreen> createState() => _HyperbolaScreenState();
}

class _HyperbolaScreenState extends State<HyperbolaScreen> {
  double _a = 1.5;
  double _b = 1.5; // Added parameter b
  double _u = 2.5;

  // Solving for y: y = ± (b/a) * √(x² - a²)
  // Here u represents x for the point check
  double _yValue() {
    final val = _u * _u - _a * _a;
    if (val < 0) {
      return 0;
    }
    return (_b / _a) * math.sqrt(val);
  }

  @override
  Widget build(BuildContext context) {
    final yVal = _yValue();
    final isValid = _u.abs() >= _a;

    return Scaffold(
      body: AnimatedBackground(
        category: 'radicals',
        child: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Header
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.cardDark.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.arrow_back,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Hyperbola', style: AppTheme.headingMedium),
                            Text(
                              'x²/a² - y²/b² = 1',
                              style: AppTheme.mathFont.copyWith(
                                color: AppTheme.accentOrange,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Visualization
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    height: 350, // Fixed height for graph in scrollable view
                    decoration: AppTheme.glassCard(
                      borderColor: AppTheme.accentOrange,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: CustomPaint(
                        painter: _HyperbolaPainter(a: _a, b: _b, u: _u),
                        size: Size.infinite,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Values display
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(20),
                  decoration: AppTheme.glassCard(
                    borderColor: AppTheme.accentOrange,
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          _ValueCard(
                            label: 'a',
                            value: _a.toStringAsFixed(2),
                            color: AppTheme.accentCyan,
                          ),
                          _ValueCard(
                            label: 'b',
                            value: _b.toStringAsFixed(2),
                            color: AppTheme.accentYellow,
                          ),
                          _ValueCard(
                            label: 'u (x)',
                            value: _u.toStringAsFixed(2),
                            color: AppTheme.accentGreen,
                          ),
                          _ValueCard(
                            label: 'y',
                            value: isValid
                                ? yVal.toStringAsFixed(2)
                                : 'undefined',
                            color: isValid
                                ? AppTheme.accentPink
                                : AppTheme.textSecondary,
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Formula explanation
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isValid
                              ? AppTheme.accentOrange.withValues(alpha: 0.1)
                              : AppTheme.accentPink.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              isValid ? Icons.check_circle : Icons.warning,
                              color: isValid
                                  ? AppTheme.accentGreen
                                  : AppTheme.accentPink,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                isValid
                                    ? 'Valid: |u| ≥ a (point on hyperbola)'
                                    : 'Invalid: |u| < a (no real solution for y)',
                                style: AppTheme.bodyMedium.copyWith(
                                  fontSize: 12,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Controls
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      ParameterSlider(
                        label: 'Semimajor Axis (a)',
                        value: _a,
                        min: 0.5,
                        max: 3.0,
                        accentColor: AppTheme.accentCyan,
                        onChanged: (v) => setState(() => _a = v),
                      ),
                      const SizedBox(height: 8),
                      ParameterSlider(
                        label: 'Semiminor Axis (b)',
                        value: _b,
                        min: 0.5,
                        max: 3.0,
                        accentColor: AppTheme.accentYellow,
                        onChanged: (v) => setState(() => _b = v),
                      ),
                      const SizedBox(height: 8),
                      ParameterSlider(
                        label: 'Position u (x)',
                        value: _u,
                        min: -4.0,
                        max: 4.0,
                        accentColor: AppTheme.accentGreen,
                        onChanged: (v) => setState(() => _u = v),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ValueCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ValueCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: AppTheme.bodyMedium.copyWith(fontSize: 11)),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTheme.mathFont.copyWith(color: color, fontSize: 18),
        ),
      ],
    );
  }
}

class _HyperbolaPainter extends CustomPainter {
  final double a;
  final double b;
  final double u;

  _HyperbolaPainter({required this.a, required this.b, required this.u});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = size.width / 10;

    // Draw grid
    final gridPaint = Paint()
      ..color = AppTheme.textSecondary.withValues(alpha: 0.1)
      ..strokeWidth = 1;

    for (double i = -5; i <= 5; i++) {
      final x = center.dx + i * scale;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
      final y = center.dy - i * scale;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Draw axes
    final axisPaint = Paint()
      ..color = AppTheme.textSecondary.withValues(alpha: 0.4)
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(0, center.dy),
      Offset(size.width, center.dy),
      axisPaint,
    );
    canvas.drawLine(
      Offset(center.dx, 0),
      Offset(center.dx, size.height),
      axisPaint,
    );

    // Draw hyperbola (x²/a² - y²/b² = 1 => y = ± (b/a)√(x² - a²))
    final hyperbolaPaint = Paint()
      ..color = AppTheme.accentOrange
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final ratio = b / a;

    // Right branch
    final rightPath = Path();
    bool firstRight = true;
    for (double x = a; x <= 5; x += 0.05) {
      final y = ratio * math.sqrt(x * x - a * a);
      if (firstRight) {
        rightPath.moveTo(center.dx + x * scale, center.dy - y * scale);
        firstRight = false;
      } else {
        rightPath.lineTo(center.dx + x * scale, center.dy - y * scale);
      }
    }
    // Draw negative y for right branch
    // Re-draw or reflect? Let's redraw properly
    for (double x = 5; x >= a; x -= 0.05) {
      final y = -ratio * math.sqrt(x * x - a * a);
      rightPath.lineTo(center.dx + x * scale, center.dy - y * scale);
    }

    canvas.drawPath(rightPath, hyperbolaPaint);

    // Left branch
    final leftPath = Path();
    bool firstLeft = true;
    for (double x = -a; x >= -5; x -= 0.05) {
      final y = ratio * math.sqrt(x * x - a * a);
      if (firstLeft) {
        leftPath.moveTo(center.dx + x * scale, center.dy - y * scale);
        firstLeft = false;
      } else {
        leftPath.lineTo(center.dx + x * scale, center.dy - y * scale);
      }
    }
    for (double x = -5; x <= -a; x += 0.05) {
      final y = -ratio * math.sqrt(x * x - a * a);
      leftPath.lineTo(center.dx + x * scale, center.dy - y * scale);
    }
    canvas.drawPath(leftPath, hyperbolaPaint);

    // Draw asymptotes y = ± (b/a)x
    final asymptotePaint = Paint()
      ..color = AppTheme.textSecondary.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Draw line from x=-5 to x=5
    final y1 = (b / a) * -5;
    final y2 = (b / a) * 5;
    canvas.drawLine(
      Offset(center.dx + -5 * scale, center.dy - y1 * scale),
      Offset(center.dx + 5 * scale, center.dy - y2 * scale),
      asymptotePaint,
    );
    canvas.drawLine(
      Offset(center.dx + -5 * scale, center.dy - (-y1) * scale),
      Offset(center.dx + 5 * scale, center.dy - (-y2) * scale),
      asymptotePaint,
    );

    // Draw vertices
    final vertexPaint = Paint()
      ..color = AppTheme.accentCyan
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(center.dx + a * scale, center.dy), 6, vertexPaint);
    canvas.drawCircle(Offset(center.dx - a * scale, center.dy), 6, vertexPaint);

    // If valid, draw the point and construction
    if (u.abs() >= a) {
      final y = ratio * math.sqrt(u * u - a * a);
      final pointX = center.dx + u * scale;
      final pointY = center.dy - y * scale;

      // Draw construction lines

      // Vertical to point
      final dashedPaint = Paint()
        ..color = AppTheme.accentPink.withValues(alpha: 0.6)
        ..strokeWidth = 1.5;
      // ..style = PaintingStyle.stroke; // Dash manually if needed, or solid line

      canvas.drawLine(
        Offset(pointX, center.dy),
        Offset(pointX, pointY),
        dashedPaint,
      );

      // Draw the point
      final pointPaint = Paint()
        ..color = AppTheme.textPrimary
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(pointX, pointY), 8, pointPaint);

      // Labels
      _drawLabel(
        canvas,
        'P(u,y)',
        Offset(pointX + 10, pointY),
        AppTheme.accentPink,
      );
    }
  }

  void _drawLabel(Canvas canvas, String text, Offset position, Color color) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, position);
  }

  @override
  bool shouldRepaint(covariant _HyperbolaPainter oldDelegate) {
    return oldDelegate.a != a || oldDelegate.b != b || oldDelegate.u != u;
  }
}
