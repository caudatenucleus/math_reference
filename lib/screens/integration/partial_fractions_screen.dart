import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/animated_background.dart';
import '../../widgets/parameter_slider.dart';

/// Visualizer for rational functions with (a + bu) - partial fractions
class PartialFractionsScreen extends StatefulWidget {
  const PartialFractionsScreen({super.key});

  @override
  State<PartialFractionsScreen> createState() => _PartialFractionsScreenState();
}

class _PartialFractionsScreenState extends State<PartialFractionsScreen> {
  double _a = 1.0;
  double _b = 2.0;
  String _selectedExample = 'basic';

  // Different examples of (a + bu) forms
  final Map<String, _RationalExample> _examples = {
    'basic': _RationalExample(
      title: '1/(a + bu)',
      latex: r'\int \frac{1}{a+bu} \, du = \frac{1}{b} \ln|a+bu| + C',
      f: (u, a, b) => 1 / (a + b * u),
      integral: (u, a, b) => (1 / b) * math.log((a + b * u).abs()),
      color: AppTheme.accentPink,
    ),
    'squared': _RationalExample(
      title: 'u/(a + bu)²',
      latex:
          r'\int \frac{u}{(a+bu)^2} \, du = \frac{1}{b^2}\left(\frac{a}{a+bu} + \ln|a+bu|\right) + C',
      f: (u, a, b) => u / math.pow(a + b * u, 2),
      integral: (u, a, b) =>
          (1 / (b * b)) * (a / (a + b * u) + math.log((a + b * u).abs())),
      color: AppTheme.accentCyan,
    ),
    'linear': _RationalExample(
      title: 'u/(a + bu)',
      latex:
          r'\int \frac{u}{a+bu} \, du = \frac{u}{b} - \frac{a}{b^2} \ln|a+bu| + C',
      f: (u, a, b) => u / (a + b * u),
      integral: (u, a, b) =>
          (u / b) - (a / (b * b)) * math.log((a + b * u).abs()),
      color: AppTheme.accentGreen,
    ),
  };

  List<FlSpot> _getSpots() {
    final example = _examples[_selectedExample]!;
    final spots = <FlSpot>[];
    for (double u = -3; u <= 3; u += 0.05) {
      final y = example.f(u, _a, _b);
      if (y.isFinite && y.abs() < 10) {
        spots.add(FlSpot(u, y));
      }
    }
    return spots;
  }

  List<FlSpot> _getIntegralSpots() {
    final example = _examples[_selectedExample]!;
    final spots = <FlSpot>[];
    // Start from the asymptote
    final asymptote = -_a / _b;
    for (double u = asymptote + 0.1; u <= 3; u += 0.05) {
      final y = example.integral(u, _a, _b);
      if (y.isFinite && y.abs() < 10) {
        spots.add(FlSpot(u, y));
      }
    }
    return spots;
  }

  @override
  Widget build(BuildContext context) {
    final example = _examples[_selectedExample]!;
    final asymptote = -_a / _b;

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
                          Text('(a + bu) Forms', style: AppTheme.headingMedium),
                          Text(
                            'Rational functions & partial fractions',
                            style: AppTheme.bodyMedium.copyWith(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Example selector
              SizedBox(
                height: 50,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: _examples.entries.map((e) {
                    final isSelected = e.key == _selectedExample;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedExample = e.key),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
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
                            e.value.title,
                            style: AppTheme.mathFont.copyWith(
                              color: isSelected
                                  ? e.value.color
                                  : AppTheme.textSecondary,
                              fontSize: 14,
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
                  decoration: AppTheme.glassCard(borderColor: example.color),
                  padding: const EdgeInsets.all(16),
                  child: LineChart(
                    LineChartData(
                      minX: -3,
                      maxX: 3,
                      minY: -5,
                      maxY: 5,
                      gridData: FlGridData(
                        show: true,
                        getDrawingHorizontalLine: (value) => FlLine(
                          color: AppTheme.textSecondary.withValues(alpha: 
                            value == 0 ? 0.4 : 0.1,
                          ),
                          strokeWidth: 1,
                        ),
                        getDrawingVerticalLine: (value) => FlLine(
                          color: AppTheme.textSecondary.withValues(alpha: 
                            value == 0 ? 0.4 : 0.1,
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
                            reservedSize: 30,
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
                      extraLinesData: ExtraLinesData(
                        verticalLines: [
                          VerticalLine(
                            x: asymptote,
                            color: AppTheme.accentPink.withValues(alpha: 0.5),
                            strokeWidth: 2,
                            dashArray: [5, 5],
                            label: VerticalLineLabel(
                              show: true,
                              labelResolver: (_) => 'asymptote',
                              style: TextStyle(
                                color: AppTheme.accentPink,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),
                      lineBarsData: [
                        LineChartBarData(
                          spots: _getSpots(),
                          isCurved: true,
                          color: example.color,
                          barWidth: 3,
                          dotData: const FlDotData(show: false),
                        ),
                        LineChartBarData(
                          spots: _getIntegralSpots(),
                          isCurved: true,
                          color: example.color.withValues(alpha: 0.4),
                          barWidth: 2,
                          dotData: const FlDotData(show: false),
                          dashArray: [5, 5],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Explanation
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: AppTheme.glassCard(borderColor: example.color),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _ValueChip(
                          label: 'a',
                          value: _a.toStringAsFixed(1),
                          color: AppTheme.accentCyan,
                        ),
                        _ValueChip(
                          label: 'b',
                          value: _b.toStringAsFixed(1),
                          color: AppTheme.accentGreen,
                        ),
                        _ValueChip(
                          label: 'Asymptote',
                          value: 'u = ${asymptote.toStringAsFixed(2)}',
                          color: AppTheme.accentPink,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppTheme.accentYellow.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.lightbulb,
                                color: AppTheme.accentYellow,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  _a > 0 && _b > 0
                                      ? 'Asymptote at u = ${asymptote.toStringAsFixed(2)} (where a + bu = 0)'
                                      : 'Change a and b to move the asymptote!',
                                  style: AppTheme.bodyMedium.copyWith(
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Solid line = f(u), Dashed line = ∫f(u)du',
                            style: AppTheme.bodyMedium.copyWith(
                              fontSize: 11,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Sliders
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    ParameterSlider(
                      label: 'Constant a',
                      value: _a,
                      min: 0.5,
                      max: 3.0,
                      accentColor: AppTheme.accentCyan,
                      onChanged: (v) => setState(() => _a = v),
                    ),
                    const SizedBox(height: 8),
                    ParameterSlider(
                      label: 'Coefficient b',
                      value: _b,
                      min: 0.5,
                      max: 3.0,
                      accentColor: AppTheme.accentGreen,
                      onChanged: (v) => setState(() => _b = v),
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

class _RationalExample {
  final String title;
  final String latex;
  final double Function(double u, double a, double b) f;
  final double Function(double u, double a, double b) integral;
  final Color color;

  const _RationalExample({
    required this.title,
    required this.latex,
    required this.f,
    required this.integral,
    required this.color,
  });
}

class _ValueChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ValueChip({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: AppTheme.bodyMedium.copyWith(fontSize: 11)),
        Text(
          value,
          style: AppTheme.mathFont.copyWith(color: color, fontSize: 14),
        ),
      ],
    );
  }
}
