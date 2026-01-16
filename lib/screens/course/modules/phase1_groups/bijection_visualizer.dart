import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class BijectionVisualizer extends StatefulWidget {
  const BijectionVisualizer({super.key});

  @override
  State<BijectionVisualizer> createState() => _BijectionVisualizerState();
}

class _BijectionVisualizerState extends State<BijectionVisualizer> {
  // Working with (Z/7Z)x = {1, 2, 3, 4, 5, 6}
  final List<int> elements = [1, 2, 3, 4, 5, 6];
  int _multiplier = 3; // Default g = 3 from Example 1.2.7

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
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Left Multiplication Map",
                        style: AppTheme.headingSmall.copyWith(fontSize: 18),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "x \u2192 $_multiplier \u00B7 x (mod 7)",
                        style: AppTheme.bodyMedium.copyWith(
                          color: AppTheme.accentCyan,
                          fontFamily: 'monospace',
                        ),
                      ),
                    ],
                  ),
                ),

                // Multiplier Selector
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceDark,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: _multiplier,
                      dropdownColor: AppTheme.surfaceDark,
                      icon: const Icon(
                        Icons.arrow_drop_down,
                        color: AppTheme.accentCyan,
                      ),
                      items: elements
                          .map(
                            (e) => DropdownMenuItem(
                              value: e,
                              child: Text(
                                "g = $e",
                                style: const TextStyle(color: Colors.white),
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _multiplier = val);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: Row(
              children: [
                // Domain Column
                Expanded(
                  child: _buildColumn("Domain G", elements, isSource: true),
                ),

                // Connections (Custom Paint)
                Expanded(
                  flex: 2,
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _BijectionPainter(
                      elements: elements,
                      multiplier: _multiplier,
                      color: AppTheme.accentCyan,
                    ),
                  ),
                ),

                // Codomain Column
                Expanded(
                  child: _buildColumn("Codomain G", elements, isSource: false),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              "Notice that as you change g, the arrows just untangle differently.\nEvery element on the left points to a unique element on the right.",
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.textSecondary,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildColumn(String title, List<int> items, {required bool isSource}) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white70,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        ...items.map(
          (e) => Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            height: 36,
            width: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSource ? AppTheme.primaryDark : AppTheme.surfaceDark,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: isSource
                    ? Colors.white30
                    : AppTheme.accentCyan.withValues(alpha: 0.5),
              ),
            ),
            child: Text(
              "$e",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _BijectionPainter extends CustomPainter {
  final List<int> elements;
  final int multiplier;
  final Color color;

  _BijectionPainter({
    required this.elements,
    required this.multiplier,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // We assume the columns are layout out symmetrically.
    // We need to draw lines from Left[i] to Right[j] where Right[j] == Left[i] * multiplier

    // Calculate vertical positions
    // There are 6 elements + spacers.
    // Roughly, the items are vertically centered.
    // Total height available.
    // Let's assume uniform spacing matching the widgets.

    final n = elements.length;
    final itemHeight = 36.0 + 16.0; // Height + vertical margin
    final totalListHeight = n * itemHeight;
    final startY =
        (size.height - totalListHeight) / 2 + 36.0 / 2; // Center of first item

    final paint = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (int i = 0; i < n; i++) {
      final x = elements[i];
      final target = (x * multiplier) % 7;

      // Find index of target in elements list (it might be ordered 1..6)
      final targetIndex = elements.indexOf(target);

      if (targetIndex != -1) {
        final y1 = startY + i * itemHeight;
        final y2 = startY + targetIndex * itemHeight;

        final p1 = Offset(0, y1);
        final p2 = Offset(size.width, y2);

        // Draw Bezier curve
        final path = Path();
        path.moveTo(p1.dx, p1.dy);
        path.cubicTo(
          size.width * 0.4,
          p1.dy,
          size.width * 0.6,
          p2.dy,
          p2.dx,
          p2.dy,
        );

        canvas.drawPath(path, paint);

        // Draw Arrowhead
        _drawArrow(canvas, p2, paint);
      }
    }
  }

  void _drawArrow(Canvas canvas, Offset p, Paint paint) {
    const size = 6.0;
    final path = Path();
    path.moveTo(p.dx - size, p.dy - size);
    path.lineTo(p.dx, p.dy);
    path.lineTo(p.dx - size, p.dy + size);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _BijectionPainter oldDelegate) {
    return oldDelegate.multiplier != multiplier;
  }
}
