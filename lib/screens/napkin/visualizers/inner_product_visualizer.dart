import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Interactive visualizer for inner products and orthogonality.
class InnerProductVisualizer extends StatefulWidget {
  const InnerProductVisualizer({super.key});

  @override
  State<InnerProductVisualizer> createState() => _InnerProductVisualizerState();
}

class _InnerProductVisualizerState extends State<InnerProductVisualizer> {
  Offset _vectorU = const Offset(1.5, 1.0);
  Offset _vectorV = const Offset(1.0, -0.5);

  double get _innerProduct =>
      _vectorU.dx * _vectorV.dx + _vectorU.dy * _vectorV.dy;
  double get _normU =>
      math.sqrt(_vectorU.dx * _vectorU.dx + _vectorU.dy * _vectorU.dy);
  double get _normV =>
      math.sqrt(_vectorV.dx * _vectorV.dx + _vectorV.dy * _vectorV.dy);
  double get _angle {
    if (_normU < 0.01 || _normV < 0.01) return 0;
    return math.acos(_innerProduct / (_normU * _normV)) * 180 / math.pi;
  }

  bool get _isOrthogonal => _innerProduct.abs() < 0.1;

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
          child: LayoutBuilder(
            builder: (context, constraints) {
              return GestureDetector(
                onPanUpdate: (details) {
                  final center = Offset(
                    constraints.maxWidth / 2,
                    constraints.maxHeight / 2,
                  );
                  final scale = 50.0;
                  setState(() {
                    _vectorV = Offset(
                      (details.localPosition.dx - center.dx) / scale,
                      (center.dy - details.localPosition.dy) / scale,
                    );
                  });
                },
                child: CustomPaint(
                  size: Size(constraints.maxWidth, constraints.maxHeight),
                  painter: _InnerProductPainter(
                    vectorU: _vectorU,
                    vectorV: _vectorV,
                    isOrthogonal: _isOrthogonal,
                  ),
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
            color: _isOrthogonal
                ? AppTheme.accentGreen.withValues(alpha: 0.15)
                : AppTheme.accentCyan.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Text(
                '⟨u, v⟩ = ${_innerProduct.toStringAsFixed(2)}',
                style: AppTheme.bodyMedium.copyWith(
                  color: _isOrthogonal
                      ? AppTheme.accentGreen
                      : AppTheme.accentCyan,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'θ = ${_angle.toStringAsFixed(1)}°',
                    style: AppTheme.bodyMedium.copyWith(
                      fontSize: 11,
                      color: Colors.white70,
                    ),
                  ),
                  const SizedBox(width: 16),
                  if (_isOrthogonal)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.accentGreen.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'u ⊥ v',
                        style: AppTheme.bodyMedium.copyWith(
                          color: AppTheme.accentGreen,
                          fontSize: 11,
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // Vector U control
        Row(
          children: [
            Text(
              'u = (${_vectorU.dx.toStringAsFixed(1)}, ${_vectorU.dy.toStringAsFixed(1)})',
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.accentOrange,
                fontSize: 11,
              ),
            ),
            Expanded(
              child: Slider(
                value: _vectorU.dx,
                min: -2,
                max: 2,
                onChanged: (v) =>
                    setState(() => _vectorU = Offset(v, _vectorU.dy)),
                activeColor: AppTheme.accentOrange,
              ),
            ),
          ],
        ),

        Text(
          'Drag blue vector v to explore!',
          style: AppTheme.bodyMedium.copyWith(
            color: Colors.white54,
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}

class _InnerProductPainter extends CustomPainter {
  final Offset vectorU;
  final Offset vectorV;
  final bool isOrthogonal;

  _InnerProductPainter({
    required this.vectorU,
    required this.vectorV,
    required this.isOrthogonal,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = 50.0;

    // Draw grid
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..strokeWidth = 1;
    for (int i = -3; i <= 3; i++) {
      canvas.drawLine(
        Offset(center.dx + i * scale, 0),
        Offset(center.dx + i * scale, size.height),
        gridPaint,
      );
      canvas.drawLine(
        Offset(0, center.dy + i * scale),
        Offset(size.width, center.dy + i * scale),
        gridPaint,
      );
    }

    // Draw axes
    canvas.drawLine(
      Offset(0, center.dy),
      Offset(size.width, center.dy),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.3)
        ..strokeWidth = 2,
    );
    canvas.drawLine(
      Offset(center.dx, 0),
      Offset(center.dx, size.height),
      Paint()
        ..color = Colors.white.withValues(alpha: 0.3)
        ..strokeWidth = 2,
    );

    // Draw vector u
    final uEnd = Offset(
      center.dx + vectorU.dx * scale,
      center.dy - vectorU.dy * scale,
    );
    _drawVector(canvas, center, uEnd, AppTheme.accentOrange, 'u');

    // Draw vector v
    final vEnd = Offset(
      center.dx + vectorV.dx * scale,
      center.dy - vectorV.dy * scale,
    );
    _drawVector(canvas, center, vEnd, AppTheme.accentCyan, 'v');

    // Draw projection if not orthogonal
    if (!isOrthogonal) {
      final dot = vectorU.dx * vectorV.dx + vectorU.dy * vectorV.dy;
      final normU2 = vectorU.dx * vectorU.dx + vectorU.dy * vectorU.dy;
      if (normU2 > 0.01) {
        final projScale = dot / normU2;
        final proj = Offset(vectorU.dx * projScale, vectorU.dy * projScale);
        final projEnd = Offset(
          center.dx + proj.dx * scale,
          center.dy - proj.dy * scale,
        );

        // Projection line
        canvas.drawLine(
          vEnd,
          projEnd,
          Paint()
            ..color = Colors.white.withValues(alpha: 0.4)
            ..strokeWidth = 1
            ..style = PaintingStyle.stroke,
        );

        // Projection point
        canvas.drawCircle(projEnd, 4, Paint()..color = AppTheme.accentGreen);
      }
    }

    // Right angle marker if orthogonal
    if (isOrthogonal) {
      final corner = 15.0;
      final path = Path()
        ..moveTo(center.dx + corner, center.dy)
        ..lineTo(center.dx + corner, center.dy - corner)
        ..lineTo(center.dx, center.dy - corner);
      canvas.drawPath(
        path,
        Paint()
          ..color = AppTheme.accentGreen
          ..strokeWidth = 2
          ..style = PaintingStyle.stroke,
      );
    }
  }

  void _drawVector(
    Canvas canvas,
    Offset start,
    Offset end,
    Color color,
    String label,
  ) {
    canvas.drawLine(
      start,
      end,
      Paint()
        ..color = color
        ..strokeWidth = 3,
    );

    // Arrowhead
    final dir = (end - start);
    final len = dir.distance;
    if (len > 10) {
      final norm = dir / len;
      final perp = Offset(-norm.dy, norm.dx);
      final arrowSize = 10.0;
      final arrowPath = Path()
        ..moveTo(end.dx, end.dy)
        ..lineTo(
          end.dx - norm.dx * arrowSize + perp.dx * arrowSize / 2,
          end.dy - norm.dy * arrowSize + perp.dy * arrowSize / 2,
        )
        ..lineTo(
          end.dx - norm.dx * arrowSize - perp.dx * arrowSize / 2,
          end.dy - norm.dy * arrowSize - perp.dy * arrowSize / 2,
        )
        ..close();
      canvas.drawPath(arrowPath, Paint()..color = color);
    }

    // Label
    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, end + const Offset(5, -15));
  }

  @override
  bool shouldRepaint(covariant _InnerProductPainter oldDelegate) => true;
}
