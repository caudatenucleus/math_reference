import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Visualizer for phase portraits and stability of ODE systems.
class PhasePortraitVisualizer extends StatefulWidget {
  const PhasePortraitVisualizer({super.key});

  @override
  State<PhasePortraitVisualizer> createState() =>
      _PhasePortraitVisualizerState();
}

class _PhasePortraitVisualizerState extends State<PhasePortraitVisualizer>
    with SingleTickerProviderStateMixin {
  // System type
  int _systemType = 0; // 0: stable node, 1: unstable node, 2: saddle, 3: spiral

  // Animation
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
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
        // System selector
        Padding(
          padding: const EdgeInsets.all(8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (int i = 0; i < 4; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(
                        _getSystemLabel(i),
                        style: const TextStyle(fontSize: 11),
                      ),
                      selected: _systemType == i,
                      onSelected: (s) {
                        if (s) setState(() => _systemType = i);
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),

        // Phase portrait
        SizedBox(
          height: 280,
          child: AnimatedBuilder(
            animation: _animation,
            builder: (context, _) {
              return CustomPaint(
                painter: _PhasePortraitPainter(
                  systemType: _systemType,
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
        Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Text(
                _getSystemLabel(_systemType),
                style: theme.textTheme.titleSmall,
              ),
              const SizedBox(height: 4),
              Text(
                _getEigenvalueInfo(_systemType),
                style: theme.textTheme.bodySmall?.copyWith(
                  fontFamily: 'monospace',
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _getStabilityInfo(_systemType),
                style: TextStyle(
                  color: _getStabilityColor(_systemType),
                  fontStyle: FontStyle.italic,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _getSystemLabel(int type) {
    switch (type) {
      case 0:
        return 'Stable Node';
      case 1:
        return 'Unstable Node';
      case 2:
        return 'Saddle Point';
      case 3:
        return 'Stable Spiral';
      default:
        return '';
    }
  }

  String _getEigenvalueInfo(int type) {
    switch (type) {
      case 0:
        return 'λ₁ = -1, λ₂ = -2 (both negative)';
      case 1:
        return 'λ₁ = 1, λ₂ = 2 (both positive)';
      case 2:
        return 'λ₁ = 1, λ₂ = -1 (opposite signs)';
      case 3:
        return 'λ = -0.2 ± i (complex, Re < 0)';
      default:
        return '';
    }
  }

  String _getStabilityInfo(int type) {
    switch (type) {
      case 0:
        return 'All trajectories → origin (asymptotically stable)';
      case 1:
        return 'All trajectories → ∞ (unstable)';
      case 2:
        return 'Approach along one axis, escape along other (unstable)';
      case 3:
        return 'Spiral inward (asymptotically stable)';
      default:
        return '';
    }
  }

  Color _getStabilityColor(int type) {
    switch (type) {
      case 0:
      case 3:
        return Colors.green;
      case 1:
      case 2:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }
}

class _PhasePortraitPainter extends CustomPainter {
  final int systemType;
  final double t;
  final Color accentColor;
  final Color textColor;

  _PhasePortraitPainter({
    required this.systemType,
    required this.t,
    required this.accentColor,
    required this.textColor,
  });

  (double, double) _flow(double x, double y) {
    switch (systemType) {
      case 0: // Stable node: x' = -x, y' = -2y
        return (-x, -2 * y);
      case 1: // Unstable node: x' = x, y' = 2y
        return (x, 2 * y);
      case 2: // Saddle: x' = x, y' = -y
        return (x, -y);
      case 3: // Spiral: x' = -0.2x - y, y' = x - 0.2y
        return (-0.2 * x - y, x - 0.2 * y);
      default:
        return (0, 0);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = math.min(size.width, size.height) / 5;

    // Draw grid
    _drawGrid(canvas, size, center, scale);

    // Draw vector field
    _drawVectorField(canvas, center, scale);

    // Draw trajectories
    _drawTrajectories(canvas, center, scale);

    // Draw axes
    _drawAxes(canvas, size, center);

    // Draw equilibrium point
    canvas.drawCircle(center, 6, Paint()..color = Colors.red);
  }

  void _drawVectorField(Canvas canvas, Offset center, double scale) {
    final paint = Paint()
      ..color = textColor.withValues(alpha: 0.3)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    for (double x = -2; x <= 2; x += 0.5) {
      for (double y = -2; y <= 2; y += 0.5) {
        if (x == 0 && y == 0) continue;

        final (fx, fy) = _flow(x, y);
        final mag = math.sqrt(fx * fx + fy * fy);
        if (mag < 0.01) continue;

        final len = math.min(mag * 8, 15.0);
        final nx = fx / mag * len;
        final ny = fy / mag * len;

        final px = center.dx + x * scale;
        final py = center.dy - y * scale;

        canvas.drawLine(Offset(px, py), Offset(px + nx, py - ny), paint);
      }
    }
  }

  void _drawTrajectories(Canvas canvas, Offset center, double scale) {
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.cyan,
      Colors.pink,
    ];

    // Initial conditions
    final starts = [
      (1.5, 1.5),
      (-1.5, 1.5),
      (1.5, -1.5),
      (-1.5, -1.5),
      (2.0, 0.5),
      (0.5, 2.0),
    ];

    for (int i = 0; i < starts.length; i++) {
      final paint = Paint()
        ..color = colors[i % colors.length]
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;

      double x = starts[i].$1;
      double y = starts[i].$2;

      final path = Path();
      path.moveTo(center.dx + x * scale, center.dy - y * scale);

      final maxSteps = (t * 100).floor() + 50;
      const dt = 0.02;

      for (int step = 0; step < maxSteps; step++) {
        final (fx, fy) = _flow(x, y);
        x += fx * dt;
        y += fy * dt;

        if (x.abs() > 3 || y.abs() > 3) break;

        final px = center.dx + x * scale;
        final py = center.dy - y * scale;
        path.lineTo(px, py);
      }

      canvas.drawPath(path, paint);

      // Draw current point
      final currentX = starts[i].$1;
      final currentY = starts[i].$2;
      double cx = currentX, cy = currentY;
      final animSteps = (t * 150).floor();
      for (int step = 0; step < animSteps; step++) {
        final (fx, fy) = _flow(cx, cy);
        cx += fx * dt;
        cy += fy * dt;
        if (cx.abs() > 3 || cy.abs() > 3) break;
      }
      if (cx.abs() <= 3 && cy.abs() <= 3) {
        canvas.drawCircle(
          Offset(center.dx + cx * scale, center.dy - cy * scale),
          5,
          Paint()..color = colors[i % colors.length],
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
  bool shouldRepaint(covariant _PhasePortraitPainter oldDelegate) {
    return systemType != oldDelegate.systemType || t != oldDelegate.t;
  }
}
