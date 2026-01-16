import 'dart:ui';

import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

enum SequenceType {
  harmonic, // 1/n
  alternating, // (-1)^n
  boundedDivergent, // (-1)^n * (n+1)/n
  divergent, // n
}

class SequenceConvergenceVisualizer extends StatefulWidget {
  const SequenceConvergenceVisualizer({super.key});

  @override
  State<SequenceConvergenceVisualizer> createState() =>
      _SequenceConvergenceVisualizerState();
}

class _SequenceConvergenceVisualizerState
    extends State<SequenceConvergenceVisualizer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  int _n = 1;
  bool _isPlaying = false;

  // Interactive Epsilon
  double _epsilon = 0.2;
  bool _showEpsilonBand = false;
  SequenceType _type = SequenceType.harmonic;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 10))
          ..addListener(() {
            setState(() {
              // Map 0.0-1.0 to n=1..100
              _n = 1 + (_controller.value * 99).floor();
            });
          });
  }

  double _getLimit() {
    switch (_type) {
      case SequenceType.harmonic:
        return 0.0;
      case SequenceType.alternating:
        return 0.0; // Has no limit, but we check against 0? No, let's say we are checking limit=0
      case SequenceType.boundedDivergent:
        return 1.0; // Oscillates near 1 and -1? No.
      // Let's define the "Target Limit" we are testing.
      case SequenceType.divergent:
        return 0.0;
    }
  }

  // Gets the nth value
  double _getValue(int n) {
    switch (_type) {
      case SequenceType.harmonic:
        return 1.0 / n;
      case SequenceType.alternating:
        return (n % 2 == 0) ? 1.0 : -1.0;
      case SequenceType.boundedDivergent:
        // (-1)^n * (n+1)/n -> alternates close to 1 and -1
        return ((n % 2 == 0) ? 1.0 : -1.0) * (n + 1) / n;
      case SequenceType.divergent:
        return n / 10.0; // scale down
    }
  }

  void _togglePlay() {
    setState(() {
      _isPlaying = !_isPlaying;
      if (_isPlaying) {
        if (_controller.value == 1.0) _controller.reset();
        _controller.forward();
      } else {
        _controller.stop();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    double limit = _getLimit();
    double currentVal = _getValue(_n);
    bool inEpsilon = (currentVal - limit).abs() < _epsilon;

    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accentCyan.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("Convergence Lab", style: AppTheme.headingSmall),
                IconButton(
                  onPressed: _togglePlay,
                  icon: Icon(
                    _isPlaying ? Icons.pause_circle : Icons.play_circle,
                    color: AppTheme.accentCyan,
                    size: 32,
                  ),
                ),
              ],
            ),
          ),

          Expanded(child: _buildGraph(limit)),

          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                // Sequence Selector
                DropdownButton<SequenceType>(
                  value: _type,
                  dropdownColor: AppTheme.cardDark,
                  isExpanded: true,
                  items: const [
                    DropdownMenuItem(
                      value: SequenceType.harmonic,
                      child: Text("x_n = 1/n  (Converges to 0)"),
                    ),
                    DropdownMenuItem(
                      value: SequenceType.alternating,
                      child: Text("x_n = (-1)^n  (Diverges)"),
                    ),
                    DropdownMenuItem(
                      value: SequenceType.divergent,
                      child: Text("x_n = n/10  (Diverges to ∞)"),
                    ),
                  ],
                  onChanged: (v) => setState(() => _type = v!),
                ),

                const SizedBox(height: 16),

                // Controls
                Row(
                  children: [
                    Text("n = $_n", style: AppTheme.bodyMedium),
                    Expanded(
                      child: Slider(
                        value: _n.toDouble(),
                        min: 1,
                        max: 100,
                        divisions: 99,
                        activeColor: AppTheme.accentCyan,
                        onChanged: (val) {
                          _isPlaying = false;
                          _controller.stop();
                          setState(() {
                            _n = val.toInt();
                            _controller.value = (_n - 1) / 99;
                          });
                        },
                      ),
                    ),
                  ],
                ),

                Row(
                  children: [
                    Checkbox(
                      value: _showEpsilonBand,
                      activeColor: AppTheme.accentCyan,
                      onChanged: (v) => setState(() => _showEpsilonBand = v!),
                    ),
                    Text("Show ε-Band", style: AppTheme.bodyMedium),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Visibility(
                        visible: _showEpsilonBand,
                        child: Row(
                          children: [
                            Text(
                              "ε = ${_epsilon.toStringAsFixed(2)}",
                              style: AppTheme.bodyMedium.copyWith(fontSize: 12),
                            ),
                            Expanded(
                              child: Slider(
                                value: _epsilon,
                                min: 0.05,
                                max: 1.0,
                                activeColor: AppTheme.accentYellow,
                                onChanged: (v) => setState(() => _epsilon = v),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                if (_showEpsilonBand)
                  Text(
                    inEpsilon ? "Inside Band!" : "Outside Band!",
                    style: TextStyle(
                      color: inEpsilon
                          ? AppTheme.accentGreen
                          : AppTheme.accentRed,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGraph(double limit) {
    return CustomPaint(
      painter: _SequenceGraphPainter(
        n: _n,
        getValue: _getValue,
        epsilon: _epsilon,
        showEpsilon: _showEpsilonBand,
        limit: limit,
      ),
      child: Container(),
    );
  }
}

class _SequenceGraphPainter extends CustomPainter {
  final int n;
  final double Function(int) getValue;
  final double epsilon;
  final bool showEpsilon;
  final double limit;

  _SequenceGraphPainter({
    required this.n,
    required this.getValue,
    required this.epsilon,
    required this.showEpsilon,
    required this.limit,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final axisPaint = Paint()
      ..color = Colors.white24
      ..strokeWidth = 1;
    final pointPaint = Paint()
      ..color = AppTheme.accentCyan
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;

    // Draw Integers on X-Axis
    // Draw 0 line
    canvas.drawLine(
      Offset(20, center.dy),
      Offset(size.width, center.dy),
      axisPaint,
    );
    canvas.drawLine(Offset(20, 0), Offset(20, size.height), axisPaint);

    // Scaling
    // X axis: 0 to 100 maps to 20 to width-20
    // Y axis: -2 to 2 maps to height to 0 (roughly)
    double xScale = (size.width - 40) / 100;
    double yScale = (size.height / 2 - 20) / 1.5; // Map 1.5 to edge

    // Draw Epsilon Band
    if (showEpsilon) {
      double yTop = center.dy - (limit + epsilon) * yScale;
      double yBottom = center.dy - (limit - epsilon) * yScale;

      final bandPaint = Paint()
        ..color = AppTheme.accentYellow.withValues(alpha: 0.1)
        ..style = PaintingStyle.fill;

      canvas.drawRect(Rect.fromLTRB(20, yTop, size.width, yBottom), bandPaint);

      // Draw limit line
      final limitPaint = Paint()
        ..color = AppTheme.accentYellow.withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1; // dashed?
      double yLimit = center.dy - limit * yScale;
      canvas.drawLine(
        Offset(20, yLimit),
        Offset(size.width, yLimit),
        limitPaint,
      );
    }

    // Plot points 1..n
    for (int i = 1; i <= n; i++) {
      double val = getValue(i);
      double x = 20 + i * xScale;
      double y = center.dy - val * yScale;

      Color c = pointPaint.color;
      if (showEpsilon) {
        if ((val - limit).abs() < epsilon) {
          c = AppTheme.accentGreen;
        } else {
          c = AppTheme.accentRed;
        }
      }

      // Highlight current
      if (i == n) {
        canvas.drawCircle(Offset(x, y), 6, Paint()..color = Colors.white);
      }

      canvas.drawPoints(
        PointMode.points,
        [Offset(x, y)],
        Paint()
          ..color = c
          ..strokeWidth = 5
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SequenceGraphPainter oldDelegate) {
    return oldDelegate.n != n ||
        oldDelegate.epsilon != epsilon ||
        oldDelegate.showEpsilon != showEpsilon ||
        oldDelegate.limit != limit;
  }
}
