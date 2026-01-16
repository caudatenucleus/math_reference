import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/animated_background.dart';
import '../../widgets/parameter_slider.dart';

/// Interactive Riemann sum visualization
/// Now supports transformations A * f(k * x)
class RiemannSumScreen extends StatefulWidget {
  const RiemannSumScreen({super.key});

  @override
  State<RiemannSumScreen> createState() => _RiemannSumScreenState();
}

class _RiemannSumScreenState extends State<RiemannSumScreen> {
  int _rectangles = 10;
  final double _lowerBound = -2.0;
  final double _upperBound = 2.0;
  String _selectedFunction = 'sin';
  String _method = 'left';

  // Customization
  double _amplitude = 1.0;
  double _frequency = 1.0;

  final Map<String, double Function(double)> _baseFunctions = {
    'sin': (x) => math.sin(x),
    'cos': (x) => math.cos(x),
    'x²': (x) => x * x,
    'x³': (x) => x * x * x,
    '√x': (x) => x >= 0 ? math.sqrt(x) : 0,
    '1/x': (x) => x.abs() > 0.1 ? 1 / x : 0,
    'eˣ': (x) => math.exp(x),
    'e⁻ˣ²': (x) => math.exp(-x * x), // Gaussian
    'ln(x)': (x) => x > 0 ? math.log(x) : -10,
    'tan': (x) => math.tan(x).clamp(-10, 10),
    '|x|': (x) => x.abs(),
    'x·sin(x)': (x) => x * math.sin(x),
    'sin²': (x) => math.pow(math.sin(x), 2).toDouble(),
    '1/(1+x²)': (x) => 1 / (1 + x * x), // Arctangent derivative
    '√(1-x²)': (x) => x.abs() <= 1 ? math.sqrt(1 - x * x) : 0, // Circle
  };

  // Evaluate transformed function
  double _f(double x) {
    final base = _baseFunctions[_selectedFunction]!;
    // A * f(k * x)
    // For x^2, it becomes A * (kx)^2
    return _amplitude * base(_frequency * x);
  }

  double _calculateRiemannSum() {
    final dx = (_upperBound - _lowerBound) / _rectangles;
    double sum = 0;

    for (int i = 0; i < _rectangles; i++) {
      double x;
      switch (_method) {
        case 'left':
          x = _lowerBound + i * dx;
          break;
        case 'right':
          x = _lowerBound + (i + 1) * dx;
          break;
        case 'midpoint':
          x = _lowerBound + (i + 0.5) * dx;
          break;
        default:
          x = _lowerBound + i * dx;
      }
      sum += _f(x) * dx;
    }
    return sum;
  }

  // Exact integral of A * f(k*x) from a to b
  // Let u = kx, du = k dx => dx = du/k
  // Int = (A/k) * [F(u)] from ka to kb
  // where F is antiderivative of basic f
  double _calculateExactIntegral() {
    final k = _frequency;
    final A = _amplitude;
    final a = _lowerBound * k;
    final b = _upperBound * k;

    double valB = 0;
    double valA = 0;

    switch (_selectedFunction) {
      case 'sin':
        // Antiderivative of sin(u) is -cos(u)
        valB = -math.cos(b);
        valA = -math.cos(a);
        break;
      case 'x²':
        // Antiderivative of u^2 is u^3 / 3
        valB = math.pow(b, 3) / 3;
        valA = math.pow(a, 3) / 3;
        break;
      case 'cos':
        // Antiderivative of cos(u) is sin(u)
        valB = math.sin(b);
        valA = math.sin(a);
        break;
      case '√x':
        // Antiderivative of sqrt(u) is (2/3)u^(3/2)
        valB = (2 / 3) * math.pow(b, 1.5);
        valA = (2 / 3) * math.pow(a, 1.5);
        break;
    }

    return (A / k) * (valB - valA);
  }

