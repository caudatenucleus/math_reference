import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Interactive Gram-Schmidt orthogonalization visualizer.
class GramSchmidtVisualizer extends StatefulWidget {
  const GramSchmidtVisualizer({super.key});

  @override
  State<GramSchmidtVisualizer> createState() => _GramSchmidtVisualizerState();
}

class _GramSchmidtVisualizerState extends State<GramSchmidtVisualizer>
    with SingleTickerProviderStateMixin {
  Offset _v1 = const Offset(2.0, 0.5);
  Offset _v2 = const Offset(1.0, 1.5);
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // u1 = v1
  Offset get _u1 => _v1;

  // u2 = v2 - proj_{u1}(v2)
  Offset get _u2 {
    final dot = _v2.dx * _u1.dx + _v2.dy * _u1.dy;
    final norm2 = _u1.dx * _u1.dx + _u1.dy * _u1.dy;
    if (norm2 < 0.01) return _v2;
    final scale = dot / norm2;
    return Offset(_v2.dx - scale * _u1.dx, _v2.dy - scale * _u1.dy);
  }

  // Projection of v2 onto u1
  Offset get _proj {
    final dot = _v2.dx * _u1.dx + _v2.dy * _u1.dy;
    final norm2 = _u1.dx * _u1.dx + _u1.dy * _u1.dy;
    if (norm2 < 0.01) return Offset.zero;
    final scale = dot / norm2;
    return Offset(scale * _u1.dx, scale * _u1.dy);
  }

  double get _dotProduct {
    return _u1.dx * _u2.dx + _u1.dy * _u2.dy;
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
                painter: _GramSchmidtPainter(
                  v1: _v1,
                  v2: _v2,
                  u1: _u1,
                  u2: _u2,
                  proj: _proj,
                  progress: _controller.value,
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 12),

        // Formula and result
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: AppTheme.accentGreen.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Text(
                'u₂ = v₂ - proj_{u₁}(v₂)',
                style: AppTheme.bodyMedium.copyWith(
                  color: AppTheme.accentGreen,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '⟨u₁, u₂⟩ = ${_dotProduct.toStringAsFixed(3)} ≈ 0',
                style: AppTheme.bodyMedium.copyWith(
                  color: _dotProduct.abs() < 0.1
                      ? AppTheme.accentGreen
                      : Colors.red,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // Animate button
        ElevatedButton.icon(
          onPressed: () {
            _controller.reset();
            _controller.forward();
          },
          icon: const Icon(Icons.play_arrow, size: 16),
          label: const Text('Animate', style: TextStyle(fontSize: 12)),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.accentGreen,
            foregroundColor: Colors.black,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          ),
        ),

        const SizedBox(height: 8),

        // Vector controls
        Row(
          children: [
            Text('v₁.x', style: AppTheme.bodyMedium.copyWith(fontSize: 10)),
            Expanded(
              child: Slider(
                value: _v1.dx,
                min: 0.5,
                max: 2.5,
                onChanged: (v) => setState(() => _v1 = Offset(v, _v1.dy)),
                activeColor: AppTheme.accentOrange,
              ),
            ),
            Text('v₂.y', style: AppTheme.bodyMedium.copyWith(fontSize: 10)),
            Expanded(
              child: Slider(
                value: _v2.dy,
                min: 0.5,
                max: 2.0,
                onChanged: (v) => setState(() => _v2 = Offset(_v2.dx, v)),
                activeColor: AppTheme.accentCyan,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _GramSchmidtPainter extends CustomPainter {
  final Offset v1, v2, u1, u2, proj;
  final double progress;

  _GramSchmidtPainter({
    required this.v1,
    required this.v2,
    required this.u1,
    required this.u2,
    required this.proj,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2 - 30, size.height / 2 + 20);
    final scale = 50.0;

    // Grid
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..strokeWidth = 1;
    for (int i = -2; i <= 3; i++) {
      canvas.drawLine(
        Offset(center.dx + i * scale, 0),
        Offset(center.dx + i * scale, size.height),
        gridPaint,
      );
      canvas.drawLine(
        Offset(0, center.dy - i * scale),
        Offset(size.width, center.dy - i * scale),
        gridPaint,
      );
    }

    // Original vectors v1, v2 (dim)
    _drawVector(
      canvas,
      center,
      v1,
      scale,
      Colors.orange.withValues(alpha: 0.4),
      'v₁',
    );
    _drawVector(
      canvas,
      center,
      v2,
      scale,
      Colors.cyan.withValues(alpha: 0.4),
      'v₂',
    );

    // Animated orthogonal vectors
    if (progress > 0) {
      // u1 = v1 (always)
      _drawVector(canvas, center, u1, scale, AppTheme.accentOrange, 'u₁');

      // Show projection being subtracted
      if (progress < 0.5) {
        // Draw projection
        final projEnd = Offset(
          center.dx + proj.dx * scale,
          center.dy - proj.dy * scale,
        );
        final v2End = Offset(
          center.dx + v2.dx * scale,
          center.dy - v2.dy * scale,
        );
        canvas.drawLine(
          v2End,
          projEnd,
          Paint()
            ..color = Colors.white54
            ..strokeWidth = 1
            ..style = PaintingStyle.stroke,
        );
        canvas.drawCircle(projEnd, 4, Paint()..color = AppTheme.accentPurple);
      }

      if (progress > 0.5) {
        // u2 = v2 - proj
        final animatedU2 = Offset(
          v2.dx - (progress - 0.5) * 2 * proj.dx,
          v2.dy - (progress - 0.5) * 2 * proj.dy,
        );
        _drawVector(
          canvas,
          center,
          animatedU2,
          scale,
          AppTheme.accentCyan,
          'u₂',
        );
      }
    }
  }

  void _drawVector(
    Canvas canvas,
    Offset origin,
    Offset vec,
    double scale,
    Color color,
    String label,
  ) {
    final end = Offset(origin.dx + vec.dx * scale, origin.dy - vec.dy * scale);
    canvas.drawLine(
      origin,
      end,
      Paint()
        ..color = color
        ..strokeWidth = 3,
    );

    // Arrowhead
    final dir = (end - origin);
    final len = dir.distance;
    if (len > 10) {
      final norm = dir / len;
      final perp = Offset(-norm.dy, norm.dx);
      final arrowPath = Path()
        ..moveTo(end.dx, end.dy)
        ..lineTo(
          end.dx - norm.dx * 8 + perp.dx * 4,
          end.dy - norm.dy * 8 + perp.dy * 4,
        )
        ..lineTo(
          end.dx - norm.dx * 8 - perp.dx * 4,
          end.dy - norm.dy * 8 - perp.dy * 4,
        )
        ..close();
      canvas.drawPath(arrowPath, Paint()..color = color);
    }

    final textPainter = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(color: color, fontSize: 10),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, end + const Offset(5, -12));
  }

  @override
  bool shouldRepaint(covariant _GramSchmidtPainter oldDelegate) => true;
}
