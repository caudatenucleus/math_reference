import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Visualizer for double integrals and iterated integration.
class DoubleIntegralVisualizer extends StatefulWidget {
  const DoubleIntegralVisualizer({super.key});

  @override
  State<DoubleIntegralVisualizer> createState() =>
      _DoubleIntegralVisualizerState();
}

class _DoubleIntegralVisualizerState extends State<DoubleIntegralVisualizer> {
  // Function type
  int _functionType = 0; // 0: 1, 1: x, 2: x+y, 3: x²+y²

  // Region type
  int _regionType = 0; // 0: rectangle, 1: disk, 2: triangle

  // Integration mode
  int _mode = 0; // 0: volume, 1: dx first, 2: dy first

  // Slices for visualization
  int _slices = 8;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        // Function selector
        Padding(
          padding: const EdgeInsets.all(8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                const Text('f = ', style: TextStyle(fontSize: 12)),
                for (int i = 0; i < 4; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: ChoiceChip(
                      label: Text(
                        _getFunctionLabel(i),
                        style: const TextStyle(fontSize: 11),
                      ),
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

        // Region selector
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              const Text('Region: ', style: TextStyle(fontSize: 12)),
              for (int i = 0; i < 3; i++)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: ChoiceChip(
                    label: Text(
                      _getRegionLabel(i),
                      style: const TextStyle(fontSize: 11),
                    ),
                    selected: _regionType == i,
                    onSelected: (s) {
                      if (s) setState(() => _regionType = i);
                    },
                  ),
                ),
            ],
          ),
        ),

        const SizedBox(height: 4),

        // Visualization
        SizedBox(
          height: 220,
          child: CustomPaint(
            painter: _DoubleIntegralPainter(
              functionType: _functionType,
              regionType: _regionType,
              mode: _mode,
              slices: _slices,
              accentColor: theme.colorScheme.primary,
              textColor: theme.colorScheme.onSurface,
            ),
            child: const SizedBox.expand(),
          ),
        ),

        // Mode selector
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: SegmentedButton<int>(
            segments: const [
              ButtonSegment(
                value: 0,
                label: Text('Volume', style: TextStyle(fontSize: 11)),
              ),
              ButtonSegment(
                value: 1,
                label: Text('∫dx∫dy', style: TextStyle(fontSize: 11)),
              ),
              ButtonSegment(
                value: 2,
                label: Text('∫dy∫dx', style: TextStyle(fontSize: 11)),
              ),
            ],
            selected: {_mode},
            onSelectionChanged: (set) => setState(() => _mode = set.first),
          ),
        ),

        // Slices slider
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              const Text('Slices: ', style: TextStyle(fontSize: 12)),
              Expanded(
                child: Slider(
                  value: _slices.toDouble(),
                  min: 4,
                  max: 20,
                  divisions: 16,
                  onChanged: (v) => setState(() => _slices = v.round()),
                ),
              ),
              Text('$_slices'),
            ],
          ),
        ),

        // Result
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 12),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Text(
                '∬ ${_getFunctionLabel(_functionType)} dA',
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 4),
              Text(
                '≈ ${_computeIntegral().toStringAsFixed(3)}',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _getFunctionLabel(int type) {
    switch (type) {
      case 0:
        return '1';
      case 1:
        return 'x';
      case 2:
        return 'x+y';
      case 3:
        return 'x²+y²';
      default:
        return '';
    }
  }

  String _getRegionLabel(int type) {
    switch (type) {
      case 0:
        return '□';
      case 1:
        return '○';
      case 2:
        return '△';
      default:
        return '';
    }
  }

  double _f(double x, double y) {
    switch (_functionType) {
      case 0:
        return 1;
      case 1:
        return x;
      case 2:
        return x + y;
      case 3:
        return x * x + y * y;
      default:
        return 0;
    }
  }

  bool _inRegion(double x, double y) {
    switch (_regionType) {
      case 0: // Rectangle [0,1] x [0,1]
        return x >= 0 && x <= 1 && y >= 0 && y <= 1;
      case 1: // Disk x² + y² ≤ 1
        return x * x + y * y <= 1;
      case 2: // Triangle x,y ≥ 0, x+y ≤ 1
        return x >= 0 && y >= 0 && x + y <= 1;
      default:
        return false;
    }
  }

  double _computeIntegral() {
    double sum = 0;
    final n = 50;
    final dx = 2.0 / n;
    final dy = 2.0 / n;

    for (int i = 0; i < n; i++) {
      for (int j = 0; j < n; j++) {
        final x = -1 + (i + 0.5) * dx;
        final y = -1 + (j + 0.5) * dy;
        if (_inRegion(x, y)) {
          sum += _f(x, y) * dx * dy;
        }
      }
    }
    return sum;
  }
}

