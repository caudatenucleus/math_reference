import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Interactive connected components visualizer.
class ConnectedVisualizer extends StatefulWidget {
  const ConnectedVisualizer({super.key});

  @override
  State<ConnectedVisualizer> createState() => _ConnectedVisualizerState();
}

class _ConnectedVisualizerState extends State<ConnectedVisualizer> {
  double _gap = 0.0;
  bool _showPath = true;

  bool get _isConnected => _gap < 0.1;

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
            painter: _ConnectedPainter(
              gap: _gap,
              showPath: _showPath,
              isConnected: _isConnected,
            ),
          ),
        ),

        const SizedBox(height: 12),

        // Status
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: _isConnected
                ? AppTheme.accentGreen.withValues(alpha: 0.15)
                : Colors.red.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    _isConnected ? Icons.link : Icons.link_off,
                    color: _isConnected ? AppTheme.accentGreen : Colors.red,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      _isConnected
                          ? 'Connected'
                          : 'Disconnected (2 components)',
                      style: AppTheme.bodyMedium.copyWith(
                        color: _isConnected ? AppTheme.accentGreen : Colors.red,
                        fontSize: 12,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              if (!_isConnected) ...[
                const SizedBox(height: 4),
                Text(
                  'X = U ∪ V where U, V are disjoint open sets',
                  style: AppTheme.bodyMedium.copyWith(
                    color: Colors.white54,
                    fontSize: 10,
                  ),
                ),
              ],
            ],
          ),
        ),

        const SizedBox(height: 8),

        // Gap slider
        Row(
          children: [
            Text(
              'Gap: ${(_gap * 100).toStringAsFixed(0)}%',
              style: AppTheme.bodyMedium.copyWith(fontSize: 11),
            ),
            Expanded(
              child: Slider(
                value: _gap,
                min: 0,
                max: 1,
                onChanged: (v) => setState(() => _gap = v),
                activeColor: _isConnected ? AppTheme.accentGreen : Colors.red,
              ),
            ),
          ],
        ),

        // Path toggle
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Show path',
              style: AppTheme.bodyMedium.copyWith(fontSize: 11),
            ),
            Switch(
              value: _showPath,
              onChanged: (v) => setState(() => _showPath = v),
              activeThumbColor: AppTheme.accentCyan,
            ),
          ],
        ),
      ],
    );
  }
}

class _ConnectedPainter extends CustomPainter {
  final double gap;
  final bool showPath;
  final bool isConnected;

  _ConnectedPainter({
    required this.gap,
    required this.showPath,
    required this.isConnected,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height / 2;
    final leftCenter = Offset(size.width / 3 - gap * 40, centerY);
    final rightCenter = Offset(2 * size.width / 3 + gap * 40, centerY);
    final radius = 50.0;

    // Left blob
    canvas.drawCircle(
      leftCenter,
      radius,
      Paint()..color = AppTheme.accentPurple.withValues(alpha: 0.3),
    );
    canvas.drawCircle(
      leftCenter,
      radius,
      Paint()
        ..color = AppTheme.accentPurple
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Right blob
    canvas.drawCircle(
      rightCenter,
      radius,
      Paint()..color = AppTheme.accentCyan.withValues(alpha: 0.3),
    );
    canvas.drawCircle(
      rightCenter,
      radius,
      Paint()
        ..color = AppTheme.accentCyan
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Connection bridge if connected
    if (isConnected) {
      final bridgeRect = Rect.fromPoints(
        Offset(leftCenter.dx, centerY - 15),
        Offset(rightCenter.dx, centerY + 15),
      );
      canvas.drawRect(
        bridgeRect,
        Paint()..color = AppTheme.accentGreen.withValues(alpha: 0.3),
      );
    }

    // Path from left to right
    if (showPath && isConnected) {
      final pathPaint = Paint()
        ..color = AppTheme.accentGreen
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke;

      final path = Path()
        ..moveTo(leftCenter.dx - radius / 2, centerY)
        ..quadraticBezierTo(
          size.width / 2,
          centerY - 30,
          rightCenter.dx + radius / 2,
          centerY,
        );

      canvas.drawPath(path, pathPaint);

      // Arrow
      canvas.drawCircle(
        Offset(rightCenter.dx + radius / 2, centerY),
        4,
        Paint()..color = AppTheme.accentGreen,
      );
    }

    // Points
    canvas.drawCircle(
      Offset(leftCenter.dx - radius / 2, centerY),
      5,
      Paint()..color = Colors.white,
    );
    canvas.drawCircle(
      Offset(rightCenter.dx + radius / 2, centerY),
      5,
      Paint()..color = Colors.white,
    );

    // Labels
    _drawLabel(
      canvas,
      Offset(leftCenter.dx - 8, leftCenter.dy + radius + 5),
      'U',
    );
    _drawLabel(
      canvas,
      Offset(rightCenter.dx - 8, rightCenter.dy + radius + 5),
      'V',
    );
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
  bool shouldRepaint(covariant _ConnectedPainter oldDelegate) {
    return oldDelegate.gap != gap ||
        oldDelegate.showPath != showPath ||
        oldDelegate.isConnected != isConnected;
  }
}
