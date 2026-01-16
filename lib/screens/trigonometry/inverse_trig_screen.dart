import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/animated_background.dart';

/// Interactive inverse trigonometric functions visualizer
class InverseTrigScreen extends StatefulWidget {
  const InverseTrigScreen({super.key});

  @override
  State<InverseTrigScreen> createState() => _InverseTrigScreenState();
}

class _InverseTrigScreenState extends State<InverseTrigScreen> {
  String _selectedFunc = 'arcsin';
  double _inputValue = 0.5;

  final Map<String, _InverseTrigFunc> _functions = {
    'arcsin': _InverseTrigFunc(
      name: 'arcsin(x)',
      latex: r'\int \frac{1}{\sqrt{1-x^2}} dx = \arcsin(x) + C',
      domain: (-1.0, 1.0),
      range: (-math.pi / 2, math.pi / 2),
      color: AppTheme.accentPink,
      f: (x) => x >= -1 && x <= 1 ? math.asin(x) : double.nan,
      description: 'Returns angle whose sine is x',
    ),
    'arccos': _InverseTrigFunc(
      name: 'arccos(x)',
      latex: r'\int \frac{-1}{\sqrt{1-x^2}} dx = \arccos(x) + C',
      domain: (-1.0, 1.0),
      range: (0, math.pi),
      color: AppTheme.accentGreen,
      f: (x) => x >= -1 && x <= 1 ? math.acos(x) : double.nan,
      description: 'Returns angle whose cosine is x',
    ),
    'arctan': _InverseTrigFunc(
      name: 'arctan(x)',
      latex: r'\int \frac{1}{1+x^2} dx = \arctan(x) + C',
      domain: (-5.0, 5.0),
      range: (-math.pi / 2, math.pi / 2),
      color: AppTheme.accentCyan,
      f: (x) => math.atan(x),
      description: 'Returns angle whose tangent is x',
    ),
  };

  List<FlSpot> _getSpots() {
    final func = _functions[_selectedFunc]!;
    final spots = <FlSpot>[];
    final step = (func.domain.$2 - func.domain.$1) / 100;

    for (double x = func.domain.$1; x <= func.domain.$2; x += step) {
      final y = func.f(x);
      if (y.isFinite) {
        spots.add(FlSpot(x, y));
      }
    }
    return spots;
  }

