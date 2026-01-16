import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Visualizer for number theory: primes, modular arithmetic, residues.
class NumberTheoryVisualizer extends StatefulWidget {
  const NumberTheoryVisualizer({super.key});

  @override
  State<NumberTheoryVisualizer> createState() => _NumberTheoryVisualizerState();
}

class _NumberTheoryVisualizerState extends State<NumberTheoryVisualizer> {
  // Mode
  int _mode = 0; // 0: primes, 1: modular, 2: quadratic residues

  // Parameters
  int _nMax = 100;
  int _modulus = 7;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        // Mode selector
        Padding(
          padding: const EdgeInsets.all(8),
          child: SegmentedButton<int>(
            segments: const [
              ButtonSegment(
                value: 0,
                label: Text('Primes', style: TextStyle(fontSize: 11)),
              ),
              ButtonSegment(
                value: 1,
                label: Text('Mod n', style: TextStyle(fontSize: 11)),
              ),
              ButtonSegment(
                value: 2,
                label: Text('Residues', style: TextStyle(fontSize: 11)),
              ),
            ],
            selected: {_mode},
            onSelectionChanged: (set) => setState(() => _mode = set.first),
          ),
        ),

        // Visualization
        SizedBox(
          height: 220,
          child: CustomPaint(
            painter: _NumberTheoryPainter(
              mode: _mode,
              nMax: _nMax,
              modulus: _modulus,
              accentColor: theme.colorScheme.primary,
              textColor: theme.colorScheme.onSurface,
            ),
            child: const SizedBox.expand(),
          ),
        ),