class _DoubleIntegralPainter extends CustomPainter {
  final int functionType;
  final int regionType;
  final int mode;
  final int slices;
  final Color accentColor;
  final Color textColor;

  _DoubleIntegralPainter({
    required this.functionType,
    required this.regionType,
    required this.mode,
    required this.slices,
    required this.accentColor,
    required this.textColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = math.min(size.width, size.height) / 4;

    // Draw grid
    _drawGrid(canvas, size, center, scale);

    // Draw region
    _drawRegion(canvas, center, scale);

    // Draw integration visualization
    if (mode == 1) {
      _drawXSlices(canvas, center, scale);
    } else if (mode == 2) {
      _drawYSlices(canvas, center, scale);
    }

    // Draw axes
    _drawAxes(canvas, size, center);
  }

  void _drawRegion(Canvas canvas, Offset center, double scale) {
    final paint = Paint()
      ..color = accentColor.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = accentColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    Path path;

    switch (regionType) {
      case 0: // Rectangle
        final rect = Rect.fromLTRB(
          center.dx,
          center.dy - scale,
          center.dx + scale,
          center.dy,
        );
        canvas.drawRect(rect, paint);
        canvas.drawRect(rect, borderPaint);
        break;

      case 1: // Disk
        canvas.drawCircle(center, scale, paint);
        canvas.drawCircle(center, scale, borderPaint);
        break;

      case 2: // Triangle
        path = Path()
          ..moveTo(center.dx, center.dy)
          ..lineTo(center.dx + scale, center.dy)
          ..lineTo(center.dx, center.dy - scale)
          ..close();
        canvas.drawPath(path, paint);
        canvas.drawPath(path, borderPaint);
        break;
    }
  }

  void _drawXSlices(Canvas canvas, Offset center, double scale) {
    final slicePaint = Paint()
      ..color = Colors.blue.withValues(alpha: 0.5)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < slices; i++) {
      final x = (i + 0.5) / slices;
      if (regionType == 1) {
        // For disk
        final xMapped = -1 + x * 2;
        if (xMapped.abs() < 1) {
          final yMax = math.sqrt(1 - xMapped * xMapped);
          canvas.drawLine(
            Offset(center.dx + xMapped * scale, center.dy - yMax * scale),
            Offset(center.dx + xMapped * scale, center.dy + yMax * scale),
            slicePaint,
          );
        }
      } else {
        // Rectangle or triangle
        final px = center.dx + x * scale;
        double yMin = center.dy;
        double yMax = center.dy - scale;
        if (regionType == 2) {
          yMax = center.dy - (1 - x) * scale;
        }
        canvas.drawLine(Offset(px, yMin), Offset(px, yMax), slicePaint);
      }
    }
  }

  void _drawYSlices(Canvas canvas, Offset center, double scale) {
    final slicePaint = Paint()
      ..color = Colors.red.withValues(alpha: 0.5)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (int i = 0; i < slices; i++) {
      final y = (i + 0.5) / slices;
      if (regionType == 1) {
        // For disk
        final yMapped = -1 + y * 2;
        if (yMapped.abs() < 1) {
          final xMax = math.sqrt(1 - yMapped * yMapped);
          canvas.drawLine(
            Offset(center.dx - xMax * scale, center.dy - yMapped * scale),
            Offset(center.dx + xMax * scale, center.dy - yMapped * scale),
            slicePaint,
          );
        }
      } else {
        // Rectangle or triangle
        final py = center.dy - y * scale;
        double xMin = center.dx;
        double xMax = center.dx + scale;
        if (regionType == 2) {
          xMax = center.dx + (1 - y) * scale;
        }
        canvas.drawLine(Offset(xMin, py), Offset(xMax, py), slicePaint);
      }
    }
  }

  void _drawGrid(Canvas canvas, Size size, Offset center, double scale) {
    final paint = Paint()
      ..color = textColor.withValues(alpha: 0.1)
      ..strokeWidth = 1;

    for (double i = -2; i <= 2; i++) {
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
  bool shouldRepaint(covariant _DoubleIntegralPainter oldDelegate) {
    return functionType != oldDelegate.functionType ||
        regionType != oldDelegate.regionType ||
        mode != oldDelegate.mode ||
        slices != oldDelegate.slices;
  }
}
