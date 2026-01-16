import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/animated_background.dart';
import '../../widgets/parameter_slider.dart';

/// Visualizer for √(u² + a²) forms - appears in many integrals
class SqrtSumSquaresScreen extends StatefulWidget {
  const SqrtSumSquaresScreen({super.key});

  @override
  State<SqrtSumSquaresScreen> createState() => _SqrtSumSquaresScreenState();
}

class _SqrtSumSquaresScreenState extends State<SqrtSumSquaresScreen> {
  double _a = 1.5;
  double _u = 2.0;

  double get _hypotenuse => math.sqrt(_u * _u + _a * _a);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBackground(
        category: 'radicals',
        child: SafeArea(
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
                          Text('√(u² + a²)', style: AppTheme.headingMedium),
                          Text(
                            'Hypotenuse of right triangle',
                            style: AppTheme.bodyMedium.copyWith(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Visualization
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    decoration: AppTheme.glassCard(
                      borderColor: AppTheme.accentGreen,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: CustomPaint(
                        painter: _TrianglePainter(a: _a, u: _u),
                        size: Size.infinite,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Values & Explanation
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(20),
                decoration: AppTheme.glassCard(
                  borderColor: AppTheme.accentGreen,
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
                          description: 'constant',
                        ),
                        _ValueCard(
                          label: 'u',
                          value: _u.toStringAsFixed(2),
                          color: AppTheme.accentPink,
                          description: 'variable',
                        ),
                        _ValueCard(
                          label: '√(u²+a²)',
                          value: _hypotenuse.toStringAsFixed(2),
                          color: AppTheme.accentGreen,
                          description: 'result',
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _ExplanationCard(
                      icon: Icons.lightbulb,
                      title: 'What happens when you change u?',
                      content: _u < _a
                          ? 'u < a: The hypotenuse is closer to a (a dominates)'
                          : _u > 2 * _a
                          ? 'u >> a: The hypotenuse ≈ u (u dominates)'
                          : 'u ≈ a: Both terms contribute equally',
                      color: AppTheme.accentYellow,
                    ),
                    const SizedBox(height: 12),
                    _ExplanationCard(
                      icon: Icons.calculate,
                      title: 'Common integral:',
                      content:
                          '∫ √(u² + a²) du = (u/2)√(u²+a²) + (a²/2)ln|u + √(u²+a²)| + C',
                      color: AppTheme.accentPurple,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Sliders
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    ParameterSlider(
                      label: 'Constant a (vertical leg)',
                      value: _a,
                      min: 0.5,
                      max: 3.0,
                      accentColor: AppTheme.accentCyan,
                      onChanged: (v) => setState(() => _a = v),
                    ),
                    const SizedBox(height: 8),
                    ParameterSlider(
                      label: 'Variable u (horizontal leg)',
                      value: _u,
                      min: 0.0,
                      max: 4.0,
                      accentColor: AppTheme.accentPink,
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
    );
  }
}

class _ValueCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final String description;

  const _ValueCard({
    required this.label,
    required this.value,
    required this.color,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: AppTheme.mathFont.copyWith(color: color, fontSize: 16),
        ),
        Text(value, style: AppTheme.mathFont.copyWith(fontSize: 22)),
        Text(description, style: AppTheme.bodyMedium.copyWith(fontSize: 10)),
      ],
    );
  }
}

class _ExplanationCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String content;
  final Color color;

  const _ExplanationCard({
    required this.icon,
    required this.title,
    required this.content,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.bodyMedium.copyWith(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
                Text(
                  content,
                  style: AppTheme.bodyMedium.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TrianglePainter extends CustomPainter {
  final double a;
  final double u;

  _TrianglePainter({required this.a, required this.u});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = size.width / 10;

    // Draw grid
    final gridPaint = Paint()
      ..color = AppTheme.textSecondary.withValues(alpha: 0.1)
      ..strokeWidth = 1;
    for (double i = -5; i <= 5; i++) {
      canvas.drawLine(
        Offset(center.dx + i * scale, 0),
        Offset(center.dx + i * scale, size.height),
        gridPaint,
      );
      canvas.drawLine(
        Offset(0, center.dy - i * scale),
        Offset(size.width, center.dy - i * scale),
        gridPaint,
      );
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

    // Triangle vertices
    final origin = center;
    final pointU = Offset(center.dx + u * scale, center.dy);
    final pointH = Offset(center.dx + u * scale, center.dy - a * scale);

    // Draw legs
    // Horizontal (u)
    final uPaint = Paint()
      ..color = AppTheme.accentPink
      ..strokeWidth = 4;
    canvas.drawLine(origin, pointU, uPaint);

    // Vertical (a)
    final aPaint = Paint()
      ..color = AppTheme.accentCyan
      ..strokeWidth = 4;
    canvas.drawLine(pointU, pointH, aPaint);

    // Hypotenuse (√(u² + a²))
    final hypPaint = Paint()
      ..color = AppTheme.accentGreen
      ..strokeWidth = 4;
    canvas.drawLine(origin, pointH, hypPaint);

    // Right angle marker
    final rightAngleSize = 10.0;
    final raPaint = Paint()
      ..color = AppTheme.textSecondary
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawRect(
      Rect.fromLTWH(
        pointU.dx - rightAngleSize,
        pointU.dy - rightAngleSize,
        rightAngleSize,
        rightAngleSize,
      ),
      raPaint,
    );

    // Labels
    _drawLabel(
      canvas,
      'u',
      Offset((origin.dx + pointU.dx) / 2, origin.dy + 20),
      AppTheme.accentPink,
    );
    _drawLabel(
      canvas,
      'a',
      Offset(pointU.dx + 15, (pointU.dy + pointH.dy) / 2),
      AppTheme.accentCyan,
    );
    _drawLabel(
      canvas,
      '√(u²+a²)',
      Offset(
        (origin.dx + pointH.dx) / 2 - 30,
        (origin.dy + pointH.dy) / 2 - 10,
      ),
      AppTheme.accentGreen,
    );

    // Draw vertices
    final vertexPaint = Paint()..style = PaintingStyle.fill;
    vertexPaint.color = AppTheme.textPrimary;
    canvas.drawCircle(origin, 6, vertexPaint);
    canvas.drawCircle(pointU, 6, vertexPaint);
    canvas.drawCircle(pointH, 8, vertexPaint);
  }

  void _drawLabel(Canvas canvas, String text, Offset position, Color color) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, position);
  }

  @override
  bool shouldRepaint(covariant _TrianglePainter oldDelegate) {
    return oldDelegate.a != a || oldDelegate.u != u;
  }
}