        // Controls
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            children: [
              if (_mode == 0) ...[
                Row(
                  children: [
                    const Text('Max: ', style: TextStyle(fontSize: 12)),
                    Expanded(
                      child: Slider(
                        value: _nMax.toDouble(),
                        min: 50,
                        max: 200,
                        divisions: 15,
                        onChanged: (v) => setState(() => _nMax = v.round()),
                      ),
                    ),
                    SizedBox(width: 35, child: Text('$_nMax')),
                  ],
                ),
              ],
              if (_mode == 1 || _mode == 2) ...[
                Row(
                  children: [
                    const Text('n = ', style: TextStyle(fontSize: 12)),
                    Expanded(
                      child: Slider(
                        value: _modulus.toDouble(),
                        min: 2,
                        max: 23,
                        divisions: 21,
                        onChanged: (v) => setState(() => _modulus = v.round()),
                      ),
                    ),
                    SizedBox(width: 30, child: Text('$_modulus')),
                  ],
                ),
              ],
            ],
          ),
        ),

        // Info panel
        Container(
          margin: const EdgeInsets.all(8),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            _getInfo(),
            style: theme.textTheme.bodySmall,
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  String _getInfo() {
    switch (_mode) {
      case 0:
        final primes = _countPrimes(_nMax);
        return 'π($_nMax) = $primes primes. Prime density ≈ 1/ln($_nMax) ≈ ${(1 / math.log(_nMax)).toStringAsFixed(3)}';
      case 1:
        return 'ℤ/$_modulus residue classes. φ($_modulus) = ${_euler(_modulus)} units.';
      case 2:
        final qr = _quadraticResidues(_modulus);
        return 'Quadratic residues mod $_modulus: {${qr.join(", ")}}';
      default:
        return '';
    }
  }

  int _countPrimes(int n) {
    int count = 0;
    for (int i = 2; i <= n; i++) {
      if (_isPrime(i)) count++;
    }
    return count;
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

  int _euler(int n) {
    int result = n;
    for (int p = 2; p * p <= n; p++) {
      if (n % p == 0) {
        while (n % p == 0) {
          n ~/= p;
        }
        result -= result ~/ p;
      }
    }
    if (n > 1) {
      result -= result ~/ n;
    }
    return result;
  }

  List<int> _quadraticResidues(int n) {
    final residues = <int>{};
    for (int a = 1; a < n; a++) {
      residues.add((a * a) % n);
    }
    return residues.toList()..sort();
  }
}

class _NumberTheoryPainter extends CustomPainter {
  final int mode;
  final int nMax;
  final int modulus;
  final Color accentColor;
  final Color textColor;

  _NumberTheoryPainter({
    required this.mode,
    required this.nMax,
    required this.modulus,
    required this.accentColor,
    required this.textColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    switch (mode) {
      case 0:
        _drawPrimeSieve(canvas, size);
        break;
      case 1:
        _drawModularArithmetic(canvas, size);
        break;
      case 2:
        _drawQuadraticResidues(canvas, size);
        break;
    }
  }

  void _drawPrimeSieve(Canvas canvas, Size size) {
    final cols = 10;
    final rows = (nMax / cols).ceil();
    final cellSize = math.min(size.width / cols, size.height / rows) * 0.9;
    final offsetX = (size.width - cols * cellSize) / 2;
    final offsetY = (size.height - rows * cellSize) / 2;

    for (int n = 1; n <= nMax; n++) {
      final row = (n - 1) ~/ cols;
      final col = (n - 1) % cols;
      final x = offsetX + col * cellSize;
      final y = offsetY + row * cellSize;

      final isPrime = _isPrime(n);

      final paint = Paint()
        ..color = isPrime ? accentColor : textColor.withValues(alpha: 0.2);

      canvas.drawRect(
        Rect.fromLTWH(x + 1, y + 1, cellSize - 2, cellSize - 2),
        paint,
      );

      if (cellSize > 15) {
        final textPainter = TextPainter(
          text: TextSpan(
            text: '$n',
            style: TextStyle(
              color: isPrime ? Colors.white : textColor.withValues(alpha: 0.5),
              fontSize: cellSize * 0.4,
            ),
          ),
          textDirection: TextDirection.ltr,
        );
        textPainter.layout();
        textPainter.paint(
          canvas,
          Offset(
            x + (cellSize - textPainter.width) / 2,
            y + (cellSize - textPainter.height) / 2,
          ),
        );
      }
    }
  }

  void _drawModularArithmetic(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2.5;

    // Draw circle
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = textColor.withValues(alpha: 0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Draw residue classes
    for (int i = 0; i < modulus; i++) {
      final angle = -math.pi / 2 + 2 * math.pi * i / modulus;
      final x = center.dx + radius * math.cos(angle);
      final y = center.dy + radius * math.sin(angle);

      // Highlight units
      final isUnit = _gcd(i, modulus) == 1;

      canvas.drawCircle(
        Offset(x, y),
        isUnit ? 15 : 12,
        Paint()
          ..color = isUnit ? accentColor : textColor.withValues(alpha: 0.3),
      );

      final textPainter = TextPainter(
        text: TextSpan(
          text: '$i',
          style: TextStyle(
            color: isUnit ? Colors.white : textColor,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, y - textPainter.height / 2),
      );
    }
  }

  void _drawQuadraticResidues(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = math.min(size.width, size.height) / 2.5;

    // Get quadratic residues
    final qr = <int>{};
    for (int a = 1; a < modulus; a++) {
      qr.add((a * a) % modulus);
    }

    // Draw circle
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = textColor.withValues(alpha: 0.2)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Draw residues
    for (int i = 0; i < modulus; i++) {
      final angle = -math.pi / 2 + 2 * math.pi * i / modulus;
      final x = center.dx + radius * math.cos(angle);
      final y = center.dy + radius * math.sin(angle);

      final isQR = qr.contains(i);

      canvas.drawCircle(
        Offset(x, y),
        isQR ? 15 : 12,
        Paint()..color = isQR ? Colors.green : textColor.withValues(alpha: 0.3),
      );

      final textPainter = TextPainter(
        text: TextSpan(
          text: '$i',
          style: TextStyle(
            color: isQR ? Colors.white : textColor,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, y - textPainter.height / 2),
      );
    }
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

  int _gcd(int a, int b) {
    while (b != 0) {
      final t = b;
      b = a % b;
      a = t;
    }
    return a;
  }

  @override
  bool shouldRepaint(covariant _NumberTheoryPainter oldDelegate) {
    return mode != oldDelegate.mode ||
        nMax != oldDelegate.nMax ||
        modulus != oldDelegate.modulus;
  }
}
