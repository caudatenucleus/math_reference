// Shader Demo Screen - Visual Engine Showcase
// Demonstrates the bioluminescent aesthetic with interactive controls

import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/shaders/shader_manager.dart';
import '../../widgets/parameter_slider.dart';

class ShaderDemoScreen extends StatefulWidget {
  const ShaderDemoScreen({super.key});

  @override
  State<ShaderDemoScreen> createState() => _ShaderDemoScreenState();
}

class _ShaderDemoScreenState extends State<ShaderDemoScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  double _fieldStrength = 1.0;
  double _flowSpeed = 1.0;
  double _zoom = 1.0;
  Offset _pan = Offset.zero;
  Color _accentColor = AppTheme.accentCyan;
  bool _showControls = true;

  final List<Color> _colorOptions = [
    AppTheme.accentCyan,
    AppTheme.accentPurple,
    AppTheme.accentGreen,
    AppTheme.accentPink,
    AppTheme.accentOrange,
    AppTheme.accentYellow,
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3600),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Shader Canvas (full screen)
          GestureDetector(
            onScaleUpdate: (details) {
              setState(() {
                _zoom = (_zoom * details.scale).clamp(0.5, 5.0);
                _pan += details.focalPointDelta * 0.01;
              });
            },
            onDoubleTap: () {
              setState(() {
                _zoom = 1.0;
                _pan = Offset.zero;
              });
            },
            onTap: () {
              setState(() => _showControls = !_showControls);
            },
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return CustomPaint(
                  painter: BioluminescentPainter(
                    time: _controller.value * 60,
                    shader: null, // Use fallback for now
                    zoom: _zoom,
                    pan: _pan,
                    accentColor: _accentColor,
                    fieldStrength: _fieldStrength,
                    flowSpeed: _flowSpeed,
                  ),
                  size: Size.infinite,
                );
              },
            ),
          ),

          // Overlay UI
          SafeArea(
            child: Column(
              children: [
                // Header
                _buildHeader(),

                const Spacer(),

                // Controls (collapsible)
                if (_showControls) _buildControls(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.cardDark.withValues(alpha: 0.7),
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
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: AppTheme.cardDark.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bioluminescent Engine',
                    style: AppTheme.headingSmall.copyWith(fontSize: 16),
                  ),
                  Text(
                    'The Cinema of Mathematics',
                    style: AppTheme.bodyMedium.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: () => setState(() => _showControls = !_showControls),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.cardDark.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                _showControls ? Icons.visibility_off : Icons.visibility,
                color: AppTheme.textPrimary,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardDark.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _accentColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Color picker
          Row(
            children: [
              Text(
                'Color',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
              ),
              const Spacer(),
              ..._colorOptions.map(
                (c) => GestureDetector(
                  onTap: () => setState(() => _accentColor = c),
                  child: Container(
                    margin: const EdgeInsets.only(left: 8),
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: _accentColor == c
                          ? Border.all(color: Colors.white, width: 2)
                          : null,
                    ),
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Field Strength
          ParameterSlider(
            label: 'Field Strength',
            value: _fieldStrength,
            min: 0.1,
            max: 3.0,
            accentColor: _accentColor,
            onChanged: (v) => setState(() => _fieldStrength = v),
          ),

          const SizedBox(height: 8),

          // Flow Speed
          ParameterSlider(
            label: 'Flow Speed',
            value: _flowSpeed,
            min: 0.1,
            max: 3.0,
            accentColor: _accentColor,
            onChanged: (v) => setState(() => _flowSpeed = v),
          ),

          const SizedBox(height: 16),

          // Info row
          Row(
            children: [
              Icon(Icons.touch_app, color: AppTheme.textSecondary, size: 14),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Pinch to zoom • Drag to pan • Double-tap to reset',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 10),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
