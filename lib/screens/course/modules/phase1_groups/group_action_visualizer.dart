import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Interactive visualizer for group actions.
/// Shows orbits and stabilizers for D4 acting on vertices of a square.
class GroupActionVisualizer extends StatefulWidget {
  const GroupActionVisualizer({super.key});

  @override
  State<GroupActionVisualizer> createState() => _GroupActionVisualizerState();
}

class _GroupActionVisualizerState extends State<GroupActionVisualizer>
    with SingleTickerProviderStateMixin {
  // D4 acts on vertices {1, 2, 3, 4} of a square
  int _selectedVertex = 1;
  String _selectedElement = 'e'; // Identity

  // D4 elements: e, r, r², r³, s, sr, sr², sr³
  final List<String> _d4Elements = [
    'e',
    'r',
    'r²',
    'r³',
    's',
    'sr',
    'sr²',
    'sr³',
  ];

  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _animation = Tween<double>(
      begin: 0,
      end: 1,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Apply group element to vertex
  int _applyAction(String element, int vertex) {
    // Vertex numbering: 1=top-left, 2=top-right, 3=bottom-right, 4=bottom-left
    // r = 90° clockwise rotation
    // s = reflection across vertical axis

    switch (element) {
      case 'e':
        return vertex;
      case 'r':
        return [2, 3, 4, 1][vertex - 1];
      case 'r²':
        return _applyAction('r', _applyAction('r', vertex));
      case 'r³':
        return _applyAction('r', _applyAction('r²', vertex));
      case 's':
        return [2, 1, 4, 3][vertex - 1]; // Swap 1↔2, 3↔4
      case 'sr':
        return _applyAction('s', _applyAction('r', vertex));
      case 'sr²':
        return _applyAction('s', _applyAction('r²', vertex));
      case 'sr³':
        return _applyAction('s', _applyAction('r³', vertex));
      default:
        return vertex;
    }
  }

  // Compute the orbit of the selected vertex
  Set<int> get _orbit {
    Set<int> orbit = {};
    for (String g in _d4Elements) {
      orbit.add(_applyAction(g, _selectedVertex));
    }
    return orbit;
  }

  // Compute the stabilizer of the selected vertex
  List<String> get _stabilizer {
    return _d4Elements
        .where((g) => _applyAction(g, _selectedVertex) == _selectedVertex)
        .toList();
  }

  void _applyElement(String element) {
    setState(() {
      _selectedElement = element;
    });
    _controller.reset();
    _controller.forward();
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
          // Visualization
          SizedBox(
            height: 260,
            child: AnimatedBuilder(
              animation: _animation,
              builder: (context, child) {
                return ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(16),
                  ),
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _ActionPainter(
                      selectedVertex: _selectedVertex,
                      targetVertex: _applyAction(
                        _selectedElement,
                        _selectedVertex,
                      ),
                      animationProgress: _animation.value,
                      orbit: _orbit,
                    ),
                  ),
                );
              },
            ),
          ),

          // Controls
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
                Text(
                  'D₄ acting on vertices of a square',
                  style: AppTheme.headingSmall,
                ),
                const SizedBox(height: 8),

                // Vertex selector
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text('Select vertex: ', style: AppTheme.bodyMedium),
                    ...List.generate(4, (i) {
                      final v = i + 1;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: ChoiceChip(
                          label: Text('$v'),
                          selected: _selectedVertex == v,
                          onSelected: (_) =>
                              setState(() => _selectedVertex = v),
                          selectedColor: AppTheme.accentCyan,
                          backgroundColor: AppTheme.surfaceDark,
                        ),
                      );
                    }),
                  ],
                ),

                const SizedBox(height: 12),

                // Group element buttons
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _d4Elements.map((g) {
                    return ElevatedButton(
                      onPressed: () => _applyElement(g),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _selectedElement == g
                            ? AppTheme.accentCyan
                            : AppTheme.surfaceDark,
                        foregroundColor: _selectedElement == g
                            ? Colors.black
                            : Colors.white70,
                        minimumSize: const Size(50, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                      child: Text(g),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 12),

                // Orbit-Stabilizer info
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.accentOrange.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Orbit',
                              style: AppTheme.bodyMedium.copyWith(
                                color: AppTheme.accentOrange,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '{${_orbit.toList()..sort()}}',
                              style: AppTheme.bodyMedium,
                            ),
                            Text(
                              '|Orbit| = ${_orbit.length}',
                              style: AppTheme.bodyMedium.copyWith(fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.accentGreen.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'Stabilizer',
                              style: AppTheme.bodyMedium.copyWith(
                                color: AppTheme.accentGreen,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '{${_stabilizer.join(", ")}}',
                              style: AppTheme.bodyMedium.copyWith(fontSize: 11),
                            ),
                            Text(
                              '|Stab| = ${_stabilizer.length}',
                              style: AppTheme.bodyMedium.copyWith(fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                Text(
                  'Orbit-Stabilizer: |D₄| = |Orbit| × |Stab| = ${_orbit.length} × ${_stabilizer.length} = 8 ✓',
                  style: AppTheme.bodyMedium.copyWith(
                    color: Colors.white54,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActionPainter extends CustomPainter {
  final int selectedVertex;
  final int targetVertex;
  final double animationProgress;
  final Set<int> orbit;

  _ActionPainter({
    required this.selectedVertex,
    required this.targetVertex,
    required this.animationProgress,
    required this.orbit,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final squareSize = 120.0;

    // Vertex positions (1=top-left, 2=top-right, 3=bottom-right, 4=bottom-left)
    final vertices = {
      1: center + Offset(-squareSize / 2, -squareSize / 2),
      2: center + Offset(squareSize / 2, -squareSize / 2),
      3: center + Offset(squareSize / 2, squareSize / 2),
      4: center + Offset(-squareSize / 2, squareSize / 2),
    };

    // Draw square
    final squarePath = Path()
      ..moveTo(vertices[1]!.dx, vertices[1]!.dy)
      ..lineTo(vertices[2]!.dx, vertices[2]!.dy)
      ..lineTo(vertices[3]!.dx, vertices[3]!.dy)
      ..lineTo(vertices[4]!.dx, vertices[4]!.dy)
      ..close();

    canvas.drawPath(
      squarePath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.1)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      squarePath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Draw vertices
    for (int v = 1; v <= 4; v++) {
      final pos = vertices[v]!;
      final inOrbit = orbit.contains(v);
      final isSelected = v == selectedVertex;
      final isTarget = v == targetVertex && animationProgress > 0.5;

      Color color = Colors.grey;
      if (isSelected) {
        color = AppTheme.accentCyan;
      }
      if (isTarget) {
        color = AppTheme.accentOrange;
      }
      if (inOrbit && !isSelected && !isTarget) {
        color = AppTheme.accentOrange.withValues(alpha: 0.5);
      }

      canvas.drawCircle(pos, isSelected ? 20 : 16, Paint()..color = color);

      // Label
      final textPainter = TextPainter(
        text: TextSpan(
          text: '$v',
          style: TextStyle(
            color: isSelected || isTarget ? Colors.black : Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        pos - Offset(textPainter.width / 2, textPainter.height / 2),
      );
    }

    // Draw animation arrow
    if (selectedVertex != targetVertex && animationProgress > 0) {
      final startPos = vertices[selectedVertex]!;
      final endPos = vertices[targetVertex]!;
      final currentPos = Offset.lerp(startPos, endPos, animationProgress)!;

      canvas.drawLine(
        startPos,
        currentPos,
        Paint()
          ..color = AppTheme.accentCyan
          ..strokeWidth = 3,
      );

      // Moving dot
      canvas.drawCircle(currentPos, 8, Paint()..color = AppTheme.accentCyan);
    }
  }

  @override
  bool shouldRepaint(covariant _ActionPainter oldDelegate) {
    return oldDelegate.selectedVertex != selectedVertex ||
        oldDelegate.targetVertex != targetVertex ||
        oldDelegate.animationProgress != animationProgress;
  }
}
