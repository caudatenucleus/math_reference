import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

enum MetricType { euclidean, taxicab, chebyshev }

class MetricBallVisualizer extends StatefulWidget {
  const MetricBallVisualizer({super.key});

  @override
  State<MetricBallVisualizer> createState() => _MetricBallVisualizerState();
}

class _MetricBallVisualizerState extends State<MetricBallVisualizer> {
  MetricType _selectedMetric = MetricType.euclidean;
  double _radius = 1.0;

  // For interaction
  Offset _centerPoint = const Offset(0, 0);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accentGreen.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          // Visualization Area
          SizedBox(
            height: 300,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: GestureDetector(
                onPanUpdate: (details) {
                  setState(() {
                    _centerPoint += details.delta;
                  });
                },
                child: CustomPaint(
                  size: Size.infinite,
                  painter: _MetricBallPainter(
                    metric: _selectedMetric,
                    radius: _radius,
                    centerOffset: _centerPoint, // Pass user offset
                    accentColor: AppTheme.accentGreen,
                  ),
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Metric:', style: AppTheme.bodyMedium),
                    DropdownButton<MetricType>(
                      value: _selectedMetric,
                      dropdownColor: AppTheme.surfaceDark,
                      style: AppTheme.bodyMedium,
                      underline: Container(
                        height: 1,
                        color: AppTheme.accentGreen,
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: MetricType.euclidean,
                          child: Text('Euclidean (L2)'),
                        ),
                        DropdownMenuItem(
                          value: MetricType.taxicab,
                          child: Text('Taxicab (L1)'),
                        ),
                        DropdownMenuItem(
                          value: MetricType.chebyshev,
                          child: Text('Chebyshev (L∞)'),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _selectedMetric = val);
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      'Radius: ${_radius.toStringAsFixed(1)}',
                      style: AppTheme.bodyMedium,
                    ),
                    Expanded(
                      child: Slider(
                        value: _radius,
                        min: 0.1,
                        max: 2.0,
                        activeColor: AppTheme.accentGreen,
                        onChanged: (val) => setState(() => _radius = val),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _getMetricDescription(),
                  textAlign: TextAlign.center,
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getMetricDescription() {
    switch (_selectedMetric) {
      case MetricType.euclidean:
        return 'Standard distance: √((x₁-x₂)² + (y₁-y₂)²)';
      case MetricType.taxicab:
        return 'Manhattan distance: |x₁-x₂| + |y₁-y₂|';
      case MetricType.chebyshev:
        return 'Chessboard distance: max(|x₁-x₂|, |y₁-y₂|)';
    }
  }
}

class _MetricBallPainter extends CustomPainter {
  final MetricType metric;
  final double radius;
  final Offset centerOffset; // User-controlled offset
  final Color accentColor;

  _MetricBallPainter({
    required this.metric,
    required this.radius,
    required this.centerOffset,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = size.height / 4; // Scale units to pixels

    // Draw grid
    _drawGrid(canvas, size, center, scale);

    final ballCenter = center + centerOffset;

    final Paint fillPaint = Paint()
      ..color = accentColor.withValues(alpha: 0.2)
      ..style = PaintingStyle.fill;

    final Paint borderPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    Path path = Path();
    final rPx = radius * scale;

    // Draw shape based on metric
    switch (metric) {
      case MetricType.euclidean:
        // Circle
        path.addOval(Rect.fromCircle(center: ballCenter, radius: rPx));
        break;

      case MetricType.taxicab:
        // Diamond (Square rotated 45 degrees)
        path.moveTo(ballCenter.dx + rPx, ballCenter.dy);
        path.lineTo(ballCenter.dx, ballCenter.dy - rPx);
        path.lineTo(ballCenter.dx - rPx, ballCenter.dy);
        path.lineTo(ballCenter.dx, ballCenter.dy + rPx);
        path.close();
        break;

      case MetricType.chebyshev:
        // Square
        path.addRect(
          Rect.fromCenter(center: ballCenter, width: 2 * rPx, height: 2 * rPx),
        );
        break;
    }

    // Draw the "Ball" (Open Set visual)
    canvas.drawPath(path, fillPaint);
    canvas.drawPath(path, borderPaint); // Boundary

    // Draw Center Point of the ball
    canvas.drawCircle(ballCenter, 4, Paint()..color = Colors.white);

    // Draw limit radius line (dashed roughly)
    // Optional: visualized radius
  }

  void _drawGrid(Canvas canvas, Size size, Offset center, double scale) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1;

    // Grid lines passing through center
    // Vertical
    for (double x = center.dx; x < size.width; x += scale) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double x = center.dx; x > 0; x -= scale) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // Horizontal
    for (double y = center.dy; y < size.height; y += scale) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    for (double y = center.dy; y > 0; y -= scale) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }

    // Axes
    final axisPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.2)
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(center.dx, 0),
      Offset(center.dx, size.height),
      axisPaint,
    );
    canvas.drawLine(
      Offset(0, center.dy),
      Offset(size.width, center.dy),
      axisPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _MetricBallPainter oldDelegate) {
    return oldDelegate.metric != metric ||
        oldDelegate.radius != radius ||
        oldDelegate.centerOffset != centerOffset;
  }
}
