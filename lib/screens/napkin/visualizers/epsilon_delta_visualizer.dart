import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Interactive ε-δ game visualizer for continuity.
/// Users adjust ε and see the required δ response.
class EpsilonDeltaVisualizer extends StatefulWidget {
  const EpsilonDeltaVisualizer({super.key});

  @override
  State<EpsilonDeltaVisualizer> createState() => _EpsilonDeltaVisualizerState();
}

class _EpsilonDeltaVisualizerState extends State<EpsilonDeltaVisualizer> {
  double _epsilon = 0.5;
  double _delta = 0.5;
  final double _pointA = 1.0;

  // Function: f(x) = x²
  double _f(double x) => x * x;

  // For x², if |x - a| < δ, then |x² - a²| < ε
  // |x² - a²| = |x-a||x+a| < δ(2a + δ) < ε
  // So δ < (-a + sqrt(a² + ε)) approximately
  double get _requiredDelta {
    // For f(x) = x² at point a:
    // δ = min(1, ε / (2|a| + 1))
    return math.min(1, _epsilon / (2 * _pointA.abs() + 1));
  }

  bool get _isValidDelta => _delta <= _requiredDelta;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Visualization
        Container(
          height: 180,
          decoration: BoxDecoration(
            color: AppTheme.surfaceDark,
            borderRadius: BorderRadius.circular(12),
          ),
          child: CustomPaint(
            size: Size.infinite,
            painter: _EpsilonDeltaPainter(
              f: _f,
              pointA: _pointA,
              epsilon: _epsilon,
              delta: _delta,
              isValid: _isValidDelta,
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Status
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: _isValidDelta
                ? AppTheme.accentGreen.withValues(alpha: 0.2)
                : Colors.red.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _isValidDelta ? Icons.check_circle : Icons.error,
                color: _isValidDelta ? AppTheme.accentGreen : Colors.red,
                size: 18,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  _isValidDelta
                      ? 'δ works! |x-$_pointA| < δ ⟹ |f(x)-f($_pointA)| < ε'
                      : 'δ too large! Try δ ≤ ${_requiredDelta.toStringAsFixed(2)}',
                  style: AppTheme.bodyMedium.copyWith(
                    color: _isValidDelta ? AppTheme.accentGreen : Colors.red,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Epsilon slider
        Row(
          children: [
            SizedBox(
              width: 80,
              child: Text(
                'ε = ${_epsilon.toStringAsFixed(2)}',
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.accentOrange,
                  fontSize: 12,
                ),
              ),
            ),
            Expanded(
              child: Slider(
                value: _epsilon,
                min: 0.1,
                max: 1.5,
                onChanged: (v) => setState(() => _epsilon = v),
                activeColor: AppTheme.accentOrange,
              ),
            ),
          ],
        ),

        // Delta slider
        Row(
          children: [
            SizedBox(
              width: 80,
              child: Text(
                'δ = ${_delta.toStringAsFixed(2)}',
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.accentCyan,
                  fontSize: 12,
                ),
              ),
            ),
            Expanded(
              child: Slider(
                value: _delta,
                min: 0.05,
                max: 1.0,
                onChanged: (v) => setState(() => _delta = v),
                activeColor: AppTheme.accentCyan,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _EpsilonDeltaPainter extends CustomPainter {
  final double Function(double) f;
  final double pointA;
  final double epsilon;
  final double delta;
  final bool isValid;

  _EpsilonDeltaPainter({
    required this.f,
    required this.pointA,
    required this.epsilon,
    required this.delta,
    required this.isValid,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final margin = 30.0;
    final plotW = size.width - 2 * margin;
    final plotH = size.height - 2 * margin;

    // Coordinate transform: x in [0, 2], y in [0, 4]
    Offset toScreen(double x, double y) {
      return Offset(
        margin + (x / 2.5) * plotW,
        size.height - margin - (y / 4) * plotH,
      );
    }

    // Draw epsilon band (horizontal)
    final fA = f(pointA);
    final epsBandTop = toScreen(0, fA + epsilon);
    final epsBandBot = toScreen(2.5, fA - epsilon);
    canvas.drawRect(
      Rect.fromPoints(epsBandTop, epsBandBot),
      Paint()..color = AppTheme.accentOrange.withValues(alpha: 0.2),
    );

    // Draw delta band (vertical)
    final deltaBandLeft = toScreen(pointA - delta, 0);
    final deltaBandRight = toScreen(pointA + delta, 4);
    canvas.drawRect(
      Rect.fromPoints(deltaBandLeft, deltaBandRight),
      Paint()..color = AppTheme.accentCyan.withValues(alpha: 0.2),
    );

    // Draw function curve
    final curvePaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path();
    bool first = true;
    for (double x = 0; x <= 2.5; x += 0.05) {
      final pos = toScreen(x, f(x));
      if (first) {
        path.moveTo(pos.dx, pos.dy);
        first = false;
      } else {
        path.lineTo(pos.dx, pos.dy);
      }
    }
    canvas.drawPath(path, curvePaint);

    // Draw point a
    final pointPos = toScreen(pointA, fA);
    canvas.drawCircle(
      pointPos,
      6,
      Paint()..color = isValid ? AppTheme.accentGreen : Colors.red,
    );

    // Axes
    canvas.drawLine(
      toScreen(0, 0),
      toScreen(2.5, 0),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.3)
        ..strokeWidth = 1,
    );
    canvas.drawLine(
      toScreen(0, 0),
      toScreen(0, 4),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.3)
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant _EpsilonDeltaPainter oldDelegate) {
    return oldDelegate.epsilon != epsilon ||
        oldDelegate.delta != delta ||
        oldDelegate.isValid != isValid;
  }
}
