import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/animated_background.dart';
import '../../widgets/parameter_slider.dart';

/// Interactive Limits Visualizer - epsilon-delta definition and limit laws
class LimitsVisualizerScreen extends StatefulWidget {
  const LimitsVisualizerScreen({super.key});

  @override
  State<LimitsVisualizerScreen> createState() => _LimitsVisualizerScreenState();
}

class _LimitsVisualizerScreenState extends State<LimitsVisualizerScreen> {
  double _a = 2.0; // Point approaching
  double _epsilon = 0.5; // Error bound on y
  double _delta = 0.3; // Error bound on x
  int _functionIndex = 0;

  final List<_LimitFunction> _functions = [
    _LimitFunction(
      name: 'f(x) = x²',
      latex: r'\lim_{x \to 2} x^2 = 4',
      f: (x) => x * x,
      limit: (a) => a * a,
    ),
    _LimitFunction(
      name: 'f(x) = sin(x)/x',
      latex: r'\lim_{x \to 0} \frac{\sin x}{x} = 1',
      f: (x) => x == 0 ? 1 : math.sin(x) / x,
      limit: (a) => a == 0 ? 1 : math.sin(a) / a,
      specialPoint: 0,
    ),
    _LimitFunction(
      name: 'f(x) = (x²-1)/(x-1)',
      latex: r'\lim_{x \to 1} \frac{x^2-1}{x-1} = 2',
      f: (x) => x == 1 ? 2 : (x * x - 1) / (x - 1),
      limit: (a) => a + 1,
      specialPoint: 1,
    ),
    _LimitFunction(
      name: 'f(x) = (1-cos(x))/x',
      latex: r'\lim_{x \to 0} \frac{1-\cos x}{x} = 0',
      f: (x) => x == 0 ? 0 : (1 - math.cos(x)) / x,
      limit: (a) => a == 0 ? 0 : (1 - math.cos(a)) / a,
      specialPoint: 0,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _updateForFunction();
  }

  void _updateForFunction() {
    final func = _functions[_functionIndex];
    _a = func.specialPoint ?? 2.0;
  }

  @override
  Widget build(BuildContext context) {
    final func = _functions[_functionIndex];
    final limitValue = func.limit(_a);

    return Scaffold(
      body: AnimatedBackground(
        category: 'integration',
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.cardDark.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.arrow_back,
                          color: AppTheme.textPrimary,
                          size: 20,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Limits Visualizer',
                            style: AppTheme.headingSmall,
                          ),
                          Text(
                            'ε-δ definition interactive',
                            style: AppTheme.bodyMedium.copyWith(fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Function selector
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _functions.length,
                    itemBuilder: (context, index) {
                      final isSelected = index == _functionIndex;
                      return GestureDetector(
                        onTap: () => setState(() {
                          _functionIndex = index;
                          _updateForFunction();
                        }),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppTheme.accentCyan.withValues(alpha: 0.2)
                                : AppTheme.cardDark.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? AppTheme.accentCyan
                                  : AppTheme.textSecondary.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Text(
                            _functions[index].name,
                            style: TextStyle(
                              color: isSelected
                                  ? AppTheme.accentCyan
                                  : AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 16),

                // Graph
                Container(
                  height: 250,
                  decoration: AppTheme.glassCard(
                    borderColor: AppTheme.accentCyan,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: CustomPaint(
                      painter: _LimitPainter(
                        f: func.f,
                        a: _a,
                        epsilon: _epsilon,
                        delta: _delta,
                        limitValue: limitValue,
                      ),
                      size: Size.infinite,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Explanation
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: AppTheme.glassCard(
                    borderColor: AppTheme.accentYellow,
                  ),
                  child: Column(
                    children: [
                      Text(
                        'The ε-δ Definition',
                        style: AppTheme.headingSmall.copyWith(
                          fontSize: 14,
                          color: AppTheme.accentYellow,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'For every ε > 0, there exists δ > 0 such that:\nif 0 < |x - a| < δ, then |f(x) - L| < ε',
                        style: AppTheme.bodyMedium.copyWith(fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.accentGreen.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'L = ${limitValue.toStringAsFixed(3)}  |  a = ${_a.toStringAsFixed(1)}',
                          style: AppTheme.mathFont.copyWith(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Sliders
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: AppTheme.glassCard(
                    borderColor: AppTheme.accentPink,
                  ),
                  child: Column(
                    children: [
                      ParameterSlider(
                        label: 'ε (epsilon) - vertical error bound',
                        value: _epsilon,
                        min: 0.1,
                        max: 1.5,
                        accentColor: AppTheme.accentPink,
                        onChanged: (v) => setState(() => _epsilon = v),
                      ),
                      const SizedBox(height: 8),
                      ParameterSlider(
                        label: 'δ (delta) - horizontal error bound',
                        value: _delta,
                        min: 0.1,
                        max: 1.0,
                        accentColor: AppTheme.accentCyan,
                        onChanged: (v) => setState(() => _delta = v),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Real-time explanation
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.accentYellow.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.lightbulb,
                        color: AppTheme.accentYellow,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _getExplanation(),
                          style: AppTheme.bodyMedium.copyWith(fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _getExplanation() {
    if (_delta < _epsilon * 0.5) {
      return 'Good! With this δ, all points within δ of a stay within ε of the limit L.';
    } else if (_delta > _epsilon) {
      return 'δ is too large! Some points escape the ε-band. Decrease δ.';
    }
    return 'Adjust δ so the function stays within the pink ε-band when x is within the blue δ-band.';
  }
}

class _LimitFunction {
  final String name;
  final String latex;
  final double Function(double) f;
  final double Function(double) limit;
  final double? specialPoint;

  const _LimitFunction({
    required this.name,
    required this.latex,
    required this.f,
    required this.limit,
    this.specialPoint,
  });
}

class _LimitPainter extends CustomPainter {
  final double Function(double) f;
  final double a, epsilon, delta, limitValue;

  _LimitPainter({
    required this.f,
    required this.a,
    required this.epsilon,
    required this.delta,
    required this.limitValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final scaleX = size.width / 6;
    final scaleY = size.height / 6;

    // Epsilon band (horizontal)
    final epsilonRect = Rect.fromLTRB(
      0,
      centerY - (limitValue + epsilon) * scaleY / 2 + limitValue * scaleY / 2,
      size.width,
      centerY - (limitValue - epsilon) * scaleY / 2 + limitValue * scaleY / 2,
    );
    canvas.drawRect(
      epsilonRect,
      Paint()..color = AppTheme.accentPink.withValues(alpha: 0.2),
    );

    // Delta band (vertical)
    final deltaRect = Rect.fromLTRB(
      centerX + (a - delta) * scaleX,
      0,
      centerX + (a + delta) * scaleX,
      size.height,
    );
    canvas.drawRect(
      deltaRect,
      Paint()..color = AppTheme.accentCyan.withValues(alpha: 0.2),
    );

    // Axes
    canvas.drawLine(
      Offset(0, centerY),
      Offset(size.width, centerY),
      Paint()..color = AppTheme.textSecondary.withValues(alpha: 0.3),
    );
    canvas.drawLine(
      Offset(centerX, 0),
      Offset(centerX, size.height),
      Paint()..color = AppTheme.textSecondary.withValues(alpha: 0.3),
    );

    // Function curve
    final path = Path();
    bool started = false;
    for (double x = -3; x <= 3; x += 0.05) {
      try {
        final y = f(x);
        if (y.isFinite && y.abs() < 10) {
          final px = centerX + x * scaleX;
          final py = centerY - y * scaleY / 2;
          if (!started) {
            path.moveTo(px, py);
            started = true;
          } else {
            path.lineTo(px, py);
          }
        }
      } catch (_) {}
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppTheme.accentGreen
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );

    // Point at a
    final aX = centerX + a * scaleX;
    final aY = centerY - limitValue * scaleY / 2;
    canvas.drawCircle(Offset(aX, aY), 8, Paint()..color = AppTheme.textPrimary);

    // Limit line
    canvas.drawLine(
      Offset(0, aY),
      Offset(size.width, aY),
      Paint()
        ..color = AppTheme.accentYellow
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _LimitPainter old) =>
      old.a != a || old.epsilon != epsilon || old.delta != delta;
}
