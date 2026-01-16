import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Visualizer for vector fields: divergence, curl, and line integrals.
class VectorFieldVisualizer extends StatefulWidget {
  const VectorFieldVisualizer({super.key});

  @override
  State<VectorFieldVisualizer> createState() => _VectorFieldVisualizerState();
}

class _VectorFieldVisualizerState extends State<VectorFieldVisualizer>
    with SingleTickerProviderStateMixin {
  // Field type
  int _fieldType = 0; // 0: radial, 1: rotational, 2: source, 3: saddle

  // Mode: 0 = field, 1 = divergence, 2 = curl
  int _mode = 0;

  // Animation for particle flow
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(_controller);
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        // Field selector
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
                      label: Text(_getFieldLabel(i)),
                      selected: _fieldType == i,
                      onSelected: (s) {
                        if (s) setState(() => _fieldType = i);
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
              ButtonSegment(value: 0, label: Text('Field')),
              ButtonSegment(value: 1, label: Text('Div')),
              ButtonSegment(value: 2, label: Text('Curl')),
            ],
            selected: {_mode},
            onSelectionChanged: (set) => setState(() => _mode = set.first),
          ),
        ),

        const SizedBox(height: 8),

        // Visualization
        SizedBox(
          height: 280,
          child: AnimatedBuilder(
            animation: _animation,
            builder: (context, _) {
              return CustomPaint(
                painter: _VectorFieldPainter(
                  fieldType: _fieldType,
                  mode: _mode,
                  t: _animation.value,
                  accentColor: theme.colorScheme.primary,
                  textColor: theme.colorScheme.onSurface,
                ),
                child: const SizedBox.expand(),
              );
            },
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
                  'F(x,y) = ${_getFieldFormula(_fieldType)}',
                  style: theme.textTheme.titleSmall,
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildMetric('∇·F', _getDivergence(_fieldType), theme),
                    _buildMetric('∇×F', _getCurl(_fieldType), theme),
                  ],
                ),
                const SizedBox(height: 8),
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

  Widget _buildMetric(String label, String value, ThemeData theme) {
    return Column(
      children: [
        Text(label, style: theme.textTheme.bodySmall),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }

  String _getFieldLabel(int type) {
    switch (type) {
      case 0:
        return 'Radial';
      case 1:
        return 'Rotational';
      case 2:
        return 'Source';
      case 3:
        return 'Saddle';
      default:
        return '';
    }
  }

  String _getFieldFormula(int type) {
    switch (type) {
      case 0:
        return '(x, y)';
      case 1:
        return '(-y, x)';
      case 2:
        return '(x, y)/r';
      case 3:
        return '(x, -y)';
      default:
        return '';
    }
  }

  String _getDivergence(int type) {
    switch (type) {
      case 0:
        return '2';
      case 1:
        return '0';
      case 2:
        return '1/r';
      case 3:
        return '0';
      default:
        return '';
    }
  }

  String _getCurl(int type) {
    switch (type) {
      case 0:
        return '0';
      case 1:
        return '2';
      case 2:
        return '0';
      case 3:
        return '0';
      default:
        return '';
    }
  }

  String _getModeDescription(int mode) {
    switch (mode) {
      case 0:
        return 'Vector field: arrows show direction and magnitude.';
      case 1:
        return 'Divergence: red = source (∇·F > 0), blue = sink (∇·F < 0).';
      case 2:
        return 'Curl: circles show rotation. Larger = more rotation.';
      default:
        return '';
    }
  }
}

class _VectorFieldPainter extends CustomPainter {
  final int fieldType;
  final int mode;
  final double t;
  final Color accentColor;
  final Color textColor;

  _VectorFieldPainter({
    required this.fieldType,
    required this.mode,
    required this.t,
    required this.accentColor,
    required this.textColor,
  });

  (double, double) _field(double x, double y) {
    switch (fieldType) {
      case 0: // Radial
        return (x, y);
      case 1: // Rotational
        return (-y, x);
      case 2: // Source (normalized)
        final r = math.sqrt(x * x + y * y);
        if (r < 0.1) return (0, 0);
        return (x / r, y / r);
      case 3: // Saddle
        return (x, -y);
      default:
        return (0, 0);
    }
  }

  double _divergence(double x, double y) {
    switch (fieldType) {
      case 0:
        return 2;
      case 1:
        return 0;
      case 2:
        final r = math.sqrt(x * x + y * y);
        return r > 0.1 ? 1 / r : 0;
      case 3:
        return 0;
      default:
        return 0;
    }
  }

  double _curl(double x, double y) {
    switch (fieldType) {
      case 0:
        return 0;
      case 1:
        return 2;
      case 2:
        return 0;
      case 3:
        return 0;
      default:
        return 0;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = math.min(size.width, size.height) / 5;

    // Draw grid
    _drawGrid(canvas, size, center, scale);

    switch (mode) {
      case 0:
        _drawVectorField(canvas, center, scale);
        break;
      case 1:
        _drawDivergence(canvas, center, scale);
        break;
      case 2:
        _drawCurl(canvas, center, scale);
        break;
    }

    // Draw axes
    _drawAxes(canvas, size, center);
  }

  void _drawVectorField(Canvas canvas, Offset center, double scale) {
    for (double x = -2; x <= 2; x += 0.5) {
      for (double y = -2; y <= 2; y += 0.5) {
        final (fx, fy) = _field(x, y);
        final mag = math.sqrt(fx * fx + fy * fy);
        if (mag < 0.01) continue;

        // Color based on magnitude
        final hue = (mag * 60).clamp(0.0, 240.0);
        final color = HSVColor.fromAHSV(1, hue, 0.8, 0.9).toColor();

        final arrowPaint = Paint()
          ..color = color
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke;

        // Normalize
        final arrowLen = math.min(mag * 15, 25.0);
        final nx = fx / mag * arrowLen;
        final ny = fy / mag * arrowLen;

        final start = Offset(center.dx + x * scale, center.dy - y * scale);
        final end = Offset(start.dx + nx, start.dy - ny);

        canvas.drawLine(start, end, arrowPaint);

        // Arrowhead
        final angle = math.atan2(-ny, nx);
        final headSize = 5.0;
        canvas.drawLine(
          end,
          Offset(
            end.dx - headSize * math.cos(angle - 0.5),
            end.dy - headSize * math.sin(angle - 0.5),
          ),
          arrowPaint,
        );
        canvas.drawLine(
          end,
          Offset(
            end.dx - headSize * math.cos(angle + 0.5),
            end.dy - headSize * math.sin(angle + 0.5),
          ),
          arrowPaint,
        );
      }
    }
  }

  void _drawDivergence(Canvas canvas, Offset center, double scale) {
    for (double x = -2; x <= 2; x += 0.4) {
      for (double y = -2; y <= 2; y += 0.4) {
        final div = _divergence(x, y);
        final color = div > 0
            ? Colors.red.withValues(alpha: (div / 3).clamp(0.1, 0.8))
            : Colors.blue.withValues(alpha: (-div / 3).clamp(0.1, 0.8));

        final pos = Offset(center.dx + x * scale, center.dy - y * scale);
        canvas.drawCircle(pos, 8, Paint()..color = color);
      }
    }
  }

  void _drawCurl(Canvas canvas, Offset center, double scale) {
    for (double x = -2; x <= 2; x += 0.6) {
      for (double y = -2; y <= 2; y += 0.6) {
        final curl = _curl(x, y);
        if (curl.abs() < 0.01) continue;

        final pos = Offset(center.dx + x * scale, center.dy - y * scale);
        final radius = curl.abs() * 8;

        final paint = Paint()
          ..color = curl > 0 ? Colors.green : Colors.purple
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke;

        // Draw rotation arc
        final startAngle = t * 2 * math.pi;
        canvas.drawArc(
          Rect.fromCircle(center: pos, radius: radius),
          startAngle,
          math.pi * 1.5,
          false,
          paint,
        );

        // Arrow on arc
        final arrowAngle = startAngle + math.pi * 1.5;
        final arrowPos = Offset(
          pos.dx + radius * math.cos(arrowAngle),
          pos.dy + radius * math.sin(arrowAngle),
        );
        final tangent = curl > 0
            ? arrowAngle + math.pi / 2
            : arrowAngle - math.pi / 2;
        canvas.drawLine(
          arrowPos,
          Offset(
            arrowPos.dx + 5 * math.cos(tangent - 0.5),
            arrowPos.dy + 5 * math.sin(tangent - 0.5),
          ),
          paint,
        );
      }
    }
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
  bool shouldRepaint(covariant _VectorFieldPainter oldDelegate) {
    return fieldType != oldDelegate.fieldType ||
        mode != oldDelegate.mode ||
        t != oldDelegate.t;
  }
}
