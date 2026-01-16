import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:ui' as ui;
import '../../../../core/theme/app_theme.dart';

class BlochSphereVisualizer extends StatefulWidget {
  const BlochSphereVisualizer({super.key});

  @override
  State<BlochSphereVisualizer> createState() => _BlochSphereVisualizerState();
}

class _BlochSphereVisualizerState extends State<BlochSphereVisualizer>
    with SingleTickerProviderStateMixin {
  // Qubit state params: |ψ⟩ = cos(θ/2)|0⟩ + e^(iφ)sin(θ/2)|1⟩
  double _theta = 1.0;
  double _phi = 0.5;

  // Animation for rotation
  final double _rotationY = 0.0;
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return CustomPaint(
                size: Size.infinite,
                painter: _BlochSpherePainter(
                  theta: _theta,
                  phi: _phi,
                  rotationY:
                      _rotationY + _controller.value * 2 * pi, // Full rotation
                ),
              );
            },
          ),
        ),
        _buildControls(),
      ],
    );
  }

  Widget _buildControls() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        border: Border(
          top: BorderSide(color: AppTheme.accentCyan.withValues(alpha: 0.2)),
        ),
      ),
      child: Column(
        children: [
          _buildSlider(
            "Theta (θ)",
            _theta,
            0,
            pi,
            (val) => setState(() => _theta = val),
          ),
          const SizedBox(height: 8),
          _buildSlider(
            "Phi (φ)",
            _phi,
            0,
            2 * pi,
            (val) => setState(() => _phi = val),
          ),
          const SizedBox(height: 16),
          // State Display
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.primaryDark,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppTheme.accentCyan.withValues(alpha: 0.3),
              ),
            ),
            child: Text(
              _formatState(),
              style: const TextStyle(
                fontFamily: 'monospace',
                color: AppTheme.accentCyan,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatState() {
    final c = cos(_theta / 2).toStringAsFixed(2);
    final s = sin(_theta / 2).toStringAsFixed(2);
    final p = (_phi / pi).toStringAsFixed(2);
    return '|ψ⟩ = $c|0⟩ + e^(i$pπ)$s|1⟩';
  }

  Widget _buildSlider(
    String label,
    double value,
    double min,
    double max,
    Function(double) onChanged,
  ) {
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: const TextStyle(color: AppTheme.textSecondary),
          ),
        ),
        Expanded(
          child: Slider(
            value: value,
            min: min,
            max: max,
            activeColor: AppTheme.accentCyan,
            inactiveColor: AppTheme.accentCyan.withValues(alpha: 0.2),
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

class _BlochSpherePainter extends CustomPainter {
  final double theta;
  final double phi;
  final double rotationY;

  _BlochSpherePainter({
    required this.theta,
    required this.phi,
    required this.rotationY,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = min(size.width, size.height) * 0.35;

    // Draw Sphere Outline
    final paint = Paint()
      ..color = AppTheme.textSecondary.withValues(alpha: 0.1)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, radius, paint);

    paint
      ..color = AppTheme.textSecondary.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;
    canvas.drawCircle(center, radius, paint);

    // 3D Projection Logic
    Offset project(double x, double y, double z) {
      final xR = x * cos(rotationY) - z * sin(rotationY);
      return center + Offset(xR, -y);
    }

    // Draw Equator and Meridians via PointMode
    paint.color = AppTheme.textSecondary.withValues(alpha: 0.2);
    final List<Offset> points = [];
    for (double t = 0; t < 2 * pi; t += 0.05) {
      points.add(project(radius * cos(t), 0, radius * sin(t)));
    }
    canvas.drawPoints(ui.PointMode.points, points, paint..strokeWidth = 2);

    // Draw Axes
    paint
      ..color = AppTheme.textSecondary.withValues(alpha: 0.5)
      ..strokeWidth = 1.0;

    final zAxisTop = project(0, radius + 20, 0);
    final zAxisBot = project(0, -radius - 20, 0);
    canvas.drawLine(zAxisBot, zAxisTop, paint);

    _drawText(canvas, project(0, radius + 25, 0), '|0⟩');
    _drawText(canvas, project(0, -radius - 25, 0), '|1⟩');

    // State Vector
    final vecX = radius * sin(theta) * cos(phi);
    final vecY = radius * sin(theta) * sin(phi);
    final vecZ = radius * cos(theta);

    final statePos = project(vecX, vecZ, vecY);

    final vectorPaint = Paint()
      ..color = AppTheme.accentCyan
      ..strokeWidth = 3.0
      ..strokeCap = StrokeCap.round;

    canvas.drawLine(center, statePos, vectorPaint);
    canvas.drawCircle(statePos, 6, vectorPaint..style = PaintingStyle.fill);

    // Projections
    // Dashed lines via manual drawing or simple transparent lines
    final projPaint = Paint()
      ..color = AppTheme.accentCyan.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke;

    canvas.drawLine(statePos, project(0, vecZ, 0), projPaint);
    canvas.drawLine(statePos, project(vecX, 0, vecY), projPaint);
    canvas.drawLine(center, project(vecX, 0, vecY), projPaint);
  }

  void _drawText(Canvas canvas, Offset pos, String text) {
    final textSpan = TextSpan(
      text: text,
      style: const TextStyle(
        color: AppTheme.textSecondary,
        fontSize: 14,
        fontWeight: FontWeight.bold,
      ),
    );
    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      pos - Offset(textPainter.width / 2, textPainter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _BlochSpherePainter oldDelegate) =>
      theta != oldDelegate.theta ||
      phi != oldDelegate.phi ||
      rotationY != oldDelegate.rotationY;
}
