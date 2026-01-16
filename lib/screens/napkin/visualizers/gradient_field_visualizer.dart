import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Visualizer for gradient fields and partial derivatives.
class GradientFieldVisualizer extends StatefulWidget {
  const GradientFieldVisualizer({super.key});

  @override
  State<GradientFieldVisualizer> createState() =>
      _GradientFieldVisualizerState();
}

class _GradientFieldVisualizerState extends State<GradientFieldVisualizer> {
  // Function type
  int _functionType = 0; // 0: x²+y², 1: xy, 2: sin(x)cos(y), 3: x²-y²

  // View point for cross-section
  double _crossX = 0.5;
  final double _crossY = 0.0;

  // Mode: 0 = gradient field, 1 = level curves, 2 = cross-section
  int _mode = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        // Function selector
        Padding(
          padding: const EdgeInsets.all(12),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (int i = 0; i < 4; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(_getFunctionLabel(i)),
                      selected: _functionType == i,
                      onSelected: (s) {
                        if (s) setState(() => _functionType = i);
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),

        // Mode selector
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: SegmentedButton<int>(
            segments: const [
              ButtonSegment(value: 0, label: Text('Gradient')),
              ButtonSegment(value: 1, label: Text('Level')),
              ButtonSegment(value: 2, label: Text('Slice')),
            ],
            selected: {_mode},
            onSelectionChanged: (set) => setState(() => _mode = set.first),
          ),
        ),

        const SizedBox(height: 8),

        // Visualization
        SizedBox(
          height: 280,
          child: CustomPaint(
            painter: _GradientFieldPainter(
              functionType: _functionType,
              mode: _mode,
              crossX: _crossX,
              crossY: _crossY,
              accentColor: theme.colorScheme.primary,
              textColor: theme.colorScheme.onSurface,
            ),
            child: const SizedBox.expand(),
          ),
        ),

        // Cross-section controls (only for slice mode)
        if (_mode == 2)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                Row(
                  children: [
                    const Text('x = '),
                    Expanded(
                      child: Slider(
                        value: _crossX,
                        min: -2,
                        max: 2,
                        onChanged: (v) => setState(() => _crossX = v),
                      ),
                    ),
                    SizedBox(
                      width: 40,
                      child: Text(_crossX.toStringAsFixed(1)),
                    ),
                  ],
                ),
                Text(
                  '∂f/∂y at x=${_crossX.toStringAsFixed(1)}: slope of blue curve',
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontStyle: FontStyle.italic,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),

        // Info panel
        Padding(
          padding: const EdgeInsets.all(12),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  'f(x,y) = ${_getFunctionLabel(_functionType)}',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Text(
                  _getModeDescription(_mode),
                  style: theme.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _getFunctionLabel(int type) {
    switch (type) {
      case 0:
        return 'x² + y²';
      case 1:
        return 'xy';
      case 2:
        return 'sin(x)cos(y)';
      case 3:
        return 'x² - y²';
      default:
        return '';
    }
  }

  String _getModeDescription(int mode) {
    switch (mode) {
      case 0:
        return 'Gradient vectors point toward steepest ascent.\nLonger arrows = steeper slope.';
      case 1:
        return 'Level curves connect points of equal value.\nGradient is perpendicular to level curves.';
      case 2:
        return 'Cross-section shows f as a function of y.\nSlope = partial derivative ∂f/∂y.';
      default:
        return '';
    }
  }
}

class _GradientFieldPainter extends CustomPainter {
  final int functionType;
  final int mode;
  final double crossX;
  final double crossY;
  final Color accentColor;
  final Color textColor;

  _GradientFieldPainter({
    required this.functionType,
    required this.mode,
    required this.crossX,
    required this.crossY,
    required this.accentColor,
    required this.textColor,
  });

  double _f(double x, double y) {
    switch (functionType) {
      case 0:
        return x * x + y * y;
      case 1:
        return x * y;
      case 2:
        return math.sin(x) * math.cos(y);
      case 3:
        return x * x - y * y;
      default:
        return 0;
    }
  }

  (double, double) _gradient(double x, double y) {
    const h = 0.01;
    final fx = (_f(x + h, y) - _f(x - h, y)) / (2 * h);
    final fy = (_f(x, y + h) - _f(x, y - h)) / (2 * h);
    return (fx, fy);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = math.min(size.width, size.height) / 5;

    // Draw grid
    _drawGrid(canvas, size, center, scale);

    switch (mode) {
      case 0:
        _drawGradientField(canvas, center, scale);
        break;
      case 1:
        _drawLevelCurves(canvas, center, scale);
        break;
      case 2:
        _drawCrossSection(canvas, size, center, scale);
        break;
    }

    // Draw axes
    _drawAxes(canvas, size, center);
  }

  void _drawGradientField(Canvas canvas, Offset center, double scale) {
    final arrowPaint = Paint()
      ..color = accentColor
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    for (double x = -2; x <= 2; x += 0.5) {
      for (double y = -2; y <= 2; y += 0.5) {
        final (gx, gy) = _gradient(x, y);
        final mag = math.sqrt(gx * gx + gy * gy);
        if (mag < 0.01) continue;

        // Normalize and scale
        final arrowLen = math.min(mag * 10, 20.0);
        final nx = gx / mag * arrowLen;
        final ny = gy / mag * arrowLen;

        final start = Offset(center.dx + x * scale, center.dy - y * scale);
        final end = Offset(start.dx + nx, start.dy - ny);

        canvas.drawLine(start, end, arrowPaint);

        // Arrowhead
        final angle = math.atan2(-ny, nx);
        final headSize = 4.0;
        final head1 = Offset(
          end.dx - headSize * math.cos(angle - 0.5),
          end.dy - headSize * math.sin(angle - 0.5),
        );
        final head2 = Offset(
          end.dx - headSize * math.cos(angle + 0.5),
          end.dy - headSize * math.sin(angle + 0.5),
        );
        canvas.drawLine(end, head1, arrowPaint);
        canvas.drawLine(end, head2, arrowPaint);
      }
    }
  }

  void _drawLevelCurves(Canvas canvas, Offset center, double scale) {
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.red,
      Colors.purple,
    ];

    for (int i = 0; i < 5; i++) {
      final c = (i - 2) * 0.5;
      final paint = Paint()
        ..color = colors[i]
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;

      final path = Path();
      bool first = true;

      // March around looking for level curve
      for (double theta = 0; theta <= 2 * math.pi; theta += 0.05) {
        // Search along ray from origin
        for (double r = 0.1; r < 2.5; r += 0.1) {
          final x = r * math.cos(theta);
          final y = r * math.sin(theta);
          final val = _f(x, y);
          if ((val - c).abs() < 0.15) {
            final px = center.dx + x * scale;
            final py = center.dy - y * scale;
            if (first) {
              path.moveTo(px, py);
              first = false;
            } else {
              path.lineTo(px, py);
            }
            break;
          }
        }
      }

      canvas.drawPath(path, paint);
    }
  }

  void _drawCrossSection(
    Canvas canvas,
    Size size,
    Offset center,
    double scale,
  ) {
    // Draw vertical line at x = crossX
    final linePaint = Paint()
      ..color = accentColor.withValues(alpha: 0.5)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final xPos = center.dx + crossX * scale;
    canvas.drawLine(Offset(xPos, 0), Offset(xPos, size.height), linePaint);

    // Draw f(crossX, y) curve
    final curvePaint = Paint()
      ..color = Colors.blue
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final path = Path();
    bool first = true;
    for (double py = 0; py < size.height; py += 2) {
      final y = -(py - center.dy) / scale;
      final f = _f(crossX, y);
      final fx = center.dx + f * scale * 0.5;
      if (first) {
        path.moveTo(fx, py);
        first = false;
      } else {
        path.lineTo(fx, py);
      }
    }
    canvas.drawPath(path, curvePaint);
  }

  void _drawGrid(Canvas canvas, Size size, Offset center, double scale) {
    final paint = Paint()
      ..color = textColor.withValues(alpha: 0.1)
      ..strokeWidth = 1;

    for (double i = -3; i <= 3; i++) {
      final x = center.dx + i * scale;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);

      final y = center.dy + i * scale;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  void _drawAxes(Canvas canvas, Size size, Offset center) {
    final axisPaint = Paint()
      ..color = textColor.withValues(alpha: 0.5)
      ..strokeWidth = 1.5;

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
  }

  @override
  bool shouldRepaint(covariant _GradientFieldPainter oldDelegate) {
    return functionType != oldDelegate.functionType ||
        mode != oldDelegate.mode ||
        crossX != oldDelegate.crossX;
  }
}
