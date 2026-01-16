import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Interactive visualizer for Riemann sums showing area approximation.
class RiemannSumVisualizer extends StatefulWidget {
  const RiemannSumVisualizer({super.key});

  @override
  State<RiemannSumVisualizer> createState() => _RiemannSumVisualizerState();
}

enum RiemannType { left, right, midpoint }

class _RiemannSumVisualizerState extends State<RiemannSumVisualizer> {
  int _numRectangles = 5;
  RiemannType _type = RiemannType.left;

  // Integrate x^2 from 0 to 2
  final double _a = 0;
  final double _b = 2;

  double _f(double x) => x * x;

  double get _exactIntegral => 8 / 3; // ∫x² from 0 to 2 = 8/3

  double get _riemannSum {
    final dx = (_b - _a) / _numRectangles;
    double sum = 0;

    for (int i = 0; i < _numRectangles; i++) {
      double samplePoint;
      switch (_type) {
        case RiemannType.left:
          samplePoint = _a + i * dx;
          break;
        case RiemannType.right:
          samplePoint = _a + (i + 1) * dx;
          break;
        case RiemannType.midpoint:
          samplePoint = _a + (i + 0.5) * dx;
          break;
      }
      sum += _f(samplePoint) * dx;
    }
    return sum;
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
            height: 220,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: CustomPaint(
                size: Size.infinite,
                painter: _RiemannPainter(
                  f: _f,
                  a: _a,
                  b: _b,
                  numRectangles: _numRectangles,
                  type: _type,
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
                Text('∫₀² x² dx', style: AppTheme.headingSmall),
                const SizedBox(height: 8),

                // Results
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildResult('Riemann', _riemannSum, AppTheme.accentGreen),
                    _buildResult('Exact', _exactIntegral, AppTheme.accentCyan),
                    _buildResult(
                      'Error',
                      (_riemannSum - _exactIntegral).abs(),
                      Colors.orange,
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Type selector
                Wrap(
                  spacing: 8,
                  children: RiemannType.values.map((t) {
                    final isSelected = _type == t;
                    return ChoiceChip(
                      label: Text(_typeLabel(t)),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) setState(() => _type = t);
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

                const SizedBox(height: 8),

                // Rectangle slider
                Row(
                  children: [
                    Text('n = $_numRectangles', style: AppTheme.bodyMedium),
                    Expanded(
                      child: Slider(
                        value: _numRectangles.toDouble(),
                        min: 2,
                        max: 30,
                        divisions: 28,
                        onChanged: (v) =>
                            setState(() => _numRectangles = v.round()),
                        activeColor: AppTheme.accentGreen,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResult(String label, double value, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: AppTheme.bodyMedium.copyWith(
            color: Colors.white54,
            fontSize: 11,
          ),
        ),
        Text(
          value.toStringAsFixed(4),
          style: AppTheme.bodyMedium.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  String _typeLabel(RiemannType t) {
    switch (t) {
      case RiemannType.left:
        return 'Left';
      case RiemannType.right:
        return 'Right';
      case RiemannType.midpoint:
        return 'Midpoint';
    }
  }
}

class _RiemannPainter extends CustomPainter {
  final double Function(double) f;
  final double a, b;
  final int numRectangles;
  final RiemannType type;

  _RiemannPainter({
    required this.f,
    required this.a,
    required this.b,
    required this.numRectangles,
    required this.type,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final marginLeft = 40.0;
    final marginBottom = 30.0;
    final plotWidth = size.width - marginLeft - 20;
    final plotHeight = size.height - marginBottom - 20;

    final maxY = 4.5; // f(2) = 4, give some margin

    Offset toScreen(double x, double y) {
      return Offset(
        marginLeft + (x - a) / (b - a) * plotWidth,
        size.height - marginBottom - (y / maxY) * plotHeight,
      );
    }

    // Draw axes
    final axisPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.5)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(marginLeft, size.height - marginBottom),
      Offset(size.width - 20, size.height - marginBottom),
      axisPaint,
    );
    canvas.drawLine(
      Offset(marginLeft, size.height - marginBottom),
      Offset(marginLeft, 20),
      axisPaint,
    );

    // Draw rectangles
    final dx = (b - a) / numRectangles;
    for (int i = 0; i < numRectangles; i++) {
      double samplePoint;
      switch (type) {
        case RiemannType.left:
          samplePoint = a + i * dx;
          break;
        case RiemannType.right:
          samplePoint = a + (i + 1) * dx;
          break;
        case RiemannType.midpoint:
          samplePoint = a + (i + 0.5) * dx;
          break;
      }

      final height = f(samplePoint);
      final left = toScreen(a + i * dx, 0);
      final right = toScreen(a + (i + 1) * dx, height);

      final rect = Rect.fromPoints(Offset(left.dx, toScreen(0, 0).dy), right);

      canvas.drawRect(
        rect,
        Paint()..color = AppTheme.accentGreen.withValues(alpha: 0.4),
      );
      canvas.drawRect(
        rect,
        Paint()
          ..color = AppTheme.accentGreen
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }

    // Draw function
    final funcPaint = Paint()
      ..color = Colors.blue
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path();
    bool first = true;
    for (double x = a; x <= b; x += 0.02) {
      final pos = toScreen(x, f(x));
      if (first) {
        path.moveTo(pos.dx, pos.dy);
        first = false;
      } else {
        path.lineTo(pos.dx, pos.dy);
      }
    }
    canvas.drawPath(path, funcPaint);

    // Labels
    _drawLabel(
      canvas,
      Offset(marginLeft - 5, size.height - marginBottom + 15),
      '0',
    );
    _drawLabel(
      canvas,
      Offset(marginLeft + plotWidth - 5, size.height - marginBottom + 15),
      '2',
    );
    _drawLabel(canvas, Offset(marginLeft - 20, toScreen(0, 4).dy - 5), '4');
  }

  void _drawLabel(Canvas canvas, Offset pos, String text) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(color: Colors.white54, fontSize: 11),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, pos);
  }

  @override
  bool shouldRepaint(covariant _RiemannPainter oldDelegate) {
    return oldDelegate.numRectangles != numRectangles ||
        oldDelegate.type != type;
  }
}
