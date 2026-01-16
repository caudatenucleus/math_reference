import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Interactive visualizer for category theory concepts.
/// Shows objects, morphisms, and commutative diagrams.
class CategoryVisualizer extends StatefulWidget {
  const CategoryVisualizer({super.key});

  @override
  State<CategoryVisualizer> createState() => _CategoryVisualizerState();
}

enum CategoryExample { set, group, vector, product }

class _CategoryVisualizerState extends State<CategoryVisualizer> {
  CategoryExample _example = CategoryExample.set;

  String get _title {
    switch (_example) {
      case CategoryExample.set:
        return 'Category Set';
      case CategoryExample.group:
        return 'Category Grp';
      case CategoryExample.vector:
        return 'Category Vect_k';
      case CategoryExample.product:
        return 'Universal Property of Product';
    }
  }

  String get _description {
    switch (_example) {
      case CategoryExample.set:
        return 'Objects: Sets. Morphisms: Functions. Composition: Function composition.';
      case CategoryExample.group:
        return 'Objects: Groups. Morphisms: Homomorphisms. Forgetful functor to Set.';
      case CategoryExample.vector:
        return 'Objects: Vector spaces. Morphisms: Linear maps. Matrices!';
      case CategoryExample.product:
        return 'A × B with projections π₁, π₂. For any X with maps to A and B, there\'s a unique map to A × B.';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accentPurple.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          // Visualization
          SizedBox(
            height: 220,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: CustomPaint(
                size: Size.infinite,
                painter: _CategoryPainter(example: _example),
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
                Text(_title, style: AppTheme.headingSmall),
                const SizedBox(height: 4),
                Text(
                  _description,
                  style: AppTheme.bodyMedium.copyWith(color: Colors.white70),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 12),

                // Example selector
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: CategoryExample.values.map((e) {
                    final isSelected = _example == e;
                    return ChoiceChip(
                      label: Text(_exampleLabel(e)),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) setState(() => _example = e);
                      },
                      selectedColor: AppTheme.accentPurple,
                      backgroundColor: AppTheme.surfaceDark,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.black : Colors.white70,
                        fontSize: 12,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _exampleLabel(CategoryExample e) {
    switch (e) {
      case CategoryExample.set:
        return 'Set';
      case CategoryExample.group:
        return 'Grp';
      case CategoryExample.vector:
        return 'Vect';
      case CategoryExample.product:
        return 'Product';
    }
  }
}

class _CategoryPainter extends CustomPainter {
  final CategoryExample example;

  _CategoryPainter({required this.example});

  @override
  void paint(Canvas canvas, Size size) {
    switch (example) {
      case CategoryExample.set:
      case CategoryExample.group:
      case CategoryExample.vector:
        _drawSimpleCategory(canvas, size);
        break;
      case CategoryExample.product:
        _drawProductDiagram(canvas, size);
        break;
    }
  }

  void _drawSimpleCategory(Canvas canvas, Size size) {
    // Draw three objects with arrows between them
    final objA = Offset(size.width * 0.2, size.height * 0.5);
    final objB = Offset(size.width * 0.5, size.height * 0.3);
    final objC = Offset(size.width * 0.8, size.height * 0.5);

    // Draw objects
    _drawObject(canvas, objA, 'A');
    _drawObject(canvas, objB, 'B');
    _drawObject(canvas, objC, 'C');

    // Draw arrows
    _drawArrow(canvas, objA, objB, 'f');
    _drawArrow(canvas, objB, objC, 'g');
    _drawArrow(canvas, objA, objC, 'g∘f', below: true);
  }

  void _drawProductDiagram(Canvas canvas, Size size) {
    final objA = Offset(size.width * 0.2, size.height * 0.7);
    final objB = Offset(size.width * 0.8, size.height * 0.7);
    final objAxB = Offset(size.width * 0.5, size.height * 0.7);
    final objX = Offset(size.width * 0.5, size.height * 0.25);

    _drawObject(canvas, objA, 'A');
    _drawObject(canvas, objB, 'B');
    _drawObject(canvas, objAxB, 'A×B');
    _drawObject(canvas, objX, 'X');

    // Projections from A×B
    _drawArrow(canvas, objAxB, objA, 'π₁');
    _drawArrow(canvas, objAxB, objB, 'π₂');

    // Maps from X
    _drawArrow(canvas, objX, objA, 'f', dashed: true);
    _drawArrow(canvas, objX, objB, 'g', dashed: true);
    _drawArrow(canvas, objX, objAxB, '∃!', dashed: true);
  }

  void _drawObject(Canvas canvas, Offset pos, String label) {
    canvas.drawCircle(
      pos,
      25,
      Paint()..color = AppTheme.accentPurple.withValues(alpha: 0.3),
    );
    canvas.drawCircle(
      pos,
      25,
      Paint()
        ..color = AppTheme.accentPurple
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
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

  void _drawArrow(
    Canvas canvas,
    Offset from,
    Offset to,
    String label, {
    bool below = false,
    bool dashed = false,
  }) {
    // Shorten arrow to not overlap circles
    final dir = (to - from);
    final len = dir.distance;
    final unit = dir / len;
    final start = from + unit * 30;
    final end = to - unit * 30;

    final paint = Paint()
      ..color = dashed ? Colors.white54 : Colors.white70
      ..strokeWidth = 2;

    if (dashed) {
      // Draw dashed line
      double dashLen = 5;
      double gapLen = 5;
      double dist = 0;
      final totalLen = (end - start).distance;
      final unitVec = (end - start) / totalLen;

      while (dist < totalLen) {
        final segStart = start + unitVec * dist;
        final segEnd = start + unitVec * math.min(dist + dashLen, totalLen);
        canvas.drawLine(segStart, segEnd, paint);
        dist += dashLen + gapLen;
      }
    } else {
      canvas.drawLine(start, end, paint);
    }

    // Arrowhead
    final arrowSize = 8.0;
    final angle = math.atan2(end.dy - start.dy, end.dx - start.dx);
    final path = Path()
      ..moveTo(end.dx, end.dy)
      ..lineTo(
        end.dx - arrowSize * math.cos(angle - 0.4),
        end.dy - arrowSize * math.sin(angle - 0.4),
      )
      ..lineTo(
        end.dx - arrowSize * math.cos(angle + 0.4),
        end.dy - arrowSize * math.sin(angle + 0.4),
      )
      ..close();
    canvas.drawPath(
      path,
      Paint()..color = dashed ? Colors.white54 : Colors.white70,
    );

    // Label
    final midpoint = (start + end) / 2;
    final perpOffset = below ? 12.0 : -12.0;
    final labelPos =
        midpoint + Offset(-unit.dy * perpOffset, unit.dx * perpOffset);

    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      labelPos - Offset(textPainter.width / 2, textPainter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _CategoryPainter oldDelegate) {
    return oldDelegate.example != example;
  }
}
