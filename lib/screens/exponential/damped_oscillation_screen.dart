import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/animated_background.dart';
import '../../widgets/interactive_graph.dart';
import '../../widgets/parameter_slider.dart';

/// Damped oscillation visualizer using InteractiveGraph for precise control
class DampedOscillationScreen extends StatefulWidget {
  const DampedOscillationScreen({super.key});

  @override
  State<DampedOscillationScreen> createState() =>
      _DampedOscillationScreenState();
}

class _DampedOscillationScreenState extends State<DampedOscillationScreen>
    with SingleTickerProviderStateMixin {
  double _a = -0.3; // Damping coefficient
  double _b = 2.0; // Angular frequency
  double _amplitude = 1.0;
  bool _showEnvelope = true;
  bool _animate = false;
  late AnimationController _animController;
  double _time = 0;

  @override
  void initState() {
    super.initState();
    _animController =
        AnimationController(vsync: this, duration: const Duration(seconds: 10))
          ..addListener(() {
            if (_animate) {
              setState(() {
                _time = _animController.value * 10;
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

  double _f(double t) => _amplitude * math.exp(_a * t) * math.sin(_b * t);
  double _env(double t) => _amplitude * math.exp(_a * t);

  @override
  Widget build(BuildContext context) {
    final currentValue = _f(_time);
    final dampingType = _a < 0
        ? 'Underdamped'
        : (_a > 0 ? 'Unstable' : 'Undamped');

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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Damped Oscillation',
                              style: AppTheme.headingMedium,
                            ),
                            Text(
                              'f(t) = e^{at} · sin(bt)',
                              style: AppTheme.mathFont.copyWith(
                                color: AppTheme.accentOrange,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _toggleAnimation,
                        icon: Icon(
                          _animate ? Icons.pause : Icons.play_arrow,
                          color: AppTheme.accentOrange,
                        ),
                      ),
                    ],
                  ),
                ),

                // Context Hint
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.accentYellow.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      const Text('🎸', style: TextStyle(fontSize: 24)),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Models guitar strings, shock absorbers, RLC circuits! Type: $dampingType',
                          style: AppTheme.bodyMedium.copyWith(fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Interactive Graph
                Container(
                  height: 300, // Fixed height for graph in scrollable view
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: AppTheme.glassCard(
                    borderColor: AppTheme.accentOrange,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: InteractiveGraph(
                      initialXRange: 12.0,
                      settings: const GraphSettings(gridColor: Colors.grey),
                      objects: [
                        // Envelope (Upper)
                        GraphFunction(
                          function: (x) => _env(x),
                          color: AppTheme.accentPink.withValues(alpha: 0.5),
                          isDashed: true,
                          visible: _showEnvelope,
                          strokeWidth: 1.5,
                        ),
                        // Envelope (Lower)
                        GraphFunction(
                          function: (x) => -_env(x),
                          color: AppTheme.accentPink.withValues(alpha: 0.5),
                          isDashed: true,
                          visible: _showEnvelope,
                          strokeWidth: 1.5,
                        ),
                        // The Wave
                        GraphFunction(
                          function: _f,
                          color: AppTheme.accentOrange,
                          strokeWidth: 3.0,
                        ),
                        // Time Marker Line
                        if (_animate || _time > 0)
                          GraphLine(
                            start: Offset(_time, -100),
                            end: Offset(_time, 100),
                            color: AppTheme.accentGreen.withValues(alpha: 0.6),
                          ),
                        // Current Point
                        if (_animate || _time > 0)
                          GraphPoint(
                            x: _time,
                            y: currentValue,
                            color: AppTheme.accentGreen,
                            label: 't=${_time.toStringAsFixed(1)}',
                          ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                // Value Display
                if (_animate || _time > 0)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.all(12),
                    decoration: AppTheme.glassCard(
                      borderColor: AppTheme.accentGreen,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _StatCol(
                          't',
                          _time.toStringAsFixed(2),
                          AppTheme.accentCyan,
                        ),
                        _StatCol(
                          'f(t)',
                          currentValue.toStringAsFixed(3),
                          AppTheme.accentOrange,
                        ),
                        _StatCol(
                          'Env',
                          _env(_time).toStringAsFixed(3),
                          AppTheme.accentPink,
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
                        label: 'Damping (a)',
                        value: _a,
                        min: -1.0,
                        max: 0.5,
                        accentColor: AppTheme.accentPink,
                        onChanged: (v) => setState(() => _a = v),
                      ),
                      const SizedBox(height: 8),
                      ParameterSlider(
                        label: 'Amplitude (A)',
                        value: _amplitude,
                        min: 0.5,
                        max: 3.0,
                        accentColor: AppTheme.accentOrange,
                        onChanged: (v) => setState(() => _amplitude = v),
                      ),
                      const SizedBox(height: 8),
                      ParameterSlider(
                        label: 'Frequency (b)',
                        value: _b,
                        min: 0.5,
                        max: 5.0,
                        accentColor: AppTheme.accentCyan,
                        onChanged: (v) => setState(() => _b = v),
                      ),
                      const SizedBox(height: 8),
                      // Toggle Envelope
                      GestureDetector(
                        onTap: () =>
                            setState(() => _showEnvelope = !_showEnvelope),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            color: _showEnvelope
                                ? AppTheme.accentPink.withValues(alpha: 0.2)
                                : Colors.black12,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _showEnvelope
                                  ? AppTheme.accentPink
                                  : Colors.white10,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              _showEnvelope ? 'Hide Envelope' : 'Show Envelope',
                              style: TextStyle(
                                color: _showEnvelope
                                    ? AppTheme.accentPink
                                    : AppTheme.textSecondary,
                              ),
                            ),
                          ),
                        ),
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

class _StatCol extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatCol(this.label, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: AppTheme.mathFont.copyWith(color: color, fontSize: 14),
        ),
        Text(value, style: AppTheme.mathFont.copyWith(fontSize: 18)),
      ],
    );
  }
}
