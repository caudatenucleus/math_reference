// Lorenz Attractor Screen
// Interactive 3D chaos theory visualization

import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/animated_background.dart';
import '../../widgets/parameter_slider.dart';

class LorenzAttractorScreen extends StatefulWidget {
  const LorenzAttractorScreen({super.key});

  @override
  State<LorenzAttractorScreen> createState() => _LorenzAttractorScreenState();
}

class _LorenzAttractorScreenState extends State<LorenzAttractorScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  // Lorenz parameters
  double _sigma = 10.0;
  double _rho = 28.0;
  double _beta = 8.0 / 3.0;

  // View rotation
  double _rotationX = 0.3;
  double _rotationZ = 0.0;
  double _zoom = 1.0;

  bool _running = true;
  final bool _showTrail = true;
  final int _trailLength = 500;

  final List<List<double>> _points = [];
  List<double> _currentPoint = [1.0, 1.0, 1.0];

  final double _dt = 0.005;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(
            vsync: this,
            duration: const Duration(seconds: 3600),
          )
          ..addListener(_tick)
          ..repeat();

    // Initialize with some points
    for (int i = 0; i < 100; i++) {
      _step();
    }
  }

  void _tick() {
    if (!_running) return;
    setState(() {
      for (int i = 0; i < 5; i++) {
        _step();
      }
      _rotationZ += 0.001; // Slow auto-rotate
    });
  }

  void _step() {
    final x = _currentPoint[0];
    final y = _currentPoint[1];
    final z = _currentPoint[2];

    // Lorenz equations
    final dx = _sigma * (y - x);
    final dy = x * (_rho - z) - y;
    final dz = x * y - _beta * z;

    _currentPoint = [x + dx * _dt, y + dy * _dt, z + dz * _dt];

    _points.add(List.from(_currentPoint));
    if (_points.length > _trailLength) {
      _points.removeAt(0);
    }
  }

  void _reset() {
    setState(() {
      _points.clear();
      _currentPoint = [1.0 + math.Random().nextDouble() * 0.01, 1.0, 1.0];
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBackground(
        category: 'calculus',
        child: SafeArea(
          child: Column(
            children: [
              // Header
              _buildHeader(),

              // Lorenz visualization
              Expanded(
                flex: 3,
                child: GestureDetector(
                  onScaleUpdate: (details) {
                    setState(() {
                      _rotationZ += details.focalPointDelta.dx * 0.01;
                      _rotationX += details.focalPointDelta.dy * 0.01;
                      _zoom = (_zoom * details.scale).clamp(0.5, 3.0);
                    });
                  },
                  child: Container(
                    margin: const EdgeInsets.all(12),
                    decoration: AppTheme.glassCard(
                      borderColor: AppTheme.accentPurple,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(20),
                      child: CustomPaint(
                        painter: _LorenzPainter(
                          points: _points,
                          rotationX: _rotationX,
                          rotationZ: _rotationZ,
                          zoom: _zoom,
                          showTrail: _showTrail,
                        ),
                        size: Size.infinite,
                      ),
                    ),
                  ),
                ),
              ),

              // Info card
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 12),
                padding: const EdgeInsets.all(12),
                decoration: AppTheme.glassCard(
                  borderColor: AppTheme.accentYellow,
                ),
                child: Column(
                  children: [
                    Text(
                      'dx/dt = σ(y-x)  •  dy/dt = x(ρ-z)-y  •  dz/dt = xy-βz',
                      style: AppTheme.mathFont.copyWith(
                        fontSize: 11,
                        color: AppTheme.accentYellow,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '"The Butterfly Effect" - Tiny changes in initial conditions '
                      'lead to wildly different outcomes.',
                      style: AppTheme.bodyMedium.copyWith(fontSize: 10),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Controls
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                height: 140,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      ParameterSlider(
                        label: 'σ (Sigma)',
                        value: _sigma,
                        min: 1,
                        max: 20,
                        accentColor: AppTheme.accentCyan,
                        onChanged: (v) => setState(() => _sigma = v),
                      ),
                      const SizedBox(height: 6),
                      ParameterSlider(
                        label: 'ρ (Rho)',
                        value: _rho,
                        min: 1,
                        max: 50,
                        accentColor: AppTheme.accentPink,
                        onChanged: (v) => setState(() => _rho = v),
                      ),
                      const SizedBox(height: 6),
                      ParameterSlider(
                        label: 'β (Beta)',
                        value: _beta,
                        min: 0.1,
                        max: 5,
                        accentColor: AppTheme.accentGreen,
                        onChanged: (v) => setState(() => _beta = v),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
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
                Text('🦋 Lorenz Attractor', style: AppTheme.headingSmall),
                Text(
                  'Chaos Theory - Deterministic but unpredictable',
                  style: AppTheme.bodyMedium.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => setState(() => _running = !_running),
            icon: Icon(
              _running ? Icons.pause : Icons.play_arrow,
              color: AppTheme.accentPurple,
            ),
          ),
          IconButton(
            onPressed: _reset,
            icon: const Icon(Icons.refresh, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}

class _LorenzPainter extends CustomPainter {
  final List<List<double>> points;
  final double rotationX;
  final double rotationZ;
  final double zoom;
  final bool showTrail;

  _LorenzPainter({
    required this.points,
    required this.rotationX,
    required this.rotationZ,
    required this.zoom,
    required this.showTrail,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final scale = size.width / 80 * zoom;

    // Transform and project points
    List<Offset> projected = [];
    for (final p in points) {
      final pt = _project(p[0], p[1], p[2], scale, cx, cy);
      projected.add(pt);
    }

    // Draw trail
    if (showTrail && projected.length > 1) {
      for (int i = 1; i < projected.length; i++) {
        final alpha = i / projected.length;
        final color = Color.lerp(
          AppTheme.accentCyan,
          AppTheme.accentPurple,
          alpha,
        )!.withValues(alpha: alpha * 0.8);

        canvas.drawLine(
          projected[i - 1],
          projected[i],
          Paint()
            ..color = color
            ..strokeWidth = 1 + alpha,
        );
      }
    }

    // Draw current point
    if (projected.isNotEmpty) {
      final last = projected.last;
      canvas.drawCircle(last, 6, Paint()..color = AppTheme.accentPink);
      canvas.drawCircle(
        last,
        10,
        Paint()
          ..color = AppTheme.accentPink.withValues(alpha: 0.3)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }

    // Draw axes
    _drawAxes(canvas, size, cx, cy, scale);
  }

  Offset _project(
    double x,
    double y,
    double z,
    double scale,
    double cx,
    double cy,
  ) {
    // Rotate around X axis
    final cosX = math.cos(rotationX);
    final sinX = math.sin(rotationX);
    final y1 = y * cosX - z * sinX;
    final z1 = y * sinX + z * cosX;

    // Rotate around Z axis
    final cosZ = math.cos(rotationZ);
    final sinZ = math.sin(rotationZ);
    final x2 = x * cosZ - y1 * sinZ;
    final y2 = x * sinZ + y1 * cosZ;

    // Simple perspective projection
    final perspective = 1.0 + z1 / 100;
    return Offset(cx + x2 * scale / perspective, cy - y2 * scale / perspective);
  }

  void _drawAxes(Canvas canvas, Size size, double cx, double cy, double scale) {
    final axisLength = 20.0;
    final origin = _project(0, 0, 0, scale, cx, cy);

    final xEnd = _project(axisLength, 0, 0, scale, cx, cy);
    final yEnd = _project(0, axisLength, 0, scale, cx, cy);
    final zEnd = _project(0, 0, axisLength, scale, cx, cy);

    canvas.drawLine(
      origin,
      xEnd,
      Paint()
        ..color = Colors.red.withValues(alpha: 0.5)
        ..strokeWidth = 1,
    );
    canvas.drawLine(
      origin,
      yEnd,
      Paint()
        ..color = Colors.green.withValues(alpha: 0.5)
        ..strokeWidth = 1,
    );
    canvas.drawLine(
      origin,
      zEnd,
      Paint()
        ..color = Colors.blue.withValues(alpha: 0.5)
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant _LorenzPainter old) => true;
}
