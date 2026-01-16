import 'package:flutter/material.dart';
import 'dart:math' as math;

/// Animated mathematical icon for Analysis subject
/// Shows epsilon-delta limit visualization
class AnalysisIcon extends StatefulWidget {
  final double size;
  final Color color;
  final bool animate;

  const AnalysisIcon({
    super.key,
    this.size = 80,
    this.color = const Color(0xFF4FC3F7),
    this.animate = true,
  });

  @override
  State<AnalysisIcon> createState() => _AnalysisIconState();
}

class _AnalysisIconState extends State<AnalysisIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    if (widget.animate) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: Size(widget.size, widget.size),
          painter: _AnalysisIconPainter(
            progress: _controller.value,
            color: widget.color,
          ),
        );
      },
    );
  }
}

class _AnalysisIconPainter extends CustomPainter {
  final double progress;
  final Color color;

  _AnalysisIconPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.35;

    // Draw function curve (approaching limit)
    final curvePaint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path();
    for (double x = 0; x <= 1; x += 0.02) {
      final xPos = size.width * 0.1 + x * size.width * 0.8;
      // f(x) = 1/x approaching 0 as x -> infinity (scaled)
      final normalizedX = x * 3 + 0.3;
      final y = 1 / normalizedX;
      final yPos = center.dy - y * radius * 0.8;

      if (x == 0) {
        path.moveTo(xPos, yPos);
      } else {
        path.lineTo(xPos, yPos);
      }
    }
    canvas.drawPath(path, curvePaint);

    // Animated epsilon band
    final epsilon = 0.3 - progress * 0.25; // Shrinking epsilon
    final limitY = center.dy - 0.3 * radius;

    final bandPaint = Paint()
      ..color = color.withValues(alpha: 0.2)
      ..style = PaintingStyle.fill;

    canvas.drawRect(
      Rect.fromLTRB(
        size.width * 0.1,
        limitY - epsilon * radius,
        size.width * 0.9,
        limitY + epsilon * radius,
      ),
      bandPaint,
    );

    // Limit line
    final limitPaint = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;

    canvas.drawLine(
      Offset(size.width * 0.1, limitY),
      Offset(size.width * 0.9, limitY),
      limitPaint,
    );

    // Draw epsilon symbol
    final textPainter = TextPainter(
      text: TextSpan(
        text: 'ε',
        style: TextStyle(
          color: color,
          fontSize: size.width * 0.15,
          fontFamily: 'serif',
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, Offset(size.width * 0.02, limitY - 10));
  }

  @override
  bool shouldRepaint(covariant _AnalysisIconPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

/// Animated mathematical icon for Algebra subject
/// Shows group operation visualization
class AlgebraIcon extends StatefulWidget {
  final double size;
  final Color color;
  final bool animate;

  const AlgebraIcon({
    super.key,
    this.size = 80,
    this.color = const Color(0xFF66BB6A),
    this.animate = true,
  });

  @override
  State<AlgebraIcon> createState() => _AlgebraIconState();
}

class _AlgebraIconState extends State<AlgebraIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 4),
      vsync: this,
    );
    if (widget.animate) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: Size(widget.size, widget.size),
          painter: _AlgebraIconPainter(
            progress: _controller.value,
            color: widget.color,
          ),
        );
      },
    );
  }
}

class _AlgebraIconPainter extends CustomPainter {
  final double progress;
  final Color color;

  _AlgebraIconPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.35;

    // Draw rotating elements (group action on circle)
    final numElements = 6;
    final rotation = progress * 2 * math.pi;

    for (int i = 0; i < numElements; i++) {
      final angle = (i / numElements) * 2 * math.pi + rotation;
      final pos = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );

      final paint = Paint()
        ..color = color.withValues(alpha: 0.3 + 0.7 * (i / numElements))
        ..style = PaintingStyle.fill;

      canvas.drawCircle(pos, size.width * 0.08, paint);

      // Connection lines
      final nextAngle =
          ((i + 1) % numElements / numElements) * 2 * math.pi + rotation;
      final nextPos = Offset(
        center.dx + radius * math.cos(nextAngle),
        center.dy + radius * math.sin(nextAngle),
      );

      final linePaint = Paint()
        ..color = color.withValues(alpha: 0.3)
        ..strokeWidth = 1;

      canvas.drawLine(pos, nextPos, linePaint);
    }

    // Center operation symbol
    final textPainter = TextPainter(
      text: TextSpan(
        text: '⊕',
        style: TextStyle(color: color, fontSize: size.width * 0.25),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(
      canvas,
      Offset(
        center.dx - textPainter.width / 2,
        center.dy - textPainter.height / 2,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant _AlgebraIconPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

/// Animated mathematical icon for Topology subject
/// Shows rubber sheet deformation
class TopologyIcon extends StatefulWidget {
  final double size;
  final Color color;
  final bool animate;

  const TopologyIcon({
    super.key,
    this.size = 80,
    this.color = const Color(0xFFAB47BC),
    this.animate = true,
  });

  @override
  State<TopologyIcon> createState() => _TopologyIconState();
}

class _TopologyIconState extends State<TopologyIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    if (widget.animate) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: Size(widget.size, widget.size),
          painter: _TopologyIconPainter(
            progress: _controller.value,
            color: widget.color,
          ),
        );
      },
    );
  }
}

