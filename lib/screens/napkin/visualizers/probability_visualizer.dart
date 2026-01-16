import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Visualizer for probability distributions and statistics.
class ProbabilityVisualizer extends StatefulWidget {
  const ProbabilityVisualizer({super.key});

  @override
  State<ProbabilityVisualizer> createState() => _ProbabilityVisualizerState();
}

class _ProbabilityVisualizerState extends State<ProbabilityVisualizer>
    with SingleTickerProviderStateMixin {
  // Distribution type
  int _distType = 0; // 0: Binomial, 1: Normal, 2: Poisson, 3: Exp

  // Parameters
  double _n = 20;
  double _p = 0.5;
  double _lambda = 3;

  // Animation
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        // Distribution selector
        Padding(
          padding: const EdgeInsets.all(8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (int i = 0; i < 4; i++)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(
                        _getDistLabel(i),
                        style: const TextStyle(fontSize: 11),
                      ),
                      selected: _distType == i,
                      onSelected: (s) {
                        if (s) setState(() => _distType = i);
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),

        // Visualization
        SizedBox(
          height: 200,
          child: CustomPaint(
            painter: _ProbabilityPainter(
              distType: _distType,
              n: _n.round(),
              p: _p,
              lambda: _lambda,
              accentColor: theme.colorScheme.primary,
              textColor: theme.colorScheme.onSurface,
            ),
            child: const SizedBox.expand(),
          ),
        ),

        // Parameter controls
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              if (_distType == 0 || _distType == 1) ...[
                Row(
                  children: [
                    Text(
                      _distType == 0 ? 'n = ' : 'μ = ',
                      style: const TextStyle(fontSize: 12),
                    ),
                    Expanded(
                      child: Slider(
                        value: _n,
                        min: 5,
                        max: 50,
                        onChanged: (v) => setState(() => _n = v),
                      ),
                    ),
                    SizedBox(width: 30, child: Text(_n.round().toString())),
                  ],
                ),
              ],
              if (_distType == 0) ...[
                Row(
                  children: [
                    const Text('p = ', style: TextStyle(fontSize: 12)),
                    Expanded(
                      child: Slider(
                        value: _p,
                        min: 0.1,
                        max: 0.9,
                        onChanged: (v) => setState(() => _p = v),
                      ),
                    ),
                    SizedBox(width: 35, child: Text(_p.toStringAsFixed(2))),
                  ],
                ),
              ],
              if (_distType == 2 || _distType == 3) ...[
                Row(
                  children: [
                    const Text('λ = ', style: TextStyle(fontSize: 12)),
                    Expanded(
                      child: Slider(
                        value: _lambda,
                        min: 0.5,
                        max: 10,
                        onChanged: (v) => setState(() => _lambda = v),
                      ),
                    ),
                    SizedBox(
                      width: 35,
                      child: Text(_lambda.toStringAsFixed(1)),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),

        // Stats
        Container(
          margin: const EdgeInsets.all(8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStat('E[X]', _getMean(), theme),
              _buildStat('Var', _getVariance(), theme),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStat(String label, String value, ThemeData theme) {
    return Column(
      children: [
        Text(label, style: theme.textTheme.bodySmall),
        Text(
          value,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }

  String _getDistLabel(int type) {
    switch (type) {
      case 0:
        return 'Binomial';
      case 1:
        return 'Normal';
      case 2:
        return 'Poisson';
      case 3:
        return 'Exponential';
      default:
        return '';
    }
  }

  String _getMean() {
    switch (_distType) {
      case 0:
        return (_n * _p).toStringAsFixed(1);
      case 1:
        return _n.toStringAsFixed(1);
      case 2:
        return _lambda.toStringAsFixed(1);
      case 3:
        return (1 / _lambda).toStringAsFixed(2);
      default:
        return '';
    }
  }

  String _getVariance() {
    switch (_distType) {
      case 0:
        return (_n * _p * (1 - _p)).toStringAsFixed(1);
      case 1:
        return '1.0';
      case 2:
        return _lambda.toStringAsFixed(1);
      case 3:
        return (1 / (_lambda * _lambda)).toStringAsFixed(2);
      default:
        return '';
    }
  }
}

class _ProbabilityPainter extends CustomPainter {
  final int distType;
  final int n;
  final double p;
  final double lambda;
  final Color accentColor;
  final Color textColor;

  _ProbabilityPainter({
    required this.distType,
    required this.n,
    required this.p,
    required this.lambda,
    required this.accentColor,
    required this.textColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final baseline = size.height - 30;
    final width = size.width - 40;

    switch (distType) {
      case 0:
        _drawBinomial(canvas, size, baseline, width);
        break;
      case 1:
        _drawNormal(canvas, size, baseline, width);
        break;
      case 2:
        _drawPoisson(canvas, size, baseline, width);
        break;
      case 3:
        _drawExponential(canvas, size, baseline, width);
        break;
    }
  }

  void _drawBinomial(Canvas canvas, Size size, double baseline, double width) {
    final barWidth = width / (n + 1) * 0.8;

    for (int k = 0; k <= n; k++) {
      final prob = _binomialPMF(k);
      final x = 20 + k * width / n;
      final height = prob * 500;

      final rect = Rect.fromLTWH(
        x - barWidth / 2,
        baseline - height,
        barWidth,
        height,
      );

      canvas.drawRect(
        rect,
        Paint()..color = accentColor.withValues(alpha: 0.7),
      );
    }
  }

  double _binomialPMF(int k) {
    // C(n,k) * p^k * (1-p)^(n-k)
    double coeff = 1;
    for (int i = 0; i < k; i++) {
      coeff *= (n - i) / (i + 1);
    }
    return coeff * math.pow(p, k) * math.pow(1 - p, n - k);
  }

  void _drawNormal(Canvas canvas, Size size, double baseline, double width) {
    final paint = Paint()
      ..color = accentColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final fillPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    final path = Path();
    final fillPath = Path();
    fillPath.moveTo(20, baseline);

    for (double x = 0; x <= 1; x += 0.01) {
      final z = (x - 0.5) * 6; // -3 to 3
      final pdf = math.exp(-z * z / 2) / math.sqrt(2 * math.pi);
      final px = 20 + x * width;
      final py = baseline - pdf * 350;

      if (x == 0) {
        path.moveTo(px, py);
      } else {
        path.lineTo(px, py);
      }
      fillPath.lineTo(px, py);
    }

    fillPath.lineTo(20 + width, baseline);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, paint);
  }

  void _drawPoisson(Canvas canvas, Size size, double baseline, double width) {
    final maxK = (lambda * 3).ceil().clamp(10, 30);
    final barWidth = width / maxK * 0.7;

    for (int k = 0; k <= maxK; k++) {
      final prob = _poissonPMF(k);
      final x = 20 + k * width / maxK;
      final height = prob * 400;

      final rect = Rect.fromLTWH(
        x - barWidth / 2,
        baseline - height,
        barWidth,
        height,
      );

      canvas.drawRect(
        rect,
        Paint()..color = accentColor.withValues(alpha: 0.7),
      );
    }
  }

  double _poissonPMF(int k) {
    // e^(-λ) * λ^k / k!
    double factorial = 1;
    for (int i = 2; i <= k; i++) {
      factorial *= i;
    }
    return math.exp(-lambda) * math.pow(lambda, k) / factorial;
  }

  void _drawExponential(
    Canvas canvas,
    Size size,
    double baseline,
    double width,
  ) {
    final paint = Paint()
      ..color = accentColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final fillPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    final path = Path();
    final fillPath = Path();
    fillPath.moveTo(20, baseline);

    for (double x = 0; x <= 1; x += 0.01) {
      final t = x * 5 / lambda; // Scale by lambda
      final pdf = lambda * math.exp(-lambda * t);
      final px = 20 + x * width;
      final py = baseline - pdf * 100;

      if (x == 0) {
        path.moveTo(px, py);
      } else {
        path.lineTo(px, py);
      }
      fillPath.lineTo(px, py);
    }

    fillPath.lineTo(20 + width, baseline);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ProbabilityPainter oldDelegate) {
    return distType != oldDelegate.distType ||
        n != oldDelegate.n ||
        p != oldDelegate.p ||
        lambda != oldDelegate.lambda;
  }
}