  @override
  Widget build(BuildContext context) {
    final riemannSum = _calculateRiemannSum();
    final exactValue = _calculateExactIntegral();
    final error = (riemannSum - exactValue).abs();

    return Scaffold(
      body: AnimatedBackground(
        category: 'integration',
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.cardDark.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.arrow_back,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Riemann Sums', style: AppTheme.headingMedium),
                          Text(
                            "Area under A·f(k·x)",
                            style: AppTheme.bodyMedium.copyWith(
                              fontSize: 12,
                              color: AppTheme.accentPink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Graph
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    decoration: AppTheme.glassCard(
                      borderColor: AppTheme.accentPink,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: CustomPaint(
                        painter: _RiemannSumPainter(
                          function: _f, // Use transformed function
                          lowerBound: _lowerBound,
                          upperBound: _upperBound,
                          rectangles: _rectangles,
                          method: _method,
                        ),
                        size: Size.infinite,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Results
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: AppTheme.glassCard(
                  borderColor: AppTheme.accentPink,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _ResultCard(
                      label: 'Riemann Sum',
                      value: riemannSum.toStringAsFixed(4),
                      color: AppTheme.accentPink,
                    ),
                    _ResultCard(
                      label: 'Exact Value',
                      value: exactValue.toStringAsFixed(4),
                      color: AppTheme.accentGreen,
                    ),
                    _ResultCard(
                      label: 'Error',
                      value: error.toStringAsFixed(4),
                      color: error < 0.1
                          ? AppTheme.accentGreen
                          : AppTheme.accentOrange,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Controls
              Expanded(
                flex: 2,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      // Function selector
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.cardDark.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Text('Function: ', style: AppTheme.bodyMedium),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Wrap(
                                spacing: 8,
                                children: _baseFunctions.keys.map((name) {
                                  final isSelected = name == _selectedFunction;
                                  return GestureDetector(
                                    onTap: () => setState(
                                      () => _selectedFunction = name,
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? AppTheme.accentPink
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: isSelected
                                              ? AppTheme.accentPink
                                              : AppTheme.textSecondary,
                                        ),
                                      ),
                                      child: Text(
                                        name,
                                        style: AppTheme.mathFont.copyWith(
                                          color: isSelected
                                              ? Colors.white
                                              : AppTheme.textSecondary,
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Parameters
                      ParameterSlider(
                        label: 'Amplitude (A)',
                        value: _amplitude,
                        min: 0.1,
                        max: 3.0,
                        accentColor: AppTheme.accentPink,
                        onChanged: (v) => setState(() => _amplitude = v),
                      ),
                      const SizedBox(height: 8),
                      ParameterSlider(
                        label: 'Frequency (k)',
                        value: _frequency,
                        min: 0.1,
                        max: 3.0,
                        accentColor: AppTheme.accentOrange,
                        onChanged: (v) => setState(() => _frequency = v),
                      ),
                      const SizedBox(height: 12),

                      // Method selector
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.cardDark.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Text('Method: ', style: AppTheme.bodyMedium),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Wrap(
                                spacing: 8,
                                children: ['left', 'right', 'midpoint'].map((
                                  method,
                                ) {
                                  final isSelected = method == _method;
                                  return GestureDetector(
                                    onTap: () =>
                                        setState(() => _method = method),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? AppTheme.accentCyan
                                            : Colors.transparent,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: isSelected
                                              ? AppTheme.accentCyan
                                              : AppTheme.textSecondary,
                                        ),
                                      ),
                                      child: Text(
                                        method,
                                        style: AppTheme.bodyMedium.copyWith(
                                          color: isSelected
                                              ? Colors.white
                                              : AppTheme.textSecondary,
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Rectangle count slider
                      ParameterSlider(
                        label: 'Rectangles (n)',
                        value: _rectangles.toDouble(),
                        min: 1,
                        max: 100,
                        divisions: 99,
                        accentColor: AppTheme.accentPink,
                        onChanged: (v) =>
                            setState(() => _rectangles = v.round()),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ResultCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: AppTheme.bodyMedium.copyWith(fontSize: 12)),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTheme.mathFont.copyWith(color: color, fontSize: 18),
        ),
      ],
    );
  }
}

class _RiemannSumPainter extends CustomPainter {
  final double Function(double) function;
  final double lowerBound;
  final double upperBound;
  final int rectangles;
  final String method;

  _RiemannSumPainter({
    required this.function,
    required this.lowerBound,
    required this.upperBound,
    required this.rectangles,
    required this.method,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final padding = 40.0;
    final graphWidth = size.width - 2 * padding;
    final graphHeight = size.height - 2 * padding;

    // Determine Y Range based on sampled points
    double minY = 0, maxY = 0;
    // We sample a bit more than just rect points to get curve range
    for (double x = lowerBound; x <= upperBound; x += 0.05) {
      final y = function(x);
      if (y < minY) minY = y;
      if (y > maxY) maxY = y;
    }
    // ensure 0 is in frame and some padding
    if (minY > 0) minY = 0;
    if (maxY < 0) maxY = 0;

    // Add margin
    final range = maxY - minY;
    if (range < 0.1) {
      maxY += 1;
      minY -= 1;
    } else {
      maxY += range * 0.1;
      minY -= range * 0.1;
    }

    // Transform functions
    double toScreenX(double x) =>
        padding + ((x - lowerBound) / (upperBound - lowerBound)) * graphWidth;
    double toScreenY(double y) =>
        padding + ((maxY - y) / (maxY - minY)) * graphHeight;

    final axisPaint = Paint()
      ..color = AppTheme.textSecondary.withValues(alpha: 0.3)
      ..strokeWidth = 1;

    // Draw axes
    final zeroY = toScreenY(0);
    // X-axis
    if (zeroY >= padding && zeroY <= size.height - padding) {
      canvas.drawLine(
        Offset(padding, zeroY),
        Offset(size.width - padding, zeroY),
        axisPaint,
      );
    }
    // Y-axis (if 0 is in x range)
    if (lowerBound <= 0 && upperBound >= 0) {
      final zeroX = toScreenX(0);
      canvas.drawLine(
        Offset(zeroX, padding),
        Offset(zeroX, size.height - padding),
        axisPaint,
      );
    }

    // Draw rectangles
    final dx = (upperBound - lowerBound) / rectangles;
    final rectPaint = Paint()
      ..color = AppTheme.accentPink.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;
    final rectBorderPaint = Paint()
      ..color = AppTheme.accentPink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    for (int i = 0; i < rectangles; i++) {
      double x;
      switch (method) {
        case 'left':
          x = lowerBound + i * dx;
          break;
        case 'right':
          x = lowerBound + (i + 1) * dx;
          break;
        case 'midpoint':
          x = lowerBound + (i + 0.5) * dx;
          break;
        default:
          x = lowerBound + i * dx;
      }

      final y = function(x);
      // We clamp visualization needed? No, let's just draw.

      final left = toScreenX(lowerBound + i * dx);
      final right = toScreenX(lowerBound + (i + 1) * dx);
      final top = toScreenY(y);
      final bottom = toScreenY(0);

      final r = Rect.fromPoints(Offset(left, top), Offset(right, bottom));
      canvas.drawRect(r, rectPaint);
      canvas.drawRect(r, rectBorderPaint);
    }

    // Draw function curve
    final curvePaint = Paint()
      ..color = AppTheme.accentCyan
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final path = Path();
    bool first = true;
    for (double x = lowerBound; x <= upperBound; x += 0.01) {
      final screenX = toScreenX(x);
      final screenY = toScreenY(function(x));
      if (first) {
        path.moveTo(screenX, screenY);
        first = false;
      } else {
        path.lineTo(screenX, screenY);
      }
    }
    canvas.drawPath(path, curvePaint);

    // Draw labels
    _drawLabel(
      canvas,
      lowerBound.toStringAsFixed(1),
      Offset(toScreenX(lowerBound), zeroY + 15),
    );
    // Avoid overlap if bounds are close
    if ((upperBound - lowerBound).abs() > 0.5) {
      _drawLabel(
        canvas,
        upperBound.toStringAsFixed(1),
        Offset(toScreenX(upperBound) - 15, zeroY + 15),
      );
    }
  }

  void _drawLabel(Canvas canvas, String text, Offset position) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, position);
  }

  @override
  bool shouldRepaint(covariant _RiemannSumPainter oldDelegate) {
    return oldDelegate.rectangles != rectangles ||
        oldDelegate.method != method ||
        oldDelegate.lowerBound != lowerBound ||
        oldDelegate.upperBound != upperBound ||
        oldDelegate.function !=
            function; // Check function closure identity or just repaint always
    // Since function is created in build, this works if reference changes.
  }
}
