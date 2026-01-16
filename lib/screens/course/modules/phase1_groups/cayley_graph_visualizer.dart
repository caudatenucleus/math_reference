import 'dart:math';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class CayleyGraphVisualizer extends StatefulWidget {
  const CayleyGraphVisualizer({super.key});

  @override
  State<CayleyGraphVisualizer> createState() => _CayleyGraphVisualizerState();
}

class _CayleyGraphVisualizerState extends State<CayleyGraphVisualizer>
    with SingleTickerProviderStateMixin {
  // State
  int _order = 4;
  double _rotationAngle = 0.0;
  int? _selectedNodeIndex;

  // Animation
  late AnimationController _autoRotateController;

  @override
  void initState() {
    super.initState();
    _autoRotateController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _autoRotateController.dispose();
    super.dispose();
  }

  void _handlePanUpdate(DragUpdateDetails details) {
    setState(() {
      // Stop auto-rotation when user interacts
      if (_autoRotateController.isAnimating) {
        _autoRotateController.stop();
      }
      _rotationAngle += details.delta.dx * 0.01;
    });
  }

  void _handleTapDown(TapDownDetails details, Size size) {
    if (_autoRotateController.isAnimating) {
      _autoRotateController.stop();
    }

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.height * 0.35;

    // Check collision with nodes
    for (int i = 0; i < _order; i++) {
      final baseAngle = (2 * pi * i / _order) - (pi / 2);
      final angle =
          baseAngle +
          _rotationAngle +
          (_autoRotateController.isAnimating
              ? _autoRotateController.value * 2 * pi
              : 0);

      final nodePos = Offset(
        center.dx + radius * 0.9 * cos(angle),
        center.dy + radius * 0.9 * sin(angle),
      );

      if ((details.localPosition - nodePos).distance < 25) {
        // Hit radius
        setState(() {
          _selectedNodeIndex = i;
        });
        return;
      }
    }

    // Deselect if clicked empty space
    setState(() {
      _selectedNodeIndex = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accentCyan.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          // Graph Area
          SizedBox(
            height: 300,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return GestureDetector(
                  onPanUpdate: _handlePanUpdate,
                  onTapDown: (details) =>
                      _handleTapDown(details, constraints.biggest),
                  child: AnimatedBuilder(
                    animation: _autoRotateController,
                    builder: (context, child) {
                      return CustomPaint(
                        size: Size.infinite,
                        painter: _CayleyGraphPainter(
                          order: _order,
                          rotation:
                              _rotationAngle +
                              (_autoRotateController.isAnimating
                                  ? _autoRotateController.value * 2 * pi
                                  : 0),
                          selectedNodeIndex: _selectedNodeIndex,
                          accentColor: AppTheme.accentCyan,
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          ),

          // Controls & Info
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surfaceDark.withValues(alpha: 0.5),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(16),
              ),
            ),
            child: Column(
              children: [
                // Info Panel
                if (_selectedNodeIndex != null)
                  _buildNodeInfo()
                else
                  Text(
                    'Cyclic Group C$_order\nGenerator: Rotation by ${360 ~/ _order}°',
                    textAlign: TextAlign.center,
                    style: AppTheme.bodyMedium,
                  ),

                const SizedBox(height: 16),

                // Slider
                Row(
                  children: [
                    Text('Order: $_order', style: AppTheme.bodyMedium),
                    Expanded(
                      child: Slider(
                        value: _order.toDouble(),
                        min: 3,
                        max: 12,
                        divisions: 9,
                        activeColor: AppTheme.accentCyan,
                        onChanged: (val) {
                          setState(() {
                            _order = val.toInt();
                            _selectedNodeIndex = null;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                Text(
                  '(Drag to rotate, Tap nodes for info)',
                  style: AppTheme.bodyMedium.copyWith(
                    fontSize: 10,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNodeInfo() {
    final element = _selectedNodeIndex == 0 ? 'e' : 'a^$_selectedNodeIndex';
    // Calculate inverse: g * g^-1 = e. In Cn, i + inv = 0 mod n -> inv = (n - i) mod n
    final inverseIndex = (_order - _selectedNodeIndex!) % _order;
    final inverse = inverseIndex == 0 ? 'e' : 'a^$inverseIndex';

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _infoItem('Element', element),
        const Icon(Icons.arrow_right_alt, color: AppTheme.textSecondary),
        _infoItem('Inverse', inverse),
      ],
    );
  }

  Widget _infoItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: AppTheme.bodyMedium.copyWith(fontSize: 10)),
        Text(
          value,
          style: AppTheme.headingSmall.copyWith(color: AppTheme.accentCyan),
        ),
      ],
    );
  }
}

class _CayleyGraphPainter extends CustomPainter {
  final int order;
  final double rotation;
  final int? selectedNodeIndex;
  final Color accentColor;

  _CayleyGraphPainter({
    required this.order,
    required this.rotation,
    required this.selectedNodeIndex,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final Paint linePaint = Paint()
      ..color = accentColor.withValues(alpha: 0.5)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final Paint arrowPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.fill;

    final Paint nodePaint = Paint()
      ..color = AppTheme.surfaceDark
      ..style = PaintingStyle.fill;

    final Paint selectedNodePaint = Paint()
      ..color = AppTheme.accentPurple
      ..style = PaintingStyle.fill;

    final Paint nodeBorderPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.height * 0.35;

    // Calculate node positions
    final List<Offset> currentNodes = [];
    for (int i = 0; i < order; i++) {
      final baseAngle = (2 * pi * i / order) - (pi / 2);
      final angle = baseAngle + rotation;

      currentNodes.add(
        Offset(
          center.dx + radius * 0.9 * cos(angle),
          center.dy + radius * 0.9 * sin(angle),
        ),
      );
    }

    // Draw Edges (Generator 'a')
    for (int i = 0; i < order; i++) {
      final start = currentNodes[i];
      final end = currentNodes[(i + 1) % order];

      canvas.drawLine(start, end, linePaint);

      // Draw arrow head
      final midPoint = Offset((start.dx + end.dx) / 2, (start.dy + end.dy) / 2);
      final direction = (end - start).direction;

      final path = Path();
      path.moveTo(
        midPoint.dx + 6 * cos(direction),
        midPoint.dy + 6 * sin(direction),
      );
      path.lineTo(
        midPoint.dx - 6 * cos(direction - 0.5),
        midPoint.dy - 6 * sin(direction - 0.5),
      );
      path.lineTo(
        midPoint.dx - 6 * cos(direction + 0.5),
        midPoint.dy - 6 * sin(direction + 0.5),
      );
      path.close();
      canvas.drawPath(path, arrowPaint);
    }

    // Draw Nodes
    for (int i = 0; i < order; i++) {
      final isSelected = i == selectedNodeIndex;
      final radius = isSelected ? 20.0 : 16.0;

      canvas.drawCircle(
        currentNodes[i],
        radius,
        isSelected ? selectedNodePaint : nodePaint,
      );
      canvas.drawCircle(currentNodes[i], radius, nodeBorderPaint);

      // Label
      final label = i == 0 ? 'e' : 'a${i == 1 ? "" : (i > 9 ? "" : "^$i")}';

      final TextSpan span = TextSpan(
        text: label,
        style: TextStyle(
          color: isSelected ? Colors.white : accentColor,
          fontWeight: FontWeight.bold,
          fontSize: isSelected ? 14 : 12,
        ),
      );
      final TextPainter tp = TextPainter(
        text: span,
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      );
      tp.layout();
      tp.paint(canvas, currentNodes[i] - Offset(tp.width / 2, tp.height / 2));
    }
  }

  @override
  bool shouldRepaint(covariant _CayleyGraphPainter oldDelegate) {
    return oldDelegate.rotation != rotation ||
        oldDelegate.order != order ||
        oldDelegate.selectedNodeIndex != selectedNodeIndex;
  }
}
