import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/animated_background.dart';
import '../../widgets/parameter_slider.dart';

/// Interactive derivative visualizer showing tangent lines
/// Now supports Chain Rule transformations: A * f(k * x)
class DerivativeVisualizerScreen extends StatefulWidget {
  const DerivativeVisualizerScreen({super.key});

  @override
  State<DerivativeVisualizerScreen> createState() =>
      _DerivativeVisualizerScreenState();
}

class _DerivativeVisualizerScreenState
    extends State<DerivativeVisualizerScreen> {
  double _x = 1.0;
  String _selectedFunction = 'x²';
  bool _showTangent = true;
  bool _showSecant = false;
  double _h = 0.5; // For secant line

  // Transformation parameters
  double _amplitude = 1.0; // A
  double _frequency = 1.0; // k

  final Map<String, _DerivativeFunc> _functions = {
    'x²': _DerivativeFunc(
      f: (x) => x * x,
      df: (x) => 2 * x,
      fName: 'x²',
      dfName: '2x',
    ),
    'x³': _DerivativeFunc(
      f: (x) => x * x * x,
      df: (x) => 3 * x * x,
      fName: 'x³',
      dfName: '3x²',
    ),
    'sin(x)': _DerivativeFunc(
      f: (x) => math.sin(x),
      df: (x) => math.cos(x),
      fName: 'sin(x)',
      dfName: 'cos(x)',
    ),
    'eˣ': _DerivativeFunc(
      f: (x) => math.exp(x),
      df: (x) => math.exp(x),
      fName: 'eˣ',
      dfName: 'eˣ',
    ),
    'ln(x)': _DerivativeFunc(
      f: (x) => x > 0 ? math.log(x) : 0,
      df: (x) => x > 0 ? 1 / x : 0,
      fName: 'ln(x)',
      dfName: '1/x',
    ),
  };

  // Transformed evaluation
  double _evalF(double x) {
    final func = _functions[_selectedFunction]!;
    return _amplitude * func.f(_frequency * x);
  }

  double _evalDf(double x) {
    final func = _functions[_selectedFunction]!;
    // Chain rule: d/dx [A * f(k*x)] = A * k * f'(k*x)
    return _amplitude * _frequency * func.df(_frequency * x);
  }

  @override
  Widget build(BuildContext context) {
    final y = _evalF(_x);
    final slope = _evalDf(_x);
    final secantSlope = _h != 0 ? (_evalF(_x + _h) - _evalF(_x)) / _h : slope;

    return Scaffold(
      body: AnimatedBackground(
        category: 'integration',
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
                          Text(
                            'Derivative Visualizer',
                            style: AppTheme.headingMedium,
                          ),
                          Text(
                            _frequency == 1.0 && _amplitude == 1.0
                                ? "f'(x) = slope"
                                : "f(x) = A·${_selectedFunction.replaceAll('(x)', '')}(k·x)",
                            style: AppTheme.bodyMedium.copyWith(
                              fontSize: 12,
                              color: AppTheme.accentOrange,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Function selector
              SizedBox(
                height: 50,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: _functions.entries.map((e) {
                    final isSelected = e.key == _selectedFunction;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedFunction = e.key),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.accentPurple.withValues(alpha: 0.2)
                              : AppTheme.cardDark.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.accentPurple
                                : AppTheme.textSecondary.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            e.key,
                            style: AppTheme.mathFont.copyWith(
                              color: isSelected
                                  ? AppTheme.accentPurple
                                  : AppTheme.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 16),

              // Visualization
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: AppTheme.glassCard(
                    borderColor: AppTheme.accentPurple,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: CustomPaint(
                      painter: _DerivativePainter(
                        f: _evalF,
                        x: _x,
                        showTangent: _showTangent,
                        showSecant: _showSecant,
                        h: _h,
                      ),
                      size: Size.infinite,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Results
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: AppTheme.glassCard(
                  borderColor: AppTheme.accentPurple,
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _ValueCard(
                          label: 'x',
                          value: _x.toStringAsFixed(2),
                          color: AppTheme.accentCyan,
                        ),
                        _ValueCard(
                          label: 'f(x)',
                          value: y.toStringAsFixed(2),
                          color: AppTheme.accentPink,
                        ),
                        _ValueCard(
                          label: "f'(x)",
                          value: slope.toStringAsFixed(2),
                          color: AppTheme.accentGreen,
                        ),
                      ],
                    ),
                    if (_showSecant) ...[
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('Secant slope: ', style: AppTheme.bodyMedium),
                          Text(
                            secantSlope.toStringAsFixed(3),
                            style: AppTheme.mathFont.copyWith(
                              color: AppTheme.accentOrange,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '(h = ${_h.toStringAsFixed(2)})',
                            style: AppTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Controls
              SizedBox(
                height: 220, // Fixed height for scrollable controls
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      ParameterSlider(
                        label: 'x position',
                        value: _x,
                        min: _selectedFunction == 'ln(x)' ? 0.1 : -3.0,
                        max: 3.0,
                        accentColor: AppTheme.accentCyan,
                        onChanged: (v) => setState(() => _x = v),
                      ),
                      const SizedBox(height: 8),
                      // New Customization Sliders
                      ParameterSlider(
                        label: 'Amplitude (A)',
                        value: _amplitude,
                        min: 0.1,
                        max: 3.0,
                        accentColor: AppTheme.accentPink,
                        onChanged: (v) => setState(() => _amplitude = v),
                      ),
                      const SizedBox(height: 8),
                      ParameterSlider(
                        label: 'Frequency (k)',
                        value: _frequency,
                        min: 0.1,
                        max: 3.0,
                        accentColor: AppTheme.accentPurple,
                        onChanged: (v) => setState(() => _frequency = v),
                      ),
                      const SizedBox(height: 8),

                      Row(
                        children: [
                          Expanded(
                            child: _ToggleButton(
                              label: 'Tangent',
                              isActive: _showTangent,
                              color: AppTheme.accentGreen,
                              onTap: () =>
                                  setState(() => _showTangent = !_showTangent),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _ToggleButton(
                              label: 'Secant (h)',
                              isActive: _showSecant,
                              color: AppTheme.accentOrange,
                              onTap: () =>
                                  setState(() => _showSecant = !_showSecant),
                            ),
                          ),
                        ],
                      ),
                      if (_showSecant) ...[
                        const SizedBox(height: 8),
                        ParameterSlider(
                          label: 'h (secant width)',
                          value: _h,
                          min: 0.01,
                          max: 2.0,
                          accentColor: AppTheme.accentOrange,
                          onChanged: (v) => setState(() => _h = v),
                        ),
                      ],
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DerivativeFunc {
  final double Function(double) f;
  final double Function(double) df;
  final String fName;
  final String dfName;

  const _DerivativeFunc({
    required this.f,
    required this.df,
    required this.fName,
    required this.dfName,
  });
}

class _ValueCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ValueCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: AppTheme.mathFont.copyWith(color: color, fontSize: 14),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTheme.mathFont.copyWith(
            color: AppTheme.textPrimary,
            fontSize: 20,
          ),
        ),
      ],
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
            color: isActive
                ? color
                : AppTheme.textSecondary.withValues(alpha: 0.3),
          ),
        ),
        child: Center(
          child: Text(
            label,
            style: AppTheme.bodyMedium.copyWith(
              color: isActive ? color : AppTheme.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

class _DerivativePainter extends CustomPainter {
  final double Function(double) f;
  final double x;
  final bool showTangent;
  final bool showSecant;
  final double h;

  _DerivativePainter({
    required this.f,
    required this.x,
    required this.showTangent,
    required this.showSecant,
    required this.h,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = size.width / 10;

    // Grid
    final gridPaint = Paint()
      ..color = AppTheme.textSecondary.withValues(alpha: 0.15)
      ..strokeWidth = 1;

    for (double i = -5; i <= 5; i++) {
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

    // Axes
    final axisPaint = Paint()
      ..color = AppTheme.textSecondary.withValues(alpha: 0.4)
      ..strokeWidth = 2;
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

    // Function curve
    final curvePaint = Paint()
      ..color = AppTheme.accentPink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final path = Path();
    bool first = true;
    for (double px = -5; px <= 5; px += 0.05) {
      final py = f(px);
      if (py.isFinite && py.abs() < 10) {
        final sx = center.dx + px * scale;
        final sy = center.dy - py * scale;
        if (first) {
          path.moveTo(sx, sy);
          first = false;
        } else {
          path.lineTo(sx, sy);
        }
      }
    }
    canvas.drawPath(path, curvePaint);

    // Point on curve
    final y = f(x);
    final pointX = center.dx + x * scale;
    final pointY = center.dy - y * scale;

    // Secant line
    if (showSecant && h > 0) {
      final y2 = f(x + h);
      final x2Screen = center.dx + (x + h) * scale;
      final y2Screen = center.dy - y2 * scale;

      final secantPaint = Paint()
        ..color = AppTheme.accentOrange
        ..strokeWidth = 2;

      // Extend secant line
      final slope = (y2 - y) / h;
      final x1Ext = -6;
      final x2Ext = 6;
      final leftY = y + slope * (x1Ext - x);
      final rightY = y + slope * (x2Ext - x);

      canvas.drawLine(
        Offset(center.dx + x1Ext * scale, center.dy - leftY * scale),
        Offset(center.dx + x2Ext * scale, center.dy - rightY * scale),
        secantPaint,
      );

      // Second point
      final secondPointPaint = Paint()
        ..color = AppTheme.accentOrange
        ..style = PaintingStyle.fill;
      canvas.drawCircle(Offset(x2Screen, y2Screen), 6, secondPointPaint);
    }

    // Tangent line
    if (showTangent && y.isFinite) {
      final tangentPaint = Paint()
        ..color = AppTheme.accentGreen
        ..strokeWidth = 2;

      // Calculate slope numerically (using wrapper f)
      final dx = 0.001;
      final slope = (f(x + dx) - f(x - dx)) / (2 * dx);

      final x1 = x - 4;
      final x2 = x + 4;
      final y1 = y + slope * (x1 - x);
      final y2 = y + slope * (x2 - x);

      canvas.drawLine(
        Offset(center.dx + x1 * scale, center.dy - y1 * scale),
        Offset(center.dx + x2 * scale, center.dy - y2 * scale),
        tangentPaint,
      );
    }

    // Main point
    final pointPaint = Paint()
      ..color = AppTheme.textPrimary
      ..style = PaintingStyle.fill;
    canvas.drawCircle(Offset(pointX, pointY), 8, pointPaint);
  }

  @override
  bool shouldRepaint(covariant _DerivativePainter oldDelegate) {
    return oldDelegate.x != x ||
        oldDelegate.showTangent != showTangent ||
        oldDelegate.showSecant != showSecant ||
        oldDelegate.h != h ||
        oldDelegate.f != f; // f might change closure
  }
}
