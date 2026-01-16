import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Interactive visualizer for Z/nZ group properties
/// Shows the cyclic structure with addition table
class ZnGroupVisualizer extends StatefulWidget {
  const ZnGroupVisualizer({super.key});

  @override
  State<ZnGroupVisualizer> createState() => _ZnGroupVisualizerState();
}

class _ZnGroupVisualizerState extends State<ZnGroupVisualizer> {
  int _modulus = 6;
  int? _selectedA;
  int? _selectedB;

  int _add(int a, int b) => (a + b) % _modulus;
  int _inverse(int a) => (_modulus - a) % _modulus;
  bool _isGenerator(int a) {
    if (a == 0) return false;
    Set<int> generated = {};
    int current = 0;
    for (int i = 0; i < _modulus; i++) {
      current = (current + a) % _modulus;
      generated.add(current);
    }
    return generated.length == _modulus;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Circle visualization
        Container(
          height: 160,
          decoration: BoxDecoration(
            color: AppTheme.surfaceDark,
            borderRadius: BorderRadius.circular(12),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return CustomPaint(
                size: Size(constraints.maxWidth, constraints.maxHeight),
                painter: _ZnCirclePainter(
                  modulus: _modulus,
                  selectedA: _selectedA,
                  selectedB: _selectedB,
                  result: _selectedA != null && _selectedB != null
                      ? _add(_selectedA!, _selectedB!)
                      : null,
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 12),

        // Info display
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.accentPurple.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Text(
                'ℤ/$_modulus ℤ = {0, 1, ..., ${_modulus - 1}}',
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.accentPurple,
                ),
              ),
              if (_selectedA != null && _selectedB != null) ...[
                const SizedBox(height: 4),
                Text(
                  '$_selectedA + $_selectedB ≡ ${_add(_selectedA!, _selectedB!)} (mod $_modulus)',
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.accentCyan,
                    fontSize: 12,
                  ),
                ),
              ],
              if (_selectedA != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Inverse of $_selectedA: ${_inverse(_selectedA!)} (since $_selectedA + ${_inverse(_selectedA!)} = 0)',
                  style: AppTheme.bodyMedium.copyWith(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 8),

        // Element selector
        Text(
          'Tap to select elements:',
          style: AppTheme.bodyMedium.copyWith(fontSize: 11),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 6,
          children: List.generate(_modulus, (i) {
            final isA = _selectedA == i;
            final isB = _selectedB == i;
            final isGen = _isGenerator(i);
            return GestureDetector(
              onTap: () {
                setState(() {
                  if (_selectedA == null) {
                    _selectedA = i;
                  } else if (_selectedB == null && i != _selectedA) {
                    _selectedB = i;
                  } else {
                    _selectedA = i;
                    _selectedB = null;
                  }
                });
              },
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isA
                      ? AppTheme.accentOrange
                      : isB
                      ? AppTheme.accentCyan
                      : AppTheme.surfaceDark,
                  border: Border.all(
                    color: isGen ? AppTheme.accentGreen : Colors.white24,
                    width: isGen ? 2 : 1,
                  ),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '$i',
                    style: TextStyle(
                      color: (isA || isB) ? Colors.black : Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            );
          }),
        ),

        const SizedBox(height: 8),

        // Modulus slider
        Row(
          children: [
            Text(
              'n = $_modulus',
              style: AppTheme.bodyMedium.copyWith(fontSize: 11),
            ),
            Expanded(
              child: Slider(
                value: _modulus.toDouble(),
                min: 2,
                max: 12,
                divisions: 10,
                onChanged: (v) => setState(() {
                  _modulus = v.round();
                  _selectedA = null;
                  _selectedB = null;
                }),
                activeColor: AppTheme.accentPurple,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ZnCirclePainter extends CustomPainter {
  final int modulus;
  final int? selectedA;
  final int? selectedB;
  final int? result;

  _ZnCirclePainter({
    required this.modulus,
    this.selectedA,
    this.selectedB,
    this.result,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.height / 2 - 25;

    // Draw circle
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Draw elements
    for (int i = 0; i < modulus; i++) {
      final angle = -3.14159 / 2 + (2 * 3.14159 * i / modulus);
      final pos = Offset(
        center.dx + radius * cos(angle),
        center.dy + radius * sin(angle),
      );

      Color color = Colors.white54;
      double r = 14;
      if (i == selectedA) {
        color = AppTheme.accentOrange;
        r = 18;
      } else if (i == selectedB) {
        color = AppTheme.accentCyan;
        r = 18;
      } else if (i == result) {
        color = AppTheme.accentGreen;
        r = 20;
      }

      canvas.drawCircle(pos, r, Paint()..color = color.withValues(alpha: 0.3));
      canvas.drawCircle(
        pos,
        r,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );

      // Label
      final textPainter = TextPainter(
        text: TextSpan(
          text: '$i',
          style: TextStyle(
            color: Colors.white,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(
        canvas,
        pos - Offset(textPainter.width / 2, textPainter.height / 2),
      );
    }

    // Draw addition arc if both selected
    if (selectedA != null && selectedB != null && result != null) {
      final angleA = -3.14159 / 2 + (2 * 3.14159 * selectedA! / modulus);
      final angleR = -3.14159 / 2 + (2 * 3.14159 * result! / modulus);

      final arcPaint = Paint()
        ..color = AppTheme.accentGreen.withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;

      if ((angleR - angleA).abs() < 6) {
        canvas.drawArc(
          Rect.fromCircle(center: center, radius: radius * 0.6),
          angleA,
          angleR - angleA,
          false,
          arcPaint,
        );
      }
    }
  }

  double cos(double x) => x == 0 ? 1 : (x.abs() < 0.0001 ? 1 : _cos(x));
  double sin(double x) => x == 0 ? 0 : _sin(x);

  double _cos(double x) {
    double result = 0;
    for (int n = 0; n < 10; n++) {
      result += _pow(-1, n) * _pow(x, 2 * n) / _factorial(2 * n);
    }
    return result;
  }

  double _sin(double x) {
    double result = 0;
    for (int n = 0; n < 10; n++) {
      result += _pow(-1, n) * _pow(x, 2 * n + 1) / _factorial(2 * n + 1);
    }
    return result;
  }

  double _pow(double base, int exp) {
    double result = 1;
    for (int i = 0; i < exp; i++) {
      result *= base;
    }
    return result;
  }

  double _factorial(int n) {
    double result = 1;
    for (int i = 2; i <= n; i++) {
      result *= i;
    }
    return result;
  }

  @override
  bool shouldRepaint(covariant _ZnCirclePainter oldDelegate) => true;
}
