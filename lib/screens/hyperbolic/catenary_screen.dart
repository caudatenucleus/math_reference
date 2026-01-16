import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/animated_background.dart';
import '../../widgets/parameter_slider.dart';

/// Interactive catenary (hanging chain) visualization
class CatenaryScreen extends StatefulWidget {
  const CatenaryScreen({super.key});

  @override
  State<CatenaryScreen> createState() => _CatenaryScreenState();
}

class _CatenaryScreenState extends State<CatenaryScreen> {
  double _a = 1.0; // Catenary parameter
  bool _showParabola = false;
  bool _showGatewayArch = false;

  // Catenary: y = a * cosh(x/a)
  double _catenary(double x) => _a * _cosh(x / _a);

  // Inverted catenary (like Gateway Arch)
  double _invertedCatenary(double x) => -_a * _cosh(x / _a);

  // Parabola for comparison
  double _parabola(double x) => x * x / (2 * _a) + _a;

  // Hyperbolic cosine
  double _cosh(double x) => (math.exp(x) + math.exp(-x)) / 2;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBackground(
        category: 'hyperbolic',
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Catenary Curve', style: AppTheme.headingMedium),
                          Text(
                            'y = a · cosh(x/a)',
                            style: AppTheme.mathFont.copyWith(
                              color: AppTheme.accentOrange,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Visualization
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    decoration: AppTheme.glassCard(
                      borderColor: AppTheme.accentOrange,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: Stack(
                        children: [
                          CustomPaint(
                            painter: _CatenaryPainter(
                              catenary: _catenary,
                              parabola: _showParabola ? _parabola : null,
                              invertedCatenary: _showGatewayArch
                                  ? _invertedCatenary
                                  : null,
                              a: _a,
                            ),
                            size: Size.infinite,
                          ),
                          // Real-world hint
                          if (!_showGatewayArch)
                            Positioned(
                              top: 10,
                              left: 0,
                              right: 0,
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.cardDark.withValues(alpha: 0.7),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Text(
                                    '⛓️ Power lines hang in this shape!',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppTheme.textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Info cards
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: AppTheme.glassCard(
                  borderColor: AppTheme.accentOrange,
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.lightbulb,
                          color: AppTheme.accentYellow,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'A hanging chain forms a catenary, not a parabola!',
                            style: AppTheme.bodyMedium.copyWith(
                              color: AppTheme.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'The catenary minimizes gravitational potential energy. The Gateway Arch in St. Louis is an inverted catenary.',
                      style: AppTheme.bodyMedium.copyWith(fontSize: 12),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Controls
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    ParameterSlider(
                      label: 'Parameter a',
                      value: _a,
                      min: 0.5,
                      max: 3.0,
                      accentColor: AppTheme.accentOrange,
                      onChanged: (v) => setState(() => _a = v),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _ToggleButton(
                            label: 'Compare Parabola',
                            isActive: _showParabola,
                            color: AppTheme.accentPurple,
                            onTap: () =>
                                setState(() => _showParabola = !_showParabola),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _ToggleButton(
                            label: 'Gateway Arch',
                            isActive: _showGatewayArch,
                            color: AppTheme.accentCyan,
                            onTap: () => setState(
                              () => _showGatewayArch = !_showGatewayArch,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToggleButton extends StatelessWidget {
  final String label;
  final bool isActive;
  final Color color;
  final VoidCallback onTap;

  const _ToggleButton({
    required this.label,
    required this.isActive,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isActive
              ? color.withValues(alpha: 0.2)
              : AppTheme.cardDark.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive ? color : AppTheme.textSecondary.withValues(alpha: 0.3),
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: AppTheme.bodyMedium.copyWith(
              color: isActive ? color : AppTheme.textSecondary,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}

class _CatenaryPainter extends CustomPainter {
  final double Function(double) catenary;
  final double Function(double)? parabola;
  final double Function(double)? invertedCatenary;
  final double a;

  _CatenaryPainter({
    required this.catenary,
    this.parabola,
    this.invertedCatenary,
    required this.a,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = size.width / 8;

    // Draw grid
    final gridPaint = Paint()
      ..color = AppTheme.textSecondary.withValues(alpha: 0.1)
      ..strokeWidth = 1;

    for (double i = -4; i <= 4; i++) {
      final x = center.dx + i * scale;
      final y = center.dy - i * scale;
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Draw axes
    final axisPaint = Paint()
      ..color = AppTheme.textSecondary.withValues(alpha: 0.3)
      ..strokeWidth = 1;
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

    // Draw catenary or inverted catenary
    final catenaryPaint = Paint()
      ..color = AppTheme.accentOrange
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final path = Path();
    bool first = true;

    if (invertedCatenary != null) {
      // Draw inverted catenary (Gateway Arch)
      final baseY = center.dy + 2 * scale; // Base of arch
      for (double x = -2; x <= 2; x += 0.05) {
        final screenX = center.dx + x * scale;
        final y = invertedCatenary!(x);
        final screenY = baseY + y * scale;
        if (first) {
          path.moveTo(screenX, screenY);
          first = false;
        } else {
          path.lineTo(screenX, screenY);
        }
      }

      // Draw arch supports
      final supportPaint = Paint()
        ..color = AppTheme.textSecondary.withValues(alpha: 0.5)
        ..strokeWidth = 4;
      canvas.drawLine(
        Offset(center.dx - 2 * scale, baseY - a * scale),
        Offset(center.dx - 2 * scale, size.height),
        supportPaint,
      );
      canvas.drawLine(
        Offset(center.dx + 2 * scale, baseY - a * scale),
        Offset(center.dx + 2 * scale, size.height),
        supportPaint,
      );
    } else {
      // Draw regular hanging catenary
      for (double x = -3; x <= 3; x += 0.05) {
        final screenX = center.dx + x * scale;
        final y = catenary(x);
        final screenY = center.dy - y * scale + 2 * scale; // Shift down
        if (first) {
          path.moveTo(screenX, screenY);
          first = false;
        } else {
          path.lineTo(screenX, screenY);
        }
      }

      // Draw chain supports
      final supportPaint = Paint()
        ..color = AppTheme.textSecondary.withValues(alpha: 0.5)
        ..strokeWidth = 3;
      final leftY = center.dy - catenary(-3) * scale + 2 * scale;
      final rightY = center.dy - catenary(3) * scale + 2 * scale;
      canvas.drawLine(
        Offset(center.dx - 3 * scale, 0),
        Offset(center.dx - 3 * scale, leftY),
        supportPaint,
      );
      canvas.drawLine(
        Offset(center.dx + 3 * scale, 0),
        Offset(center.dx + 3 * scale, rightY),
        supportPaint,
      );
    }

    canvas.drawPath(path, catenaryPaint);

    // Draw parabola comparison if enabled
    if (parabola != null && invertedCatenary == null) {
      final parabolaPaint = Paint()
        ..color = AppTheme.accentPurple
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      final parabolaPath = Path();
      bool firstP = true;
      for (double x = -3; x <= 3; x += 0.05) {
        final screenX = center.dx + x * scale;
        final y = parabola!(x);
        final screenY = center.dy - y * scale + 2 * scale;
        if (firstP) {
          parabolaPath.moveTo(screenX, screenY);
          firstP = false;
        } else {
          parabolaPath.lineTo(screenX, screenY);
        }
      }
      canvas.drawPath(parabolaPath, parabolaPaint);

      // Legend
      _drawLegend(canvas, size);
    }
  }

  void _drawLegend(Canvas canvas, Size size) {
    final catenaryPaint = Paint()
      ..color = AppTheme.accentOrange
      ..strokeWidth = 3;
    final parabolaPaint = Paint()
      ..color = AppTheme.accentPurple
      ..strokeWidth = 2;

    canvas.drawLine(const Offset(15, 30), const Offset(35, 30), catenaryPaint);
    canvas.drawLine(const Offset(15, 50), const Offset(35, 50), parabolaPaint);

    final tp1 = TextPainter(
      text: const TextSpan(
        text: 'Catenary',
        style: TextStyle(color: AppTheme.accentOrange, fontSize: 10),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp1.paint(canvas, const Offset(40, 24));

    final tp2 = TextPainter(
      text: const TextSpan(
        text: 'Parabola',
        style: TextStyle(color: AppTheme.accentPurple, fontSize: 10),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp2.paint(canvas, const Offset(40, 44));
  }

  @override
  bool shouldRepaint(covariant _CatenaryPainter oldDelegate) {
    return oldDelegate.a != a ||
        oldDelegate.parabola != parabola ||
        oldDelegate.invertedCatenary != invertedCatenary;
  }
}
