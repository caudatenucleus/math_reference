import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/animated_background.dart';
import '../../widgets/parameter_slider.dart';

/// Interactive trigonometric wave visualizer
class TrigWavesScreen extends StatefulWidget {
  const TrigWavesScreen({super.key});

  @override
  State<TrigWavesScreen> createState() => _TrigWavesScreenState();
}

class _TrigWavesScreenState extends State<TrigWavesScreen>
    with SingleTickerProviderStateMixin {
  double _amplitude = 1.0;
  double _frequency = 1.0;
  double _phase = 0.0;
  bool _showSin = true;
  bool _showCos = true;
  bool _showTan = false;
  bool _animate = false;
  late AnimationController _animController;

  @override
  void initState() {
    super.initState();
    _animController =
        AnimationController(vsync: this, duration: const Duration(seconds: 4))
          ..addListener(() {
            if (_animate) {
              setState(() {
                _phase = _animController.value * 2 * math.pi;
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

  List<FlSpot> _getSpots(double Function(double) f) {
    final spots = <FlSpot>[];
    for (double x = -2 * math.pi; x <= 2 * math.pi; x += 0.1) {
      final y = _amplitude * f(_frequency * x + _phase);
      if (y.isFinite && y.abs() < 10) {
        spots.add(FlSpot(x, y));
      }
    }
    return spots;
  }

  @override
  Widget build(BuildContext context) {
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
                      child: Text(
                        'Wave Functions',
                        style: AppTheme.headingMedium,
                      ),
                    ),
                    IconButton(
                      onPressed: _toggleAnimation,
                      icon: Icon(
                        _animate ? Icons.pause : Icons.play_arrow,
                        color: AppTheme.accentCyan,
                      ),
                    ),
                  ],
                ),
              ),

              // Function toggles
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    _FunctionChip(
                      label: 'sin(x)',
                      color: AppTheme.accentPink,
                      selected: _showSin,
                      onTap: () => setState(() => _showSin = !_showSin),
                    ),
                    const SizedBox(width: 8),
                    _FunctionChip(
                      label: 'cos(x)',
                      color: AppTheme.accentGreen,
                      selected: _showCos,
                      onTap: () => setState(() => _showCos = !_showCos),
                    ),
                    const SizedBox(width: 8),
                    _FunctionChip(
                      label: 'tan(x)',
                      color: AppTheme.accentOrange,
                      selected: _showTan,
                      onTap: () => setState(() => _showTan = !_showTan),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Chart
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: AppTheme.glassCard(
                    borderColor: AppTheme.accentCyan,
                  ),
                  padding: const EdgeInsets.all(16),
                  child: LineChart(
                    LineChartData(
                      minX: -2 * math.pi,
                      maxX: 2 * math.pi,
                      minY: -3,
                      maxY: 3,
                      gridData: FlGridData(
                        show: true,
                        drawHorizontalLine: true,
                        drawVerticalLine: true,
                        horizontalInterval: 1,
                        verticalInterval: math.pi / 2,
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
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: math.pi,
                            getTitlesWidget: (value, meta) {
                              String text = '';
                              if (value == -2 * math.pi) {
                                text = '-2π';
                              } else if (value == -math.pi) {
                                text = '-π';
                              } else if (value == 0) {
                                text = '0';
                              } else if (value == math.pi) {
                                text = 'π';
                              } else if (value == 2 * math.pi) {
                                text = '2π';
                              }
                              return Text(
                                text,
                                style: TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 10,
                                ),
                              );
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: 1,
                            reservedSize: 30,
                            getTitlesWidget: (value, meta) {
                              if (value == value.roundToDouble()) {
                                return Text(
                                  '${value.toInt()}',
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
                        if (_showSin)
                          LineChartBarData(
                            spots: _getSpots(math.sin),
                            isCurved: true,
                            color: AppTheme.accentPink,
                            barWidth: 3,
                            dotData: const FlDotData(show: false),
                          ),
                        if (_showCos)
                          LineChartBarData(
                            spots: _getSpots(math.cos),
                            isCurved: true,
                            color: AppTheme.accentGreen,
                            barWidth: 3,
                            dotData: const FlDotData(show: false),
                          ),
                        if (_showTan)
                          LineChartBarData(
                            spots: _getSpots(math.tan),
                            isCurved: true,
                            color: AppTheme.accentOrange,
                            barWidth: 2,
                            dotData: const FlDotData(show: false),
                          ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Current values at phase
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: AppTheme.glassCard(
                  borderColor: AppTheme.accentCyan,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _ValueDisplay(
                      label: 'φ',
                      value: '${(_phase * 180 / math.pi).toStringAsFixed(0)}°',
                      color: AppTheme.accentYellow,
                    ),
                    if (_showSin)
                      _ValueDisplay(
                        label: 'sin',
                        value: math.sin(_phase).toStringAsFixed(3),
                        color: AppTheme.accentPink,
                      ),
                    if (_showCos)
                      _ValueDisplay(
                        label: 'cos',
                        value: math.cos(_phase).toStringAsFixed(3),
                        color: AppTheme.accentGreen,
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
                      label: 'Amplitude (A)',
                      value: _amplitude,
                      min: 0.1,
                      max: 2.0,
                      accentColor: AppTheme.accentCyan,
                      onChanged: (v) => setState(() => _amplitude = v),
                    ),
                    const SizedBox(height: 8),
                    ParameterSlider(
                      label: 'Frequency (f)',
                      value: _frequency,
                      min: 0.5,
                      max: 3.0,
                      accentColor: AppTheme.accentCyan,
                      onChanged: (v) => setState(() => _frequency = v),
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

class _FunctionChip extends StatelessWidget {
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  const _FunctionChip({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? color.withValues(alpha: 0.2) : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? color
                : AppTheme.textSecondary.withValues(alpha: 0.3),
          ),
        ),
        child: Text(
          label,
          style: AppTheme.mathFont.copyWith(
            color: selected ? color : AppTheme.textSecondary,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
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
          style: AppTheme.mathFont.copyWith(color: color, fontSize: 14),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTheme.mathFont.copyWith(
            color: AppTheme.textPrimary,
            fontSize: 18,
          ),
        ),
      ],
    );
  }
}
