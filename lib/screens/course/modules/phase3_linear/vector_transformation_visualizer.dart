import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class VectorTransformationVisualizer extends StatefulWidget {
  const VectorTransformationVisualizer({super.key});

  @override
  State<VectorTransformationVisualizer> createState() =>
      _VectorTransformationVisualizerState();
}

class _VectorTransformationVisualizerState
    extends State<VectorTransformationVisualizer> {
  // Matrix [[a, b], [c, d]]
  double _a = 1.0;
  double _b = 0.0;
  double _c = 0.0;
  double _d = 1.0;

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
            height: 300,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: CustomPaint(
                size: Size.infinite,
                painter: _TransformationPainter(
                  a: _a,
                  b: _b,
                  c: _c,
                  d: _d,
                  accentColor: AppTheme.accentOrange,
                ),
              ),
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
                Text('Transformation Matrix', style: AppTheme.bodyMedium),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    _buildMatrixControl(
                      'i_x (a)',
                      _a,
                      (val) => setState(() => _a = val),
                    ),
                    _buildMatrixControl(
                      'j_x (b)',
                      _b,
                      (val) => setState(() => _b = val),
                    ),
                    _buildMatrixControl(
                      'i_y (c)',
                      _c,
                      (val) => setState(() => _c = val),
                    ),
                    _buildMatrixControl(
                      'j_y (d)',
                      _d,
                      (val) => setState(() => _d = val),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  'Determinant: ${(_a * _d - _b * _c).toStringAsFixed(2)}',
                  style: AppTheme.headingSmall.copyWith(
                    fontSize: 14,
                    color: AppTheme.accentOrange,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMatrixControl(
    String label,
    double value,
    ValueChanged<double> onChanged,
  ) {
    return SizedBox(
      width: 100,
      child: Column(
        children: [
          Text(
            '$label: ${value.toStringAsFixed(1)}',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 10),
          ),
          Slider(
            value: value,
            min: -2.0,
            max: 2.0,
            divisions: 40,
            activeColor: AppTheme.accentOrange,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

class _TransformationPainter extends CustomPainter {
  final double a, b, c, d;
  final Color accentColor;

  _TransformationPainter({
    required this.a,
    required this.b,
    required this.c,
    required this.d,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = 40.0; // Pixels per unit

    // 1. Draw transformed grid
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..strokeWidth = 1;

    // Transform function: v' = M * v
    Offset transform(double x, double y) {
      // world -> matrix -> screen
      final tx = a * x + b * y;
      final ty = c * x + d * y;
      // Flip Y for screen coords
      return Offset(center.dx + tx * scale, center.dy - ty * scale);
    }

    // Grid lines
    for (int i = -10; i <= 10; i++) {
      // Vertical lines (constant x)
      canvas.drawLine(
        transform(i.toDouble(), -10),
        transform(i.toDouble(), 10),
        gridPaint,
      );
      // Horizontal lines (constant y)
      canvas.drawLine(
        transform(-10, i.toDouble()),
        transform(10, i.toDouble()),
        gridPaint,
      );
    }

    // 2. Draw axes (Transformed)
    final axisPaint = Paint()
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // X Axis
    canvas.drawLine(
      transform(-10, 0),
      transform(10, 0),
      axisPaint..color = Colors.red.withValues(alpha: 0.5),
    );
    // Y Axis
    canvas.drawLine(
      transform(0, -10),
      transform(0, 10),
      axisPaint..color = Colors.green.withValues(alpha: 0.5),
    );

    // 3. Draw Basis Vectors i-hat and j-hat
    _drawVector(canvas, transform(0, 0), transform(1, 0), Colors.red, "i-hat");
    _drawVector(
      canvas,
      transform(0, 0),
      transform(0, 1),
      Colors.green,
      "j-hat",
    );

    // 4. Draw Unit Square Area (Determinant viz)
    final path = Path();
    final p0 = transform(0, 0);
    final p1 = transform(1, 0);
    final p2 = transform(1, 1);
    final p3 = transform(0, 1);

    path.moveTo(p0.dx, p0.dy);
    path.lineTo(p1.dx, p1.dy);
    path.lineTo(p2.dx, p2.dy);
    path.lineTo(p3.dx, p3.dy);
    path.close();

    canvas.drawPath(path, Paint()..color = accentColor.withValues(alpha: 0.2));
  }

  void _drawVector(
    Canvas canvas,
    Offset start,
    Offset end,
    Color color,
    String label,
  ) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    canvas.drawLine(start, end, paint);

    // Arrowhead (simple)
    final arrowSize = 8.0;
    final path = Path();
    path.moveTo(
      end.dx - arrowSize * 1.5 * 0.5,
      end.dy - arrowSize * 1.5 * 0.866,
    ); // Approximated cos/sin
    // ... simpler approach for cleaner code without dart:math imports for cos/sin if not needed,
    // but we likely need math.
    // Actually, drawing a small circle is easier for now to mark the tip
    canvas.drawCircle(
      end,
      4,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant _TransformationPainter oldDelegate) {
    return oldDelegate.a != a ||
        oldDelegate.b != b ||
        oldDelegate.c != c ||
        oldDelegate.d != d;
  }
}
