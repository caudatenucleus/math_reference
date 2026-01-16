import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Interactive visualizer for tangent planes on surfaces.
/// Shows how tangent spaces look on different 2D manifolds.
class TangentSpaceVisualizer extends StatefulWidget {
  const TangentSpaceVisualizer({super.key});

  @override
  State<TangentSpaceVisualizer> createState() => _TangentSpaceVisualizerState();
}

class _TangentSpaceVisualizerState extends State<TangentSpaceVisualizer> {
  double _pointU = 0; // Parameter u ∈ [-π, π]
  double _pointV = 0; // Parameter v ∈ [-π/2, π/2]
  bool _showTangentVectors = true;

  // Parametric sphere: (sin(v)cos(u), sin(v)sin(u), cos(v))
  List<double> _spherePoint(double u, double v) {
    return [math.cos(v) * math.cos(u), math.cos(v) * math.sin(u), math.sin(v)];
  }

  // Tangent vectors
  List<double> _tangentU(double u, double v) {
    return [-math.cos(v) * math.sin(u), math.cos(v) * math.cos(u), 0];
  }

  List<double> _tangentV(double u, double v) {
    return [
      -math.sin(v) * math.cos(u),
      -math.sin(v) * math.sin(u),
      math.cos(v),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accentOrange.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          // Visualization
          SizedBox(
            height: 240,
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
              child: CustomPaint(
                size: Size.infinite,
                painter: _TangentPainter(
                  pointU: _pointU,
                  pointV: _pointV,
                  showTangentVectors: _showTangentVectors,
                  spherePoint: _spherePoint,
                  tangentU: _tangentU,
                  tangentV: _tangentV,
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
                Text('Tangent Plane to S²', style: AppTheme.headingSmall),
                const SizedBox(height: 4),
                Text(
                  'At each point p, the tangent space T_p M is a 2D plane "touching" the sphere.',
                  style: AppTheme.bodyMedium.copyWith(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 12),

                // Theta slider (u)
                Row(
                  children: [
                    Text('θ: ', style: AppTheme.bodyMedium),
                    Expanded(
                      child: Slider(
                        value: _pointU,
                        min: -math.pi,
                        max: math.pi,
                        onChanged: (v) => setState(() => _pointU = v),
                        activeColor: AppTheme.accentOrange,
                      ),
                    ),
                  ],
                ),

                // Phi slider (v)
                Row(
                  children: [
                    Text('φ: ', style: AppTheme.bodyMedium),
                    Expanded(
                      child: Slider(
                        value: _pointV,
                        min: -math.pi / 2 + 0.1,
                        max: math.pi / 2 - 0.1,
                        onChanged: (v) => setState(() => _pointV = v),
                        activeColor: AppTheme.accentCyan,
                      ),
                    ),
                  ],
                ),

                // Toggle tangent vectors
                SwitchListTile(
                  title: Text(
                    'Show Tangent Vectors',
                    style: AppTheme.bodyMedium,
                  ),
                  value: _showTangentVectors,
                  onChanged: (v) => setState(() => _showTangentVectors = v),
                  activeThumbColor: AppTheme.accentGreen,
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TangentPainter extends CustomPainter {
  final double pointU, pointV;
  final bool showTangentVectors;
  final List<double> Function(double, double) spherePoint;
  final List<double> Function(double, double) tangentU;
  final List<double> Function(double, double) tangentV;

  _TangentPainter({
    required this.pointU,
    required this.pointV,
    required this.showTangentVectors,
    required this.spherePoint,
    required this.tangentU,
    required this.tangentV,
  });

  Offset project(List<double> p, Size size) {
    // Simple isometric projection
    final x = p[0] - 0.5 * p[2];
    final y = -p[1] + 0.3 * p[2];
    final scale = 80.0;
    return Offset(size.width / 2 + x * scale, size.height / 2 + y * scale);
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Draw sphere wireframe
    _drawSphereWireframe(canvas, size);

    // Draw current point
    final p = spherePoint(pointU, pointV);
    final pScreen = project(p, size);

    canvas.drawCircle(pScreen, 8, Paint()..color = AppTheme.accentOrange);

    if (showTangentVectors) {
      // Draw tangent vectors
      final tu = tangentU(pointU, pointV);
      final tv = tangentV(pointU, pointV);

      // Scale and draw
      final tuEnd = [
        p[0] + 0.4 * tu[0],
        p[1] + 0.4 * tu[1],
        p[2] + 0.4 * tu[2],
      ];
      final tvEnd = [
        p[0] + 0.4 * tv[0],
        p[1] + 0.4 * tv[1],
        p[2] + 0.4 * tv[2],
      ];

      _drawArrow(
        canvas,
        pScreen,
        project(tuEnd, size),
        AppTheme.accentCyan,
        '∂/∂θ',
      );
      _drawArrow(
        canvas,
        pScreen,
        project(tvEnd, size),
        AppTheme.accentGreen,
        '∂/∂φ',
      );

      // Draw tangent plane (as a parallelogram)
      final corners = [
        [
          p[0] + 0.3 * tu[0] + 0.3 * tv[0],
          p[1] + 0.3 * tu[1] + 0.3 * tv[1],
          p[2] + 0.3 * tu[2] + 0.3 * tv[2],
        ],
        [
          p[0] + 0.3 * tu[0] - 0.3 * tv[0],
          p[1] + 0.3 * tu[1] - 0.3 * tv[1],
          p[2] + 0.3 * tu[2] - 0.3 * tv[2],
        ],
        [
          p[0] - 0.3 * tu[0] - 0.3 * tv[0],
          p[1] - 0.3 * tu[1] - 0.3 * tv[1],
          p[2] - 0.3 * tu[2] - 0.3 * tv[2],
        ],
        [
          p[0] - 0.3 * tu[0] + 0.3 * tv[0],
          p[1] - 0.3 * tu[1] + 0.3 * tv[1],
          p[2] - 0.3 * tu[2] + 0.3 * tv[2],
        ],
      ];

      final path = Path()
        ..moveTo(project(corners[0], size).dx, project(corners[0], size).dy)
        ..lineTo(project(corners[1], size).dx, project(corners[1], size).dy)
        ..lineTo(project(corners[2], size).dx, project(corners[2], size).dy)
        ..lineTo(project(corners[3], size).dx, project(corners[3], size).dy)
        ..close();

      canvas.drawPath(
        path,
        Paint()..color = AppTheme.accentOrange.withValues(alpha: 0.2),
      );
    }
  }

  void _drawSphereWireframe(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Longitude lines
    for (double u = 0; u < 2 * math.pi; u += math.pi / 6) {
      final path = Path();
      bool first = true;
      for (double v = -math.pi / 2; v <= math.pi / 2; v += 0.1) {
        final p = spherePoint(u, v);
        final pos = project(p, size);
        if (first) {
          path.moveTo(pos.dx, pos.dy);
          first = false;
        } else {
          path.lineTo(pos.dx, pos.dy);
        }
      }
      canvas.drawPath(path, paint);
    }

    // Latitude lines
    for (double v = -math.pi / 3; v <= math.pi / 3; v += math.pi / 6) {
      final path = Path();
      bool first = true;
      for (double u = 0; u <= 2 * math.pi; u += 0.1) {
        final p = spherePoint(u, v);
        final pos = project(p, size);
        if (first) {
          path.moveTo(pos.dx, pos.dy);
          first = false;
        } else {
          path.lineTo(pos.dx, pos.dy);
        }
      }
      canvas.drawPath(path, paint);
    }
  }

  void _drawArrow(
    Canvas canvas,
    Offset from,
    Offset to,
    Color color,
    String label,
  ) {
    canvas.drawLine(
      from,
      to,
      Paint()
        ..color = color
        ..strokeWidth = 3,
    );

    // Arrowhead
    final dir = (to - from);
    final angle = math.atan2(dir.dy, dir.dx);
    final arrowSize = 8.0;
    final path = Path()
      ..moveTo(to.dx, to.dy)
      ..lineTo(
        to.dx - arrowSize * math.cos(angle - 0.4),
        to.dy - arrowSize * math.sin(angle - 0.4),
      )
      ..lineTo(
        to.dx - arrowSize * math.cos(angle + 0.4),
        to.dy - arrowSize * math.sin(angle + 0.4),
      )
      ..close();
    canvas.drawPath(path, Paint()..color = color);

    // Label
    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(color: color, fontSize: 11),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, to + const Offset(5, -5));
  }

  @override
  bool shouldRepaint(covariant _TangentPainter oldDelegate) {
    return oldDelegate.pointU != pointU ||
        oldDelegate.pointV != pointV ||
        oldDelegate.showTangentVectors != showTangentVectors;
  }
}
