import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/animated_background.dart';
import '../../widgets/parameter_slider.dart';

/// Interactive hyperbolic vs trigonometric function comparison
class HyperbolicComparisonScreen extends StatefulWidget {
  const HyperbolicComparisonScreen({super.key});

  @override
  State<HyperbolicComparisonScreen> createState() =>
      _HyperbolicComparisonScreenState();
}

class _HyperbolicComparisonScreenState extends State<HyperbolicComparisonScreen>
    with SingleTickerProviderStateMixin {
  double _x = 1.0;
  String _selectedPair = 'sinh_sin';
  bool _animate = false;
  late AnimationController _animController;

  final Map<String, _FunctionPair> _pairs = {
    'sinh_sin': _FunctionPair(
      name: 'sinh vs sin',
      hyperbolic: (x) => (math.exp(x) - math.exp(-x)) / 2,
      trig: (x) => math.sin(x),
      hypName: 'sinh(x)',
      trigName: 'sin(x)',
      hypColor: AppTheme.accentPink,
      trigColor: AppTheme.accentCyan,
      formula: 'sinh(x) = (eˣ - e⁻ˣ)/2',
      realWorld: 'Catenary curves, hanging cables',
    ),
    'cosh_cos': _FunctionPair(
      name: 'cosh vs cos',
      hyperbolic: (x) => (math.exp(x) + math.exp(-x)) / 2,
      trig: (x) => math.cos(x),
      hypName: 'cosh(x)',
      trigName: 'cos(x)',
      hypColor: AppTheme.accentGreen,
      trigColor: AppTheme.accentPurple,
      formula: 'cosh(x) = (eˣ + e⁻ˣ)/2',
      realWorld: 'Minimum surface soap films',
    ),
    'tanh_tan': _FunctionPair(
      name: 'tanh vs tan',
      hyperbolic: (x) {
        final ex = math.exp(x);
        final emx = math.exp(-x);
        return (ex - emx) / (ex + emx);
      },
      trig: (x) => math.tan(x),
      hypName: 'tanh(x)',
      trigName: 'tan(x)',
      hypColor: AppTheme.accentOrange,
      trigColor: AppTheme.accentYellow,
      formula: 'tanh(x) = sinh(x)/cosh(x)',
      realWorld: 'Neural network activation',
    ),
  };

  @override
  void initState() {
    super.initState();
    _animController =
        AnimationController(vsync: this, duration: const Duration(seconds: 8))
          ..addListener(() {
            if (_animate) {
              setState(() {
                _x = -3 + _animController.value * 6;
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
      _animate = !_animate;
      if (_animate) {
        _animController.repeat();
      } else {
        _animController.stop();
      }
    });
  }

  List<FlSpot> _getHyperbolicSpots() {
    final pair = _pairs[_selectedPair]!;
    return List.generate(121, (i) {
      final x = -3.0 + i * 0.05;
      final y = pair.hyperbolic(x);
      return y.isFinite && y.abs() < 10 ? FlSpot(x, y) : null;
    }).whereType<FlSpot>().toList();
  }

  List<FlSpot> _getTrigSpots() {
    final pair = _pairs[_selectedPair]!;
    return List.generate(121, (i) {
      final x = -3.0 + i * 0.05;
      final y = pair.trig(x);
      return y.isFinite && y.abs() < 10 ? FlSpot(x, y) : null;
    }).whereType<FlSpot>().toList();
  }

  @override
  Widget build(BuildContext context) {
    final pair = _pairs[_selectedPair]!;
    final hypVal = pair.hyperbolic(_x);
    final trigVal = pair.trig(_x);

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
                          Text(
                            'Hyperbolic Functions',
                            style: AppTheme.headingMedium,
                          ),
                          Text(
                            'Compare with trigonometric',
                            style: AppTheme.bodyMedium.copyWith(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _toggleAnimation,
                      icon: Icon(
                        _animate ? Icons.pause : Icons.play_arrow,
                        color: pair.hypColor,
                      ),
                    ),
                  ],
                ),
              ),

              // Function pair selector
              SizedBox(
                height: 45,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: _pairs.entries.map((e) {
                    final isSelected = e.key == _selectedPair;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedPair = e.key),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? e.value.hypColor.withValues(alpha: 0.2)
                              : AppTheme.cardDark.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? e.value.hypColor
                                : AppTheme.textSecondary.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            e.value.name,
                            style: AppTheme.mathFont.copyWith(
                              color: isSelected
                                  ? e.value.hypColor
                                  : AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),

              const SizedBox(height: 12),

              // Graph
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: AppTheme.glassCard(borderColor: pair.hypColor),
                  padding: const EdgeInsets.all(12),
                  child: LineChart(
                    LineChartData(
                      minX: -3,
                      maxX: 3,
                      minY: -4,
                      maxY: 4,
                      gridData: FlGridData(
                        show: true,
                        horizontalInterval: 1,
                        verticalInterval: 1,
                        getDrawingHorizontalLine: (v) => FlLine(
                          color: AppTheme.textSecondary.withValues(alpha: 
                            v == 0 ? 0.4 : 0.1,
                          ),
                          strokeWidth: 1,
                        ),
                        getDrawingVerticalLine: (v) => FlLine(
                          color: AppTheme.textSecondary.withValues(alpha: 
                            v == 0 ? 0.4 : 0.1,
                          ),
                          strokeWidth: 1,
                        ),
                      ),
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (v, _) => Text(
                              v.toInt().toString(),
                              style: TextStyle(
                                fontSize: 10,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 25,
                            getTitlesWidget: (v, _) => Text(
                              v.toInt().toString(),
                              style: TextStyle(
                                fontSize: 10,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ),
                        ),
                        topTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: const AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        // Hyperbolic function
                        LineChartBarData(
                          spots: _getHyperbolicSpots(),
                          isCurved: true,
                          color: pair.hypColor,
                          barWidth: 3,
                          dotData: const FlDotData(show: false),
                        ),
                        // Trig function
                        LineChartBarData(
                          spots: _getTrigSpots(),
                          isCurved: true,
                          color: pair.trigColor,
                          barWidth: 3,
                          dotData: const FlDotData(show: false),
                        ),
                      ],
                      extraLinesData: ExtraLinesData(
                        verticalLines: [
                          VerticalLine(
                            x: _x,
                            color: AppTheme.textPrimary.withValues(alpha: 0.5),
                            strokeWidth: 2,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Values comparison
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: AppTheme.glassCard(borderColor: pair.hypColor),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _ValueDisplay(
                          label: 'x',
                          value: _x.toStringAsFixed(2),
                          color: AppTheme.textPrimary,
                        ),
                        _ValueDisplay(
                          label: pair.hypName,
                          value: hypVal.toStringAsFixed(3),
                          color: pair.hypColor,
                        ),
                        _ValueDisplay(
                          label: pair.trigName,
                          value: trigVal.isFinite
                              ? trigVal.toStringAsFixed(3)
                              : '∞',
                          color: pair.trigColor,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _ExplanationRow(
                      icon: Icons.calculate,
                      color: pair.hypColor,
                      title: 'Formula:',
                      content: pair.formula,
                    ),
                    const SizedBox(height: 8),
                    _ExplanationRow(
                      icon: Icons.public,
                      color: AppTheme.accentYellow,
                      title: 'Real-world:',
                      content: pair.realWorld,
                    ),
                    const SizedBox(height: 8),
                    _ExplanationRow(
                      icon: Icons.lightbulb,
                      color: AppTheme.accentGreen,
                      title: 'Key difference:',
                      content: _selectedPair == 'sinh_sin'
                          ? 'sinh grows exponentially, sin oscillates!'
                          : _selectedPair == 'cosh_cos'
                          ? 'cosh ≥ 1 always, cos oscillates between -1 and 1'
                          : 'tanh approaches ±1, tan has vertical asymptotes!',
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Slider
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ParameterSlider(
                  label: 'x value',
                  value: _x,
                  min: -3.0,
                  max: 3.0,
                  accentColor: pair.hypColor,
                  onChanged: (v) => setState(() => _x = v),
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

class _FunctionPair {
  final String name;
  final double Function(double) hyperbolic;
  final double Function(double) trig;
  final String hypName;
  final String trigName;
  final Color hypColor;
  final Color trigColor;
  final String formula;
  final String realWorld;

  const _FunctionPair({
    required this.name,
    required this.hyperbolic,
    required this.trig,
    required this.hypName,
    required this.trigName,
    required this.hypColor,
    required this.trigColor,
    required this.formula,
    required this.realWorld,
  });
}

class _ValueDisplay extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ValueDisplay({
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
          style: AppTheme.mathFont.copyWith(color: color, fontSize: 12),
        ),
        Text(value, style: AppTheme.mathFont.copyWith(fontSize: 18)),
      ],
    );
  }
}

class _ExplanationRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String content;

  const _ExplanationRow({
    required this.icon,
    required this.color,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 8),
        Text(
          title,
          style: AppTheme.bodyMedium.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 11,
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: Text(
            content,
            style: AppTheme.bodyMedium.copyWith(fontSize: 11),
          ),
        ),
      ],
    );
  }
}
