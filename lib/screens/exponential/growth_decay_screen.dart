import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/animated_background.dart';
import '../../widgets/parameter_slider.dart';

/// Exponential growth/decay visualization with real-world scenarios
class GrowthDecayScreen extends StatefulWidget {
  const GrowthDecayScreen({super.key});

  @override
  State<GrowthDecayScreen> createState() => _GrowthDecayScreenState();
}

class _GrowthDecayScreenState extends State<GrowthDecayScreen>
    with SingleTickerProviderStateMixin {
  String _scenario = 'population';
  double _rate = 0.1;
  double _initial = 100;
  final double _time = 0.0;

  late AnimationController _animController;
  double _animatedTime = 0;

  final Map<String, _ScenarioData> _scenarios = {
    'population': _ScenarioData(
      name: 'Population Growth',
      icon: '🦠',
      unit: 'bacteria',
      description: 'Watch bacteria multiply exponentially!',
      isGrowth: true,
      defaultRate: 0.3,
    ),
    'decay': _ScenarioData(
      name: 'Radioactive Decay',
      icon: '☢️',
      unit: 'atoms',
      description: 'Half-life of radioactive material',
      isGrowth: false,
      defaultRate: 0.1,
    ),
    'money': _ScenarioData(
      name: 'Compound Interest',
      icon: '💰',
      unit: 'dollars',
      description: 'Money growing with compound interest',
      isGrowth: true,
      defaultRate: 0.08,
    ),
    'cooling': _ScenarioData(
      name: "Newton's Cooling",
      icon: '🌡️',
      unit: '°C',
      description: 'Hot coffee cooling down',
      isGrowth: false,
      defaultRate: 0.05,
    ),
  };

  @override
  void initState() {
    super.initState();
    _animController =
        AnimationController(vsync: this, duration: const Duration(seconds: 3))
          ..addListener(() {
            setState(() {
              _animatedTime = _animController.value * _time;
            });
          });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _playAnimation() {
    _animController.forward(from: 0);
  }

  double _calculate(double t) {
    final scenario = _scenarios[_scenario]!;
    if (scenario.isGrowth) {
      return _initial * math.exp(_rate * t);
    } else {
      return _initial * math.exp(-_rate * t);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scenario = _scenarios[_scenario]!;
    final currentValue = _calculate(_animatedTime);

    return Scaffold(
      body: AnimatedBackground(
        category: 'exponential',
        child: SafeArea(
          child: SingleChildScrollView(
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
                        child: Text(
                          'Growth & Decay',
                          style: AppTheme.headingMedium,
                        ),
                      ),
                      IconButton(
                        onPressed: _playAnimation,
                        icon: const Icon(
                          Icons.play_arrow,
                          color: AppTheme.accentGreen,
                        ),
                      ),
                    ],
                  ),
                ),

                // Scenario selector
                SizedBox(
                  height: 80,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: _scenarios.entries.map((entry) {
                      final isSelected = entry.key == _scenario;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _scenario = entry.key;
                            _rate = entry.value.defaultRate;
                            _animController.reset();
                            _animatedTime = 0;
                          });
                        },
                        child: Container(
                          width: 100,
                          margin: const EdgeInsets.only(right: 12),
                          decoration: BoxDecoration(
                            gradient: isSelected
                                ? LinearGradient(
                                    colors: [
                                      AppTheme.accentGreen.withValues(
                                        alpha: 0.3,
                                      ),
                                      AppTheme.accentGreen.withValues(
                                        alpha: 0.1,
                                      ),
                                    ],
                                  )
                                : null,
                            color: isSelected
                                ? null
                                : AppTheme.cardDark.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected
                                  ? AppTheme.accentGreen
                                  : AppTheme.textSecondary.withValues(
                                      alpha: 0.3,
                                    ),
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                entry.value.icon,
                                style: const TextStyle(fontSize: 24),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                entry.value.name.split(' ')[0],
                                style: AppTheme.bodyMedium.copyWith(
                                  fontSize: 11,
                                  color: isSelected
                                      ? AppTheme.accentGreen
                                      : AppTheme.textSecondary,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),

                const SizedBox(height: 16),

                // Current value display
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(20),
                  decoration: AppTheme.glassCard(
                    borderColor: AppTheme.accentGreen,
                  ),
                  child: Column(
                    children: [
                      Text(scenario.icon, style: const TextStyle(fontSize: 40)),
                      const SizedBox(height: 8),
                      Text(
                        '${currentValue.toStringAsFixed(0)} ${scenario.unit}',
                        style: AppTheme.headingLarge.copyWith(
                          color: AppTheme.accentGreen,
                        ),
                      ),
                      Text(
                        't = ${_animatedTime.toStringAsFixed(1)}',
                        style: AppTheme.mathFont.copyWith(
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Graph
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    height: 300, // Fixed height for graph in scrollable view
                    decoration: AppTheme.glassCard(
                      borderColor: AppTheme.accentGreen,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: CustomPaint(
                        painter: _GrowthCurvePainter(
                          calculate: _calculate,
                          maxTime: _time,
                          currentTime: _animatedTime,
                          isGrowth: scenario.isGrowth,
                        ),
                        size: Size.infinite,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Controls
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      ParameterSlider(
                        label: scenario.isGrowth
                            ? 'Growth Rate (r)'
                            : 'Decay Rate (λ)',
                        value: _rate,
                        min: 0.01,
                        max: 0.5,
                        accentColor: AppTheme.accentGreen,
                        onChanged: (v) => setState(() => _rate = v),
                      ),
                      const SizedBox(height: 8),
                      ParameterSlider(
                        label: 'Initial Value',
                        value: _initial,
                        min: 10,
                        max: 1000,
                        accentColor: AppTheme.accentGreen,
                        onChanged: (v) => setState(() => _initial = v),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ScenarioData {
  final String name;
  final String icon;
  final String unit;
  final String description;
  final bool isGrowth;
  final double defaultRate;

  const _ScenarioData({
    required this.name,
    required this.icon,
    required this.unit,
    required this.description,
    required this.isGrowth,
    required this.defaultRate,
  });
}

class _GrowthCurvePainter extends CustomPainter {
  final double Function(double) calculate;
  final double maxTime;
  final double currentTime;
  final bool isGrowth;

  _GrowthCurvePainter({
    required this.calculate,
    required this.maxTime,
    required this.currentTime,
    required this.isGrowth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final padding = 30.0;
    final graphWidth = size.width - 2 * padding;
    final graphHeight = size.height - 2 * padding;

    // Find y range
    final values = List.generate(100, (i) => calculate(i * maxTime / 99));
    final maxY = values.reduce(math.max);
    final minY = values.reduce(math.min);
    final yRange = maxY - minY;

    double toScreenX(double t) => padding + (t / maxTime) * graphWidth;
    double toScreenY(double y) =>
        size.height - padding - ((y - minY) / yRange) * graphHeight;

    // Draw grid
    final gridPaint = Paint()
      ..color = AppTheme.textSecondary.withValues(alpha: 0.1)
      ..strokeWidth = 1;

    for (int i = 0; i <= 4; i++) {
      final x = padding + i * graphWidth / 4;
      canvas.drawLine(
        Offset(x, padding),
        Offset(x, size.height - padding),
        gridPaint,
      );
      final y = padding + i * graphHeight / 4;
      canvas.drawLine(
        Offset(padding, y),
        Offset(size.width - padding, y),
        gridPaint,
      );
    }

    // Draw curve
    final curvePaint = Paint()
      ..color = AppTheme.accentGreen
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final path = Path();
    bool first = true;
    for (double t = 0; t <= maxTime; t += maxTime / 100) {
      final x = toScreenX(t);
      final y = toScreenY(calculate(t));
      if (first) {
        path.moveTo(x, y);
        first = false;
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(path, curvePaint);

    // Draw filled area up to current time
    if (currentTime > 0) {
      final fillPath = Path();
      fillPath.moveTo(toScreenX(0), toScreenY(minY));
      for (double t = 0; t <= currentTime; t += maxTime / 100) {
        fillPath.lineTo(toScreenX(t), toScreenY(calculate(t)));
      }
      fillPath.lineTo(toScreenX(currentTime), toScreenY(minY));
      fillPath.close();

      final fillPaint = Paint()
        ..color = AppTheme.accentGreen.withValues(alpha: 0.2)
        ..style = PaintingStyle.fill;
      canvas.drawPath(fillPath, fillPaint);

      // Current point
      final pointPaint = Paint()
        ..color = AppTheme.textPrimary
        ..style = PaintingStyle.fill;
      canvas.drawCircle(
        Offset(toScreenX(currentTime), toScreenY(calculate(currentTime))),
        6,
        pointPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _GrowthCurvePainter oldDelegate) {
    return oldDelegate.currentTime != currentTime ||
        oldDelegate.maxTime != maxTime ||
        oldDelegate.isGrowth != isGrowth;
  }
}