class _TopologyIconPainter extends CustomPainter {
  final double progress;
  final Color color;

  _TopologyIconPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Morphing shape: circle <-> square
    final path = Path();
    final radius = size.width * 0.35;
    final numPoints = 100;

    for (int i = 0; i <= numPoints; i++) {
      final t = i / numPoints;
      final angle = t * 2 * math.pi;

      // Circle coordinates
      final circleX = math.cos(angle);
      final circleY = math.sin(angle);

      // Square coordinates (using superellipse formula)
      final n = 2 + progress * 6; // Morphs from circle (n=2) to square (n=8)
      final squareX = math.pow(math.cos(angle).abs(), 2 / n) * circleX.sign;
      final squareY = math.pow(math.sin(angle).abs(), 2 / n) * circleY.sign;

      final x = center.dx + squareX * radius;
      final y = center.dy + squareY * radius;

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    // Fill
    final fillPaint = Paint()
      ..color = color.withValues(alpha: 0.2)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    // Stroke
    final strokePaint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    canvas.drawPath(path, strokePaint);

    // Hole (torus topology)
    final holeRadius = size.width * 0.12 * (0.5 + 0.5 * progress);
    final holePaint = Paint()
      ..color = const Color(0xFF0D0D1A)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, holeRadius, holePaint);

    final holeStroke = Paint()
      ..color = color.withValues(alpha: 0.5)
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, holeRadius, holeStroke);
  }

  @override
  bool shouldRepaint(covariant _TopologyIconPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

/// Animated mathematical icon for Geometry/Fractals
/// Shows Sierpinski-like pattern
class FractalIcon extends StatefulWidget {
  final double size;
  final Color color;
  final bool animate;

  const FractalIcon({
    super.key,
    this.size = 80,
    this.color = const Color(0xFFFF7043),
    this.animate = true,
  });

  @override
  State<FractalIcon> createState() => _FractalIconState();
}

class _FractalIconState extends State<FractalIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 5),
      vsync: this,
    );
    if (widget.animate) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomPaint(
          size: Size(widget.size, widget.size),
          painter: _FractalIconPainter(
            progress: _controller.value,
            color: widget.color,
          ),
        );
      },
    );
  }
}

class _FractalIconPainter extends CustomPainter {
  final double progress;
  final Color color;

  _FractalIconPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    // Draw Sierpinski triangle with animated depth
    final depth = (progress * 4).floor() + 1;
    _drawSierpinski(
      canvas,
      Offset(size.width / 2, size.height * 0.1),
      Offset(size.width * 0.1, size.height * 0.9),
      Offset(size.width * 0.9, size.height * 0.9),
      depth,
      color.withValues(alpha: 0.3 + 0.7 * progress),
    );
  }

  void _drawSierpinski(
    Canvas canvas,
    Offset p1,
    Offset p2,
    Offset p3,
    int depth,
    Color c,
  ) {
    if (depth == 0) {
      final path = Path()
        ..moveTo(p1.dx, p1.dy)
        ..lineTo(p2.dx, p2.dy)
        ..lineTo(p3.dx, p3.dy)
        ..close();

      final paint = Paint()
        ..color = c
        ..style = PaintingStyle.fill;
      canvas.drawPath(path, paint);
      return;
    }

    final m1 = Offset((p1.dx + p2.dx) / 2, (p1.dy + p2.dy) / 2);
    final m2 = Offset((p2.dx + p3.dx) / 2, (p2.dy + p3.dy) / 2);
    final m3 = Offset((p1.dx + p3.dx) / 2, (p1.dy + p3.dy) / 2);

    _drawSierpinski(canvas, p1, m1, m3, depth - 1, c);
    _drawSierpinski(canvas, m1, p2, m2, depth - 1, c);
    _drawSierpinski(canvas, m3, m2, p3, depth - 1, c);
  }

  @override
  bool shouldRepaint(covariant _FractalIconPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

/// Factory to get the appropriate icon for a subject
class MathIconFactory {
  static Widget getIcon(
    String subjectId, {
    double size = 80,
    Color? color,
    bool animate = true,
  }) {
    switch (subjectId.toLowerCase()) {
      case 'analysis':
        return AnalysisIcon(
          size: size,
          color: color ?? const Color(0xFF4FC3F7),
          animate: animate,
        );
      case 'algebra':
        return AlgebraIcon(
          size: size,
          color: color ?? const Color(0xFF66BB6A),
          animate: animate,
        );
      case 'topology':
        return TopologyIcon(
          size: size,
          color: color ?? const Color(0xFFAB47BC),
          animate: animate,
        );
      case 'fractals':
      case 'geometry':
        return FractalIcon(
          size: size,
          color: color ?? const Color(0xFFFF7043),
          animate: animate,
        );
      default:
        return Icon(
          Icons.school,
          size: size * 0.6,
          color: color ?? Colors.white54,
        );
    }
  }
}
