import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Interactive visualizer for eigenvalues and eigenvectors.
/// Shows how eigenvectors remain in their direction under a linear transformation.
class EigenVisualizer extends StatefulWidget {
  const EigenVisualizer({super.key});

  @override
  State<EigenVisualizer> createState() => _EigenVisualizerState();
}

class _EigenVisualizerState extends State<EigenVisualizer>
    with SingleTickerProviderStateMixin {
  // Matrix entries [a, b; c, d]
  double a = 2.0;
  double b = 1.0;
  double c = 0.0;
  double d = 1.5;

  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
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

  // Compute eigenvalues of 2x2 matrix
  List<double> _computeEigenvalues() {
    // Characteristic polynomial: λ² - (a+d)λ + (ad-bc) = 0
    final trace = a + d;
    final det = a * d - b * c;
    final discriminant = trace * trace - 4 * det;

    if (discriminant < 0) {
      // Complex eigenvalues - return empty
      return [];
    }

    final sqrtDisc = math.sqrt(discriminant);
    return [(trace + sqrtDisc) / 2, (trace - sqrtDisc) / 2];
  }

  // Compute eigenvector for eigenvalue λ
  Offset _computeEigenvector(double lambda) {
    // Solve (A - λI)v = 0
    // [a-λ, b; c, d-λ] * [x; y] = 0
    // If c != 0: eigenvector is (λ - d, c)
    // If b != 0: eigenvector is (b, λ - a)
    // Otherwise: eigenvector is (1, 0) or (0, 1)

    final aMinusLambda = a - lambda;

    if (c.abs() > 0.0001) {
      final vec = Offset(lambda - d, c);
      return vec / vec.distance;
    } else if (b.abs() > 0.0001) {
      final vec = Offset(b, lambda - a);
      return vec / vec.distance;
    } else if (aMinusLambda.abs() < 0.0001) {
      return const Offset(1, 0);
    } else {
      return const Offset(0, 1);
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
          // Visualization Area
          SizedBox(
            height: 300,
            child: AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _EigenPainter(
                      a: a,
                      b: b,
                      c: c,
                      d: d,
                      t: _animation.value,
                      eigenvalues: _computeEigenvalues(),
                      computeEigenvector: _computeEigenvector,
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
                // Matrix Display
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryDark,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppTheme.accentCyan.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('A = ', style: AppTheme.bodyLarge),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          border: Border(
                            left: BorderSide(
                              color: AppTheme.textPrimary,
                              width: 2,
                            ),
                            right: BorderSide(
                              color: AppTheme.textPrimary,
                              width: 2,
                            ),
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Text(
                                  a.toStringAsFixed(1),
                                  style: AppTheme.bodyMedium,
                                ),
                                const SizedBox(width: 16),
                                Text(
                                  b.toStringAsFixed(1),
                                  style: AppTheme.bodyMedium,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text(
                                  c.toStringAsFixed(1),
                                  style: AppTheme.bodyMedium,
                                ),
                                const SizedBox(width: 16),
                                Text(
                                  d.toStringAsFixed(1),
                                  style: AppTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Sliders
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

                // Eigenvalue Display
                _buildEigenvalueDisplay(),

                const SizedBox(height: 12),

                // Play Button
                ElevatedButton.icon(
                  onPressed: _playAnimation,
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
          min: -3,
          max: 3,
          onChanged: onChanged,
          activeColor: AppTheme.accentCyan,
        ),
      ],
    );
  }

  Widget _buildEigenvalueDisplay() {
    final eigenvalues = _computeEigenvalues();

    if (eigenvalues.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppTheme.accentRed.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          'Complex Eigenvalues (Rotation)',
          style: AppTheme.bodyMedium.copyWith(color: AppTheme.accentRed),
        ),
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildEigenvalueChip('λ₁', eigenvalues[0], Colors.orange),
        _buildEigenvalueChip('λ₂', eigenvalues[1], Colors.green),
      ],
    );
  }

  Widget _buildEigenvalueChip(String label, double value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color),
      ),
      child: Text(
        '$label = ${value.toStringAsFixed(2)}',
        style: AppTheme.bodyMedium.copyWith(color: color),
      ),
    );
  }
}

