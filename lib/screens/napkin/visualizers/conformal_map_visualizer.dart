import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Visualizer for conformal mappings in complex analysis.
class ConformalMapVisualizer extends StatefulWidget {
  const ConformalMapVisualizer({super.key});

  @override
  State<ConformalMapVisualizer> createState() => _ConformalMapVisualizerState();
}

class _ConformalMapVisualizerState extends State<ConformalMapVisualizer> {
  // Map type
  int _mapType = 0; // 0: z², 1: e^z, 2: 1/z, 3: (z-a)/(1-āz)

  // Grid density
  int _gridDensity = 5;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        // Map selector
        Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (int i = 0; i < 4; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(_getMapLabel(i)),
                      selected: _mapType == i,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _mapType = i);
                        }
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),

        // Side by side visualization
        SizedBox(
          height: 280,
          child: Row(
            children: [
              // Original domain
              Expanded(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        'Domain (z-plane)',
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    Expanded(
                      child: CustomPaint(
                        painter: _DomainPainter(
                          gridDensity: _gridDensity,
                          accentColor: theme.colorScheme.primary,
                          textColor: theme.colorScheme.onSurface,
                        ),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ],
                ),
              ),

              // Arrow
              const Icon(Icons.arrow_forward, size: 32),

              // Image
              Expanded(
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        'Image (w-plane)',
                        style: theme.textTheme.titleSmall,
                      ),
                    ),
                    Expanded(
                      child: CustomPaint(
                        painter: _ImagePainter(
                          mapType: _mapType,
                          gridDensity: _gridDensity,
                          accentColor: theme.colorScheme.primary,
                          secondaryColor: theme.colorScheme.secondary,
                          textColor: theme.colorScheme.onSurface,
                        ),
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Info panel
        Padding(
          padding: const EdgeInsets.all(16),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              children: [
                Text(
                  'f(z) = ${_getMapLabel(_mapType)}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontFamily: 'serif',
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _getMapDescription(_mapType),
                  style: theme.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text('Grid density: '),
                    Expanded(
                      child: Slider(
                        value: _gridDensity.toDouble(),
                        min: 3,
                        max: 10,
                        divisions: 7,
                        onChanged: (v) =>
                            setState(() => _gridDensity = v.round()),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  String _getMapLabel(int type) {
    switch (type) {
      case 0:
        return 'z²';
      case 1:
        return 'eᶻ';
      case 2:
        return '1/z';
      case 3:
        return 'sin(z)';
      default:
        return '';
    }
  }

  String _getMapDescription(int type) {
    switch (type) {
      case 0:
        return 'Squares the complex number: doubles angles, squares magnitude.\nMaps the half-plane to the whole plane.';
      case 1:
        return 'Exponential maps vertical lines to circles,\nhorizontal lines to rays from origin.';
      case 2:
        return 'Inversion: swaps inside and outside of unit circle.\nMaps circles to circles/lines.';
      case 3:
        return 'Complex sine: oscillates along real axis,\nexponentially grows along imaginary axis.';
      default:
        return '';
    }
  }
}

class _DomainPainter extends CustomPainter {
  final int gridDensity;
  final Color accentColor;
  final Color textColor;

  _DomainPainter({
    required this.gridDensity,
    required this.accentColor,
    required this.textColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = math.min(size.width, size.height) / 4;

    // Draw grid
    _drawGrid(canvas, size, center, scale);

    // Draw colored orthogonal grid
    for (int i = -gridDensity; i <= gridDensity; i++) {
      final t = i / gridDensity * 1.5;

      // Horizontal lines (blue)
      final hPaint = Paint()
        ..color = Colors.blue.withValues(alpha: 0.7)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;

      final hPath = Path();
      hPath.moveTo(center.dx - 1.5 * scale, center.dy - t * scale);
      hPath.lineTo(center.dx + 1.5 * scale, center.dy - t * scale);
      canvas.drawPath(hPath, hPaint);

      // Vertical lines (red)
      final vPaint = Paint()
        ..color = Colors.red.withValues(alpha: 0.7)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;

      final vPath = Path();
      vPath.moveTo(center.dx + t * scale, center.dy - 1.5 * scale);
      vPath.lineTo(center.dx + t * scale, center.dy + 1.5 * scale);
      canvas.drawPath(vPath, vPaint);
    }

    // Draw axes
    _drawAxes(canvas, size, center);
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
  bool shouldRepaint(covariant _DomainPainter oldDelegate) {
    return gridDensity != oldDelegate.gridDensity;
  }
}

class _ImagePainter extends CustomPainter {
  final int mapType;
  final int gridDensity;
  final Color accentColor;
  final Color secondaryColor;
  final Color textColor;

  _ImagePainter({
    required this.mapType,
    required this.gridDensity,
    required this.accentColor,
    required this.secondaryColor,
    required this.textColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = math.min(size.width, size.height) / 4;

    // Draw grid
    _drawGrid(canvas, size, center, scale);

    // Draw transformed grid
    for (int i = -gridDensity; i <= gridDensity; i++) {
      final t = i / gridDensity * 1.5;

      // Transformed horizontal lines (blue)
      final hPaint = Paint()
        ..color = Colors.blue.withValues(alpha: 0.7)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;

      final hPath = Path();
      bool first = true;
      for (double s = -1.5; s <= 1.5; s += 0.05) {
        final x = s;
        final y = t;
        final w = _applyMap(x, y);
        final px = center.dx + w.$1 * scale;
        final py = center.dy - w.$2 * scale;

        if (px.isFinite && py.isFinite && px.abs() < 1e6 && py.abs() < 1e6) {
          if (first) {
            hPath.moveTo(px, py);
            first = false;
          } else {
            hPath.lineTo(px, py);
          }
        } else {
          first = true;
        }
      }
      canvas.drawPath(hPath, hPaint);

      // Transformed vertical lines (red)
      final vPaint = Paint()
        ..color = Colors.red.withValues(alpha: 0.7)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;

      final vPath = Path();
      first = true;
      for (double s = -1.5; s <= 1.5; s += 0.05) {
        final x = t;
        final y = s;
        final w = _applyMap(x, y);
        final px = center.dx + w.$1 * scale;
        final py = center.dy - w.$2 * scale;

        if (px.isFinite && py.isFinite && px.abs() < 1e6 && py.abs() < 1e6) {
          if (first) {
            vPath.moveTo(px, py);
            first = false;
          } else {
            vPath.lineTo(px, py);
          }
        } else {
          first = true;
        }
      }
      canvas.drawPath(vPath, vPaint);
    }

    // Draw axes
    _drawAxes(canvas, size, center);
  }

  (double, double) _applyMap(double x, double y) {
    switch (mapType) {
      case 0: // z²
        return (x * x - y * y, 2 * x * y);
      case 1: // e^z
        final r = math.exp(x);
        return (r * math.cos(y), r * math.sin(y));
      case 2: // 1/z
        final denom = x * x + y * y;
        if (denom < 0.01) return (double.infinity, double.infinity);
        return (x / denom, -y / denom);
      case 3: // sin(z)
        return (math.sin(x) * _cosh(y), math.cos(x) * _sinh(y));
      default:
        return (x, y);
    }
  }

  double _sinh(double x) => (math.exp(x) - math.exp(-x)) / 2;
  double _cosh(double x) => (math.exp(x) + math.exp(-x)) / 2;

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
  bool shouldRepaint(covariant _ImagePainter oldDelegate) {
    return mapType != oldDelegate.mapType ||
        gridDensity != oldDelegate.gridDensity;
  }
}
