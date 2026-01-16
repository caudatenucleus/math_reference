import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Interactive visualizer for open balls in different metrics.
/// Shows how the shape of a ball depends on the metric.
class MetricBallVisualizer extends StatefulWidget {
  const MetricBallVisualizer({super.key});

  @override
  State<MetricBallVisualizer> createState() => _MetricBallVisualizerState();
}

enum MetricType { euclidean, taxicab, chebyshev }

class _MetricBallVisualizerState extends State<MetricBallVisualizer> {
  MetricType _selectedMetric = MetricType.euclidean;
  double _radius = 1.0;
  Offset _center = Offset.zero;

  String get _metricFormula {
    switch (_selectedMetric) {
      case MetricType.euclidean:
        return 'd(x, y) = √((x₁-y₁)² + (x₂-y₂)²)';
      case MetricType.taxicab:
        return 'd(x, y) = |x₁-y₁| + |x₂-y₂|';
      case MetricType.chebyshev:
        return 'd(x, y) = max(|x₁-y₁|, |x₂-y₂|)';
    }
  }

  String get _ballShape {
    switch (_selectedMetric) {
      case MetricType.euclidean:
        return 'Circle (round ball)';
      case MetricType.taxicab:
        return 'Diamond (rotated square)';
      case MetricType.chebyshev:
        return 'Square';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Visualization
        Container(
          height: 200,
          decoration: BoxDecoration(
            color: AppTheme.surfaceDark,
            borderRadius: BorderRadius.circular(12),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return GestureDetector(
                onPanUpdate: (details) {
                  setState(() {
                    _center = Offset(
                      (details.localPosition.dx - constraints.maxWidth / 2) /
                          50,
                      (constraints.maxHeight / 2 - details.localPosition.dy) /
                          50,
                    );
                  });
                },
                child: CustomPaint(
                  size: Size(constraints.maxWidth, constraints.maxHeight),
                  painter: _MetricBallPainter(
                    metric: _selectedMetric,
                    radius: _radius,
                    center: _center,
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 12),

        // Formula display
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.accentCyan.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Text(
                _metricFormula,
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.accentCyan,
                  fontFamily: 'monospace',
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Ball shape: $_ballShape',
                style: AppTheme.bodyMedium.copyWith(
                  color: Colors.white70,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 12),

        // Metric selector
        Wrap(
          spacing: 6,
          children: MetricType.values.map((m) {
            final isSelected = _selectedMetric == m;
            return ChoiceChip(
              label: Text(_metricLabel(m)),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) setState(() => _selectedMetric = m);
              },
              selectedColor: AppTheme.accentCyan,
              backgroundColor: AppTheme.surfaceDark,
              labelStyle: TextStyle(
                color: isSelected ? Colors.black : Colors.white70,
                fontSize: 12,
              ),
            );
          }).toList(),
        ),

        const SizedBox(height: 8),

        // Radius slider
        Row(
          children: [
            Text(
              'r = ${_radius.toStringAsFixed(1)}',
              style: AppTheme.bodyMedium,
            ),
            Expanded(
              child: Slider(
                value: _radius,
                min: 0.3,
                max: 2.0,
                onChanged: (v) => setState(() => _radius = v),
                activeColor: AppTheme.accentCyan,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _metricLabel(MetricType m) {
    switch (m) {
      case MetricType.euclidean:
        return 'Euclidean';
      case MetricType.taxicab:
        return 'Taxicab';
      case MetricType.chebyshev:
        return 'Chebyshev';
    }
  }
}

class _MetricBallPainter extends CustomPainter {
  final MetricType metric;
  final double radius;
  final Offset center;

  _MetricBallPainter({
    required this.metric,
    required this.radius,
    required this.center,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final screenCenter = Offset(size.width / 2, size.height / 2);
    final scale = 50.0;

    // Draw grid
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..strokeWidth = 1;

    for (int i = -3; i <= 3; i++) {
      canvas.drawLine(
        Offset(screenCenter.dx + i * scale, 0),
        Offset(screenCenter.dx + i * scale, size.height),
        gridPaint,
      );
      canvas.drawLine(
        Offset(0, screenCenter.dy + i * scale),
        Offset(size.width, screenCenter.dy + i * scale),
        gridPaint,
      );
    }

    // Draw axes
    final axisPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.4)
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(0, screenCenter.dy),
      Offset(size.width, screenCenter.dy),
      axisPaint,
    );
    canvas.drawLine(
      Offset(screenCenter.dx, 0),
      Offset(screenCenter.dx, size.height),
      axisPaint,
    );

    // Draw ball
    final ballCenter = Offset(
      screenCenter.dx + center.dx * scale,
      screenCenter.dy - center.dy * scale,
    );
    final ballRadius = radius * scale;

    final ballPaint = Paint()
      ..color = AppTheme.accentCyan.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = AppTheme.accentCyan
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    switch (metric) {
      case MetricType.euclidean:
        canvas.drawCircle(ballCenter, ballRadius, ballPaint);
        canvas.drawCircle(ballCenter, ballRadius, borderPaint);
        break;
      case MetricType.taxicab:
        final path = Path()
          ..moveTo(ballCenter.dx, ballCenter.dy - ballRadius)
          ..lineTo(ballCenter.dx + ballRadius, ballCenter.dy)
          ..lineTo(ballCenter.dx, ballCenter.dy + ballRadius)
          ..lineTo(ballCenter.dx - ballRadius, ballCenter.dy)
          ..close();
        canvas.drawPath(path, ballPaint);
        canvas.drawPath(path, borderPaint);
        break;
      case MetricType.chebyshev:
        final rect = Rect.fromCenter(
          center: ballCenter,
          width: 2 * ballRadius,
          height: 2 * ballRadius,
        );
        canvas.drawRect(rect, ballPaint);
        canvas.drawRect(rect, borderPaint);
        break;
    }

    // Draw center point
    canvas.drawCircle(ballCenter, 5, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _MetricBallPainter oldDelegate) {
    return oldDelegate.metric != metric ||
        oldDelegate.radius != radius ||
        oldDelegate.center != center;
  }
}
