import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Interactive visualizer for basis and span.
/// Shows how two vectors span a 2D space and lets users drag them.
class BasisVisualizer extends StatefulWidget {
  const BasisVisualizer({super.key});

  @override
  State<BasisVisualizer> createState() => _BasisVisualizerState();
}

class _BasisVisualizerState extends State<BasisVisualizer> {
  // Two basis vectors (in math coordinates, y up)
  Offset v1 = const Offset(1.0, 0.5);
  Offset v2 = const Offset(0.2, 1.0);

  // Linear combination coefficients
  double c1 = 1.0;
  double c2 = 1.0;

  int? _draggingVector;

  bool get isLinearlyIndependent {
    // Check if determinant is nonzero
    final det = v1.dx * v2.dy - v1.dy * v2.dx;
    return det.abs() > 0.01;
  }

  Offset get linearCombination =>
      Offset(c1 * v1.dx + c2 * v2.dx, c1 * v1.dy + c2 * v2.dy);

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
            child: LayoutBuilder(
              builder: (context, constraints) {
                return GestureDetector(
                  onPanStart: (details) {
                    final center = Offset(
                      constraints.maxWidth / 2,
                      constraints.maxHeight / 2,
                    );
                    final scale = 60.0;

                    // Check which vector is being dragged
                    final v1Screen =
                        center + Offset(v1.dx * scale, -v1.dy * scale);
                    final v2Screen =
                        center + Offset(v2.dx * scale, -v2.dy * scale);

                    final pos = details.localPosition;
                    if ((pos - v1Screen).distance < 20) {
                      _draggingVector = 1;
                    } else if ((pos - v2Screen).distance < 20) {
                      _draggingVector = 2;
                    }
                  },
                  onPanUpdate: (details) {
                    if (_draggingVector == null) return;

                    final center = Offset(
                      constraints.maxWidth / 2,
                      constraints.maxHeight / 2,
                    );
                    final scale = 60.0;

                    final mathCoord = Offset(
                      (details.localPosition.dx - center.dx) / scale,
                      -(details.localPosition.dy - center.dy) / scale,
                    );

                    setState(() {
                      if (_draggingVector == 1) {
                        v1 = mathCoord;
                      } else {
                        v2 = mathCoord;
                      }
                    });
                  },
                  onPanEnd: (_) {
                    _draggingVector = null;
                  },
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                    child: CustomPaint(
                      size: Size.infinite,
                      painter: _BasisPainter(
                        v1: v1,
                        v2: v2,
                        c1: c1,
                        c2: c2,
                        linearCombination: linearCombination,
                        isIndependent: isLinearlyIndependent,
                      ),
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
                // Status
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isLinearlyIndependent
                        ? AppTheme.accentGreen.withValues(alpha: 0.15)
                        : AppTheme.accentRed.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isLinearlyIndependent
                          ? AppTheme.accentGreen
                          : AppTheme.accentRed,
                    ),
                  ),
                  child: Text(
                    isLinearlyIndependent
                        ? '✓ Linearly Independent (Forms a Basis!)'
                        : '⚠️ Linearly Dependent (Parallel vectors)',
                    style: AppTheme.bodyMedium.copyWith(
                      color: isLinearlyIndependent
                          ? AppTheme.accentGreen
                          : AppTheme.accentRed,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Coefficient sliders
                Text(
                  'Linear Combination: c₁v₁ + c₂v₂',
                  style: AppTheme.bodyMedium.copyWith(color: Colors.white70),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildCoefficientSlider(
                      'c₁',
                      c1,
                      (v) => setState(() => c1 = v),
                      Colors.orange,
                    ),
                    _buildCoefficientSlider(
                      'c₂',
                      c2,
                      (v) => setState(() => c2 = v),
                      Colors.cyan,
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                Text(
                  'Drag the vector tips to move them!',
                  style: AppTheme.bodyMedium.copyWith(
                    color: Colors.white54,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoefficientSlider(
    String label,
    double value,
    ValueChanged<double> onChanged,
    Color color,
  ) {
    return Expanded(
      child: Column(
        children: [
          Text(
            '$label = ${value.toStringAsFixed(1)}',
            style: AppTheme.bodyMedium.copyWith(color: color, fontSize: 12),
          ),
          Slider(
            value: value,
            min: -2,
            max: 2,
            onChanged: onChanged,
            activeColor: color,
          ),
        ],
      ),
    );
  }
}

class _BasisPainter extends CustomPainter {
  final Offset v1, v2;
  final double c1, c2;
  final Offset linearCombination;
  final bool isIndependent;

  _BasisPainter({
    required this.v1,
    required this.v2,
    required this.c1,
    required this.c2,
    required this.linearCombination,
    required this.isIndependent,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = 60.0;

    // Draw grid
    _drawGrid(canvas, size, center, scale);

    // Draw span (parallelogram lattice) if independent
    if (isIndependent) {
      _drawSpanLattice(canvas, center, scale);
    }

    // Draw basis vectors
    _drawVector(canvas, center, scale, v1, Colors.orange, 'v₁');
    _drawVector(canvas, center, scale, v2, Colors.cyan, 'v₂');

    // Draw linear combination result
    _drawVector(
      canvas,
      center,
      scale,
      linearCombination,
      Colors.green,
      'result',
      dashed: true,
    );

    // Draw parallelogram for the linear combination
    _drawParallelogram(canvas, center, scale);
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

  void _drawSpanLattice(Canvas canvas, Offset center, double scale) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1;

    // Draw a lattice of v1 and v2 combinations
    for (int i = -3; i <= 3; i++) {
      for (int j = -3; j <= 3; j++) {
        final point = Offset(i * v1.dx + j * v2.dx, i * v1.dy + j * v2.dy);
        final screenPoint =
            center + Offset(point.dx * scale, -point.dy * scale);
        canvas.drawCircle(screenPoint, 2, paint);
      }
    }
  }

  void _drawVector(
    Canvas canvas,
    Offset center,
    double scale,
    Offset vec,
    Color color,
    String label, {
    bool dashed = false,
  }) {
    final end = center + Offset(vec.dx * scale, -vec.dy * scale);

    final paint = Paint()
      ..color = color
      ..strokeWidth = dashed ? 2 : 3;

    canvas.drawLine(center, end, paint);

    // Arrowhead
    final angle = math.atan2(-vec.dy, vec.dx);
    _drawArrowHead(canvas, end, angle, color);

    // Draggable handle
    canvas.drawCircle(end, 8, Paint()..color = color);
    canvas.drawCircle(
      end,
      8,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Label
    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: color,
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    textPainter.paint(canvas, end + const Offset(10, -20));
  }

  void _drawArrowHead(Canvas canvas, Offset pos, double angle, Color color) {
    final path = Path();
    const size = 12.0;

    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(angle);

    path.moveTo(0, 0);
    path.lineTo(-size, -size / 2);
    path.lineTo(-size, size / 2);
    path.close();

    canvas.drawPath(path, Paint()..color = color);
    canvas.restore();
  }

  void _drawParallelogram(Canvas canvas, Offset center, double scale) {
    // Show c1*v1 and c2*v2 as sides of parallelogram
    final p1 = center;
    final p2 = center + Offset(c1 * v1.dx * scale, -c1 * v1.dy * scale);
    final p3 =
        center +
        Offset(linearCombination.dx * scale, -linearCombination.dy * scale);
    final p4 = center + Offset(c2 * v2.dx * scale, -c2 * v2.dy * scale);

    final path = Path()
      ..moveTo(p1.dx, p1.dy)
      ..lineTo(p2.dx, p2.dy)
      ..lineTo(p3.dx, p3.dy)
      ..lineTo(p4.dx, p4.dy)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.green.withValues(alpha: 0.1)
        ..style = PaintingStyle.fill,
    );

    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.green.withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant _BasisPainter oldDelegate) {
    return oldDelegate.v1 != v1 ||
        oldDelegate.v2 != v2 ||
        oldDelegate.c1 != c1 ||
        oldDelegate.c2 != c2;
  }
}
