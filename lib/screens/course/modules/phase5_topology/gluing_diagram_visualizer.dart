import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

enum GluingDirection { same, opposite, none }

class GluingDiagramVisualizer extends StatefulWidget {
  const GluingDiagramVisualizer({super.key});

  @override
  State<GluingDiagramVisualizer> createState() =>
      _GluingDiagramVisualizerState();
}

class _GluingDiagramVisualizerState extends State<GluingDiagramVisualizer> {
  // Top/Bottom pair (Red)
  GluingDirection _verticalGluing = GluingDirection.none;
  // Left/Right pair (Blue)
  GluingDirection _horizontalGluing = GluingDirection.none;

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
            height: 320,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: CustomPaint(
                size: Size.infinite,
                painter: _GluingPainter(
                  verticalGluing: _verticalGluing,
                  horizontalGluing: _horizontalGluing,
                  accentColor: AppTheme.accentPink,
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
                _buildControlRow(
                  'Blue Edge (Left/Right)',
                  _horizontalGluing,
                  (val) => setState(() => _horizontalGluing = val),
                  Colors.blue,
                ),
                const SizedBox(height: 8),
                _buildControlRow(
                  'Red Edge (Top/Bottom)',
                  _verticalGluing,
                  (val) => setState(() => _verticalGluing = val),
                  Colors.red,
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.accentPink.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppTheme.accentPink.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    _identifyShape(),
                    style: AppTheme.headingSmall.copyWith(
                      color: AppTheme.accentPink,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _identifyShape() {
    if (_verticalGluing == GluingDirection.none &&
        _horizontalGluing == GluingDirection.none) {
      return 'Square (Disk)';
    }
    if (_verticalGluing == GluingDirection.none &&
        _horizontalGluing == GluingDirection.same) {
      return 'Cylinder';
    }
    if (_verticalGluing == GluingDirection.same &&
        _horizontalGluing == GluingDirection.none) {
      return 'Cylinder';
    }
    if (_verticalGluing == GluingDirection.none &&
        _horizontalGluing == GluingDirection.opposite) {
      return 'Möbius Strip';
    }
    if (_verticalGluing == GluingDirection.opposite &&
        _horizontalGluing == GluingDirection.none) {
      return 'Möbius Strip';
    }
    if (_verticalGluing == GluingDirection.same &&
        _horizontalGluing == GluingDirection.same) {
      return 'Torus (Donut)';
    }
    if ((_verticalGluing == GluingDirection.same &&
            _horizontalGluing == GluingDirection.opposite) ||
        (_verticalGluing == GluingDirection.opposite &&
            _horizontalGluing == GluingDirection.same)) {
      return 'Klein Bottle';
    }
    if (_verticalGluing == GluingDirection.opposite &&
        _horizontalGluing == GluingDirection.opposite) {
      return 'Real Projective Plane (ℝP²)';
    }
    return 'Unknown';
  }

  Widget _buildControlRow(
    String label,
    GluingDirection current,
    ValueChanged<GluingDirection> onChanged,
    Color indicatorColor,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(width: 12, height: 12, color: indicatorColor),
            const SizedBox(width: 8),
            Text(label, style: AppTheme.bodyMedium.copyWith(fontSize: 12)),
          ],
        ),
        DropdownButton<GluingDirection>(
          value: current,
          dropdownColor: AppTheme.surfaceDark,
          style: AppTheme.bodyMedium,
          underline: Container(height: 1, color: indicatorColor),
          items: const [
            DropdownMenuItem(value: GluingDirection.none, child: Text('None')),
            DropdownMenuItem(
              value: GluingDirection.same,
              child: Text('Same >>'),
            ),
            DropdownMenuItem(
              value: GluingDirection.opposite,
              child: Text('Opposite ><'),
            ),
          ],
          onChanged: (val) {
            if (val != null) onChanged(val);
          },
        ),
      ],
    );
  }
}

class _GluingPainter extends CustomPainter {
  final GluingDirection verticalGluing;
  final GluingDirection horizontalGluing;
  final Color accentColor;

