import 'package:flutter/material.dart';
import 'dart:math';
import '../../../../core/theme/app_theme.dart';

class CosetVisualizer extends StatefulWidget {
  const CosetVisualizer({super.key});

  @override
  State<CosetVisualizer> createState() => _CosetVisualizerState();
}

class _CosetVisualizerState extends State<CosetVisualizer> {
  final int _groupOrder = 6; // Z/12Z
  int _generator = 3; // Subgroup generator (e.g., 3 generates {0, 3, 6, 9})

  @override
  Widget build(BuildContext context) {
    // 1. Calculate Subgroup H = <generator>
    Set<int> h = {0};
    int current = _generator % _groupOrder;
    while (current != 0) {
      h.add(current);
      current = (current + _generator) % _groupOrder;
    }
    List<int> sortedH = h.toList()..sort();

    // 2. Calculate Cosets
    // We iterate through 0..n-1. If not used, Generate coset g+H.
    List<List<int>> cosets = [];
    Set<int> used = {};

    for (int g = 0; g < _groupOrder; g++) {
      if (used.contains(g)) continue;

      List<int> coset = [];
      for (int element in sortedH) {
        int val = (g + element) % _groupOrder;
        coset.add(val);
        used.add(val);
      }
      cosets.add(coset..sort());
    }

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accentPink.withValues(alpha: 0.3)),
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
                        "Cosets & Lagrange's Theorem",
                        style: AppTheme.headingSmall.copyWith(fontSize: 18),
                      ),
                      const SizedBox(height: 4),
                      RichText(
                        text: TextSpan(
                          style: AppTheme.bodyMedium.copyWith(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                          ),
                          children: [
                            TextSpan(text: "Subgroup H = <$_generator>: "),
                            TextSpan(
                              text: "{${sortedH.join(',')}}",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Fixed height for scroll compatibility
          SizedBox(
            height: 300,
            child: Row(
              children: [
                // Visualizer (Circle)
                Expanded(
                  flex: 3,
                  child: Center(
                    child: SizedBox(
                      height: 250,
                      width: 250,
                      child: CustomPaint(
                        painter: _CosetPainter(
                          order: _groupOrder,
                          cosets: cosets,
                        ),
                      ),
                    ),
                  ),
                ),
                // Legend / List
                Expanded(
                  flex: 2,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: cosets.length,
                    itemBuilder: (context, index) {
                      final coset = cosets[index];
                      final color = HSVColor.fromAHSV(
                        1,
                        (index * 360 / cosets.length) % 360,
                        0.7,
                        0.9,
                      ).toColor();
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.1),
                          border: Border.all(
                            color: color.withValues(alpha: 0.5),
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              index == 0 ? "H (Subgroup)" : "${coset[0]} + H",
                              style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                            Text(
                              "{${coset.join(', ')}}",
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 10,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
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
                Row(
                  children: [
                    const Text(
                      "Subgroup Generator: ",
                      style: TextStyle(color: Colors.white70),
                    ),
                    Expanded(
                      child: Slider(
                        value: _generator.toDouble(),
                        min: 1,
                        max: max(1, (_groupOrder - 1).toDouble()),
                        divisions: max(1, _groupOrder - 2),
                        activeColor: AppTheme.accentPink,
                        onChanged: (val) =>
                            setState(() => _generator = val.toInt()),
                      ),
                    ),
                    Text(
                      "$_generator",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                Text(
                  "|G| = $_groupOrder, |H| = ${sortedH.length}, Index [G:H] = ${cosets.length}.\n$_groupOrder = ${sortedH.length} \u00D7 ${cosets.length} (Lagrange holds!)",
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CosetPainter extends CustomPainter {
  final int order;
  final List<List<int>> cosets;

  _CosetPainter({required this.order, required this.cosets});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.4;

    // Draw base structure rings
    final basePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = Colors.white10;
    canvas.drawCircle(center, radius, basePaint);

    // Points
    List<Offset> points = [];
    for (int i = 0; i < order; i++) {
      final angle = -pi / 2 + (2 * pi * i) / order;
      points.add(
        Offset(
          center.dx + radius * cos(angle),
          center.dy + radius * sin(angle),
        ),
      );
    }

    // Draw Coset Regions
    // Connect elements of the same coset?
    // Or color the nodes? Coloring nodes is best.

    for (int c = 0; c < cosets.length; c++) {
      final coset = cosets[c];
      final color = HSVColor.fromAHSV(
        1,
        (c * 360 / cosets.length) % 360,
        0.7,
        0.9,
      ).toColor();

      final nodePaint = Paint()
        ..color = color
        ..style = PaintingStyle.fill;
      final linePaint = Paint()
        ..color = color.withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      // Connect coset elements (if size > 1) to show structure
      // Drawing a polygon for each coset
      if (coset.length > 1) {
        final path = Path();
        path.moveTo(points[coset[0]].dx, points[coset[0]].dy);
        for (int i = 1; i < coset.length; i++) {
          path.lineTo(points[coset[i]].dx, points[coset[i]].dy);
        }
        path.close();
        canvas.drawPath(path, linePaint);
      }

      for (int idx in coset) {
        canvas.drawCircle(points[idx], 8, nodePaint);
        _drawLabel(canvas, "$idx", points[idx]);
      }
    }
  }

  void _drawLabel(Canvas canvas, String text, Offset center) {
    final textSpan = TextSpan(
      text: text,
      style: const TextStyle(
        color: Colors.black87,
        fontSize: 10,
        fontWeight: FontWeight.bold,
      ),
    );
    final textPainter = TextPainter(
      text: textSpan,
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      center - Offset(textPainter.width / 2, textPainter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _CosetPainter oldDelegate) {
    return oldDelegate.order != order ||
        oldDelegate.cosets != cosets; // Approximate
  }
}
