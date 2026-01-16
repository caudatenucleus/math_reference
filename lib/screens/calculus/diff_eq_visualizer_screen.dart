import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/animated_background.dart';
import '../../widgets/parameter_slider.dart';

/// Interactive Differential Equations Visualizer - slope fields and solutions
class DiffEqVisualizerScreen extends StatefulWidget {
  const DiffEqVisualizerScreen({super.key});

  @override
  State<DiffEqVisualizerScreen> createState() => _DiffEqVisualizerScreenState();
}

class _DiffEqVisualizerScreenState extends State<DiffEqVisualizerScreen> {
  int _eqIndex = 0;
  double _initialY = 1.0;
  double _k = 1.0;
  bool _showSlopeField = true;
  bool _showSolution = true;

  final List<_DiffEq> _equations = [
    _DiffEq(
      name: "dy/dx = y (Exponential)",
      description: "Solution: y = Ce^x",
      slopeAt: (x, y, k) => y,
      solution: (x, y0, k) => y0 * math.exp(x),
    ),
    _DiffEq(
      name: "dy/dx = -ky (Decay)",
      description: "Solution: y = Ce^(-kx)",
      slopeAt: (x, y, k) => -k * y,
      solution: (x, y0, k) => y0 * math.exp(-k * x),
    ),
    _DiffEq(
      name: "dy/dx = x (Linear)",
      description: "Solution: y = x²/2 + C",
      slopeAt: (x, y, k) => x,
      solution: (x, y0, k) => x * x / 2 + y0,
    ),
    _DiffEq(
      name: "dy/dx = -y/x (Separable)",
      description: "Solution: xy = C",
      slopeAt: (x, y, k) => x == 0 ? 0 : -y / x,
      solution: (x, y0, k) => y0 / (x == 0 ? 0.001 : x),
    ),
    _DiffEq(
      name: "dy/dx = cos(x)",
      description: "Solution: y = sin(x) + C",
      slopeAt: (x, y, k) => math.cos(x),
      solution: (x, y0, k) => math.sin(x) + y0,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final eq = _equations[_eqIndex];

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
                            'Differential Equations',
                            style: AppTheme.headingSmall,
                          ),
                          Text(
                            'Slope fields & solutions',
                            style: AppTheme.bodyMedium.copyWith(fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Equation selector
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _equations.length,
                    itemBuilder: (context, index) {
                      final isSelected = index == _eqIndex;
                      return GestureDetector(
                        onTap: () => setState(() => _eqIndex = index),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppTheme.accentGreen.withValues(alpha: 0.2)
                                : AppTheme.cardDark.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? AppTheme.accentGreen
                                  : AppTheme.textSecondary.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Text(
                            _equations[index].name.split(' ')[0],
                            style: TextStyle(
                              color: isSelected
                                  ? AppTheme.accentGreen
                                  : AppTheme.textSecondary,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                const SizedBox(height: 12),

                // Toggles
                Row(
                  children: [
                    _ToggleChip(
                      'Slope Field',
                      _showSlopeField,
                      AppTheme.accentPurple,
                      () => setState(() => _showSlopeField = !_showSlopeField),
                    ),
                    const SizedBox(width: 8),
                    _ToggleChip(
                      'Solution',
                      _showSolution,
                      AppTheme.accentCyan,
                      () => setState(() => _showSolution = !_showSolution),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Slope field visualization
                Container(
                  height: 280,
                  decoration: AppTheme.glassCard(
                    borderColor: AppTheme.accentGreen,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: CustomPaint(
                      painter: _SlopeFieldPainter(
                        slopeAt: (x, y) => eq.slopeAt(x, y, _k),
                        solution: (x) => eq.solution(x, _initialY, _k),
                        showField: _showSlopeField,
                        showSolution: _showSolution,
                      ),
                      size: Size.infinite,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Equation info
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: AppTheme.glassCard(
                    borderColor: AppTheme.accentYellow,
                  ),
                  child: Column(
                    children: [
                      Text(
                        eq.name,
                        style: AppTheme.headingSmall.copyWith(
                          fontSize: 14,
                          color: AppTheme.accentYellow,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        eq.description,
                        style: AppTheme.mathFont.copyWith(fontSize: 13),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Sliders
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: AppTheme.glassCard(
                    borderColor: AppTheme.accentPink,
                  ),
                  child: Column(
                    children: [
                      ParameterSlider(
                        label: 'Initial condition y(0)',
                        value: _initialY,
                        min: -2,
                        max: 3,
                        accentColor: AppTheme.accentCyan,
                        onChanged: (v) => setState(() => _initialY = v),
                      ),
                      if (_eqIndex == 1) ...[
                        const SizedBox(height: 8),
                        ParameterSlider(
                          label: 'Decay constant k',
                          value: _k,
                          min: 0.1,
                          max: 3,
                          accentColor: AppTheme.accentPink,
                          onChanged: (v) => setState(() => _k = v),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(height: 12),

                // Explanation
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.accentYellow.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.lightbulb,
                        color: AppTheme.accentYellow,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'The slope field shows direction at each point. The solution curve always follows these slopes!',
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
}

class _ToggleChip extends StatelessWidget {
  final String label;
  final bool active;
  final Color color;
  final VoidCallback onTap;

  const _ToggleChip(this.label, this.active, this.color, this.onTap);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active
              ? color.withValues(alpha: 0.2)
              : AppTheme.cardDark.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: active ? color : AppTheme.textSecondary.withValues(alpha: 0.3),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: active ? color : AppTheme.textSecondary,
            fontSize: 11,
          ),
        ),
      ),
    );
  }
}

class _DiffEq {
  final String name;
  final String description;
  final double Function(double x, double y, double k) slopeAt;
  final double Function(double x, double y0, double k) solution;

  const _DiffEq({
    required this.name,
    required this.description,
    required this.slopeAt,
    required this.solution,
  });
}

class _SlopeFieldPainter extends CustomPainter {
  final double Function(double, double) slopeAt;
  final double Function(double) solution;
  final bool showField, showSolution;

  _SlopeFieldPainter({
    required this.slopeAt,
    required this.solution,
    required this.showField,
    required this.showSolution,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height / 2;
    final scaleX = size.width / 8;
    final scaleY = size.height / 6;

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

    // Slope field
    if (showField) {
      final fieldPaint = Paint()
        ..color = AppTheme.accentPurple.withValues(alpha: 0.6)
        ..strokeWidth = 1.5;
      for (double x = -4; x <= 4; x += 0.5) {
        for (double y = -3; y <= 3; y += 0.5) {
          final slope = slopeAt(x, y);
          if (slope.isFinite && slope.abs() < 10) {
            final px = centerX + x * scaleX;
            final py = centerY - y * scaleY;
            final len = 15.0;
            final angle = math.atan(slope);
            final dx = len * math.cos(angle) / 2;
            final dy = len * math.sin(angle) / 2;
            canvas.drawLine(
              Offset(px - dx, py + dy),
              Offset(px + dx, py - dy),
              fieldPaint,
            );
          }
        }
      }
    }

    // Solution curve
    if (showSolution) {
      final path = Path();
      bool started = false;
      for (double x = -4; x <= 4; x += 0.05) {
        final y = solution(x);
        if (y.isFinite && y.abs() < 10) {
          final px = centerX + x * scaleX;
          final py = centerY - y * scaleY;
          if (py >= 0 && py <= size.height) {
            if (!started) {
              path.moveTo(px, py);
              started = true;
            } else {
              path.lineTo(px, py);
            }
          }
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = AppTheme.accentCyan
          ..strokeWidth = 3
          ..style = PaintingStyle.stroke,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SlopeFieldPainter old) => true;
}
