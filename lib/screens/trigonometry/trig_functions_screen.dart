import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/animated_background.dart';

/// Comprehensive trigonometric functions visualizer
/// Shows all 6 trig functions with their properties and relationships
class TrigFunctionsScreen extends StatefulWidget {
  const TrigFunctionsScreen({super.key});

  @override
  State<TrigFunctionsScreen> createState() => _TrigFunctionsScreenState();
}

class _TrigFunctionsScreenState extends State<TrigFunctionsScreen>
    with SingleTickerProviderStateMixin {
  double _theta = math.pi / 4;
  final Set<String> _visibleFunctions = {'sin', 'cos'};
  String? _selectedFunction = 'sin'; // Currently editing params for this one
  bool _animate = false;
  late AnimationController _animController;

  // Custom properties for each function
  final Map<String, double> _amplitudes = {
    'sin': 1.0,
    'cos': 1.0,
    'tan': 1.0,
    'cot': 1.0,
    'sec': 1.0,
    'csc': 1.0,
  };
  final Map<String, double> _frequencies = {
    'sin': 1.0,
    'cos': 1.0,
    'tan': 1.0,
    'cot': 1.0,
    'sec': 1.0,
    'csc': 1.0,
  };

  // Base Function Definitions
  late final Map<String, _TrigFunc> _baseFunctions = {
    'sin': _TrigFunc(name: 'sin', color: AppTheme.accentPink, baseF: math.sin),
    'cos': _TrigFunc(name: 'cos', color: AppTheme.accentCyan, baseF: math.cos),
    'tan': _TrigFunc(
      name: 'tan',
      color: AppTheme.accentOrange,
      baseF: math.tan,
    ),
    'cot': _TrigFunc(
      name: 'cot',
      color: AppTheme.accentPurple,
      baseF: (t) => 1 / math.tan(t),
    ),
    'sec': _TrigFunc(
      name: 'sec',
      color: AppTheme.accentGreen,
      baseF: (t) => 1 / math.cos(t),
    ),
    'csc': _TrigFunc(
      name: 'csc',
      color: AppTheme.accentYellow,
      baseF: (t) => 1 / math.sin(t),
    ),
  };

  @override
  void initState() {
    super.initState();
    _animController =
        AnimationController(vsync: this, duration: const Duration(seconds: 6))
          ..addListener(() {
            if (_animate) {
              setState(() {
                _theta = _animController.value * 2 * math.pi;
              });
            }
          });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  double _evaluate(String key, double t) {
    final A = _amplitudes[key] ?? 1.0;
    final f = _frequencies[key] ?? 1.0;
    final func = _baseFunctions[key]!;
    return A * func.baseF(f * t);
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

  void _toggleFunction(String key) {
    setState(() {
      if (_visibleFunctions.contains(key)) {
        _visibleFunctions.remove(key);
        if (_selectedFunction == key) _selectedFunction = null;
      } else {
        _visibleFunctions.add(key);
        _selectedFunction = key; // Auto-select newly visible
      }
    });
  }

  void _selectFunction(String key) {
    if (_visibleFunctions.contains(key)) {
      setState(() => _selectedFunction = key);
    }
  }

  List<FlSpot> _getSpotsFor(String key) {
    final spots = <FlSpot>[];
    for (double t = -2 * math.pi; t <= 2 * math.pi; t += 0.05) {
      final y = _evaluate(key, t);
      if (y.isFinite && y.abs() < 5) {
        spots.add(FlSpot(t, y));
      }
    }
    return spots;
  }

  @override
  Widget build(BuildContext context) {
    final degrees = (_theta * 180 / math.pi) % 360;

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
                          Text(
                            'Trig Customization',
                            style: AppTheme.headingMedium,
                          ),
                          Text(
                            'Edit Amplitude & Frequency',
                            style: AppTheme.bodyMedium.copyWith(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _toggleAnimation,
                      icon: Icon(
                        _animate ? Icons.pause : Icons.play_arrow,
                        color: AppTheme.accentPink,
                      ),
                    ),
                  ],
                ),
              ),

              // Function toggles
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _baseFunctions.entries.map((e) {
                    final key = e.key;
                    final func = e.value;
                    final isVisible = _visibleFunctions.contains(key);
                    final isSelected = _selectedFunction == key;

                    return GestureDetector(
                      onTap: () => _toggleFunction(key),
                      onLongPress: () => _selectFunction(key),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isVisible
                              ? func.color.withValues(
                                  alpha: isSelected ? 0.4 : 0.2,
                                )
                              : AppTheme.cardDark.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isVisible
                                ? func.color
                                : AppTheme.textSecondary.withValues(alpha: 0.3),
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: Text(
                          func.name,
                          style: AppTheme.mathFont.copyWith(
                            color: isVisible
                                ? func.color
                                : AppTheme.textSecondary,
                            fontSize: 12,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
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
                  decoration: AppTheme.glassCard(
                    borderColor: _selectedFunction != null
                        ? _baseFunctions[_selectedFunction]!.color
                        : AppTheme.accentPink,
                  ),
                  padding: const EdgeInsets.all(12),
                  child: LineChart(
                    LineChartData(
                      minX: -2 * math.pi,
                      maxX: 2 * math.pi,
                      minY: -3,
                      maxY: 3,
                      gridData: FlGridData(
                        show: true,
                        horizontalInterval: 1,
                        verticalInterval: math.pi / 2,
                        getDrawingHorizontalLine: (v) => FlLine(
                          color: AppTheme.textSecondary.withValues(
                            alpha: v == 0 ? 0.4 : 0.1,
                          ),
                          strokeWidth: 1,
                        ),
                        getDrawingVerticalLine: (v) => FlLine(
                          color: AppTheme.textSecondary.withValues(
                            alpha: v.abs() < 0.1 ? 0.4 : 0.1,
                          ),
                          strokeWidth: 1,
                        ),
                      ),
                      titlesData: FlTitlesData(
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ), // Clean look
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        topTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      lineBarsData: _visibleFunctions.map((key) {
                        final func = _baseFunctions[key]!;
                        return LineChartBarData(
                          spots: _getSpotsFor(key),
                          isCurved: true,
                          color: func.color.withValues(
                            alpha:
                                _selectedFunction == key ||
                                    _selectedFunction == null
                                ? 1.0
                                : 0.5,
                          ),
                          barWidth: _selectedFunction == key ? 3 : 2,
                          dotData: const FlDotData(show: false),
                        );
                      }).toList(),
                      extraLinesData: ExtraLinesData(
                        verticalLines: [
                          VerticalLine(
                            x: _theta,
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

              // Controls Panel
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: AppTheme.glassCard(
                  borderColor: AppTheme.textSecondary,
                ),
                child: Column(
                  children: [
                    // Theta Control
                    Row(
                      children: [
                        Text(
                          "Angle (θ)",
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                        const Spacer(),
                        Text(
                          '${degrees.toStringAsFixed(0)}°',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: _theta,
                      min: 0,
                      max: 2 * math.pi,
                      activeColor: Colors.grey,
                      thumbColor: Colors.white,
                      onChanged: (v) => setState(() => _theta = v),
                    ),

                    const Divider(color: Colors.white12),

                    // Selected Function Controls
                    if (_selectedFunction != null) ...[
                      Row(
                        children: [
                          Text(
                            "Visualizing: ",
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            _baseFunctions[_selectedFunction]!.name,
                            style: TextStyle(
                              color: _baseFunctions[_selectedFunction]!.color,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Amplitude
                      Row(
                        children: [
                          Text(
                            "Amplitude",
                            style: TextStyle(color: Colors.white70),
                          ),
                          const Spacer(),
                          Text(
                            _amplitudes[_selectedFunction]!.toStringAsFixed(1),
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                      Slider(
                        value: _amplitudes[_selectedFunction]!,
                        min: 0.1,
                        max: 3.0,
                        activeColor: _baseFunctions[_selectedFunction]!.color,
                        onChanged: (v) =>
                            setState(() => _amplitudes[_selectedFunction!] = v),
                      ),
                      // Frequency
                      Row(
                        children: [
                          Text(
                            "Frequency",
                            style: TextStyle(color: Colors.white70),
                          ),
                          const Spacer(),
                          Text(
                            _frequencies[_selectedFunction]!.toStringAsFixed(1),
                            style: TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                      Slider(
                        value: _frequencies[_selectedFunction]!,
                        min: 0.1,
                        max: 4.0,
                        activeColor: _baseFunctions[_selectedFunction]!.color,
                        onChanged: (v) => setState(
                          () => _frequencies[_selectedFunction!] = v,
                        ),
                      ),
                    ] else ...[
                      const Center(
                        child: Text(
                          "Select a function above to edit properties",
                          style: TextStyle(color: Colors.white54),
                        ),
                      ),
                    ],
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

class _TrigFunc {
  final String name;
  final Color color;
  final double Function(double) baseF;

  const _TrigFunc({
    required this.name,
    required this.color,
    required this.baseF,
  });
}
