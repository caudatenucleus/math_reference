import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Interactive visualizer for ordinal numbers.
/// Shows the ordinal hierarchy up to ω².
class OrdinalVisualizer extends StatefulWidget {
  const OrdinalVisualizer({super.key});

  @override
  State<OrdinalVisualizer> createState() => _OrdinalVisualizerState();
}

class _OrdinalVisualizerState extends State<OrdinalVisualizer> {
  int _selectedLevel = 0; // 0=finite, 1=ω, 2=ω+n, 3=ω·2, 4=ω²

  List<String> get _ordinals {
    switch (_selectedLevel) {
      case 0:
        return ['0', '1', '2', '3', '4', '5', '...'];
      case 1:
        return ['0', '1', '2', '...', 'ω'];
      case 2:
        return ['0', '1', '...', 'ω', 'ω+1', 'ω+2', '...'];
      case 3:
        return ['ω', 'ω+1', '...', 'ω·2', 'ω·2+1', '...'];
      case 4:
        return ['ω', 'ω·2', 'ω·3', '...', 'ω²'];
      default:
        return [];
    }
  }

  String get _description {
    switch (_selectedLevel) {
      case 0:
        return 'Finite ordinals: 0, 1, 2, 3, ... Each is the set of all smaller ordinals.';
      case 1:
        return 'ω is the first infinite ordinal — the "limit" of all finite ordinals.';
      case 2:
        return 'We can take successors: ω+1 = ω ∪ {ω}, ω+2,  etc.';
      case 3:
        return 'ω·2 = ω + ω. After infinitely many successors of ω, we reach ω·2.';
      case 4:
        return 'ω² = sup{ω·n : n < ω}. An ordinal that\'s "ω many ω\'s."';
      default:
        return '';
    }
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
            height: 180,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: CustomPaint(
                size: Size.infinite,
                painter: _OrdinalPainter(
                  ordinals: _ordinals,
                  level: _selectedLevel,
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
                Text('The Ordinal Hierarchy', style: AppTheme.headingSmall),
                const SizedBox(height: 4),
                Text(
                  _description,
                  style: AppTheme.bodyMedium.copyWith(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 12),

                // Level slider
                Row(
                  children: [
                    Text('Level:', style: AppTheme.bodyMedium),
                    Expanded(
                      child: Slider(
                        value: _selectedLevel.toDouble(),
                        min: 0,
                        max: 4,
                        divisions: 4,
                        onChanged: (v) =>
                            setState(() => _selectedLevel = v.round()),
                        activeColor: AppTheme.accentCyan,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // Key facts
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppTheme.accentCyan.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Key: Every ordinal α is the set {β : β < α}',
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.accentCyan,
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OrdinalPainter extends CustomPainter {
  final List<String> ordinals;
  final int level;

  _OrdinalPainter({required this.ordinals, required this.level});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Draw number line
    final lineY = center.dy + 20;
    canvas.drawLine(
      Offset(30, lineY),
      Offset(size.width - 30, lineY),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.5)
        ..strokeWidth = 2,
    );

    // Draw arrowhead
    final arrowPath = Path()
      ..moveTo(size.width - 30, lineY)
      ..lineTo(size.width - 40, lineY - 6)
      ..lineTo(size.width - 40, lineY + 6)
      ..close();
    canvas.drawPath(
      arrowPath,
      Paint()..color = Colors.white.withValues(alpha: 0.5),
    );

    // Draw ordinal points
    final spacing = (size.width - 80) / (ordinals.length);

    for (int i = 0; i < ordinals.length; i++) {
      final x = 40 + i * spacing;
      final ordinal = ordinals[i];

      if (ordinal == '...') {
        // Draw dots
        _drawLabel(canvas, Offset(x, lineY - 30), '⋯');
      } else {
        // Draw point
        final isLimit = ordinal.contains('ω') && !ordinal.contains('+');
        final color = isLimit ? AppTheme.accentCyan : Colors.white;
        final radius = isLimit ? 8.0 : 5.0;

        canvas.drawCircle(Offset(x, lineY), radius, Paint()..color = color);
        _drawLabel(canvas, Offset(x, lineY - 25), ordinal);
      }
    }

    // Draw brackets for limit ordinals
    if (level >= 1) {
      final bracketPaint = Paint()
        ..color = AppTheme.accentCyan.withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      canvas.drawArc(
        Rect.fromCenter(
          center: Offset(size.width - 60, lineY),
          width: 40,
          height: 40,
        ),
        -math.pi / 2,
        math.pi,
        false,
        bracketPaint,
      );
    }
  }

  void _drawLabel(Canvas canvas, Offset pos, String text) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: const TextStyle(color: Colors.white, fontSize: 14),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, pos - Offset(textPainter.width / 2, 0));
  }

  @override
  bool shouldRepaint(covariant _OrdinalPainter oldDelegate) {
    return oldDelegate.level != level;
  }
}
