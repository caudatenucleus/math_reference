import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Interactive visualizer for Gaussian integers Z[i].
/// Shows the lattice structure and primes in the complex plane.
class GaussianIntegersVisualizer extends StatefulWidget {
  const GaussianIntegersVisualizer({super.key});

  @override
  State<GaussianIntegersVisualizer> createState() =>
      _GaussianIntegersVisualizerState();
}

class _GaussianIntegersVisualizerState
    extends State<GaussianIntegersVisualizer> {
  bool _showPrimes = true;
  bool _showNorm = false;
  int? _selectedA;
  int? _selectedB;

  // Check if a Gaussian integer is prime
  bool _isGaussianPrime(int a, int b) {
    final norm = a * a + b * b;
    if (norm == 0) return false;
    if (norm == 1) return false; // Units

    // a + bi is Gaussian prime if:
    // 1. norm is an ordinary prime (and b != 0), or
    // 2. a = 0 or b = 0 and |the other| is prime ≡ 3 (mod 4)

    if (b == 0) {
      return _isPrime(a.abs()) && (a.abs() % 4 == 3);
    }
    if (a == 0) {
      return _isPrime(b.abs()) && (b.abs() % 4 == 3);
    }

    return _isPrime(norm);
  }

  bool _isPrime(int n) {
    if (n < 2) return false;
    if (n == 2) return true;
    if (n % 2 == 0) return false;
    for (int i = 3; i * i <= n; i += 2) {
      if (n % i == 0) return false;
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accentCyan.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          // Visualization
          SizedBox(
            height: 280,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return GestureDetector(
                  onTapDown: (details) {
                    final center = Offset(
                      constraints.maxWidth / 2,
                      constraints.maxHeight / 2,
                    );
                    final scale = 25.0;
                    final a = ((details.localPosition.dx - center.dx) / scale)
                        .round();
                    final b = ((center.dy - details.localPosition.dy) / scale)
                        .round();
                    if (a.abs() <= 5 && b.abs() <= 5) {
                      setState(() {
                        _selectedA = a;
                        _selectedB = b;
                      });
                    }
                  },
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                    child: CustomPaint(
                      size: Size.infinite,
                      painter: _GaussianPainter(
                        showPrimes: _showPrimes,
                        showNorm: _showNorm,
                        selectedA: _selectedA,
                        selectedB: _selectedB,
                        isGaussianPrime: _isGaussianPrime,
                      ),
                    ),
                  ),
                );
              },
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
                Text(
                  'ℤ[i] = {a + bi : a, b ∈ ℤ}',
                  style: AppTheme.headingSmall,
                ),
                const SizedBox(height: 8),

                // Selected element info
                if (_selectedA != null && _selectedB != null) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.accentCyan.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      children: [
                        Text(
                          _formatGaussian(_selectedA!, _selectedB!),
                          style: AppTheme.headingMedium.copyWith(
                            color: AppTheme.accentCyan,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Norm: ${_selectedA! * _selectedA! + _selectedB! * _selectedB!}',
                          style: AppTheme.bodyMedium,
                        ),
                        Text(
                          _isGaussianPrime(_selectedA!, _selectedB!)
                              ? '✓ Gaussian Prime'
                              : '✗ Not Prime',
                          style: AppTheme.bodyMedium.copyWith(
                            color: _isGaussianPrime(_selectedA!, _selectedB!)
                                ? AppTheme.accentGreen
                                : Colors.white54,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],

                // Toggle buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    FilterChip(
                      label: const Text('Highlight Primes'),
                      selected: _showPrimes,
                      onSelected: (v) => setState(() => _showPrimes = v),
                      selectedColor: AppTheme.accentGreen,
                    ),
                    FilterChip(
                      label: const Text('Show Norms'),
                      selected: _showNorm,
                      onSelected: (v) => setState(() => _showNorm = v),
                      selectedColor: AppTheme.accentOrange,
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

  String _formatGaussian(int a, int b) {
    if (b == 0) return '$a';
    if (a == 0) return '${b}i';
    if (b < 0) return '$a - ${-b}i';
    return '$a + ${b}i';
  }
}

class _GaussianPainter extends CustomPainter {
  final bool showPrimes;
  final bool showNorm;
  final int? selectedA;
  final int? selectedB;
  final bool Function(int, int) isGaussianPrime;

  _GaussianPainter({
    required this.showPrimes,
    required this.showNorm,
    this.selectedA,
    this.selectedB,
    required this.isGaussianPrime,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = 25.0;

    // Draw grid
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..strokeWidth = 1;

    for (int x = -6; x <= 6; x++) {
      canvas.drawLine(
        Offset(center.dx + x * scale, 0),
        Offset(center.dx + x * scale, size.height),
        gridPaint,
      );
    }
    for (int y = -5; y <= 5; y++) {
      canvas.drawLine(
        Offset(0, center.dy + y * scale),
        Offset(size.width, center.dy + y * scale),
        gridPaint,
      );
    }

    // Draw axes
    final axisPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.5)
      ..strokeWidth = 2;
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

    // Draw lattice points
    for (int a = -5; a <= 5; a++) {
      for (int b = -5; b <= 5; b++) {
        final pos = Offset(center.dx + a * scale, center.dy - b * scale);

        final isPrime = isGaussianPrime(a, b);
        final isSelected = a == selectedA && b == selectedB;

        Color color = Colors.white.withValues(alpha: 0.5);
        double radius = 4;

        if (isSelected) {
          color = AppTheme.accentCyan;
          radius = 8;
        } else if (showPrimes && isPrime) {
          color = AppTheme.accentGreen;
          radius = 6;
        }

        canvas.drawCircle(pos, radius, Paint()..color = color);

        // Draw norm circles if enabled
        if (showNorm && (a != 0 || b != 0)) {
          final norm = math.sqrt(a * a + b * b.toDouble()) * scale;
          canvas.drawCircle(
            center,
            norm,
            Paint()
              ..color = Colors.orange.withValues(alpha: 0.1)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1,
          );
        }
      }
    }

    // Axis labels
    _drawLabel(canvas, Offset(size.width - 20, center.dy + 15), 'Re');
    _drawLabel(canvas, Offset(center.dx + 10, 15), 'Im');
  }

  void _drawLabel(Canvas canvas, Offset pos, String text) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(color: Colors.white54, fontSize: 12),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, pos);
  }

  @override
  bool shouldRepaint(covariant _GaussianPainter oldDelegate) {
    return oldDelegate.showPrimes != showPrimes ||
        oldDelegate.showNorm != showNorm ||
        oldDelegate.selectedA != selectedA ||
        oldDelegate.selectedB != selectedB;
  }
}
