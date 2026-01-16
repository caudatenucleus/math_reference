import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Visualizer for ODEs: slope fields, phase portraits, and solution curves.
class ODEVisualizer extends StatefulWidget {
  const ODEVisualizer({super.key});

  @override
  State<ODEVisualizer> createState() => _ODEVisualizerState();
}

class _ODEVisualizerState extends State<ODEVisualizer>
    with SingleTickerProviderStateMixin {
  // ODE type
  int _odeType = 0; // 0: y'=y, 1: y'=-y, 2: y'=x, 3: y'=sin(x)

  // Mode: 0 = slope field, 1 = solutions, 2 = phase portrait
  int _mode = 0;

  // Initial condition
  double _y0 = 1.0;

  // Animation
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
        // ODE selector
        Padding(
          padding: const EdgeInsets.all(8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                const Text("y' = ", style: TextStyle(fontSize: 12)),
                for (int i = 0; i < 4; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: ChoiceChip(
                      label: Text(
                        _getODELabel(i),
                        style: const TextStyle(fontSize: 11),
                      ),
                      selected: _odeType == i,
                      onSelected: (s) {
                        if (s) setState(() => _odeType = i);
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
              ButtonSegment(
                value: 0,
                label: Text('Slope', style: TextStyle(fontSize: 11)),
              ),
              ButtonSegment(
                value: 1,
                label: Text('Solutions', style: TextStyle(fontSize: 11)),
              ),
              ButtonSegment(
                value: 2,
                label: Text('Euler', style: TextStyle(fontSize: 11)),
              ),
            ],
            selected: {_mode},
            onSelectionChanged: (set) => setState(() => _mode = set.first),
          ),
        ),

        const SizedBox(height: 8),

        // Visualization
        SizedBox(
          height: 240,
          child: AnimatedBuilder(
            animation: _animation,
            builder: (context, _) {
              return CustomPaint(
                painter: _ODEPainter(
                  odeType: _odeType,
                  mode: _mode,
                  y0: _y0,
                  t: _animation.value,
                  accentColor: theme.colorScheme.primary,
                  textColor: theme.colorScheme.onSurface,
                ),
                child: const SizedBox.expand(),
              );
            },
          ),
        ),

        // Initial condition slider
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              const Text('y(0) = ', style: TextStyle(fontSize: 12)),
              Expanded(
                child: Slider(
                  value: _y0,
                  min: -2,
                  max: 2,
                  onChanged: (v) => setState(() => _y0 = v),
                ),
              ),
              SizedBox(width: 40, child: Text(_y0.toStringAsFixed(1))),
            ],
          ),
        ),

        // Info panel
        Container(
          margin: const EdgeInsets.all(8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            _getModeDescription(_mode),
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  String _getODELabel(int type) {
    switch (type) {
      case 0:
        return 'y';
      case 1:
        return '-y';
      case 2:
        return 'x';
      case 3:
        return 'sin(x)';
      default:
        return '';
    }
  }

  String _getModeDescription(int mode) {
    switch (mode) {
      case 0:
        return 'Slope field: at each point, a line segment shows the slope y\' there.';
      case 1:
        return 'Solution curves for different initial conditions follow the slope field.';
      case 2:
        return "Euler's method: step-by-step numerical approximation.";
      default:
        return '';
    }
  }
}

class _ODEPainter extends CustomPainter {
  final int odeType;
  final int mode;
  final double y0;
  final double t;
  final Color accentColor;
  final Color textColor;

  _ODEPainter({
    required this.odeType,
    required this.mode,
    required this.y0,
    required this.t,
    required this.accentColor,
    required this.textColor,
  });

  double _f(double x, double y) {
    switch (odeType) {
      case 0:
        return y; // y' = y → y = Ce^x
      case 1:
        return -y; // y' = -y → y = Ce^(-x)
      case 2:
        return x; // y' = x → y = x²/2 + C
      case 3:
        return math.sin(x); // y' = sin(x) → y = -cos(x) + C
      default:
        return 0;
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = math.min(size.width, size.height) / 6;

    // Draw grid
    _drawGrid(canvas, size, center, scale);

    // Draw based on mode
    if (mode == 0 || mode == 1) {
      _drawSlopeField(canvas, center, scale);
    }
    if (mode == 1) {
      _drawSolutionCurves(canvas, center, scale);
    }
    if (mode == 2) {
      _drawEulerMethod(canvas, center, scale);
    }

    // Draw axes
    _drawAxes(canvas, size, center);
  }

  void _drawSlopeField(Canvas canvas, Offset center, double scale) {
    final paint = Paint()
      ..color = textColor.withValues(alpha: 0.4)
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    for (double x = -3; x <= 3; x += 0.5) {
      for (double y = -3; y <= 3; y += 0.5) {
        final slope = _f(x, y);
        final angle = math.atan(slope);
        const len = 8.0;

        final px = center.dx + x * scale;
        final py = center.dy - y * scale;

        canvas.drawLine(
          Offset(px - len * math.cos(angle), py + len * math.sin(angle)),
          Offset(px + len * math.cos(angle), py - len * math.sin(angle)),
          paint,
        );
      }
    }
  }

  void _drawSolutionCurves(Canvas canvas, Offset center, double scale) {
    // Draw multiple solution curves
    final colors = [Colors.blue, Colors.green, Colors.orange, Colors.purple];
    final y0s = [y0, y0 + 1, y0 - 1, y0 * 0.5];

    for (int i = 0; i < 4; i++) {
      final paint = Paint()
        ..color = colors[i]
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;

      final path = Path();
      double y = y0s[i];
      bool first = true;

      // Forward integration
      for (double x = 0; x <= 3; x += 0.05) {
        final px = center.dx + x * scale;
        final py = center.dy - y * scale;

        if (y.abs() < 10) {
          if (first) {
            path.moveTo(px, py);
            first = false;
          } else {
            path.lineTo(px, py);
          }
        }

        // Euler step
        y += _f(x, y) * 0.05;
      }

      canvas.drawPath(path, paint);

      // Backward integration
      final pathBack = Path();
      y = y0s[i];
      first = true;

      for (double x = 0; x >= -3; x -= 0.05) {
        final px = center.dx + x * scale;
        final py = center.dy - y * scale;

        if (y.abs() < 10) {
          if (first) {
            pathBack.moveTo(px, py);
            first = false;
          } else {
            pathBack.lineTo(px, py);
          }
        }

        y -= _f(x, y) * 0.05;
      }

      canvas.drawPath(pathBack, paint);
    }
  }

  void _drawEulerMethod(Canvas canvas, Offset center, double scale) {
    final paint = Paint()
      ..color = accentColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final dotPaint = Paint()..color = accentColor;

    double y = y0;
    const h = 0.4; // Step size
    final steps = (t * 15).floor();

    final path = Path();
    path.moveTo(center.dx, center.dy - y0 * scale);

    for (int i = 0; i < steps && i < 15; i++) {
      final x = i * h;
      final px = center.dx + x * scale;
      final py = center.dy - y * scale;

      // Draw point
      canvas.drawCircle(Offset(px, py), 4, dotPaint);

      // Euler step
      final slope = _f(x, y);
      y += slope * h;

      // Draw line to next point
      final px2 = center.dx + (x + h) * scale;
      final py2 = center.dy - y * scale;
      path.lineTo(px2, py2);
    }

    canvas.drawPath(path, paint);

    // Draw exact solution for comparison
    final exactPaint = Paint()
      ..color = Colors.green.withValues(alpha: 0.5)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    final exactPath = Path();
    double ye = y0;
    for (double x = 0; x <= 6; x += 0.1) {
      final px = center.dx + x * scale;
      // Approximate exact solution
      ye = y0 * math.exp(odeType == 0 ? x : (odeType == 1 ? -x : 0));
      if (odeType == 2) ye = y0 + x * x / 2;
      if (odeType == 3) ye = y0 - math.cos(x) + 1;

      final py = center.dy - ye * scale;
      if (x == 0) {
        exactPath.moveTo(px, py);
      } else {
        exactPath.lineTo(px, py);
      }
    }
    canvas.drawPath(exactPath, exactPaint);
  }

  void _drawGrid(Canvas canvas, Size size, Offset center, double scale) {
    final paint = Paint()
      ..color = textColor.withValues(alpha: 0.1)
      ..strokeWidth = 1;

    for (double i = -4; i <= 4; i++) {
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
  bool shouldRepaint(covariant _ODEPainter oldDelegate) {
    return odeType != oldDelegate.odeType ||
        mode != oldDelegate.mode ||
        y0 != oldDelegate.y0 ||
        t != oldDelegate.t;
  }
}
