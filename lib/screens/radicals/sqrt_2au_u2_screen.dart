import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/animated_background.dart';
import '../../widgets/parameter_slider.dart';

/// Visualizer for √(2au - u²) forms - appears in many integrals
/// This is the equation of a semicircle centered at (a, 0) with radius a
class Sqrt2auU2Screen extends StatefulWidget {
  const Sqrt2auU2Screen({super.key});

  @override
  State<Sqrt2auU2Screen> createState() => _Sqrt2auU2ScreenState();
}

class _Sqrt2auU2ScreenState extends State<Sqrt2auU2Screen> {
  double _a = 2.0;
  double _u = 2.0;

  // √(2au - u²) only defined when 0 <= u <= 2a
  double _sqrtValue() {
    final val = 2 * _a * _u - _u * _u;
    return val >= 0 ? math.sqrt(val) : 0;
  }

  bool get _isValid => _u >= 0 && _u <= 2 * _a;

  @override
  Widget build(BuildContext context) {
    final sqrtVal = _sqrtValue();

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
                          Text('√(2au - u²)', style: AppTheme.headingMedium),
                          Text(
                            'Semicircle centered at (a, 0)',
                            style: AppTheme.mathFont.copyWith(
                              color: AppTheme.accentOrange,
                              fontSize: 12,
                            ),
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
                      borderColor: AppTheme.accentOrange,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: CustomPaint(
                        painter: _SemicirclePainter(a: _a, u: _u),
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
                          label: 'u',
                          value: _u.toStringAsFixed(2),
                          color: AppTheme.accentPink,
                        ),
                        _ValueCard(
                          label: '√(2au-u²)',
                          value: _isValid
                              ? sqrtVal.toStringAsFixed(2)
                              : 'undefined',
                          color: _isValid
                              ? AppTheme.accentGreen
                              : AppTheme.textSecondary,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _ExplanationBox(
                      icon: Icons.info,
                      color: AppTheme.accentYellow,
                      content: _u == _a
                          ? '✨ At u = a, the height is MAXIMUM = a (top of semicircle)!'
                          : _u < 0.5 * _a
                          ? 'u near 0: Point is near the left edge of semicircle'
                          : _u > 1.5 * _a
                          ? 'u near 2a: Point is near the right edge of semicircle'
                          : 'Point is on the upper half of the circle',
                    ),
                    const SizedBox(height: 12),
                    _ExplanationBox(
                      icon: Icons.lightbulb,
                      color: AppTheme.accentPurple,
                      content:
                          'This is a SEMICIRCLE with center (a, 0) and radius a!\n2au - u² = a² - (u - a)² → circle equation',
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: _isValid
                            ? AppTheme.accentGreen.withValues(alpha: 0.1)
                            : AppTheme.accentPink.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _isValid ? Icons.check_circle : Icons.warning,
                            color: _isValid
                                ? AppTheme.accentGreen
                                : AppTheme.accentPink,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            _isValid
                                ? 'Valid: 0 ≤ u ≤ 2a'
                                : 'Invalid: u must be between 0 and 2a',
                            style: AppTheme.bodyMedium.copyWith(fontSize: 12),
                          ),
                        ],
                      ),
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
                      label: 'Parameter a (radius & center x-position)',
                      value: _a,
                      min: 0.5,
                      max: 3.0,
                      accentColor: AppTheme.accentCyan,
                      onChanged: (v) => setState(() => _a = v),
                    ),
                    const SizedBox(height: 8),
                    ParameterSlider(
                      label: 'Position u (0 to 2a)',
                      value: _u,
                      min: 0.0,
                      max: 2 * _a,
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

  const _ValueCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: AppTheme.mathFont.copyWith(color: color, fontSize: 14),
        ),
        const SizedBox(height: 4),
        Text(value, style: AppTheme.mathFont.copyWith(fontSize: 22)),
      ],
    );
  }
}

class _ExplanationBox extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String content;

  const _ExplanationBox({
    required this.icon,
    required this.color,
    required this.content,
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
            child: Text(
              content,
              style: AppTheme.bodyMedium.copyWith(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _SemicirclePainter extends CustomPainter {
  final double a;
  final double u;

  _SemicirclePainter({required this.a, required this.u});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.6);
    final scale = size.width / 12;

    // Draw grid
    final gridPaint = Paint()
      ..color = AppTheme.textSecondary.withValues(alpha: 0.1)
      ..strokeWidth = 1;
    for (double i = -6; i <= 6; i++) {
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

    // Draw semicircle (center at (a, 0) with radius a)
    final circleCenterX = center.dx + a * scale;
    final circleRadius = a * scale;

    // Draw full circle (faded)
    final fadedCirclePaint = Paint()
      ..color = AppTheme.accentOrange.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(
      Offset(circleCenterX, center.dy),
      circleRadius,
      fadedCirclePaint,
    );

    // Draw upper semicircle (solid)
    final semicirclePaint = Paint()
      ..color = AppTheme.accentOrange
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final arcPath = Path();
    arcPath.addArc(
      Rect.fromCircle(
        center: Offset(circleCenterX, center.dy),
        radius: circleRadius,
      ),
      math.pi,
      math.pi,
    );
    canvas.drawPath(arcPath, semicirclePaint);

    // Draw center point
    final centerPointPaint = Paint()
      ..color = AppTheme.accentCyan
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(circleCenterX, center.dy), 6, centerPointPaint);
    _drawLabel(
      canvas,
      'a',
      Offset(circleCenterX - 5, center.dy + 15),
      AppTheme.accentCyan,
    );

    // Draw origin
    canvas.drawCircle(center, 5, Paint()..color = AppTheme.textSecondary);
    _drawLabel(
      canvas,
      '0',
      Offset(center.dx - 15, center.dy + 5),
      AppTheme.textSecondary,
    );

    // Draw 2a mark
    final twoAPoint = Offset(center.dx + 2 * a * scale, center.dy);
    canvas.drawCircle(twoAPoint, 5, Paint()..color = AppTheme.accentCyan);
    _drawLabel(
      canvas,
      '2a',
      Offset(twoAPoint.dx - 10, center.dy + 15),
      AppTheme.accentCyan,
    );

    // Draw current point if valid
    if (u >= 0 && u <= 2 * a) {
      final sqrtVal = math.sqrt(2 * a * u - u * u);
      final pointX = center.dx + u * scale;
      final pointY = center.dy - sqrtVal * scale;

      // Vertical line from x-axis to point
      final verticalPaint = Paint()
        ..color = AppTheme.accentGreen
        ..strokeWidth = 3;
      canvas.drawLine(
        Offset(pointX, center.dy),
        Offset(pointX, pointY),
        verticalPaint,
      );

      // Horizontal line from origin to u
      final horzPaint = Paint()
        ..color = AppTheme.accentPink
        ..strokeWidth = 2;
      canvas.drawLine(
        Offset(center.dx, center.dy),
        Offset(pointX, center.dy),
        horzPaint,
      );

      // The point
      final pointPaint = Paint()
        ..color = AppTheme.textPrimary
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(pointX, pointY), 8, pointPaint);

      // Labels
      _drawLabel(
        canvas,
        'u',
        Offset((center.dx + pointX) / 2, center.dy + 15),
        AppTheme.accentPink,
      );
      _drawLabel(
        canvas,
        '√(2au-u²)',
        Offset(pointX + 5, (center.dy + pointY) / 2),
        AppTheme.accentGreen,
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
  bool shouldRepaint(covariant _SemicirclePainter old) =>
      old.a != a || old.u != u;
}
