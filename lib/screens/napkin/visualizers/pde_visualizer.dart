import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Visualizer for PDEs: heat equation, wave equation.
class PDEVisualizer extends StatefulWidget {
  const PDEVisualizer({super.key});

  @override
  State<PDEVisualizer> createState() => _PDEVisualizerState();
}

class _PDEVisualizerState extends State<PDEVisualizer>
    with SingleTickerProviderStateMixin {
  // PDE type
  int _pdeType = 0; // 0: heat, 1: wave, 2: laplace

  // Animation
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(_controller);
    _controller.repeat();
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
        // PDE selector
        Padding(
          padding: const EdgeInsets.all(12),
          child: SegmentedButton<int>(
            segments: const [
              ButtonSegment(
                value: 0,
                label: Text('Heat', style: TextStyle(fontSize: 11)),
              ),
              ButtonSegment(
                value: 1,
                label: Text('Wave', style: TextStyle(fontSize: 11)),
              ),
              ButtonSegment(
                value: 2,
                label: Text('Fourier', style: TextStyle(fontSize: 11)),
              ),
            ],
            selected: {_pdeType},
            onSelectionChanged: (set) => setState(() => _pdeType = set.first),
          ),
        ),

        // Visualization
        SizedBox(
          height: 250,
          child: AnimatedBuilder(
            animation: _animation,
            builder: (context, _) {
              return CustomPaint(
                painter: _PDEPainter(
                  pdeType: _pdeType,
                  t: _animation.value,
                  accentColor: theme.colorScheme.primary,
                  textColor: theme.colorScheme.onSurface,
                ),
                child: const SizedBox.expand(),
              );
            },
          ),
        ),

        // Info panel
        Container(
          margin: const EdgeInsets.all(12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Text(_getPDETitle(_pdeType), style: theme.textTheme.titleSmall),
              const SizedBox(height: 4),
              Text(
                _getPDEEquation(_pdeType),
                style: theme.textTheme.bodySmall?.copyWith(fontFamily: 'serif'),
              ),
              const SizedBox(height: 4),
              Text(
                _getPDEDescription(_pdeType),
                style: theme.textTheme.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _getPDETitle(int type) {
    switch (type) {
      case 0:
        return 'Heat Equation';
      case 1:
        return 'Wave Equation';
      case 2:
        return 'Fourier Series';
      default:
        return '';
    }
  }

  String _getPDEEquation(int type) {
    switch (type) {
      case 0:
        return 'uₜ = k·uₓₓ';
      case 1:
        return 'uₜₜ = c²·uₓₓ';
      case 2:
        return 'f(x) = Σ aₙcos(nx) + bₙsin(nx)';
      default:
        return '';
    }
  }

  String _getPDEDescription(int type) {
    switch (type) {
      case 0:
        return 'Diffusion: temperature spreads out over time. Hot spots cool down.';
      case 1:
        return 'Vibrations: waves travel and reflect. Standing waves form.';
      case 2:
        return 'Any periodic function = sum of sines and cosines!';
      default:
        return '';
    }
  }
}

class _PDEPainter extends CustomPainter {
  final int pdeType;
  final double t;
  final Color accentColor;
  final Color textColor;

  _PDEPainter({
    required this.pdeType,
    required this.t,
    required this.accentColor,
    required this.textColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    switch (pdeType) {
      case 0:
        _drawHeatEquation(canvas, size);
        break;
      case 1:
        _drawWaveEquation(canvas, size);
        break;
      case 2:
        _drawFourierSeries(canvas, size);
        break;
    }

    // Draw axes
    _drawAxes(canvas, size);
  }

  void _drawHeatEquation(Canvas canvas, Size size) {
    final baseline = size.height * 0.7;
    final width = size.width - 40;

    // Draw multiple time snapshots
    for (int i = 0; i < 5; i++) {
      final time = i * 0.2 + t * 0.8;
      final alpha = 1.0 - i * 0.15;

      final paint = Paint()
        ..color = accentColor.withValues(alpha: alpha)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke;

      final path = Path();
      bool first = true;

      for (double x = 0; x <= 1; x += 0.02) {
        // Initial: spike in middle, diffuses over time
        final u = _heatSolution(x, time);
        final px = 20 + x * width;
        final py = baseline - u * 100;

        if (first) {
          path.moveTo(px, py);
          first = false;
        } else {
          path.lineTo(px, py);
        }
      }

      canvas.drawPath(path, paint);
    }

    // Label
    final textPainter = TextPainter(
      text: TextSpan(
        text: 't = ${(t * 2).toStringAsFixed(1)}',
        style: TextStyle(color: textColor, fontSize: 12),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(size.width - 60, 20));
  }

  double _heatSolution(double x, double time) {
    // Approximate Gaussian diffusion
    final sigma = 0.05 + time * 0.3;
    final center = 0.5;
    return math.exp(-math.pow(x - center, 2) / (2 * sigma * sigma)) /
        (sigma * math.sqrt(2 * math.pi)) *
        0.15;
  }

  void _drawWaveEquation(Canvas canvas, Size size) {
    final baseline = size.height * 0.5;
    final width = size.width - 40;

    final paint = Paint()
      ..color = accentColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final path = Path();
    bool first = true;

    for (double x = 0; x <= 1; x += 0.01) {
      // Standing wave: sin(nπx)cos(ωt)
      final u =
          math.sin(math.pi * x) * math.cos(2 * math.pi * t) * 0.8 +
          math.sin(2 * math.pi * x) * math.cos(4 * math.pi * t) * 0.3;
      final px = 20 + x * width;
      final py = baseline - u * 80;

      if (first) {
        path.moveTo(px, py);
        first = false;
      } else {
        path.lineTo(px, py);
      }
    }

    canvas.drawPath(path, paint);

    // Draw fixed endpoints
    canvas.drawCircle(Offset(20, baseline), 5, Paint()..color = Colors.red);
    canvas.drawCircle(
      Offset(20 + width, baseline),
      5,
      Paint()..color = Colors.red,
    );
  }

  void _drawFourierSeries(Canvas canvas, Size size) {
    final baseline = size.height * 0.5;
    final width = size.width - 40;

    // Show square wave approximation
    final nTerms = ((t * 10).floor() + 1).clamp(1, 10);

    // Draw target (square wave)
    final targetPaint = Paint()
      ..color = Colors.grey.withValues(alpha: 0.5)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final targetPath = Path();
    targetPath.moveTo(20, baseline + 60);
    targetPath.lineTo(20 + width / 2, baseline + 60);
    targetPath.lineTo(20 + width / 2, baseline - 60);
    targetPath.lineTo(20 + width, baseline - 60);
    canvas.drawPath(targetPath, targetPaint);

    // Draw Fourier approximation
    final paint = Paint()
      ..color = accentColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final path = Path();
    bool first = true;

    for (double x = 0; x <= 1; x += 0.005) {
      double u = 0;
      for (int n = 1; n <= nTerms; n++) {
        final k = 2 * n - 1; // odd harmonics only
        u += (4 / math.pi) * math.sin(k * math.pi * x) / k;
      }
      final px = 20 + x * width;
      final py = baseline - u * 60;

      if (first) {
        path.moveTo(px, py);
        first = false;
      } else {
        path.lineTo(px, py);
      }
    }

    canvas.drawPath(path, paint);

    // Label
    final textPainter = TextPainter(
      text: TextSpan(
        text: '$nTerms terms',
        style: TextStyle(color: accentColor, fontSize: 12),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(size.width - 70, 20));
  }

  void _drawAxes(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = textColor.withValues(alpha: 0.3)
      ..strokeWidth = 1;

    // Horizontal line
    canvas.drawLine(
      Offset(20, size.height * 0.5),
      Offset(size.width - 20, size.height * 0.5),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _PDEPainter oldDelegate) {
    return pdeType != oldDelegate.pdeType || t != oldDelegate.t;
  }
}
