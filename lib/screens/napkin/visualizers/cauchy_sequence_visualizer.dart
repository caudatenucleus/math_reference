import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Interactive visualizer for Cauchy sequences.
/// Shows how terms get arbitrarily close to each other.
class CauchySequenceVisualizer extends StatefulWidget {
  const CauchySequenceVisualizer({super.key});

  @override
  State<CauchySequenceVisualizer> createState() =>
      _CauchySequenceVisualizerState();
}

class _CauchySequenceVisualizerState extends State<CauchySequenceVisualizer> {
  bool _isCauchy = true;
  double _epsilon = 0.3;
  final int _nValue = 10;

  // Cauchy sequence: 1/n
  double _cauchySequence(int n) => 1.0 / n;

  // Non-Cauchy: (-1)^n (oscillates)
  double _nonCauchySequence(int n) => (n % 2 == 0) ? 1.0 : -0.5;

  double _evaluate(int n) =>
      _isCauchy ? _cauchySequence(n) : _nonCauchySequence(n);

  bool _passesTest() {
    if (!_isCauchy) return false;
    // Check if |a_m - a_n| < epsilon for m, n >= N
    for (int m = _nValue; m <= _nValue + 5; m++) {
      for (int n = _nValue; n <= _nValue + 5; n++) {
        if ((_evaluate(m) - _evaluate(n)).abs() >= _epsilon) {
          return false;
        }
      }
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Visualization
        Container(
          height: 160,
          decoration: BoxDecoration(
            color: AppTheme.surfaceDark,
            borderRadius: BorderRadius.circular(12),
          ),
          child: CustomPaint(
            size: Size.infinite,
            painter: _CauchyPainter(
              evaluate: _evaluate,
              epsilon: _epsilon,
              nValue: _nValue,
              isCauchy: _isCauchy,
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Definition
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.accentPurple.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Text(
                '∀ε>0, ∃N: m,n>N ⟹ |aₘ-aₙ|<ε',
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.accentPurple,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _passesTest() ? Icons.check_circle : Icons.cancel,
                    color: _passesTest() ? AppTheme.accentGreen : Colors.red,
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      _isCauchy
                          ? 'Cauchy sequence (converges)'
                          : 'Not Cauchy (oscillates)',
                      style: AppTheme.bodyMedium.copyWith(
                        color: _passesTest()
                            ? AppTheme.accentGreen
                            : Colors.red,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Toggle
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('aₙ = 1/n', style: AppTheme.bodyMedium.copyWith(fontSize: 12)),
            Switch(
              value: !_isCauchy,
              onChanged: (v) => setState(() => _isCauchy = !v),
              thumbColor: WidgetStateProperty.resolveWith(
                (states) =>
                    states.contains(WidgetState.selected) ? Colors.red : null,
              ),
              inactiveThumbColor: AppTheme.accentGreen,
            ),
            Text(
              'aₙ = (-1)ⁿ',
              style: AppTheme.bodyMedium.copyWith(fontSize: 12),
            ),
          ],
        ),

        // Epsilon slider
        Row(
          children: [
            Text(
              'ε = ${_epsilon.toStringAsFixed(2)}',
              style: AppTheme.bodyMedium.copyWith(fontSize: 11),
            ),
            Expanded(
              child: Slider(
                value: _epsilon,
                min: 0.05,
                max: 0.8,
                onChanged: (v) => setState(() => _epsilon = v),
                activeColor: AppTheme.accentOrange,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _CauchyPainter extends CustomPainter {
  final double Function(int) evaluate;
  final double epsilon;
  final int nValue;
  final bool isCauchy;

  _CauchyPainter({
    required this.evaluate,
    required this.epsilon,
    required this.nValue,
    required this.isCauchy,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final margin = 30.0;
    final plotW = size.width - 2 * margin;
    final plotH = size.height - 2 * margin;
    final centerY = size.height / 2;

    // Draw points
    const totalTerms = 20;
    for (int n = 1; n <= totalTerms; n++) {
      final x = margin + (n / totalTerms) * plotW;
      final value = evaluate(n);
      final y = centerY - value * (plotH / 3);

      final isAfterN = n >= nValue;
      final color = isAfterN ? AppTheme.accentGreen : Colors.white54;

      canvas.drawCircle(Offset(x, y), isAfterN ? 5 : 3, Paint()..color = color);

      // Draw epsilon band around last terms
      if (isAfterN && n == nValue && isCauchy) {
        final bandValue = evaluate(n);
        canvas.drawRect(
          Rect.fromLTRB(
            x,
            centerY - (bandValue + epsilon) * (plotH / 3),
            size.width - margin,
            centerY - (bandValue - epsilon) * (plotH / 3),
          ),
          Paint()..color = AppTheme.accentOrange.withValues(alpha: 0.2),
        );
      }
    }

    // Axis
    canvas.drawLine(
      Offset(margin, centerY),
      Offset(size.width - margin, centerY),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.3)
        ..strokeWidth = 1,
    );

    // N marker
    final nX = margin + (nValue / totalTerms) * plotW;
    canvas.drawLine(
      Offset(nX, margin),
      Offset(nX, size.height - margin),
      Paint()
        ..color = AppTheme.accentPurple.withValues(alpha: 0.5)
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _CauchyPainter oldDelegate) => true;
}
