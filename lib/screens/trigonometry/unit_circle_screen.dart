import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/animated_background.dart';

/// Interactive unit circle visualization
class UnitCircleScreen extends StatefulWidget {
  const UnitCircleScreen({super.key});

  @override
  State<UnitCircleScreen> createState() => _UnitCircleScreenState();
}

class _UnitCircleScreenState extends State<UnitCircleScreen>
    with SingleTickerProviderStateMixin {
  double _angle = math.pi / 4; // 45 degrees
  bool _showWave = true;
  bool _autoAnimate = false;
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController =
        AnimationController(vsync: this, duration: const Duration(seconds: 4))
          ..addListener(() {
            if (_autoAnimate) {
              setState(() {
                _angle = _animController.value * 2 * math.pi;
              });
            }
          });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _toggleAnimation() {
    setState(() {
      _autoAnimate = !_autoAnimate;
      if (_autoAnimate) {
        _animController.repeat();
      } else {
        _animController.stop();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final sinValue = math.sin(_angle);
    final cosValue = math.cos(_angle);
    final tanValue = sinValue / cosValue;
    final degrees = (_angle * 180 / math.pi) % 360;

    return Scaffold(
      body: AnimatedBackground(
        category: 'trigonometry',
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.cardDark.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.arrow_back,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text('Unit Circle', style: AppTheme.headingMedium),
                    ),
                    // Animation toggle
                    IconButton(
                      onPressed: _toggleAnimation,
                      icon: Icon(
                        _autoAnimate ? Icons.pause : Icons.play_arrow,
                        color: AppTheme.accentCyan,
                      ),
                    ),
                  ],
                ),
              ),

              // Unit Circle Visualization
              Expanded(
                flex: 3,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final size = math.min(
                        constraints.maxWidth,
                        constraints.maxHeight,
                      );
                      return GestureDetector(
                        onPanUpdate: (details) {
                          if (_autoAnimate) {
                            return;
                          }
                          final center = Offset(size / 2, size / 2);
                          final position = details.localPosition;
                          final dx = position.dx - center.dx;
                          final dy = center.dy - position.dy; // Flip Y
                          setState(() {
                            _angle = math.atan2(dy, dx);
                            if (_angle < 0) {
                              _angle += 2 * math.pi;
                            }
                          });
                        },
                        child: CustomPaint(
                          size: Size(size, size),
                          painter: _UnitCirclePainter(
                            angle: _angle,
                            showWave: _showWave,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Values display
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
                decoration: AppTheme.glassCard(
                  borderColor: AppTheme.accentCyan,
                ),
                child: Column(
                  children: [
                    // Angle
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'θ = ',
                          style: AppTheme.mathFont.copyWith(
                            color: AppTheme.accentYellow,
                            fontSize: 20,
                          ),
                        ),
                        Text(
                          '${degrees.toStringAsFixed(1)}°',
                          style: AppTheme.mathFont.copyWith(
                            color: AppTheme.textPrimary,
                            fontSize: 24,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Text(
                          '≈ ${(_angle / math.pi).toStringAsFixed(2)}π',
                          style: AppTheme.mathFont.copyWith(
                            color: AppTheme.textSecondary,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Trig values
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _TrigValue(
                          name: 'sin',
                          value: sinValue,
                          color: AppTheme.accentPink,
                        ),
                        _TrigValue(
                          name: 'cos',
                          value: cosValue,
                          color: AppTheme.accentGreen,
                        ),
                        _TrigValue(
                          name: 'tan',
                          value: tanValue.isFinite ? tanValue : double.infinity,
                          color: AppTheme.accentOrange,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Wave toggle
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Show Wave', style: AppTheme.bodyMedium),
                    Switch(
                      value: _showWave,
                      onChanged: (v) => setState(() => _showWave = v),
                      activeThumbColor: AppTheme.accentOrange,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TrigValue extends StatelessWidget {
  final String name;
  final double value;
  final Color color;

  const _TrigValue({
    required this.name,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          name,
          style: AppTheme.mathFont.copyWith(color: color, fontSize: 16),
        ),
        const SizedBox(height: 4),
        Text(
          value.isFinite ? value.toStringAsFixed(3) : '∞',
          style: AppTheme.mathFont.copyWith(
            color: AppTheme.textPrimary,
            fontSize: 20,
          ),
        ),
      ],
    );
  }
}

class _UnitCirclePainter extends CustomPainter {
  final double angle;
  final bool showWave;

  _UnitCirclePainter({required this.angle, required this.showWave});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.35;

    final circlePaint = Paint()
      ..color = AppTheme.accentCyan.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final axisPaint = Paint()
      ..color = AppTheme.textSecondary.withValues(alpha: 0.3)
      ..strokeWidth = 1;

    // Draw axes
    canvas.drawLine(
      Offset(0, center.dy),
      Offset(size.width, center.dy),
      axisPaint,
    );
    canvas.drawLine(
      Offset(center.dx, 0),
      Offset(center.dx, size.height),
      axisPaint,
    );

    // Draw unit circle
    canvas.drawCircle(center, radius, circlePaint);

    // Calculate point on circle
    final x = math.cos(angle);
    final y = math.sin(angle);
    final pointOnCircle = Offset(
      center.dx + x * radius,
      center.dy - y * radius, // Flip Y for screen coordinates
    );

    // Draw radius line
    final radiusPaint = Paint()
      ..color = AppTheme.accentYellow
      ..strokeWidth = 2;
    canvas.drawLine(center, pointOnCircle, radiusPaint);

    // Draw sin line (vertical)
    final sinPaint = Paint()
      ..color = AppTheme.accentPink
      ..strokeWidth = 3;
    canvas.drawLine(
      Offset(pointOnCircle.dx, center.dy),
      pointOnCircle,
      sinPaint,
    );

    // Draw cos line (horizontal)
    final cosPaint = Paint()
      ..color = AppTheme.accentGreen
      ..strokeWidth = 3;
    canvas.drawLine(center, Offset(pointOnCircle.dx, center.dy), cosPaint);

    // Draw point
    final pointPaint = Paint()
      ..color = AppTheme.textPrimary
      ..style = PaintingStyle.fill;
    canvas.drawCircle(pointOnCircle, 8, pointPaint);

    // Draw angle arc
    final arcPaint = Paint()
      ..color = AppTheme.accentYellow.withValues(alpha: 0.5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: 30),
      0,
      -angle, // Negative because screen Y is flipped
      false,
      arcPaint,
    );

    // Draw wave if enabled
    if (showWave) {
      final wavePaint = Paint()
        ..color = AppTheme.accentPink.withValues(alpha: 0.7)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      final wavePath = Path();
      final waveStartX = center.dx + radius + 20;
      final waveY = center.dy;

      wavePath.moveTo(waveStartX, waveY - math.sin(0) * radius * 0.5);
      for (double t = 0; t <= 2 * math.pi; t += 0.1) {
        final wx = waveStartX + t * 30;
        final wy = waveY - math.sin(t + angle) * radius * 0.5;
        wavePath.lineTo(wx, wy);
      }
      canvas.drawPath(wavePath, wavePaint);

      // Current position on wave
      final currentWaveX = waveStartX;
      final currentWaveY = waveY - math.sin(angle) * radius * 0.5;

      // Dashed line connecting circle to wave
      final dashPaint = Paint()
        ..color = AppTheme.accentPink.withValues(alpha: 0.4)
        ..strokeWidth = 1;
      canvas.drawLine(
        pointOnCircle,
        Offset(currentWaveX, currentWaveY),
        dashPaint,
      );
    }

    // Labels
    _drawLabel(
      canvas,
      'sin θ',
      Offset(pointOnCircle.dx + 5, (pointOnCircle.dy + center.dy) / 2),
      AppTheme.accentPink,
    );
    _drawLabel(
      canvas,
      'cos θ',
      Offset((center.dx + pointOnCircle.dx) / 2, center.dy + 15),
      AppTheme.accentGreen,
    );
  }

  void _drawLabel(Canvas canvas, String text, Offset position, Color color) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, position);
  }

  @override
  bool shouldRepaint(covariant _UnitCirclePainter oldDelegate) {
    return oldDelegate.angle != angle || oldDelegate.showWave != showWave;
  }
}
