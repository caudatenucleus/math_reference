import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Interactive visualizer for affine varieties.
/// Shows solution sets of polynomial equations.
class VarietyVisualizer extends StatefulWidget {
  const VarietyVisualizer({super.key});

  @override
  State<VarietyVisualizer> createState() => _VarietyVisualizerState();
}

enum VarietyType { circle, ellipse, hyperbola, parabola, cusp, node }

class _VarietyVisualizerState extends State<VarietyVisualizer> {
  VarietyType _selectedVariety = VarietyType.circle;

  String get _equation {
    switch (_selectedVariety) {
      case VarietyType.circle:
        return 'x² + y² = 1';
      case VarietyType.ellipse:
        return 'x² + 4y² = 1';
      case VarietyType.hyperbola:
        return 'x² - y² = 1';
      case VarietyType.parabola:
        return 'y = x²';
      case VarietyType.cusp:
        return 'y² = x³ (cusp at origin)';
      case VarietyType.node:
        return 'y² = x³ + x² (node at origin)';
    }
  }

  // Returns true if point is on variety (within tolerance)
  bool _isOnVariety(double x, double y) {
    const tol = 0.05;
    switch (_selectedVariety) {
      case VarietyType.circle:
        return (x * x + y * y - 1).abs() < tol;
      case VarietyType.ellipse:
        return (x * x + 4 * y * y - 1).abs() < tol;
      case VarietyType.hyperbola:
        return (x * x - y * y - 1).abs() < tol;
      case VarietyType.parabola:
        return (y - x * x).abs() < tol;
      case VarietyType.cusp:
        return (y * y - x * x * x).abs() < tol;
      case VarietyType.node:
        return (y * y - x * x * x - x * x).abs() < tol;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accentPurple.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          // Visualization
          SizedBox(
            height: 250,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: CustomPaint(
                size: Size.infinite,
                painter: _VarietyPainter(
                  varietyType: _selectedVariety,
                  isOnVariety: _isOnVariety,
                ),
              ),
            ),
          ),

          // Controls
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surfaceDark.withValues(alpha: 0.5),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(16),
              ),
            ),
            child: Column(
              children: [
                Text('Affine Variety V(f)', style: AppTheme.headingSmall),
                const SizedBox(height: 4),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.accentPurple.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _equation,
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.accentPurple,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Variety selector
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: VarietyType.values.map((v) {
                    final isSelected = _selectedVariety == v;
                    return ChoiceChip(
                      label: Text(_label(v)),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) setState(() => _selectedVariety = v);
                      },
                      selectedColor: AppTheme.accentPurple,
                      backgroundColor: AppTheme.surfaceDark,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.black : Colors.white70,
                        fontSize: 11,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _label(VarietyType v) {
    switch (v) {
      case VarietyType.circle:
        return 'Circle';
      case VarietyType.ellipse:
        return 'Ellipse';
      case VarietyType.hyperbola:
        return 'Hyperbola';
      case VarietyType.parabola:
        return 'Parabola';
      case VarietyType.cusp:
        return 'Cusp';
      case VarietyType.node:
        return 'Node';
    }
  }
}

class _VarietyPainter extends CustomPainter {
  final VarietyType varietyType;
  final bool Function(double, double) isOnVariety;

  _VarietyPainter({required this.varietyType, required this.isOnVariety});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = 80.0;

    // Draw grid
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..strokeWidth = 1;

    for (int i = -3; i <= 3; i++) {
      canvas.drawLine(
        Offset(center.dx + i * scale, 0),
        Offset(center.dx + i * scale, size.height),
        gridPaint,
      );
      canvas.drawLine(
        Offset(0, center.dy + i * scale),
        Offset(size.width, center.dy + i * scale),
        gridPaint,
      );
    }

    // Draw axes
    canvas.drawLine(
      Offset(0, center.dy),
      Offset(size.width, center.dy),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.3)
        ..strokeWidth = 2,
    );
    canvas.drawLine(
      Offset(center.dx, 0),
      Offset(center.dx, size.height),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.3)
        ..strokeWidth = 2,
    );

    // Draw variety by plotting points
    final varietyPaint = Paint()
      ..color = AppTheme.accentPurple
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    _drawVarietyCurve(canvas, size, center, scale, varietyPaint);
  }

  void _drawVarietyCurve(
    Canvas canvas,
    Size size,
    Offset center,
    double scale,
    Paint paint,
  ) {
    // Use parametric or implicit plotting
    switch (varietyType) {
      case VarietyType.circle:
        canvas.drawCircle(center, scale, paint);
        break;
      case VarietyType.ellipse:
        canvas.drawOval(
          Rect.fromCenter(center: center, width: 2 * scale, height: scale),
          paint,
        );
        break;
      case VarietyType.hyperbola:
        _drawParametric(
          canvas,
          center,
          scale,
          (t) {
            // cosh(t) = (e^t + e^-t) / 2, sinh(t) = (e^t - e^-t) / 2
            final expT = math.exp(t);
            final expNegT = math.exp(-t);
            return [(expT + expNegT) / 2, (expT - expNegT) / 2];
          },
          -2,
          2,
          paint,
        );
        _drawParametric(
          canvas,
          center,
          scale,
          (t) {
            final expT = math.exp(t);
            final expNegT = math.exp(-t);
            return [-(expT + expNegT) / 2, (expT - expNegT) / 2];
          },
          -2,
          2,
          paint,
        );
        break;
      case VarietyType.parabola:
        _drawParametric(
          canvas,
          center,
          scale,
          (t) {
            return [t, t * t];
          },
          -1.5,
          1.5,
          paint,
        );
        break;
      case VarietyType.cusp:
        _drawParametric(
          canvas,
          center,
          scale,
          (t) {
            return [t * t, t * t * t];
          },
          -1.2,
          1.2,
          paint,
        );
        break;
      case VarietyType.node:
        _drawParametric(
          canvas,
          center,
          scale,
          (t) {
            return [t * t - 1, t * (t * t - 1)];
          },
          -1.5,
          1.5,
          paint,
        );
        break;
    }
  }

  void _drawParametric(
    Canvas canvas,
    Offset center,
    double scale,
    List<double> Function(double) curve,
    double tMin,
    double tMax,
    Paint paint,
  ) {
    final path = Path();
    bool first = true;

    for (double t = tMin; t <= tMax; t += 0.02) {
      final p = curve(t);
      if (!p[0].isFinite || !p[1].isFinite) {
        first = true;
        continue;
      }

      final screenPos = Offset(
        center.dx + p[0] * scale,
        center.dy - p[1] * scale,
      );

      if (first) {
        path.moveTo(screenPos.dx, screenPos.dy);
        first = false;
      } else {
        path.lineTo(screenPos.dx, screenPos.dy);
      }
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _VarietyPainter oldDelegate) {
    return oldDelegate.varietyType != varietyType;
  }
}
