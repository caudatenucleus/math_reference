import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/animated_background.dart';
import '../../widgets/parameter_slider.dart';

/// Visualize radicals like √(a² - u²) as circle area
class CircleAreaScreen extends StatefulWidget {
  const CircleAreaScreen({super.key});

  @override
  State<CircleAreaScreen> createState() => _CircleAreaScreenState();
}

class _CircleAreaScreenState extends State<CircleAreaScreen>
    with SingleTickerProviderStateMixin {
  double _a = 2.0; // Circle radius
  double _u = 1.0; // Current x position
  late AnimationController _animController;
  bool _animating = false;

  @override
  void initState() {
    super.initState();
    _animController =
        AnimationController(vsync: this, duration: const Duration(seconds: 2))
          ..addListener(() {
            if (_animating) {
              setState(() {
                _u = -_a + _animController.value * 2 * _a;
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

  // √(a² - u²) - semicircle
  double _sqrtValue() {
    final val = _a * _a - _u * _u;
    return val >= 0 ? math.sqrt(val) : 0;
  }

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
                          Text(
                            'Circle & Radicals',
                            style: AppTheme.headingMedium,
                          ),
                          Text(
                            '√(a² - u²) = semicircle height',
                            style: AppTheme.mathFont.copyWith(
                              color: AppTheme.accentPurple,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _toggleAnimation,
                      icon: Icon(
                        _animating ? Icons.pause : Icons.play_arrow,
                        color: AppTheme.accentPurple,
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
                      borderColor: AppTheme.accentPurple,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: CustomPaint(
                        painter: _CircleAreaPainter(a: _a, u: _u),
                        size: Size.infinite,
                      ),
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
                  borderColor: AppTheme.accentPurple,
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _ValueCard(
                          label: 'a (radius)',
                          value: _a.toStringAsFixed(2),
                          color: AppTheme.accentCyan,
                        ),
                        _ValueCard(
                          label: 'u',
                          value: _u.toStringAsFixed(2),
                          color: AppTheme.accentGreen,
                        ),
                        _ValueCard(
                          label: '√(a² - u²)',
                          value: sqrtVal.toStringAsFixed(2),
                          color: AppTheme.accentPink,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Pythagorean theorem
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppTheme.accentPurple.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.lightbulb,
                            color: AppTheme.accentYellow,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Pythagorean: u² + (√(a²-u²))² = a²',
                            style: AppTheme.mathFont.copyWith(
                              color: AppTheme.textPrimary,
                              fontSize: 14,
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
                      label: 'Radius (a)',
                      value: _a,
                      min: 1,
                      max: 3,
                      accentColor: AppTheme.accentCyan,
                      onChanged: (v) {
                        setState(() {
                          _a = v;
                          if (_u.abs() > _a) _u = _a * _u.sign;
                        });
                      },
                    ),
                    const SizedBox(height: 8),
                    ParameterSlider(
                      label: 'Position (u)',
                      value: _u,
                      min: -_a,
                      max: _a,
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
          style: AppTheme.mathFont.copyWith(color: color, fontSize: 20),
        ),
      ],
    );
  }
}

class _CircleAreaPainter extends CustomPainter {
  final double a;
  final double u;

  _CircleAreaPainter({required this.a, required this.u});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.6);
    final scale = size.width / 8;
    final radius = a * scale;

    // Draw grid
    final gridPaint = Paint()
      ..color = AppTheme.textSecondary.withValues(alpha: 0.1)
      ..strokeWidth = 1;

    for (double i = -4; i <= 4; i++) {
      final x = center.dx + i * scale;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double i = -2; i <= 4; i++) {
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

    // Draw full circle (faint)
    final circlePaint = Paint()
      ..color = AppTheme.accentPurple.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, radius, circlePaint);

    // Draw semicircle (filled)
    final semicircleFill = Paint()
      ..color = AppTheme.accentPurple.withValues(alpha: 0.15)
      ..style = PaintingStyle.fill;

    final semicirclePath = Path();
    semicirclePath.moveTo(center.dx - radius, center.dy);
    semicirclePath.arcTo(
      Rect.fromCircle(center: center, radius: radius),
      math.pi,
      -math.pi,
      false,
    );
    semicirclePath.close();
    canvas.drawPath(semicirclePath, semicircleFill);

    // Draw the semicircle curve
    final semicircleStroke = Paint()
      ..color = AppTheme.accentPurple
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final curvePath = Path();
    curvePath.moveTo(center.dx - radius, center.dy);
    curvePath.arcTo(
      Rect.fromCircle(center: center, radius: radius),
      math.pi,
      -math.pi,
      false,
    );
    canvas.drawPath(curvePath, semicircleStroke);

    // Draw point on circle
    final sqrtVal = (a * a - u * u) >= 0 ? math.sqrt(a * a - u * u) : 0;
    final pointX = center.dx + u * scale;
    final pointY = center.dy - sqrtVal * scale;

    // Draw right triangle
    final trianglePaint = Paint()
      ..color = AppTheme.accentYellow.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    final trianglePath = Path()
      ..moveTo(center.dx, center.dy)
      ..lineTo(pointX, center.dy)
      ..lineTo(pointX, pointY)
      ..close();
    canvas.drawPath(trianglePath, trianglePaint);

    // Draw triangle edges
    // u (horizontal)
    final uPaint = Paint()
      ..color = AppTheme.accentGreen
      ..strokeWidth = 3;
    canvas.drawLine(
      Offset(center.dx, center.dy),
      Offset(pointX, center.dy),
      uPaint,
    );

    // √(a²-u²) (vertical)
    final sqrtPaint = Paint()
      ..color = AppTheme.accentPink
      ..strokeWidth = 3;
    canvas.drawLine(
      Offset(pointX, center.dy),
      Offset(pointX, pointY),
      sqrtPaint,
    );

    // a (hypotenuse/radius)
    final aPaint = Paint()
      ..color = AppTheme.accentCyan
      ..strokeWidth = 3;
    canvas.drawLine(center, Offset(pointX, pointY), aPaint);

    // Draw point
    final pointPaint = Paint()
      ..color = AppTheme.textPrimary
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(pointX, pointY), 8, pointPaint);

    // Labels
    _drawLabel(
      canvas,
      'u',
      Offset((center.dx + pointX) / 2, center.dy + 15),
      AppTheme.accentGreen,
    );
    _drawLabel(
      canvas,
      '√(a²-u²)',
      Offset(pointX + 5, (center.dy + pointY) / 2),
      AppTheme.accentPink,
    );
    _drawLabel(
      canvas,
      'a',
      Offset((center.dx + pointX) / 2 - 20, (center.dy + pointY) / 2 - 10),
      AppTheme.accentCyan,
    );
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
  bool shouldRepaint(covariant _CircleAreaPainter oldDelegate) {
    return oldDelegate.a != a || oldDelegate.u != u;
  }
}
