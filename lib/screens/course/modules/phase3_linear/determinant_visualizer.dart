import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Interactive visualizer for determinants.
/// Shows how a 2x2 matrix scales area and may flip orientation.
class DeterminantVisualizer extends StatefulWidget {
  const DeterminantVisualizer({super.key});

  @override
  State<DeterminantVisualizer> createState() => _DeterminantVisualizerState();
}

class _DeterminantVisualizerState extends State<DeterminantVisualizer>
    with SingleTickerProviderStateMixin {
  // Matrix entries [a, b; c, d]
  double a = 1.5;
  double b = 0.5;
  double c = 0.0;
  double d = 1.0;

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
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _playAnimation() {
    _controller.reset();
    _controller.forward();
  }

  double get determinant => a * d - b * c;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accentOrange.withValues(alpha: 0.3)),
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
                    painter: _DeterminantPainter(
                      a: a,
                      b: b,
                      c: c,
                      d: d,
                      t: _animation.value,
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
                // Determinant Display
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: determinant >= 0
                        ? AppTheme.accentGreen.withValues(alpha: 0.15)
                        : AppTheme.accentRed.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: determinant >= 0
                          ? AppTheme.accentGreen
                          : AppTheme.accentRed,
                      width: 2,
                    ),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'det(A) = ${determinant.toStringAsFixed(2)}',
                        style: AppTheme.headingMedium.copyWith(
                          color: determinant >= 0
                              ? AppTheme.accentGreen
                              : AppTheme.accentRed,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        determinant.abs() < 0.01
                            ? '⚠️ Singular (Collapses to line)'
                            : determinant < 0
                            ? '🔄 Flips orientation (Mirror)'
                            : '✓ Preserves orientation',
                        style: AppTheme.bodyMedium.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                      Text(
                        'Area scale factor: ${determinant.abs().toStringAsFixed(2)}×',
                        style: AppTheme.bodyMedium.copyWith(
                          color: Colors.white54,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Matrix sliders
                Row(
                  children: [
                    Expanded(
                      child: _buildSlider('a', a, (v) => setState(() => a = v)),
                    ),
                    Expanded(
                      child: _buildSlider('b', b, (v) => setState(() => b = v)),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: _buildSlider('c', c, (v) => setState(() => c = v)),
                    ),
                    Expanded(
                      child: _buildSlider('d', d, (v) => setState(() => d = v)),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Play Button
                ElevatedButton.icon(
                  onPressed: _playAnimation,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Animate'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.accentOrange,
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

  Widget _buildSlider(
    String label,
    double value,
    ValueChanged<double> onChanged,
  ) {
    return Column(
      children: [
        Text(label, style: AppTheme.bodyMedium.copyWith(fontSize: 12)),
        Slider(
          value: value,
          min: -2,
          max: 2,
          onChanged: onChanged,
          activeColor: AppTheme.accentOrange,
        ),
      ],
    );
  }
}

class _DeterminantPainter extends CustomPainter {
  final double a, b, c, d;
  final double t;

  _DeterminantPainter({
    required this.a,
    required this.b,
    required this.c,
    required this.d,
    required this.t,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = 60.0;

    // Draw grid
    _drawGrid(canvas, size, center, scale);

    // Draw original unit square (faded)
    _drawUnitSquare(canvas, center, scale, 0.3, isOriginal: true);

    // Draw transformed unit square (interpolated)
    _drawUnitSquare(canvas, center, scale, t, isOriginal: false);
  }

  void _drawGrid(Canvas canvas, Size size, Offset center, double scale) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..strokeWidth = 1;

    for (double x = -4; x <= 4; x++) {
      final screenX = center.dx + x * scale;
      canvas.drawLine(Offset(screenX, 0), Offset(screenX, size.height), paint);
    }

    for (double y = -3; y <= 3; y++) {
      final screenY = center.dy - y * scale;
      canvas.drawLine(Offset(0, screenY), Offset(size.width, screenY), paint);
    }

    // Axes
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
  }

  void _drawUnitSquare(
    Canvas canvas,
    Offset center,
    double scale,
    double progress, {
    required bool isOriginal,
  }) {
    // Unit square corners: (0,0), (1,0), (1,1), (0,1)
    final corners = [
      const Offset(0, 0),
      const Offset(1, 0),
      const Offset(1, 1),
      const Offset(0, 1),
    ];

    // Transform corners
    final transformedCorners = corners.map((corner) {
      if (isOriginal) return corner;

      final identity = corner;
      final transformed = Offset(
        a * corner.dx + b * corner.dy,
        c * corner.dx + d * corner.dy,
      );
      return Offset.lerp(identity, transformed, progress)!;
    }).toList();

    // Convert to screen coordinates
    final screenCorners = transformedCorners
        .map((c) => center + Offset(c.dx * scale, -c.dy * scale))
        .toList();

    // Draw filled parallelogram
    final path = Path()
      ..moveTo(screenCorners[0].dx, screenCorners[0].dy)
      ..lineTo(screenCorners[1].dx, screenCorners[1].dy)
      ..lineTo(screenCorners[2].dx, screenCorners[2].dy)
      ..lineTo(screenCorners[3].dx, screenCorners[3].dy)
      ..close();

    final det = a * d - b * c;
    final fillColor = isOriginal
        ? Colors.blue.withValues(alpha: 0.2)
        : (det >= 0
              ? Colors.green.withValues(alpha: 0.3)
              : Colors.red.withValues(alpha: 0.3));

    canvas.drawPath(path, Paint()..color = fillColor);

    // Draw outline
    final strokeColor = isOriginal
        ? Colors.blue.withValues(alpha: 0.5)
        : (det >= 0 ? Colors.green : Colors.red);

    canvas.drawPath(
      path,
      Paint()
        ..color = strokeColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = isOriginal ? 1 : 3,
    );

    // Label corners if not original
    if (!isOriginal && progress > 0.5) {
      _drawLabel(canvas, screenCorners[1], 'e₁\'');
      _drawLabel(canvas, screenCorners[3], 'e₂\'');
    }
  }

  void _drawLabel(Canvas canvas, Offset pos, String text) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(
      canvas,
      pos - Offset(textPainter.width / 2, textPainter.height + 5),
    );
  }

  @override
  bool shouldRepaint(covariant _DeterminantPainter oldDelegate) {
    return oldDelegate.a != a ||
        oldDelegate.b != b ||
        oldDelegate.c != c ||
        oldDelegate.d != d ||
        oldDelegate.t != t;
  }
}