class _EigenPainter extends CustomPainter {
  final double a, b, c, d;
  final double t; // Animation progress [0, 1]
  final List<double> eigenvalues;
  final Offset Function(double) computeEigenvector;

  _EigenPainter({
    required this.a,
    required this.b,
    required this.c,
    required this.d,
    required this.t,
    required this.eigenvalues,
    required this.computeEigenvector,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = 40.0;

    // Draw grid
    _drawGrid(canvas, size, center, scale);

    // Draw eigenvectors
    if (eigenvalues.isNotEmpty) {
      _drawEigenvector(canvas, center, scale, eigenvalues[0], Colors.orange);
      if (eigenvalues.length > 1 &&
          (eigenvalues[0] - eigenvalues[1]).abs() > 0.01) {
        _drawEigenvector(canvas, center, scale, eigenvalues[1], Colors.green);
      }
    }

    // Draw some sample vectors being transformed
    _drawTransformingVector(
      canvas,
      center,
      scale,
      const Offset(1, 0),
      Colors.blue,
    );
    _drawTransformingVector(
      canvas,
      center,
      scale,
      const Offset(0, 1),
      Colors.purple,
    );
    _drawTransformingVector(
      canvas,
      center,
      scale,
      const Offset(1, 1),
      Colors.cyan,
    );
  }

  void _drawGrid(Canvas canvas, Size size, Offset center, double scale) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..strokeWidth = 1;

    // Vertical lines
    for (double x = -5; x <= 5; x++) {
      final screenX = center.dx + x * scale;
      canvas.drawLine(Offset(screenX, 0), Offset(screenX, size.height), paint);
    }

    // Horizontal lines
    for (double y = -5; y <= 5; y++) {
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

  void _drawEigenvector(
    Canvas canvas,
    Offset center,
    double scale,
    double lambda,
    Color color,
  ) {
    final eigenvec = computeEigenvector(lambda);

    // Draw the eigenvector line (both directions)
    final paint = Paint()
      ..color = color.withValues(alpha: 0.8)
      ..strokeWidth = 3;

    final extent = 5.0;
    final start =
        center +
        Offset(eigenvec.dx * -extent * scale, -eigenvec.dy * extent * scale);
    final end =
        center +
        Offset(eigenvec.dx * extent * scale, -eigenvec.dy * extent * scale);
    canvas.drawLine(start, end, paint);

    // Draw arrowhead
    final arrowPos =
        center + Offset(eigenvec.dx * 2 * scale, -eigenvec.dy * 2 * scale);
    _drawArrowHead(canvas, arrowPos, eigenvec, color);
  }

  void _drawArrowHead(Canvas canvas, Offset pos, Offset dir, Color color) {
    final path = Path();
    final size = 10.0;
    final angle = math.atan2(-dir.dy, dir.dx);

    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(angle);

    path.moveTo(0, 0);
    path.lineTo(-size, -size / 2);
    path.lineTo(-size, size / 2);
    path.close();

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
    canvas.restore();
  }

  void _drawTransformingVector(
    Canvas canvas,
    Offset center,
    double scale,
    Offset original,
    Color color,
  ) {
    // Interpolate from original to transformed
    final transformed = Offset(
      a * original.dx + b * original.dy,
      c * original.dx + d * original.dy,
    );

    final current = Offset.lerp(original, transformed, t)!;

    final screenPos = center + Offset(current.dx * scale, -current.dy * scale);

    final paint = Paint()
      ..color = color.withValues(alpha: 0.7)
      ..strokeWidth = 2;

    canvas.drawLine(center, screenPos, paint);
    canvas.drawCircle(screenPos, 5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _EigenPainter oldDelegate) {
    return oldDelegate.a != a ||
        oldDelegate.b != b ||
        oldDelegate.c != c ||
        oldDelegate.d != d ||
        oldDelegate.t != t;
  }
}
