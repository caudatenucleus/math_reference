import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Interactive visualizer for compact sets and covering.
class CompactnessVisualizer extends StatefulWidget {
  const CompactnessVisualizer({super.key});

  @override
  State<CompactnessVisualizer> createState() => _CompactnessVisualizerState();
}

class _CompactnessVisualizerState extends State<CompactnessVisualizer> {
  bool _isClosed = true;
  bool _isBounded = true;
  int _coverCount = 5;

  bool get _isCompact => _isClosed && _isBounded;

  String get _status {
    if (_isCompact) return 'Compact! (Heine-Borel)';
    if (!_isClosed && !_isBounded) return 'Not compact: open and unbounded';
    if (!_isClosed) return 'Not compact: not closed';
    if (!_isBounded) return 'Not compact: unbounded';
    return '';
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
            painter: _CompactnessPainter(
              isClosed: _isClosed,
              isBounded: _isBounded,
              coverCount: _coverCount,
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Status
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: _isCompact
                ? AppTheme.accentGreen.withValues(alpha: 0.15)
                : Colors.red.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                _isCompact ? Icons.check_circle : Icons.cancel,
                color: _isCompact ? AppTheme.accentGreen : Colors.red,
                size: 18,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  _status,
                  style: AppTheme.bodyMedium.copyWith(
                    color: _isCompact ? AppTheme.accentGreen : Colors.red,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Toggles
        Wrap(
          spacing: 20,
          alignment: WrapAlignment.center,
          children: [
            _buildToggle(
              'Closed',
              _isClosed,
              (v) => setState(() => _isClosed = v),
            ),
            _buildToggle(
              'Bounded',
              _isBounded,
              (v) => setState(() => _isBounded = v),
            ),
          ],
        ),

        // Cover count
        Row(
          children: [
            Text(
              'Open covers: $_coverCount',
              style: AppTheme.bodyMedium.copyWith(fontSize: 11),
            ),
            Expanded(
              child: Slider(
                value: _coverCount.toDouble(),
                min: 3,
                max: 12,
                divisions: 9,
                onChanged: (v) => setState(() => _coverCount = v.round()),
                activeColor: AppTheme.accentPurple,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildToggle(String label, bool value, Function(bool) onChanged) {
    return Row(
      children: [
        Text(label, style: AppTheme.bodyMedium.copyWith(fontSize: 12)),
        Switch(
          value: value,
          onChanged: onChanged,
          activeTrackColor: AppTheme.accentGreen,
        ),
      ],
    );
  }
}

class _CompactnessPainter extends CustomPainter {
  final bool isClosed;
  final bool isBounded;
  final int coverCount;

  _CompactnessPainter({
    required this.isClosed,
    required this.isBounded,
    required this.coverCount,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Draw the set
    final setColor = (isClosed && isBounded)
        ? AppTheme.accentGreen
        : Colors.red;
    final setRadius = isBounded ? 50.0 : size.width / 2 + 20;

    // Open covers
    for (int i = 0; i < coverCount; i++) {
      final angle = 2 * math.pi * i / coverCount;
      final coverCenter = Offset(
        center.dx + (isBounded ? 30 : 60) * math.cos(angle),
        center.dy + (isBounded ? 30 : 60) * math.sin(angle),
      );
      canvas.drawCircle(
        coverCenter,
        isBounded ? 40 : 80,
        Paint()..color = AppTheme.accentPurple.withValues(alpha: 0.15),
      );
      canvas.drawCircle(
        coverCenter,
        isBounded ? 40 : 80,
        Paint()
          ..color = AppTheme.accentPurple.withValues(alpha: 0.4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }

    // The set itself
    canvas.drawCircle(
      center,
      setRadius.clamp(0, size.width / 2 - 5),
      Paint()..color = setColor.withValues(alpha: 0.3),
    );

    final borderPaint = Paint()
      ..color = setColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = isClosed ? 3 : 2;

    if (!isClosed) {
      // Dashed circle for open set
      final path = Path()
        ..addOval(
          Rect.fromCircle(
            center: center,
            radius: setRadius.clamp(0, size.width / 2 - 5),
          ),
        );
      _drawDashed(canvas, path, borderPaint);
    } else {
      canvas.drawCircle(
        center,
        setRadius.clamp(0, size.width / 2 - 5),
        borderPaint,
      );
    }

    // Unbounded indicator
    if (!isBounded) {
      final textPainter = TextPainter(
        text: const TextSpan(
          text: '→ ∞',
          style: TextStyle(color: Colors.white54, fontSize: 12),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(canvas, Offset(size.width - 30, center.dy - 8));
    }
  }

  void _drawDashed(Canvas canvas, Path path, Paint paint) {
    final metrics = path.computeMetrics();
    for (final metric in metrics) {
      double distance = 0;
      while (distance < metric.length) {
        final len = math.min(8.0, metric.length - distance);
        final segment = metric.extractPath(distance, distance + len);
        canvas.drawPath(segment, paint);
        distance += 12;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _CompactnessPainter oldDelegate) {
    return oldDelegate.isClosed != isClosed ||
        oldDelegate.isBounded != isBounded ||
        oldDelegate.coverCount != coverCount;
  }
}
