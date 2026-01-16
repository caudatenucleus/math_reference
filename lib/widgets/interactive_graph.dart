import 'package:flutter/material.dart';

/// Configuration for the graph's visual appearance
class GraphSettings {
  final bool showGrid;
  final bool showAxes;
  final bool showLabels;
  final Color gridColor;
  final Color axisColor;
  final Color backgroundColor;
  final double strokeWidth;

  const GraphSettings({
    this.showGrid = true,
    this.showAxes = true,
    this.showLabels = true,
    this.gridColor = Colors.grey, // default, will use theme opacity
    this.axisColor = Colors.white,
    this.backgroundColor = Colors.transparent,
    this.strokeWidth = 2.0,
  });
}

/// Helper to transform coordinates
class GraphTransform {
  final double centerX;
  final double centerY;
  final double scale;
  final Size size;

  GraphTransform({
    required this.centerX,
    required this.centerY,
    required this.scale,
    required this.size,
  });

  double toScreenX(double mathX) => (mathX - centerX) * scale + size.width / 2;
  double toScreenY(double mathY) => size.height / 2 - (mathY - centerY) * scale;

  double toMathX(double screenX) =>
      (screenX - size.width / 2) / scale + centerX;
  double toMathY(double screenY) =>
      centerY - (screenY - size.height / 2) / scale;

  Rect get mathBounds {
    final minX = toMathX(0);
    final maxX = toMathX(size.width);
    final minY = toMathY(size.height); // screen height is low y in math? No.
    // Screen Y=height (bottom) -> yMin
    final maxY = toMathY(0);
    return Rect.fromLTRB(minX, minY, maxX, maxY);
  }
}

/// Abstract base class for any drawable mathematical object
abstract class GraphObject {
  bool get visible;
  void draw(Canvas canvas, GraphTransform transform);
}

/// A continuous mathematical function y = f(x)
class GraphFunction extends GraphObject {
  final double Function(double x) function;
  final Color color;
  final double strokeWidth;
  @override
  final bool visible;

  final bool isDashed;

  GraphFunction({
    required this.function,
    required this.color,
    this.strokeWidth = 2.5,
    this.visible = true,
    this.isDashed = false,
  });

  @override
  void draw(Canvas canvas, GraphTransform transform) {
    if (!visible) {
      return;
    }

    final path = Path();
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeJoin = StrokeJoin.round;

    bool first = true;

    // We iterate in screen pixels for optimal resolution?
    // Yes, cleaner: iterate screen X, convert to math X, eval, convert to screen Y.
    for (double sx = 0; sx <= transform.size.width; sx += 2) {
      final mathX = transform.toMathX(sx);
      try {
        // Dash logic
        if (isDashed && (sx / 10).floor() % 2 != 0) {
          first = true;
          continue;
        }

        final mathY = function(mathX);
        if (mathY.isFinite) {
          final sy = transform.toScreenY(mathY);

          // Basic clipping optimization
          if (sy >= -transform.size.height && sy <= transform.size.height * 2) {
            if (first) {
              path.moveTo(sx, sy);
              first = false;
            } else {
              path.lineTo(sx, sy);
            }
          } else {
            first = true;
          }
        } else {
          first = true;
        }
      } catch (e) {
        first = true;
      }
    }
    canvas.drawPath(path, paint);
  }
}

/// A specific point (x,y)
class GraphPoint extends GraphObject {
  final double x;
  final double y;
  final Color color;
  final double radius;
  final String? label;
  @override
  final bool visible;

  GraphPoint({
    required this.x,
    required this.y,
    required this.color,
    this.radius = 6.0,
    this.label,
    this.visible = true,
  });

  @override
  void draw(Canvas canvas, GraphTransform transform) {
    if (!visible) {
      return;
    }
    final sx = transform.toScreenX(x);
    final sy = transform.toScreenY(y);

    // Check if on screen (optional, but good for perf)
    if (sx < -20 ||
        sx > transform.size.width + 20 ||
        sy < -20 ||
        sy > transform.size.height + 20) {
      return;
    }

    canvas.drawCircle(Offset(sx, sy), radius, Paint()..color = color);
    canvas.drawCircle(
      Offset(sx, sy),
      radius / 2,
      Paint()..color = Colors.white,
    );

    if (label != null) {
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      tp.layout();
      tp.paint(canvas, Offset(sx + radius + 4, sy - radius - 4));
    }
  }
}

/// A standard line segment
class GraphLine extends GraphObject {
  final Offset start; // Math coordinates
  final Offset end; // Math coordinates
  final Color color;
  final double width;
  @override
  final bool visible;

  GraphLine({
    required this.start,
    required this.end,
    required this.color,
    this.width = 2.0,
    this.visible = true,
  });

  @override
  void draw(Canvas canvas, GraphTransform transform) {
    if (!visible) {
      return;
    }
    canvas.drawLine(
      Offset(transform.toScreenX(start.dx), transform.toScreenY(start.dy)),
      Offset(transform.toScreenX(end.dx), transform.toScreenY(end.dy)),
      Paint()
        ..color = color
        ..strokeWidth = width,
    );
  }
}

/// Interactive Graph Widget
class InteractiveGraph extends StatefulWidget {
  final List<GraphObject> objects;
  final double initialXRange;
  final GraphSettings settings;

