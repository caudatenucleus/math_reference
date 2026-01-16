import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/animated_background.dart';
import '../../widgets/parameter_slider.dart';

/// Interactive Volumes of Solids - Disc, Washer, and Shell methods
class VolumesVisualizerScreen extends StatefulWidget {
  const VolumesVisualizerScreen({super.key});

  @override
  State<VolumesVisualizerScreen> createState() =>
      _VolumesVisualizerScreenState();
}

class _VolumesVisualizerScreenState extends State<VolumesVisualizerScreen>
    with SingleTickerProviderStateMixin {
  int _methodIndex = 0;
  int _functionIndex = 0;
  double _rotationAngle = 0;
  int _slices = 8;
  bool _animate = false;
  late AnimationController _animController;

  final List<String> _methods = ['Disc', 'Washer', 'Shell'];

  final List<_VolumeFunction> _functions = [
    _VolumeFunction(
      name: 'y = √x',
      f: (x) => math.sqrt(x.clamp(0, 10)),
      inner: null,
      a: 0,
      b: 4,
      volume: 8 * math.pi, // π∫₀⁴ x dx = 8π
    ),
    _VolumeFunction(
      name: 'y = x²',
      f: (x) => x * x,
      inner: null,
      a: 0,
      b: 2,
      volume: 32 * math.pi / 5, // π∫₀² x⁴ dx
    ),
    _VolumeFunction(
      name: 'y = 2 - x² (washer)',
      f: (x) => (2 - x * x).clamp(0, 10),
      inner: (x) => 0.5,
      a: 0,
      b: 1.2,
      volume: 2.5 * math.pi,
    ),
    _VolumeFunction(
      name: 'y = sin(x)',
      f: (x) => math.sin(x).clamp(0, 1),
      inner: null,
      a: 0,
      b: math.pi,
      volume: math.pi * math.pi / 2,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _animController =
        AnimationController(vsync: this, duration: const Duration(seconds: 4))
          ..addListener(() {
            if (_animate) {
              setState(
                () => _rotationAngle = _animController.value * 2 * math.pi,
              );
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

  @override
  Widget build(BuildContext context) {
    final func = _functions[_functionIndex];
    final method = _methods[_methodIndex];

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
                            'Volumes of Revolution',
                            style: AppTheme.headingSmall,
                          ),
                          Text(
                            'Disc, washer & shell methods',
                            style: AppTheme.bodyMedium.copyWith(fontSize: 11),
                          ),
                        ],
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

                const SizedBox(height: 12),

                // Method selector
                Row(
                  children: List.generate(_methods.length, (i) {
                    final isSelected = i == _methodIndex;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _methodIndex = i),
                        child: Container(
                          margin: EdgeInsets.only(right: i < 2 ? 8 : 0),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppTheme.accentPurple.withValues(alpha: 0.2)
                                : AppTheme.cardDark.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? AppTheme.accentPurple
                                  : AppTheme.textSecondary.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              _methods[i],
                              style: TextStyle(
                                color: isSelected
                                    ? AppTheme.accentPurple
                                    : AppTheme.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),

                const SizedBox(height: 12),

                // Function selector
                SizedBox(
                  height: 36,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _functions.length,
                    itemBuilder: (context, index) {
                      final isSelected = index == _functionIndex;
                      return GestureDetector(
                        onTap: () => setState(() => _functionIndex = index),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? AppTheme.accentCyan.withValues(alpha: 0.2)
                                : AppTheme.cardDark.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isSelected
                                  ? AppTheme.accentCyan
                                  : AppTheme.textSecondary.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Text(
                            _functions[index].name,
                            style: TextStyle(
                              color: isSelected
                                  ? AppTheme.accentCyan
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

                // 3D-ish visualization
                Container(
                  height: 250,
                  decoration: AppTheme.glassCard(
                    borderColor: AppTheme.accentPink,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: CustomPaint(
                      painter: _VolumePainter(
                        f: func.f,
                        inner: func.inner,
                        a: func.a,
                        b: func.b,
                        method: method,
                        rotationAngle: _rotationAngle,
                        slices: _slices,
                      ),
                      size: Size.infinite,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                // Formula and values
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: AppTheme.glassCard(
                    borderColor: AppTheme.accentYellow,
                  ),
                  child: Column(
                    children: [
                      Text(
                        '$method Method Formula',
                        style: AppTheme.headingSmall.copyWith(
                          fontSize: 13,
                          color: AppTheme.accentYellow,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _getFormula(method),
                        style: AppTheme.mathFont.copyWith(fontSize: 14),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.accentGreen.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Volume ≈ ${func.volume.toStringAsFixed(3)}',
                          style: AppTheme.mathFont.copyWith(
                            fontSize: 16,
                            color: AppTheme.accentGreen,
                          ),
                        ),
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
                      Row(
                        children: [
                          const Text(
                            'Slices: ',
                            style: TextStyle(
                              color: AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                          Expanded(
                            child: Slider(
                              value: _slices.toDouble(),
                              min: 4,
                              max: 24,
                              divisions: 20,
                              activeColor: AppTheme.accentPink,
                              onChanged: (v) =>
                                  setState(() => _slices = v.round()),
                            ),
                          ),
                          Text('$_slices', style: AppTheme.mathFont),
                        ],
                      ),
                      ParameterSlider(
                        label: 'Rotation (drag to rotate 3D view)',
                        value: _rotationAngle,
                        min: 0,
                        max: 2 * math.pi,
                        accentColor: AppTheme.accentCyan,
                        onChanged: (v) => setState(() => _rotationAngle = v),
                      ),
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
                          _getExplanation(method),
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

  String _getFormula(String method) {
    switch (method) {
      case 'Disc':
        return 'V = π ∫[a,b] [f(x)]² dx';
      case 'Washer':
        return 'V = π ∫[a,b] ([R(x)]² - [r(x)]²) dx';
      case 'Shell':
        return 'V = 2π ∫[a,b] x·f(x) dx';
      default:
        return '';
    }
  }

  String _getExplanation(String method) {
    switch (method) {
      case 'Disc':
        return 'Stack circular discs. Each disc has radius f(x) and thickness dx.';
      case 'Washer':
        return 'Like discs, but with a hole! Subtract inner radius from outer.';
      case 'Shell':
        return 'Stack cylindrical shells. Each shell has radius x and height f(x).';
      default:
        return '';
    }
  }
}

class _VolumeFunction {
  final String name;
  final double Function(double) f;
  final double Function(double)? inner;
  final double a, b, volume;

  const _VolumeFunction({
    required this.name,
    required this.f,
    required this.inner,
    required this.a,
    required this.b,
    required this.volume,
  });
}

class _VolumePainter extends CustomPainter {
  final double Function(double) f;
  final double Function(double)? inner;
  final double a, b, rotationAngle;
  final int slices;
  final String method;

  _VolumePainter({
    required this.f,
    required this.inner,
    required this.a,
    required this.b,
    required this.method,
    required this.rotationAngle,
    required this.slices,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final centerX = size.width / 2;
    final centerY = size.height * 0.7;
    final scaleX = size.width / 8;
    final scaleY = size.height / 5;

    // Axes
    canvas.drawLine(
      Offset(20, centerY),
      Offset(size.width - 20, centerY),
      Paint()..color = AppTheme.textSecondary.withValues(alpha: 0.3),
    );
    canvas.drawLine(
      Offset(centerX, 20),
      Offset(centerX, size.height - 20),
      Paint()..color = AppTheme.textSecondary.withValues(alpha: 0.3),
    );

    // Draw rotating ellipses to simulate 3D
    final perspectiveScale = math.cos(rotationAngle) * 0.5 + 0.5;

    if (method == 'Disc' || method == 'Washer') {
      // Draw discs/washers
      final dx = (b - a) / slices;
      for (int i = 0; i < slices; i++) {
        final x = a + (i + 0.5) * dx;
        final y = f(x);
        final innerY = inner != null ? inner!(x) : 0;

        final px = centerX + x * scaleX;
        final radius = y * scaleY;
        final innerRadius = innerY * scaleY;

        // Draw ellipse (flattened based on rotation)
        final ellipseHeight = radius * perspectiveScale;

        // Outer ellipse
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(px, centerY - radius / 2),
            width: dx * scaleX * 0.8,
            height: ellipseHeight,
          ),
          Paint()..color = AppTheme.accentPink.withValues(alpha: 0.3),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(px, centerY - radius / 2),
            width: dx * scaleX * 0.8,
            height: ellipseHeight,
          ),
          Paint()
            ..color = AppTheme.accentPink
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1,
        );

        // Inner ellipse for washer
        if (method == 'Washer' && innerRadius > 0) {
          canvas.drawOval(
            Rect.fromCenter(
              center: Offset(px, centerY - innerRadius / 2),
              width: dx * scaleX * 0.6,
              height: innerRadius * perspectiveScale,
            ),
            Paint()..color = AppTheme.cardDark,
          );
        }
      }
    } else {
      // Shell method - draw cylindrical shells
      final dx = (b - a) / slices;
      for (int i = 0; i < slices; i++) {
        final x = a + (i + 0.5) * dx;
        final y = f(x);

        final shellRadius = x * scaleX * 0.8;
        final shellHeight = y * scaleY;

        // Draw shell as ellipse + vertical lines
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(centerX, centerY - shellHeight),
            width: shellRadius * 2,
            height: shellRadius * perspectiveScale * 0.3,
          ),
          Paint()..color = AppTheme.accentCyan.withValues(alpha: 0.2),
        );
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(centerX, centerY - shellHeight),
            width: shellRadius * 2,
            height: shellRadius * perspectiveScale * 0.3,
          ),
          Paint()
            ..color = AppTheme.accentCyan
            ..style = PaintingStyle.stroke,
        );
      }
    }

    // Draw the function curve
    final path = Path();
    bool started = false;
    for (double x = a; x <= b; x += 0.05) {
      final y = f(x);
      final px = centerX + x * scaleX;
      final py = centerY - y * scaleY;
      if (!started) {
        path.moveTo(px, py);
        started = true;
      } else {
        path.lineTo(px, py);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppTheme.accentGreen
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _VolumePainter old) =>
      old.rotationAngle != rotationAngle ||
      old.slices != slices ||
      old.method != method;
}
