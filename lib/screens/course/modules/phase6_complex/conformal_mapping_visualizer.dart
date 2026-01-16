import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Interactive visualizer for conformal mappings.
/// Shows how analytic functions warp the complex plane while preserving angles.
class ConformalMappingVisualizer extends StatefulWidget {
  const ConformalMappingVisualizer({super.key});

  @override
  State<ConformalMappingVisualizer> createState() =>
      _ConformalMappingVisualizerState();
}

enum MappingType { identity, square, exp, reciprocal, mobius }

class _ConformalMappingVisualizerState extends State<ConformalMappingVisualizer>
    with SingleTickerProviderStateMixin {
  MappingType _selectedMapping = MappingType.square;
  double _animationProgress = 0.0;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(duration: const Duration(seconds: 2), vsync: this)
          ..addListener(() {
            setState(() {
              _animationProgress = _controller.value;
            });
          });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _animateMapping() {
    _controller.reset();
    _controller.forward();
  }

  // Complex number operations
  List<double> _multiply(List<double> a, List<double> b) {
    return [a[0] * b[0] - a[1] * b[1], a[0] * b[1] + a[1] * b[0]];
  }

  List<double> _divide(List<double> a, List<double> b) {
    double denom = b[0] * b[0] + b[1] * b[1];
    if (denom < 0.0001) return [double.infinity, double.infinity];
    return [
      (a[0] * b[0] + a[1] * b[1]) / denom,
      (a[1] * b[0] - a[0] * b[1]) / denom,
    ];
  }

  List<double> _exp(List<double> z) {
    double r = math.exp(z[0]);
    return [r * math.cos(z[1]), r * math.sin(z[1])];
  }

  // Apply the selected mapping
  List<double> _applyMapping(double x, double y) {
    switch (_selectedMapping) {
      case MappingType.identity:
        return [x, y];
      case MappingType.square:
        // z^2
        return _multiply([x, y], [x, y]);
      case MappingType.exp:
        // e^z
        return _exp([x, y]);
      case MappingType.reciprocal:
        // 1/z
        return _divide([1, 0], [x, y]);
      case MappingType.mobius:
        // (z - 1) / (z + 1)
        var num = [x - 1, y];
        var denom = [x + 1, y];
        return _divide(num, denom);
    }
  }

  String get _mappingFormula {
    switch (_selectedMapping) {
      case MappingType.identity:
        return 'f(z) = z';
      case MappingType.square:
        return 'f(z) = z²';
      case MappingType.exp:
        return 'f(z) = eᶻ';
      case MappingType.reciprocal:
        return 'f(z) = 1/z';
      case MappingType.mobius:
        return 'f(z) = (z-1)/(z+1)';
    }
  }

  String get _mappingDescription {
    switch (_selectedMapping) {
      case MappingType.identity:
        return 'The identity map. No transformation.';
      case MappingType.square:
        return 'Squares the complex number. Doubles angles, squares distances.';
      case MappingType.exp:
        return 'Complex exponential. Horizontal lines → circles, vertical lines → rays.';
      case MappingType.reciprocal:
        return 'Inversion. Maps circles/lines to circles/lines.';
      case MappingType.mobius:
        return 'Möbius transformation. Maps the unit disk to the left half-plane.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accentCyan.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          // Visualization
          SizedBox(
            height: 300,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: CustomPaint(
                size: Size.infinite,
                painter: _ConformalPainter(
                  applyMapping: _applyMapping,
                  progress: _animationProgress,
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
                // Formula display
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.accentCyan.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.accentCyan),
                  ),
                  child: Column(
                    children: [
                      Text(
                        _mappingFormula,
                        style: AppTheme.headingMedium.copyWith(
                          color: AppTheme.accentCyan,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _mappingDescription,
                        style: AppTheme.bodyMedium.copyWith(
                          color: Colors.white70,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Mapping selector
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: MappingType.values.map((m) {
                    final isSelected = _selectedMapping == m;
                    return ChoiceChip(
                      label: Text(_mappingLabel(m)),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _selectedMapping = m;
                            _controller.reset();
                          });
                        }
                      },
                      selectedColor: AppTheme.accentCyan,
                      backgroundColor: AppTheme.surfaceDark,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.black : Colors.white70,
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 12),

                // Animation button
                ElevatedButton.icon(
                  onPressed: _animateMapping,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Animate Transformation'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentCyan,
                    foregroundColor: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _mappingLabel(MappingType m) {
    switch (m) {
      case MappingType.identity:
        return 'z';
      case MappingType.square:
        return 'z²';
      case MappingType.exp:
        return 'eᶻ';
      case MappingType.reciprocal:
        return '1/z';
      case MappingType.mobius:
        return 'Möbius';
    }
  }
}

class _ConformalPainter extends CustomPainter {
  final List<double> Function(double, double) applyMapping;
  final double progress;

  _ConformalPainter({required this.applyMapping, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = 50.0;

    // Draw transformed grid
    _drawGrid(canvas, center, scale, size);
  }

  void _drawGrid(Canvas canvas, Offset center, double scale, Size size) {
    final gridPaint = Paint()
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    // Draw vertical lines
    for (double x = -3; x <= 3; x += 0.5) {
      final path = Path();
      bool first = true;

      for (double y = -3; y <= 3; y += 0.1) {
        // Interpolate between original and transformed
        final original = [x, y];
        final transformed = applyMapping(x, y);

        final current = [
          original[0] + progress * (transformed[0] - original[0]),
          original[1] + progress * (transformed[1] - original[1]),
        ];

        if (current[0].isFinite &&
            current[1].isFinite &&
            current[0].abs() < 10 &&
            current[1].abs() < 10) {
          final screenPos = Offset(
            center.dx + current[0] * scale,
            center.dy - current[1] * scale,
          );

          if (first) {
            path.moveTo(screenPos.dx, screenPos.dy);
            first = false;
          } else {
            path.lineTo(screenPos.dx, screenPos.dy);
          }
        } else {
          first = true;
        }
      }

      gridPaint.color = Colors.blue.withValues(alpha: 0.6);
      canvas.drawPath(path, gridPaint);
    }

    // Draw horizontal lines
    for (double y = -3; y <= 3; y += 0.5) {
      final path = Path();
      bool first = true;

      for (double x = -3; x <= 3; x += 0.1) {
        final original = [x, y];
        final transformed = applyMapping(x, y);

        final current = [
          original[0] + progress * (transformed[0] - original[0]),
          original[1] + progress * (transformed[1] - original[1]),
        ];

        if (current[0].isFinite &&
            current[1].isFinite &&
            current[0].abs() < 10 &&
            current[1].abs() < 10) {
          final screenPos = Offset(
            center.dx + current[0] * scale,
            center.dy - current[1] * scale,
          );

          if (first) {
            path.moveTo(screenPos.dx, screenPos.dy);
            first = false;
          } else {
            path.lineTo(screenPos.dx, screenPos.dy);
          }
        } else {
          first = true;
        }
      }

      gridPaint.color = Colors.orange.withValues(alpha: 0.6);
      canvas.drawPath(path, gridPaint);
    }

    // Draw axes
    final axisPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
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

    // Draw origin
    canvas.drawCircle(center, 4, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _ConformalPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