  const InteractiveGraph({
    super.key,
    required this.objects,
    this.initialXRange = 6.0,
    this.settings = const GraphSettings(),
  });

  @override
  State<InteractiveGraph> createState() => _InteractiveGraphState();
}

class _InteractiveGraphState extends State<InteractiveGraph> {
  double _centerX = 0.0;
  double _centerY = 0.0;
  double _scale = 50.0;

  @override
  void initState() {
    super.initState();
    // Defer initialization to layout builder?
    // Or just use arbitrary default and adjust.
    // Ideally update scale based on width/initialXRange.
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Initialize scale once based on width
        if (_scale == 50.0 && constraints.maxWidth > 0) {
          _scale = constraints.maxWidth / widget.initialXRange;
        }

        return GestureDetector(
          onScaleUpdate: (details) {
            setState(() {
              _centerX -= details.focalPointDelta.dx / _scale;
              _centerY += details.focalPointDelta.dy / _scale;

              if (details.scale != 1.0) {
                final newScale = _scale * details.scale;
                _scale = newScale.clamp(10.0, 1000.0);
              }
            });
          },
          child: Container(
            color: widget.settings.backgroundColor,
            child: ClipRect(
              child: CustomPaint(
                size: Size(constraints.maxWidth, constraints.maxHeight),
                painter: _GraphEnginePainter(
                  objects: widget.objects,
                  centerX: _centerX,
                  centerY: _centerY,
                  scale: _scale,
                  settings: widget.settings,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _GraphEnginePainter extends CustomPainter {
  final List<GraphObject> objects;
  final double centerX;
  final double centerY;
  final double scale;
  final GraphSettings settings;

  _GraphEnginePainter({
    required this.objects,
    required this.centerX,
    required this.centerY,
    required this.scale,
    required this.settings,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final transform = GraphTransform(
      centerX: centerX,
      centerY: centerY,
      scale: scale,
      size: size,
    );

    // Grid & Axes
    if (settings.showGrid) {
      _drawGrid(canvas, transform);
    }
    if (settings.showAxes) {
      _drawAxes(canvas, transform);
    }

    // Objects
    for (final obj in objects) {
      obj.draw(canvas, transform);
    }
  }

  void _drawAxes(Canvas canvas, GraphTransform tr) {
    final paint = Paint()
      ..color = settings.axisColor
      ..strokeWidth = settings.strokeWidth;

    // Y-Axis
    final sx0 = tr.toScreenX(0);
    if (sx0 >= 0 && sx0 <= tr.size.width) {
      canvas.drawLine(Offset(sx0, 0), Offset(sx0, tr.size.height), paint);
    }
    // X-Axis
    final sy0 = tr.toScreenY(0);
    if (sy0 >= 0 && sy0 <= tr.size.height) {
      canvas.drawLine(Offset(0, sy0), Offset(tr.size.width, sy0), paint);
    }
  }

  void _drawGrid(Canvas canvas, GraphTransform tr) {
    final bounds = tr.mathBounds;
    final range = bounds.width;

    double step = 1.0;
    if (range < 2) {
      step = 0.2;
    } else if (range < 5) {
      step = 0.5;
    } else if (range < 12) {
      step = 1.0;
    } else if (range < 25) {
      step = 2.0;
    } else if (range < 60) {
      step = 5.0;
    } else {
      step = 10.0;
    }

    final paint = Paint()
      ..color = settings.gridColor.withValues(alpha: 0.15)
      ..strokeWidth = 1.0;

    final textStyle = TextStyle(
      color: settings.axisColor.withValues(alpha: 0.6),
      fontSize: 10,
    );
    final tp = TextPainter(textDirection: TextDirection.ltr);

    // Verticals
    final startX = (bounds.left / step).floor() * step;
    for (double x = startX; x <= bounds.right; x += step) {
      final sx = tr.toScreenX(x);
      canvas.drawLine(Offset(sx, 0), Offset(sx, tr.size.height), paint);

      if (settings.showLabels && x.abs() > step / 10) {
        tp.text = TextSpan(text: _fmt(x), style: textStyle);
        tp.layout();
        tp.paint(canvas, Offset(sx + 3, tr.toScreenY(0) + 3));
      }
    }

    // Horizontals
    final startY =
        (bounds.bottom / step).floor() *
        step; // defined by min Y (which is bottom visually?)
    // bounds.bottom is roughly minY?
    // Rect.fromLTRB uses minX, minY, maxX, maxY.
    // In math: bottom is minY.
    for (double y = startY; y <= bounds.top; y += step) {
      final sy = tr.toScreenY(y);
      canvas.drawLine(Offset(0, sy), Offset(tr.size.width, sy), paint);

      if (settings.showLabels && y.abs() > step / 10) {
        tp.text = TextSpan(text: _fmt(y), style: textStyle);
        tp.layout();
        tp.paint(canvas, Offset(tr.toScreenX(0) + 4, sy - 14));
      }
    }
  }

  String _fmt(double d) {
    if (d == d.roundToDouble()) {
      return d.toInt().toString();
    }
    return d.toStringAsFixed(1);
  }

  @override
  bool shouldRepaint(covariant _GraphEnginePainter old) => true; // Simple, or check change
}
