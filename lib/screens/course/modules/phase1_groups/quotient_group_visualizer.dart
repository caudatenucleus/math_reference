import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Interactive visualizer for quotient groups.
/// Shows how cosets collapse into single elements when dividing by a normal subgroup.
class QuotientGroupVisualizer extends StatefulWidget {
  const QuotientGroupVisualizer({super.key});

  @override
  State<QuotientGroupVisualizer> createState() =>
      _QuotientGroupVisualizerState();
}

class _QuotientGroupVisualizerState extends State<QuotientGroupVisualizer> {
  // Group: Z/12Z
  // Normal subgroup: multiples of n (where n divides 12)
  int _subgroupGenerator = 3; // Subgroup = {0, 3, 6, 9}

  final List<int> _possibleGenerators = [2, 3, 4, 6];

  List<List<int>> get _cosets {
    // Compute cosets of the subgroup
    int subgroupOrder = _subgroupGenerator;
    int numCosets = 12 ~/ subgroupOrder;

    List<List<int>> cosets = [];
    for (int i = 0; i < numCosets; i++) {
      List<int> coset = [];
      for (int j = 0; j < subgroupOrder; j++) {
        coset.add((i + j * numCosets) % 12);
      }
      coset.sort();
      cosets.add(coset);
    }

    return cosets;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accentGreen.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          // Visualization
          SizedBox(
            height: 300,
            child: CustomPaint(
              size: Size.infinite,
              painter: _QuotientPainter(
                cosets: _cosets,
                subgroupGenerator: _subgroupGenerator,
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
                Text('G = ℤ/12ℤ', style: AppTheme.headingSmall),
                const SizedBox(height: 8),

                // Subgroup selector
                Text(
                  'Normal Subgroup N:',
                  style: AppTheme.bodyMedium.copyWith(color: Colors.white70),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: _possibleGenerators.map((n) {
                    final isSelected = _subgroupGenerator == n;
                    return ChoiceChip(
                      label: Text('${12 ~/ n}ℤ/12ℤ (order $n)'),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() => _subgroupGenerator = n);
                        }
                      },
                      selectedColor: AppTheme.accentGreen,
                      backgroundColor: AppTheme.surfaceDark,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.black : Colors.white70,
                        fontSize: 12,
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 12),

                // Result
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.accentGreen.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppTheme.accentGreen),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'G/N ≅ ℤ/${12 ~/ _subgroupGenerator}ℤ',
                        style: AppTheme.headingSmall.copyWith(
                          color: AppTheme.accentGreen,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '|G/N| = |G|/|N| = 12/$_subgroupGenerator = ${12 ~/ _subgroupGenerator}',
                        style: AppTheme.bodyMedium.copyWith(
                          color: Colors.white70,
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
    );
  }
}

class _QuotientPainter extends CustomPainter {
  final List<List<int>> cosets;
  final int subgroupGenerator;

  _QuotientPainter({required this.cosets, required this.subgroupGenerator});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = 100.0;

    // Draw the original group as a circle of 12 elements
    _drawOriginalGroup(canvas, center, radius);

    // Draw coset groupings
    _drawCosets(canvas, center, radius);
  }

  void _drawOriginalGroup(Canvas canvas, Offset center, double radius) {
    for (int i = 0; i < 12; i++) {
      final angle = -math.pi / 2 + (2 * math.pi * i / 12);
      final pos =
          center + Offset(radius * math.cos(angle), radius * math.sin(angle));

      // Find which coset this element belongs to
      final cosetIndex = cosets.indexWhere((c) => c.contains(i));
      final color = _cosetColor(cosetIndex);

      // Draw element
      canvas.drawCircle(pos, 16, Paint()..color = color.withValues(alpha: 0.8));
      canvas.drawCircle(
        pos,
        16,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );

      // Draw label
      final textPainter = TextPainter(
        text: TextSpan(
          text: '$i',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        pos - Offset(textPainter.width / 2, textPainter.height / 2),
      );
    }
  }

  void _drawCosets(Canvas canvas, Offset center, double radius) {
    // Draw arcs connecting elements in the same coset
    for (int c = 0; c < cosets.length; c++) {
      final coset = cosets[c];
      final color = _cosetColor(c);

      // Draw lines connecting elements in coset
      for (int i = 0; i < coset.length; i++) {
        for (int j = i + 1; j < coset.length; j++) {
          final angle1 = -math.pi / 2 + (2 * math.pi * coset[i] / 12);
          final angle2 = -math.pi / 2 + (2 * math.pi * coset[j] / 12);

          final pos1 =
              center +
              Offset(radius * math.cos(angle1), radius * math.sin(angle1));
          final pos2 =
              center +
              Offset(radius * math.cos(angle2), radius * math.sin(angle2));

          canvas.drawLine(
            pos1,
            pos2,
            Paint()
              ..color = color.withValues(alpha: 0.3)
              ..strokeWidth = 1,
          );
        }
      }
    }

    // Draw quotient group on the side
    final quotientCenter = Offset(size.width - 50, center.dy);
    final quotientRadius = 30.0;

    for (int c = 0; c < cosets.length; c++) {
      final angle = -math.pi / 2 + (2 * math.pi * c / cosets.length);
      final pos =
          quotientCenter +
          Offset(
            quotientRadius * math.cos(angle),
            quotientRadius * math.sin(angle),
          );

      final color = _cosetColor(c);

      canvas.drawCircle(pos, 12, Paint()..color = color);

      final textPainter = TextPainter(
        text: TextSpan(
          text: '[$c]',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        pos - Offset(textPainter.width / 2, textPainter.height / 2),
      );
    }

    // Arrow from G to G/N
    final arrowPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.5)
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(center.dx + radius + 30, center.dy),
      Offset(quotientCenter.dx - quotientRadius - 20, center.dy),
      arrowPaint,
    );
  }

  Color _cosetColor(int index) {
    final colors = [
      Colors.orange,
      Colors.cyan,
      Colors.pink,
      Colors.green,
      Colors.purple,
      Colors.yellow,
    ];
    return colors[index % colors.length];
  }

  Size get size => const Size(400, 300);

  @override
  bool shouldRepaint(covariant _QuotientPainter oldDelegate) {
    return oldDelegate.subgroupGenerator != subgroupGenerator;
  }
}
