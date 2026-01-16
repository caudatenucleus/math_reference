import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Interactive visualizer for Taylor series approximations.
/// Shows how adding more terms improves the polynomial approximation.
class TaylorSeriesVisualizer extends StatefulWidget {
  const TaylorSeriesVisualizer({super.key});

  @override
  State<TaylorSeriesVisualizer> createState() => _TaylorSeriesVisualizerState();
}

enum TaylorFunction { exp, sin, cos, ln }

class _TaylorSeriesVisualizerState extends State<TaylorSeriesVisualizer> {
  TaylorFunction _selectedFunction = TaylorFunction.sin;
  int _numTerms = 3;
  final double _centerPoint = 0.0;

  double _evaluateFunction(double x) {
    switch (_selectedFunction) {
      case TaylorFunction.exp:
        return math.exp(x);
      case TaylorFunction.sin:
        return math.sin(x);
      case TaylorFunction.cos:
        return math.cos(x);
      case TaylorFunction.ln:
        return x > 0 ? math.log(x) : double.nan;
    }
  }

  double _evaluateTaylor(double x) {
    final a = _centerPoint;
    final h = x - a;
    double sum = 0;

    switch (_selectedFunction) {
      case TaylorFunction.exp:
        // e^x = sum (x^n / n!)
        for (int n = 0; n < _numTerms; n++) {
          sum += math.pow(h, n) / _factorial(n);
        }
        sum *= math.exp(a);
        break;
      case TaylorFunction.sin:
        // sin(x) = sum ((-1)^n * x^(2n+1) / (2n+1)!)
        for (int n = 0; n < _numTerms; n++) {
          sum +=
              math.pow(-1, n) * math.pow(h, 2 * n + 1) / _factorial(2 * n + 1);
        }
        break;
      case TaylorFunction.cos:
        // cos(x) = sum ((-1)^n * x^(2n) / (2n)!)
        for (int n = 0; n < _numTerms; n++) {
          sum += math.pow(-1, n) * math.pow(h, 2 * n) / _factorial(2 * n);
        }
        break;
      case TaylorFunction.ln:
        // ln(x) around a=1: sum ((-1)^(n+1) * (x-1)^n / n)
        if (a != 1) a == 1;
        for (int n = 1; n <= _numTerms; n++) {
          sum += math.pow(-1, n + 1) * math.pow(x - 1, n) / n;
        }
        break;
    }
    return sum;
  }

  double _factorial(int n) {
    if (n <= 1) return 1;
    double result = 1;
    for (int i = 2; i <= n; i++) {
      result *= i;
    }
    return result;
  }

  String get _formulaText {
    switch (_selectedFunction) {
      case TaylorFunction.exp:
        return 'eˣ ≈ 1 + x + x²/2! + x³/3! + ...';
      case TaylorFunction.sin:
        return 'sin(x) ≈ x - x³/3! + x⁵/5! - ...';
      case TaylorFunction.cos:
        return 'cos(x) ≈ 1 - x²/2! + x⁴/4! - ...';
      case TaylorFunction.ln:
        return 'ln(x) ≈ (x-1) - (x-1)²/2 + ...';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accentOrange.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          // Visualization
          SizedBox(
            height: 250,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: CustomPaint(
                size: Size.infinite,
                painter: _TaylorPainter(
                  evaluateFunction: _evaluateFunction,
                  evaluateTaylor: _evaluateTaylor,
                  function: _selectedFunction,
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
                // Formula
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.accentOrange.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    _formulaText,
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.accentOrange,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Function selector
                Wrap(
                  spacing: 8,
                  children: TaylorFunction.values.map((f) {
                    final isSelected = _selectedFunction == f;
                    return ChoiceChip(
                      label: Text(_functionLabel(f)),
                      selected: isSelected,
                      onSelected: (selected) {
                        if (selected) setState(() => _selectedFunction = f);
                      },
                      selectedColor: AppTheme.accentOrange,
                      backgroundColor: AppTheme.surfaceDark,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.black : Colors.white70,
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 12),

                // Terms slider
                Row(
                  children: [
                    Text('Terms: $_numTerms', style: AppTheme.bodyMedium),
                    Expanded(
                      child: Slider(
                        value: _numTerms.toDouble(),
                        min: 1,
                        max: 10,
                        divisions: 9,
                        onChanged: (v) => setState(() => _numTerms = v.round()),
                        activeColor: AppTheme.accentOrange,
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

  String _functionLabel(TaylorFunction f) {
    switch (f) {
      case TaylorFunction.exp:
        return 'eˣ';
      case TaylorFunction.sin:
        return 'sin(x)';
      case TaylorFunction.cos:
        return 'cos(x)';
      case TaylorFunction.ln:
        return 'ln(x)';
    }
  }
}

class _TaylorPainter extends CustomPainter {
  final double Function(double) evaluateFunction;
  final double Function(double) evaluateTaylor;
  final TaylorFunction function;

  _TaylorPainter({
    required this.evaluateFunction,
    required this.evaluateTaylor,
    required this.function,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scaleX = size.width / 10; // -5 to 5
    final scaleY = size.height / 6; // -3 to 3

    // Draw axes
    final axisPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.3)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(0, center.dy),
      Offset(size.width, center.dy),
      axisPaint,
    );
    canvas.drawLine(
      Offset(center.dx, 0),
      Offset(center.dx, size.height),
      axisPaint,
    );

    // Draw original function
    _drawFunction(
      canvas,
      size,
      center,
      scaleX,
      scaleY,
      evaluateFunction,
      Colors.blue,
    );

    // Draw Taylor approximation
    _drawFunction(
      canvas,
      size,
      center,
      scaleX,
      scaleY,
      evaluateTaylor,
      AppTheme.accentOrange,
    );
  }

  void _drawFunction(
    Canvas canvas,
    Size size,
    Offset center,
    double scaleX,
    double scaleY,
    double Function(double) f,
    Color color,
  ) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path();
    bool first = true;

    for (double screenX = 0; screenX < size.width; screenX += 2) {
      final mathX = (screenX - center.dx) / scaleX;
      final mathY = f(mathX);

      if (!mathY.isFinite || mathY.abs() > 10) {
        first = true;
        continue;
      }

      final screenY = center.dy - mathY * scaleY;

      if (first) {
        path.moveTo(screenX, screenY);
        first = false;
      } else {
        path.lineTo(screenX, screenY);
      }
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TaylorPainter oldDelegate) {
    return oldDelegate.function != function;
  }
}