  @override
  Widget build(BuildContext context) {
    final func = _functions[_selectedFunc]!;
    final outputValue = func.f(
      _inputValue.clamp(func.domain.$1, func.domain.$2),
    );
    final outputDegrees = outputValue * 180 / math.pi;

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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Inverse Trig', style: AppTheme.headingMedium),
                          Text(
                            func.description,
                            style: AppTheme.bodyMedium.copyWith(fontSize: 12),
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
                    final isSelected = e.key == _selectedFunc;
                    return GestureDetector(
                      onTap: () => setState(() {
                        _selectedFunc = e.key;
                        _inputValue = 0.5;
                      }),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? e.value.color.withValues(alpha: 0.2)
                              : AppTheme.cardDark.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? e.value.color
                                : AppTheme.textSecondary.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            e.value.name,
                            style: AppTheme.mathFont.copyWith(
                              color: isSelected
                                  ? e.value.color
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

              // Graph
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: AppTheme.glassCard(borderColor: func.color),
                  padding: const EdgeInsets.all(16),
                  child: LineChart(
                    LineChartData(
                      minX: func.domain.$1,
                      maxX: func.domain.$2,
                      minY: func.range.$1 - 0.3,
                      maxY: func.range.$2 + 0.3,
                      gridData: FlGridData(
                        show: true,
                        horizontalInterval: math.pi / 4,
                        getDrawingHorizontalLine: (value) => FlLine(
                          color: AppTheme.textSecondary.withValues(alpha: 0.2),
                          strokeWidth: 1,
                        ),
                        getDrawingVerticalLine: (value) => FlLine(
                          color: AppTheme.textSecondary.withValues(alpha: 0.2),
                          strokeWidth: 1,
                        ),
                      ),
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (v, _) => Text(
                              v.toStringAsFixed(1),
                              style: TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 40,
                            interval: math.pi / 2,
                            getTitlesWidget: (v, _) {
                              if ((v - math.pi / 2).abs() < 0.1) {
                                return const Text(
                                  'π/2',
                                  style: TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 10,
                                  ),
                                );
                              }
                              if ((v + math.pi / 2).abs() < 0.1) {
                                return const Text(
                                  '-π/2',
                                  style: TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 10,
                                  ),
                                );
                              }
                              if (v.abs() < 0.1) {
                                return const Text(
                                  '0',
                                  style: TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 10,
                                  ),
                                );
                              }
                              if ((v - math.pi).abs() < 0.1) {
                                return const Text(
                                  'π',
                                  style: TextStyle(
                                    color: AppTheme.textSecondary,
                                    fontSize: 10,
                                  ),
                                );
                              }
                              return const SizedBox.shrink();
                            },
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
                        LineChartBarData(
                          spots: _getSpots(),
                          isCurved: true,
                          color: func.color,
                          barWidth: 3,
                          dotData: const FlDotData(show: false),
                        ),
                      ],
                      extraLinesData: ExtraLinesData(
                        verticalLines: [
                          VerticalLine(
                            x: _inputValue.clamp(
                              func.domain.$1,
                              func.domain.$2,
                            ),
                            color: AppTheme.textPrimary.withValues(alpha: 0.5),
                            strokeWidth: 2,
                            dashArray: [5, 5],
                          ),
                        ],
                        horizontalLines: [
                          if (outputValue.isFinite)
                            HorizontalLine(
                              y: outputValue,
                              color: AppTheme.accentYellow.withValues(
                                alpha: 0.5,
                              ),
                              strokeWidth: 2,
                              dashArray: [5, 5],
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Results
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(20),
                decoration: AppTheme.glassCard(borderColor: func.color),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _ValueCard(
                          label: 'Input (x)',
                          value: _inputValue.toStringAsFixed(2),
                          color: AppTheme.textPrimary,
                        ),
                        _ValueCard(
                          label: 'Radians',
                          value: outputValue.isFinite
                              ? outputValue.toStringAsFixed(3)
                              : 'undefined',
                          color: func.color,
                        ),
                        _ValueCard(
                          label: 'Degrees',
                          value: outputValue.isFinite
                              ? '${outputDegrees.toStringAsFixed(1)}°'
                              : 'undefined',
                          color: AppTheme.accentYellow,
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Integral connection
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: func.color.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.lightbulb,
                            color: AppTheme.accentYellow,
                            size: 18,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'This is the antiderivative of ${_selectedFunc == 'arcsin'
                                  ? '1/√(1-x²)'
                                  : _selectedFunc == 'arccos'
                                  ? '-1/√(1-x²)'
                                  : '1/(1+x²)'}',
                              style: AppTheme.bodyMedium.copyWith(fontSize: 12),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Slider
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Input value (x)', style: AppTheme.bodyMedium),
                    Slider(
                      value: _inputValue.clamp(func.domain.$1, func.domain.$2),
                      min: func.domain.$1,
                      max: func.domain.$2,
                      activeColor: func.color,
                      onChanged: (v) => setState(() => _inputValue = v),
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

class _InverseTrigFunc {
  final String name;
  final String latex;
  final (double, double) domain;
  final (double, double) range;
  final Color color;
  final double Function(double) f;
  final String description;

  const _InverseTrigFunc({
    required this.name,
    required this.latex,
    required this.domain,
    required this.range,
    required this.color,
    required this.f,
    required this.description,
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
        Text(label, style: AppTheme.bodyMedium.copyWith(fontSize: 11)),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTheme.mathFont.copyWith(color: color, fontSize: 18),
        ),
      ],
    );
  }
}
