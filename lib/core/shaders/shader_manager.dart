// Antigravity Math Engine - Shader Manager
// Manages FragmentProgram loading and uniform binding for mathematical visualizations

import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// Manages loading and caching of GLSL fragment shaders
class ShaderManager {
  static final ShaderManager _instance = ShaderManager._internal();
  factory ShaderManager() => _instance;
  ShaderManager._internal();

  final Map<String, ui.FragmentProgram> _programs = {};

  /// Load a shader from assets
  Future<ui.FragmentProgram> loadShader(String name) async {
    if (_programs.containsKey(name)) {
      return _programs[name]!;
    }

    try {
      final program = await ui.FragmentProgram.fromAsset(
        'assets/shaders/$name.frag',
      );
      _programs[name] = program;
      return program;
    } catch (e) {
      debugPrint('Failed to load shader $name: $e');
      rethrow;
    }
  }

  /// Get a shader instance with fresh uniforms
  ui.FragmentShader? getShader(String name) {
    if (!_programs.containsKey(name)) return null;
    return _programs[name]!.fragmentShader();
  }

  /// Preload all aesthetic shaders
  Future<void> preloadAll() async {
    await Future.wait([
      loadShader('bioluminescent'),
      loadShader('crystalline'),
      loadShader('parchment'),
    ]);
  }

  /// Check if shader is loaded
  bool isLoaded(String name) => _programs.containsKey(name);
}

/// Base class for mathematical shader painters
abstract class MathShaderPainter extends CustomPainter {
  final double time;
  final double zoom;
  final Offset pan;
  final Color accentColor;

  MathShaderPainter({
    required this.time,
    this.zoom = 1.0,
    this.pan = Offset.zero,
    this.accentColor = Colors.cyan,
  });

  /// Set common uniforms: resolution, time, zoom, pan
  void setCommonUniforms(ui.FragmentShader shader, Size size) {
    shader.setFloat(0, size.width); // iResolution.x
    shader.setFloat(1, size.height); // iResolution.y
    shader.setFloat(2, time); // iTime
    shader.setFloat(3, zoom); // u_zoom
    shader.setFloat(4, pan.dx); // u_pan.x
    shader.setFloat(5, pan.dy); // u_pan.y
    shader.setFloat(6, accentColor.r); // u_color.r
    shader.setFloat(7, accentColor.g); // u_color.g
    shader.setFloat(8, accentColor.b); // u_color.b
  }
}

/// Painter for the Bioluminescent aesthetic - flowing organic fields
class BioluminescentPainter extends MathShaderPainter {
  final ui.FragmentShader? shader;
  final double fieldStrength;
  final double flowSpeed;

  BioluminescentPainter({
    required super.time,
    required this.shader,
    super.zoom,
    super.pan,
    super.accentColor,
    this.fieldStrength = 1.0,
    this.flowSpeed = 1.0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final shader = this.shader;
    if (shader == null) {
      // Fallback: draw a simple animated gradient
      _paintFallback(canvas, size);
      return;
    }

    setCommonUniforms(shader, size);
    shader.setFloat(9, fieldStrength); // u_field_strength
    shader.setFloat(10, flowSpeed); // u_flow_speed

    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..shader = shader,
    );
  }

  void _paintFallback(Canvas canvas, Size size) {
    // Animated bioluminescent effect without shader
    final cx = size.width / 2;
    final cy = size.height / 2;

    // Draw flowing field lines
    for (int i = 0; i < 12; i++) {
      final angle = (i / 12) * 3.14159 * 2 + time * 0.5;
      final path = Path();

      for (double r = 20; r < size.width * 0.45; r += 3) {
        final wobble = 5 * sin((r + time * 50) / 30);
        final x = cx + r * cos(angle) + wobble * cos(angle + 1.57);
        final y = cy + r * sin(angle) + wobble * sin(angle + 1.57);
        if (r == 20) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }

      final opacity = (0.3 + 0.3 * sin(time * 2 + i)).clamp(0.1, 0.6);
      canvas.drawPath(
        path,
        Paint()
          ..color = accentColor.withValues(alpha: opacity)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
    }

    // Glowing center
    final glowRadius = 30 + 10 * sin(time * 3);
    for (int i = 5; i > 0; i--) {
      canvas.drawCircle(
        Offset(cx, cy),
        glowRadius + i * 10,
        Paint()
          ..color = accentColor.withValues(alpha: 0.1 / i)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
      );
    }
    canvas.drawCircle(Offset(cx, cy), 20, Paint()..color = accentColor);
  }

  double sin(double x) => x.isFinite ? (x - x.floor() - 0.5).abs() * 4 - 1 : 0;
  double cos(double x) => sin(x + 1.57);

  @override
  bool shouldRepaint(covariant BioluminescentPainter old) =>
      old.time != time || old.zoom != zoom || old.pan != pan;
}

/// Widget that renders a shader with animation support
class ShaderCanvas extends StatefulWidget {
  final String shaderName;
  final Color accentColor;
  final double fieldStrength;
  final double flowSpeed;
  final bool animate;

  const ShaderCanvas({
    super.key,
    required this.shaderName,
    this.accentColor = Colors.cyan,
    this.fieldStrength = 1.0,
    this.flowSpeed = 1.0,
    this.animate = true,
  });

  @override
  State<ShaderCanvas> createState() => _ShaderCanvasState();
}

class _ShaderCanvasState extends State<ShaderCanvas>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  ui.FragmentShader? _shader;
  double _zoom = 1.0;
  Offset _pan = Offset.zero;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3600), // 1 hour loop
    )..repeat();

    _loadShader();
  }

  Future<void> _loadShader() async {
    try {
      await ShaderManager().loadShader(widget.shaderName);
      if (mounted) {
        setState(() {
          _shader = ShaderManager().getShader(widget.shaderName);
        });
      }
    } catch (e) {
      // Use fallback rendering
      debugPrint('Shader not available, using fallback: $e');
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onScaleUpdate: (details) {
        setState(() {
          _zoom *= details.scale;
          _pan += details.focalPointDelta;
        });
      },
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return CustomPaint(
            painter: BioluminescentPainter(
              time: widget.animate ? _controller.value * 60 : 0,
              shader: _shader,
              zoom: _zoom,
              pan: _pan,
              accentColor: widget.accentColor,
              fieldStrength: widget.fieldStrength,
              flowSpeed: widget.flowSpeed,
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}
