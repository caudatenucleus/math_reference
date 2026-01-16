import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Interactive visualizer for path homotopy and the fundamental group.
/// Shows loops on different surfaces and whether they can be contracted.
class PathHomotopyVisualizer extends StatefulWidget {
  const PathHomotopyVisualizer({super.key});

  @override
  State<PathHomotopyVisualizer> createState() => _PathHomotopyVisualizerState();
}

enum Surface { plane, circle, torus, sphere }

class _PathHomotopyVisualizerState extends State<PathHomotopyVisualizer>
    with SingleTickerProviderStateMixin {
  Surface _selectedSurface = Surface.plane;
  int _windingNumber = 1;
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _animation = Tween<double>(
      begin: 1,
      end: 0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _contractLoop() {
    _controller.reset();
    _controller.forward();
  }

  bool get canContract {
    switch (_selectedSurface) {
      case Surface.plane:
      case Surface.sphere:
        return true; // Simply connected
      case Surface.circle:
      case Surface.torus:
        return _windingNumber == 0;
    }
  }

  String get fundamentalGroupDescription {
    switch (_selectedSurface) {
      case Surface.plane:
        return 'π₁(ℝ²) = {1} (trivial)\nAll loops can be shrunk to a point.';
      case Surface.circle:
        return 'π₁(S¹) = ℤ\nLoops are classified by winding number.';
      case Surface.torus:
        return 'π₁(T²) = ℤ × ℤ\nTwo independent winding directions.';
      case Surface.sphere:
        return 'π₁(S²) = {1} (trivial)\nAny loop on a sphere can be shrunk.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accentPink.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          // Visualization Area
          SizedBox(
            height: 280,
            child: AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _HomotopyPainter(
                      surface: _selectedSurface,
                      windingNumber: _windingNumber,
                      contractProgress: canContract
                          ? 1 - _animation.value
                          : 1.0,
                    ),
                  ),
                );
              },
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
                // Surface selector
                Wrap(
                  spacing: 8,
                  children: Surface.values.map((s) {
                    final isSelected = _selectedSurface == s;
                    return ChoiceChip(
                      label: Text(_surfaceName(s)),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _selectedSurface = s;
                            _controller.reset();
                          });
                        }
                      },
                      selectedColor: AppTheme.accentPink,
                      backgroundColor: AppTheme.surfaceDark,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.black : Colors.white70,
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 12),

                // Winding number slider (for circle/torus)
                if (_selectedSurface == Surface.circle ||
                    _selectedSurface == Surface.torus)
                  Column(
                    children: [
                      Text(
                        'Winding Number: $_windingNumber',
                        style: AppTheme.bodyMedium,
                      ),
                      Slider(
                        value: _windingNumber.toDouble(),
                        min: -3,
                        max: 3,
                        divisions: 6,
                        onChanged: (v) {
                          setState(() {
                            _windingNumber = v.round();
                            _controller.reset();
                          });
                        },
                        activeColor: AppTheme.accentPink,
                      ),
                    ],
                  ),

                const SizedBox(height: 8),

                // Fundamental group info
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryDark,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppTheme.accentPink.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    fundamentalGroupDescription,
                    style: AppTheme.bodyMedium.copyWith(color: Colors.white70),
                    textAlign: TextAlign.center,
                  ),
                ),

                const SizedBox(height: 12),

                // Contract button
                ElevatedButton.icon(
                  onPressed: canContract ? _contractLoop : null,
                  icon: Icon(canContract ? Icons.compress : Icons.block),
                  label: Text(
                    canContract ? 'Contract Loop' : 'Cannot Contract!',
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: canContract
                        ? AppTheme.accentPink
                        : Colors.grey,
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

  String _surfaceName(Surface s) {
    switch (s) {
      case Surface.plane:
        return 'Plane (ℝ²)';
      case Surface.circle:
        return 'Circle (S¹)';
      case Surface.torus:
        return 'Torus (T²)';
      case Surface.sphere:
        return 'Sphere (S²)';
    }
  }
}

class _HomotopyPainter extends CustomPainter {
  final Surface surface;
  final int windingNumber;
  final double contractProgress;

  _HomotopyPainter({
    required this.surface,
    required this.windingNumber,
    required this.contractProgress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Draw surface representation
    _drawSurface(canvas, size, center);

    // Draw loop
    _drawLoop(canvas, center);
  }

  void _drawSurface(Canvas canvas, Size size, Offset center) {
    switch (surface) {
      case Surface.plane:
        _drawGrid(canvas, size, center);
        break;
      case Surface.circle:
        _drawCircleSurface(canvas, center);
        break;
      case Surface.torus:
        _drawTorusSurface(canvas, center);
        break;
      case Surface.sphere:
        _drawSphereSurface(canvas, center);
        break;
    }
  }

  void _drawGrid(Canvas canvas, Size size, Offset center) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..strokeWidth = 1;

    for (double x = -5; x <= 5; x++) {
      final screenX = center.dx + x * 30;
      canvas.drawLine(Offset(screenX, 0), Offset(screenX, size.height), paint);
    }
    for (double y = -5; y <= 5; y++) {
      final screenY = center.dy + y * 30;
      canvas.drawLine(Offset(0, screenY), Offset(size.width, screenY), paint);
    }
  }

  void _drawCircleSurface(Canvas canvas, Offset center) {
    final paint = Paint()
      ..color = AppTheme.accentCyan.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;
    canvas.drawCircle(center, 80, paint);

    // Mark the hole
    canvas.drawCircle(
      center,
      20,
      Paint()..color = Colors.black.withValues(alpha: 0.5),
    );
    canvas.drawCircle(
      center,
      20,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  void _drawTorusSurface(Canvas canvas, Offset center) {
    // Draw torus as two concentric circles (schematic)
    final paint = Paint()
      ..color = AppTheme.accentOrange.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawOval(
      Rect.fromCenter(center: center, width: 160, height: 100),
      paint,
    );

    // Inner hole
    canvas.drawOval(
      Rect.fromCenter(center: center, width: 60, height: 40),
      Paint()..color = Colors.black.withValues(alpha: 0.5),
    );
  }

  void _drawSphereSurface(Canvas canvas, Offset center) {
    // Gradient sphere
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [
          AppTheme.accentGreen.withValues(alpha: 0.4),
          AppTheme.accentGreen.withValues(alpha: 0.1),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: 80));
    canvas.drawCircle(center, 80, paint);

    // Outline
    canvas.drawCircle(
      center,
      80,
      Paint()
        ..color = AppTheme.accentGreen
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  void _drawLoop(Canvas canvas, Offset center) {
    if (windingNumber == 0 && contractProgress >= 1) {
      // Just a point
      canvas.drawCircle(
        center + const Offset(0, -60),
        5,
        Paint()..color = AppTheme.accentPink,
      );
      return;
    }

    final loopPaint = Paint()
      ..color = AppTheme.accentPink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final path = Path();
    final baseRadius = 50.0 * contractProgress;
    final winds = windingNumber.abs().clamp(1, 3);

    // Draw loop that winds around 'winds' times
    for (int i = 0; i <= 360 * winds; i += 5) {
      final angle = i * math.pi / 180;
      final r = baseRadius + 10 * math.sin(angle * 3);
      final x = center.dx + r * math.cos(angle / winds);
      final y = center.dy - 60 + r * math.sin(angle / winds) * 0.6;

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    canvas.drawPath(path, loopPaint);

    // Draw basepoint
    canvas.drawCircle(
      center + Offset(baseRadius, -60),
      6,
      Paint()..color = Colors.white,
    );
  }

  @override
  bool shouldRepaint(covariant _HomotopyPainter oldDelegate) {
    return oldDelegate.surface != surface ||
        oldDelegate.windingNumber != windingNumber ||
        oldDelegate.contractProgress != contractProgress;
  }
}