  _GluingPainter({
    required this.verticalGluing,
    required this.horizontalGluing,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final squareSize = 140.0;

    final rect = Rect.fromCenter(
      center: center,
      width: squareSize,
      height: squareSize,
    );

    // Draw square background
    final bgPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.1)
      ..style = PaintingStyle.fill;
    canvas.drawRect(rect, bgPaint);

    final borderPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawRect(rect, borderPaint);

    // Draw Red Edges (Top/Bottom) - Vertical Gluing
    // Top Edge
    _drawEdge(
      canvas,
      rect.topLeft,
      rect.topRight,
      Colors.red,
      verticalGluing,
      true,
    );
    // Bottom Edge
    // If same, arrows match (left-to-right). If opposite, one is reversed.
    // Convention: Glue 'a' to 'a'.
    // If same: Top (->) matches Bottom (->).
    // If opposite: Top (->) matches Bottom (<-).
    _drawEdge(
      canvas,
      rect.bottomLeft,
      rect.bottomRight,
      Colors.red,
      verticalGluing,
      true,
    );

    // Draw Blue Edges (Left/Right) - Horizontal Gluing
    // Left Edge
    _drawEdge(
      canvas,
      rect.topLeft,
      rect.bottomLeft,
      Colors.blue,
      horizontalGluing,
      false,
    );
    // Right Edge
    _drawEdge(
      canvas,
      rect.topRight,
      rect.bottomRight,
      Colors.blue,
      horizontalGluing,
      false,
    );
  }

  void _drawEdge(
    Canvas canvas,
    Offset start,
    Offset end,
    Color color,
    GluingDirection gluing,
    bool isTopOrBottom,
  ) {
    if (gluing == GluingDirection.none) {
      // Just a line
      final paint = Paint()
        ..color = color.withValues(alpha: 0.5)
        ..strokeWidth = 3;
      canvas.drawLine(start, end, paint);
      return;
    }

    final paint = Paint()
      ..color = color
      ..strokeWidth = 4;
    canvas.drawLine(start, end, paint);

    // Determine arrow direction
    // For visualization simplicity:
    // Top/Left always forward.
    // Bottom/Right depends on gluing.

    bool forward = true;

    // Logic to distinguish 'pair' edges
    // If we are drawing the "second" edge of the pair:
    // Bottom is second to Top.
    // Right is second to Left.

    // Actual coordinate check:
    // center is roughly (width/2, height/2) ~ (150, 160)
    // square is 140.
    // Top y ~ 90, Bottom y ~ 230.
    // Left x ~ 80, Right x ~ 220.

    if (isTopOrBottom) {
      if (start.dy > 160) {
        // Bottom
        // Match top direction (Right) if SAME.
        // Reverse (Left) if OPPOSITE.
        forward = (gluing == GluingDirection.same);
      } else {
        // Top
        forward = true;
      }
    } else {
      if (start.dx > 160) {
        // Right
        // Match left direction (Down) if SAME.
        // Reverse (Up) if OPPOSITE.
        forward = (gluing == GluingDirection.same);
      } else {
        // Left
        forward = true;
      }
    }

    // Draw Arrow
    final mid = Offset((start.dx + end.dx) / 2, (start.dy + end.dy) / 2);
    // Direction vector of the edge
    var dir = (end - start).direction;
    if (!forward) {
      dir += 3.14159; // Flip
    }

    // Draw single or double arrow?
    // Let's stick to single arrow for now.

    _drawArrowHead(canvas, mid, dir, color);
    if (gluing == GluingDirection.opposite) {
      // Maybe two arrows to indicate "twist"? Or just rely on direction.
      // The direction flip in 'dir' handles it visually.
    }
  }

  void _drawArrowHead(Canvas canvas, Offset pos, double dir, Color color) {
    final path = Path();
    final size = 10.0;
    // Simple V shape
    // P1 = pos + size rotated by dir + 135
    // P2 = pos + size rotated by dir - 135
    // No trig import check: need manual rotation or pass.

    // Let's approximate rotation manually or use canvas rotate
    canvas.save();
    canvas.translate(pos.dx, pos.dy);
    canvas.rotate(dir);

    path.moveTo(-size, -size / 2);
    path.lineTo(0, 0);
    path.lineTo(-size, size / 2);

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _GluingPainter oldDelegate) {
    return oldDelegate.verticalGluing != verticalGluing ||
        oldDelegate.horizontalGluing != horizontalGluing;
  }
}
