import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Visualizer for contour integrals and residue theorem in complex analysis.
class ContourIntegralVisualizer extends StatefulWidget {
  const ContourIntegralVisualizer({super.key});

  @override
  State<ContourIntegralVisualizer> createState() =>
      _ContourIntegralVisualizerState();
}

class _ContourIntegralVisualizerState extends State<ContourIntegralVisualizer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  // Contour settings
  double _radius = 1.5;
  double _centerX = 0.0;
  final double _centerY = 0.0;

  // Function type
  int _functionType = 0; // 0: 1/z, 1: 1/(z-a), 2: 1/z², 3: z

  // Pole locations
  List<Offset> _poles = [const Offset(0, 0)];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
    _animation = Tween<double>(
      begin: 0,
      end: 2 * math.pi,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.linear));
    _controller.repeat();
    _updatePoles();
  }

  void _updatePoles() {
    switch (_functionType) {
      case 0: // 1/z
      case 2: // 1/z²
        _poles = [const Offset(0, 0)];
        break;
      case 1: // 1/(z-a)
        _poles = [const Offset(0.5, 0.5)];
        break;
      case 3: // z (no poles)
        _poles = [];
        break;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _isPoleInsideContour(Offset pole) {
    final dx = pole.dx - _centerX;
    final dy = pole.dy - _centerY;
    return dx * dx + dy * dy < _radius * _radius;
  }

  String _getIntegralResult() {
    int polesInside = 0;
    for (final pole in _poles) {
      if (_isPoleInsideContour(pole)) {
        polesInside++;
      }
    }

    switch (_functionType) {
      case 0: // 1/z - residue at z=0 is 1
        return polesInside > 0 ? '2πi' : '0';
      case 1: // 1/(z-a) - residue at z=a is 1
        return polesInside > 0 ? '2πi' : '0';
      case 2: // 1/z² - residue at z=0 is 0
        return '0';
      case 3: // z - analytic everywhere
        return '0';
      default:
        return '0';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        // Function selector
        Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (int i = 0; i < 4; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(_getFunctionLabel(i)),
                      selected: _functionType == i,
                      onSelected: (selected) {
                        if (selected) {
                          setState(() {
                            _functionType = i;
                            _updatePoles();
                          });
                        }
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),

        // Visualization
        SizedBox(
          height: 280,
          child: AnimatedBuilder(
            animation: _animation,
            builder: (context, _) {
              return CustomPaint(
                painter: _ContourPainter(
                  t: _animation.value,
                  radius: _radius,
                  centerX: _centerX,
                  centerY: _centerY,
                  poles: _poles,
                  functionType: _functionType,
                  accentColor: theme.colorScheme.primary,
                  poleColor: Colors.red,
                  textColor: theme.colorScheme.onSurface,
                ),
                child: const SizedBox.expand(),
              );
            },
          ),
        ),

        // Controls
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Radius control
              Row(
                children: [
                  const Text('Radius: '),
                  Expanded(
                    child: Slider(
                      value: _radius,
                      min: 0.5,
                      max: 2.5,
                      onChanged: (v) => setState(() => _radius = v),
                    ),
                  ),
                  SizedBox(width: 40, child: Text(_radius.toStringAsFixed(1))),
                ],
              ),
              // Center X control
              Row(
                children: [
                  const Text('Center X: '),
                  Expanded(
                    child: Slider(
                      value: _centerX,
                      min: -2,
                      max: 2,
                      onChanged: (v) => setState(() => _centerX = v),
                    ),
                  ),
                  SizedBox(width: 40, child: Text(_centerX.toStringAsFixed(1))),
                ],
              ),

              const SizedBox(height: 16),

              // Result
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  children: [
                    Text(
                      '∮ ${_getFunctionLabel(_functionType)} dz',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontFamily: 'serif',
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '= ${_getIntegralResult()}',
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: theme.colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _poles.isEmpty
                          ? 'No poles - function is analytic'
                          : _isPoleInsideContour(_poles.first)
                          ? 'Pole inside contour!'
                          : 'Pole outside contour',
                      style: TextStyle(
                        color: _poles.isEmpty
                            ? Colors.green
                            : _isPoleInsideContour(_poles.first)
                            ? Colors.red
                            : Colors.orange,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _getFunctionLabel(int type) {
    switch (type) {
      case 0:
        return '1/z';
      case 1:
        return '1/(z-a)';
      case 2:
        return '1/z²';
      case 3:
        return 'z';
      default:
        return '';
    }
  }
}

class _ContourPainter extends CustomPainter {
  final double t;
  final double radius;
  final double centerX;
  final double centerY;
  final List<Offset> poles;
  final int functionType;
  final Color accentColor;
  final Color poleColor;
  final Color textColor;

  _ContourPainter({
    required this.t,
    required this.radius,
    required this.centerX,
    required this.centerY,
    required this.poles,
    required this.functionType,
    required this.accentColor,
    required this.poleColor,
    required this.textColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final origin = Offset(size.width / 2, size.height / 2);
    final scale = math.min(size.width, size.height) / 6;

    // Draw grid
    _drawGrid(canvas, size, origin, scale);

    // Draw axes
    _drawAxes(canvas, size, origin);

    // Draw poles
    for (final pole in poles) {
      final polePos = Offset(
        origin.dx + pole.dx * scale,
        origin.dy - pole.dy * scale,
      );

      // X mark for pole
      final xPaint = Paint()
        ..color = poleColor
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke;

      canvas.drawLine(
        polePos + const Offset(-8, -8),
        polePos + const Offset(8, 8),
        xPaint,
      );
      canvas.drawLine(
        polePos + const Offset(-8, 8),
        polePos + const Offset(8, -8),
        xPaint,
      );

      // Label
      final textPainter = TextPainter(
        text: TextSpan(
          text: 'pole',
          style: TextStyle(color: poleColor, fontSize: 10),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(canvas, polePos + const Offset(10, -15));
    }

    // Draw contour (circle)
    final contourCenter = Offset(
      origin.dx + centerX * scale,
      origin.dy - centerY * scale,
    );

    final contourPaint = Paint()
      ..color = accentColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    canvas.drawCircle(contourCenter, radius * scale, contourPaint);

    // Draw direction arrow on contour
    final arrowAngle = t;
    final arrowPos = Offset(
      contourCenter.dx + radius * scale * math.cos(arrowAngle),
      contourCenter.dy - radius * scale * math.sin(arrowAngle),
    );

    // Moving point
    canvas.drawCircle(arrowPos, 8, Paint()..color = accentColor);

    // Direction indicator (arrow tangent to circle)
    final tangentAngle = arrowAngle + math.pi / 2;
    final arrowEnd = Offset(
      arrowPos.dx + 20 * math.cos(tangentAngle),
      arrowPos.dy - 20 * math.sin(tangentAngle),
    );

    final arrowPaint = Paint()
      ..color = accentColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    canvas.drawLine(arrowPos, arrowEnd, arrowPaint);

    // Contour label
    final labelAngle = math.pi / 4;
    final labelPos = Offset(
      contourCenter.dx + (radius * scale + 15) * math.cos(labelAngle),
      contourCenter.dy - (radius * scale + 15) * math.sin(labelAngle),
    );

    final textPainter = TextPainter(
      text: TextSpan(
        text: 'γ',
        style: TextStyle(
          color: accentColor,
          fontSize: 16,
          fontWeight: FontWeight.bold,
          fontStyle: FontStyle.italic,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, labelPos);
  }

  void _drawGrid(Canvas canvas, Size size, Offset origin, double scale) {
    final paint = Paint()
      ..color = textColor.withValues(alpha: 0.1)
      ..strokeWidth = 1;

    for (double i = -5; i <= 5; i++) {
      // Vertical
      final x = origin.dx + i * scale;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);

      // Horizontal
      final y = origin.dy + i * scale;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  void _drawAxes(Canvas canvas, Size size, Offset origin) {
    final axisPaint = Paint()
      ..color = textColor.withValues(alpha: 0.5)
      ..strokeWidth = 2;

    canvas.drawLine(
      Offset(0, origin.dy),
      Offset(size.width, origin.dy),
      axisPaint,
    );
    canvas.drawLine(
      Offset(origin.dx, 0),
      Offset(origin.dx, size.height),
      axisPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ContourPainter oldDelegate) {
    return t != oldDelegate.t ||
        radius != oldDelegate.radius ||
        centerX != oldDelegate.centerX ||
        centerY != oldDelegate.centerY;
  }
}
