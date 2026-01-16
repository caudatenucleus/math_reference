import 'package:flutter/material.dart';
import 'dart:math' as math;

/// Visualizer for Category Theory concepts
/// Supports: category diagrams, functors, natural transformations, adjunctions
class CategoryVisualizer extends StatefulWidget {
  const CategoryVisualizer({super.key});

  @override
  State<CategoryVisualizer> createState() => _CategoryVisualizerState();
}

class _CategoryVisualizerState extends State<CategoryVisualizer>
    with SingleTickerProviderStateMixin {
  String _mode = 'category';
  late AnimationController _controller;
  double _t = 0.0;

  final List<String> _modes = ['category', 'functor', 'natural', 'adjunction'];

  final Map<String, String> _modeLabels = {
    'category': 'Category',
    'functor': 'Functor',
    'natural': 'Natural Trans.',
    'adjunction': 'Adjunction',
  };

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 3))
          ..addListener(() {
            setState(() {
              _t = _controller.value;
            });
          });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _animate() {
    if (_controller.isAnimating) {
      _controller.stop();
    } else {
      _controller.repeat();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Mode selector
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _modes.map((mode) {
              final isSelected = mode == _mode;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(_modeLabels[mode]!),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      setState(() => _mode = mode);
                      _controller.reset();
                    }
                  },
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),
        // Visualization area
        SizedBox(
          height: 280,
          child: CustomPaint(
            painter: _CategoryPainter(
              mode: _mode,
              t: _t,
              colors: Theme.of(context).brightness == Brightness.dark
                  ? _darkColors
                  : _lightColors,
            ),
            size: Size.infinite,
          ),
        ),
        const SizedBox(height: 12),
        // Controls
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton.icon(
              onPressed: _animate,
              icon: Icon(
                _controller.isAnimating ? Icons.pause : Icons.play_arrow,
              ),
              label: Text(_controller.isAnimating ? 'Pause' : 'Animate'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // Description
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            _getDescription(),
            style: Theme.of(context).textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  String _getDescription() {
    switch (_mode) {
      case 'category':
        return 'A category has objects (nodes) and morphisms (arrows). '
            'Every object has an identity morphism, and morphisms compose associatively.';
      case 'functor':
        return 'A functor F: C → D maps objects to objects and morphisms to morphisms, '
            'preserving identity and composition: F(id) = id, F(g∘f) = F(g)∘F(f).';
      case 'natural':
        return 'A natural transformation η: F ⇒ G assigns to each object A a morphism η_A: F(A) → G(A) '
            'such that the naturality square commutes for every morphism f.';
      case 'adjunction':
        return 'An adjunction F ⊣ G means Hom(F(A), B) ≅ Hom(A, G(B)) naturally. '
            'The unit η: id → GF and counit ε: FG → id satisfy triangle identities.';
      default:
        return '';
    }
  }

  static const _lightColors = _CategoryColors(
    background: Color(0xFFF5F5F5),
    object: Color(0xFF1976D2),
    object2: Color(0xFFD32F2F),
    morphism: Color(0xFF388E3C),
    natural: Color(0xFFFF9800),
    text: Colors.black87,
  );

  static const _darkColors = _CategoryColors(
    background: Color(0xFF1E1E1E),
    object: Color(0xFF42A5F5),
    object2: Color(0xFFEF5350),
    morphism: Color(0xFF66BB6A),
    natural: Color(0xFFFFB74D),
    text: Colors.white70,
  );
}

class _CategoryColors {
  final Color background;
  final Color object;
  final Color object2;
  final Color morphism;
  final Color natural;
  final Color text;

  const _CategoryColors({
    required this.background,
    required this.object,
    required this.object2,
    required this.morphism,
    required this.natural,
    required this.text,
  });
}

class _CategoryPainter extends CustomPainter {
  final String mode;
  final double t;
  final _CategoryColors colors;

  _CategoryPainter({required this.mode, required this.t, required this.colors});

  @override
  void paint(Canvas canvas, Size size) {
    switch (mode) {
      case 'category':
        _drawCategory(canvas, size);
        break;
      case 'functor':
        _drawFunctor(canvas, size);
        break;
      case 'natural':
        _drawNaturalTransformation(canvas, size);
        break;
      case 'adjunction':
        _drawAdjunction(canvas, size);
        break;
    }
  }

  void _drawCategory(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = math.min(cx, cy) * 0.7;

    // Draw 4 objects in a square pattern
    final objects = [
      Offset(cx - r * 0.5, cy - r * 0.4),
      Offset(cx + r * 0.5, cy - r * 0.4),
      Offset(cx - r * 0.5, cy + r * 0.4),
      Offset(cx + r * 0.5, cy + r * 0.4),
    ];
    final labels = ['A', 'B', 'C', 'D'];

    // Draw morphisms (arrows)
    final morphisms = [
      (0, 1, 'f'), // A → B
      (0, 2, 'g'), // A → C
      (1, 3, 'h'), // B → D
      (2, 3, 'k'), // C → D
    ];

    final arrowPaint = Paint()
      ..color = colors.morphism
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    for (final (from, to, label) in morphisms) {
      final animatedProgress =
          ((t * 4 - morphisms.indexOf((from, to, label))) % 1.0).clamp(
            0.0,
            1.0,
          );
      _drawArrow(
        canvas,
        objects[from],
        objects[to],
        arrowPaint,
        label,
        animatedProgress,
      );
    }

    // Draw identity morphisms (loops)
    _drawLoop(canvas, objects[0], arrowPaint, 'id_A', true);
    _drawLoop(canvas, objects[3], arrowPaint, 'id_D', false);

    // Draw objects (nodes)
    final objectPaint = Paint()..color = colors.object;
    for (int i = 0; i < objects.length; i++) {
      canvas.drawCircle(objects[i], 20, objectPaint);
      _drawText(canvas, labels[i], objects[i], colors.background);
    }
  }

  void _drawFunctor(Canvas canvas, Size size) {
    final leftCx = size.width * 0.25;
    final rightCx = size.width * 0.75;
    final cy = size.height / 2;

    // Category C (left)
    final cObjects = [
      Offset(leftCx, cy - 50),
      Offset(leftCx - 40, cy + 40),
      Offset(leftCx + 40, cy + 40),
    ];

    // Category D (right)
    final dObjects = [
      Offset(rightCx, cy - 50),
      Offset(rightCx - 40, cy + 40),
      Offset(rightCx + 40, cy + 40),
    ];

    final objectPaint = Paint()..color = colors.object;
    final object2Paint = Paint()..color = colors.object2;
    final arrowPaint = Paint()
      ..color = colors.morphism
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Draw C morphisms
    _drawArrow(canvas, cObjects[0], cObjects[1], arrowPaint, 'f', 1.0);
    _drawArrow(canvas, cObjects[0], cObjects[2], arrowPaint, 'g', 1.0);

    // Draw D morphisms
    _drawArrow(canvas, dObjects[0], dObjects[1], arrowPaint, 'F(f)', 1.0);
    _drawArrow(canvas, dObjects[0], dObjects[2], arrowPaint, 'F(g)', 1.0);

    // Draw functor arrow (animated)
    final functorPaint = Paint()
      ..color = colors.natural
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final startX = leftCx + 60;
    final endX = rightCx - 60;
    final animX = startX + (endX - startX) * t;

    canvas.drawLine(Offset(startX, cy), Offset(animX, cy), functorPaint);
    _drawArrowHead(canvas, Offset(animX, cy), 0, functorPaint);

    // Draw category labels
    _drawText(canvas, 'C', Offset(leftCx, cy + 100), colors.text);
    _drawText(canvas, 'D', Offset(rightCx, cy + 100), colors.text);
    _drawText(
      canvas,
      'F',
      Offset((leftCx + rightCx) / 2, cy - 20),
      colors.natural,
    );

    // Draw objects
    for (int i = 0; i < 3; i++) {
      canvas.drawCircle(cObjects[i], 15, objectPaint);
      canvas.drawCircle(dObjects[i], 15, object2Paint);
    }
    _drawText(canvas, 'A', cObjects[0], colors.background);
    _drawText(canvas, 'B', cObjects[1], colors.background);
    _drawText(canvas, 'C', cObjects[2], colors.background);
    _drawText(canvas, 'F(A)', dObjects[0], colors.background, fontSize: 8);
    _drawText(canvas, 'F(B)', dObjects[1], colors.background, fontSize: 8);
    _drawText(canvas, 'F(C)', dObjects[2], colors.background, fontSize: 8);
  }

  void _drawNaturalTransformation(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    // Naturality square
    final corners = [
      Offset(cx - 80, cy - 60), // F(A)
      Offset(cx + 80, cy - 60), // F(B)
      Offset(cx - 80, cy + 60), // G(A)
      Offset(cx + 80, cy + 60), // G(B)
    ];

    final arrowPaint = Paint()
      ..color = colors.morphism
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final natPaint = Paint()
      ..color = colors.natural
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // Horizontal arrows (functor action)
    _drawArrow(canvas, corners[0], corners[1], arrowPaint, 'F(f)', 1.0);
    _drawArrow(canvas, corners[2], corners[3], arrowPaint, 'G(f)', 1.0);

    // Vertical arrows (natural transformation components)
    final verticalProgress = (t * 2).clamp(0.0, 1.0);
    _drawArrow(
      canvas,
      corners[0],
      corners[2],
      natPaint,
      'η_A',
      verticalProgress,
    );
    _drawArrow(
      canvas,
      corners[1],
      corners[3],
      natPaint,
      'η_B',
      verticalProgress,
    );

    // Draw animated path showing commutativity
    if (t > 0.5) {
      final pathPaint = Paint()
        ..color = colors.object.withValues(alpha: 0.5)
        ..strokeWidth = 8
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round;

      // Path 1: right then down
      canvas.drawLine(corners[0], corners[1], pathPaint);
      canvas.drawLine(corners[1], corners[3], pathPaint);
    }

    // Draw objects
    final objectPaint = Paint()..color = colors.object;
    final object2Paint = Paint()..color = colors.object2;

    canvas.drawCircle(corners[0], 18, objectPaint);
    canvas.drawCircle(corners[1], 18, objectPaint);
    canvas.drawCircle(corners[2], 18, object2Paint);
    canvas.drawCircle(corners[3], 18, object2Paint);

    _drawText(canvas, 'F(A)', corners[0], colors.background, fontSize: 9);
    _drawText(canvas, 'F(B)', corners[1], colors.background, fontSize: 9);
    _drawText(canvas, 'G(A)', corners[2], colors.background, fontSize: 9);
    _drawText(canvas, 'G(B)', corners[3], colors.background, fontSize: 9);

    // Commutativity label
    _drawText(canvas, '□ commutes', Offset(cx, cy), colors.text, fontSize: 12);
  }

  void _drawAdjunction(Canvas canvas, Size size) {
    final leftCx = size.width * 0.3;
    final rightCx = size.width * 0.7;
    final cy = size.height / 2;

    // Draw category circles
    final catPaint = Paint()
      ..color = colors.object.withValues(alpha: 0.2)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(Offset(leftCx, cy), 70, catPaint);
    canvas.drawCircle(Offset(rightCx, cy), 70, catPaint);

    // Draw objects
    final objPaint = Paint()..color = colors.object;
    final obj2Paint = Paint()..color = colors.object2;

    canvas.drawCircle(Offset(leftCx, cy), 15, objPaint);
    canvas.drawCircle(Offset(rightCx, cy), 15, obj2Paint);

    _drawText(canvas, 'A', Offset(leftCx, cy), colors.background);
    _drawText(canvas, 'B', Offset(rightCx, cy), colors.background);

    // Draw F and G functors (curved arrows)
    final arrowPaint = Paint()
      ..color = colors.morphism
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // F: C → D (top arrow, animated)
    final fPath = Path();
    final fStart = Offset(leftCx + 30, cy - 40);
    final fEnd = Offset(rightCx - 30, cy - 40);
    final fControl = Offset((leftCx + rightCx) / 2, cy - 100);
    fPath.moveTo(fStart.dx, fStart.dy);
    fPath.quadraticBezierTo(fControl.dx, fControl.dy, fEnd.dx, fEnd.dy);

    final fMetrics = fPath.computeMetrics().first;
    final fAnimPath = fMetrics.extractPath(0, fMetrics.length * t);
    canvas.drawPath(fAnimPath, arrowPaint);
    if (t > 0.9) {
      _drawArrowHead(canvas, fEnd, -0.3, arrowPaint);
    }
    _drawText(
      canvas,
      'F',
      Offset((leftCx + rightCx) / 2, cy - 90),
      colors.morphism,
    );

    // G: D → C (bottom arrow, animated)
    final gPath = Path();
    final gStart = Offset(rightCx - 30, cy + 40);
    final gEnd = Offset(leftCx + 30, cy + 40);
    final gControl = Offset((leftCx + rightCx) / 2, cy + 100);
    gPath.moveTo(gStart.dx, gStart.dy);
    gPath.quadraticBezierTo(gControl.dx, gControl.dy, gEnd.dx, gEnd.dy);

    final gMetrics = gPath.computeMetrics().first;
    final gAnimPath = gMetrics.extractPath(0, gMetrics.length * t);
    canvas.drawPath(gAnimPath, arrowPaint);
    if (t > 0.9) {
      _drawArrowHead(canvas, gEnd, math.pi + 0.3, arrowPaint);
    }
    _drawText(
      canvas,
      'G',
      Offset((leftCx + rightCx) / 2, cy + 90),
      colors.morphism,
    );

    // Labels
    _drawText(canvas, 'C', Offset(leftCx, cy + 90), colors.text);
    _drawText(canvas, 'D', Offset(rightCx, cy + 90), colors.text);
    _drawText(
      canvas,
      'F ⊣ G',
      Offset(size.width / 2, cy - 10),
      colors.natural,
      fontSize: 16,
    );
  }

  void _drawArrow(
    Canvas canvas,
    Offset from,
    Offset to,
    Paint paint,
    String label,
    double progress,
  ) {
    final direction = (to - from);
    final length = direction.distance;
    final unit = direction / length;

    // Shorten to account for node radius
    final start = from + unit * 22;
    final end = from + unit * (22 + (length - 44) * progress);

    canvas.drawLine(start, end, paint);

    if (progress > 0.9) {
      final angle = math.atan2(direction.dy, direction.dx);
      _drawArrowHead(canvas, end, angle, paint);
    }

    // Draw label at midpoint
    final mid = (from + to) / 2 + Offset(-unit.dy, unit.dx) * 15;
    _drawText(canvas, label, mid, colors.text, fontSize: 10);
  }

  void _drawArrowHead(Canvas canvas, Offset tip, double angle, Paint paint) {
    final headLength = 10.0;
    final headAngle = 0.5;

    final p1 =
        tip -
        Offset(
          math.cos(angle - headAngle) * headLength,
          math.sin(angle - headAngle) * headLength,
        );
    final p2 =
        tip -
        Offset(
          math.cos(angle + headAngle) * headLength,
          math.sin(angle + headAngle) * headLength,
        );

    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(p1.dx, p1.dy)
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(p2.dx, p2.dy);

    canvas.drawPath(path, paint);
  }

  void _drawLoop(
    Canvas canvas,
    Offset center,
    Paint paint,
    String label,
    bool left,
  ) {
    final loopRadius = 25.0;
    final loopCenter = center + Offset(left ? -30 : 30, -30);

    canvas.drawArc(
      Rect.fromCircle(center: loopCenter, radius: loopRadius),
      left ? 0.5 : 2.0,
      4.5,
      false,
      paint,
    );

    _drawText(
      canvas,
      label,
      loopCenter + Offset(0, -20),
      colors.text,
      fontSize: 9,
    );
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset position,
    Color color, {
    double fontSize = 12,
  }) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      position - Offset(textPainter.width / 2, textPainter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _CategoryPainter oldDelegate) {
    return oldDelegate.mode != mode || oldDelegate.t != t;
  }
}
