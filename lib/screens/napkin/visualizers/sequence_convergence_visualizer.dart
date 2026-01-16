import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Interactive visualizer for sequence convergence.
/// Shows how sequences approach their limit.
class SequenceConvergenceVisualizer extends StatefulWidget {
  const SequenceConvergenceVisualizer({super.key});

  @override
  State<SequenceConvergenceVisualizer> createState() =>
      _SequenceConvergenceVisualizerState();
}

enum SequenceType { oneOverN, alternating, geometric, harmonic }

class _SequenceConvergenceVisualizerState
    extends State<SequenceConvergenceVisualizer>
    with SingleTickerProviderStateMixin {
  SequenceType _selectedSequence = SequenceType.oneOverN;
  double _epsilon = 0.3;
  final int _visibleTerms = 20;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  double _evaluateSequence(int n) {
    switch (_selectedSequence) {
      case SequenceType.oneOverN:
        return 1.0 / n;
      case SequenceType.alternating:
        return math.pow(-1, n).toDouble() / n;
      case SequenceType.geometric:
        return math.pow(0.7, n).toDouble();
      case SequenceType.harmonic:
        // Partial sums diverge, but show bounded part
        return 1.0 / (1 + n * 0.3);
    }
  }

  double get _limit {
    switch (_selectedSequence) {
      case SequenceType.oneOverN:
      case SequenceType.alternating:
      case SequenceType.geometric:
      case SequenceType.harmonic:
        return 0;
    }
  }

  String get _formula {
    switch (_selectedSequence) {
      case SequenceType.oneOverN:
        return 'aₙ = 1/n → 0';
      case SequenceType.alternating:
        return 'aₙ = (-1)ⁿ/n → 0';
      case SequenceType.geometric:
        return 'aₙ = 0.7ⁿ → 0';
      case SequenceType.harmonic:
        return 'aₙ = 1/(1+0.3n) → 0';
    }
  }

  int get _nForEpsilon {
    // Find smallest N where |a_n - L| < epsilon for all n > N
    for (int n = 1; n <= 100; n++) {
      if ((_evaluateSequence(n) - _limit).abs() < _epsilon) {
        return n;
      }
    }
    return 100;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Visualization
        Container(
          height: 180,
          decoration: BoxDecoration(
            color: AppTheme.surfaceDark,
            borderRadius: BorderRadius.circular(12),
          ),
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return CustomPaint(
                size: Size.infinite,
                painter: _SequencePainter(
                  evaluateSequence: _evaluateSequence,
                  limit: _limit,
                  epsilon: _epsilon,
                  visibleTerms: _visibleTerms,
                  animationValue: _controller.value,
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 12),

        // Formula and N display
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.accentGreen.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Text(
                _formula,
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.accentGreen,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppTheme.accentOrange.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'N(ε) = $_nForEpsilon',
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.accentOrange,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Sequence selector
        Wrap(
          spacing: 6,
          children: SequenceType.values.map((s) {
            final isSelected = _selectedSequence == s;
            return ChoiceChip(
              label: Text(_sequenceLabel(s)),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) setState(() => _selectedSequence = s);
              },
              selectedColor: AppTheme.accentGreen,
              backgroundColor: AppTheme.surfaceDark,
              labelStyle: TextStyle(
                color: isSelected ? Colors.black : Colors.white70,
                fontSize: 11,
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 8),

        // Epsilon slider
        Row(
          children: [
            Text(
              'ε = ${_epsilon.toStringAsFixed(2)}',
              style: AppTheme.bodyMedium.copyWith(fontSize: 12),
            ),
            Expanded(
              child: Slider(
                value: _epsilon,
                min: 0.05,
                max: 0.5,
                onChanged: (v) => setState(() => _epsilon = v),
                activeColor: AppTheme.accentOrange,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _sequenceLabel(SequenceType s) {
    switch (s) {
      case SequenceType.oneOverN:
        return '1/n';
      case SequenceType.alternating:
        return '(-1)ⁿ/n';
      case SequenceType.geometric:
        return '0.7ⁿ';
      case SequenceType.harmonic:
        return 'Decay';
    }
  }
}

class _SequencePainter extends CustomPainter {
  final double Function(int) evaluateSequence;
  final double limit;
  final double epsilon;
  final int visibleTerms;
  final double animationValue;

  _SequencePainter({
    required this.evaluateSequence,
    required this.limit,
    required this.epsilon,
    required this.visibleTerms,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final margin = 40.0;
    final plotWidth = size.width - 2 * margin;
    final plotHeight = size.height - margin;
    final centerY = size.height / 2;

    // Draw epsilon band
    final epsBand = epsilon * (plotHeight / 2);
    final limitY = centerY - limit * (plotHeight / 2);

    canvas.drawRect(
      Rect.fromLTRB(
        margin,
        limitY - epsBand,
        size.width - margin,
        limitY + epsBand,
      ),
      Paint()..color = AppTheme.accentOrange.withValues(alpha: 0.2),
    );

    // Draw limit line
    canvas.drawLine(
      Offset(margin, limitY),
      Offset(size.width - margin, limitY),
      Paint()
        ..color = AppTheme.accentGreen
        ..strokeWidth = 2,
    );

    // Draw axes
    canvas.drawLine(
      Offset(margin, size.height - 20),
      Offset(size.width - margin, size.height - 20),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.3)
        ..strokeWidth = 1,
    );

    // Draw sequence points
    final animatedTerms = (visibleTerms * (0.3 + 0.7 * animationValue)).toInt();

    for (int n = 1; n <= animatedTerms; n++) {
      final x = margin + (n / visibleTerms) * plotWidth;
      final value = evaluateSequence(n);
      final y = centerY - value * (plotHeight / 2);

      final isInBand = (value - limit).abs() < epsilon;
      final color = isInBand ? AppTheme.accentGreen : AppTheme.accentPurple;

      canvas.drawCircle(Offset(x, y), 4, Paint()..color = color);
    }

    // Labels
    _drawLabel(canvas, Offset(size.width - margin + 5, size.height - 25), 'n');
    _drawLabel(canvas, Offset(margin - 15, limitY - 5), 'L');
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
  bool shouldRepaint(covariant _SequencePainter oldDelegate) => true;
}
