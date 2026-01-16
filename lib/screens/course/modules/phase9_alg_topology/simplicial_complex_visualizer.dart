import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

/// Interactive visualizer for simplicial complexes and homology.
/// Shows how to compute holes by counting cycles and boundaries.
class SimplicialComplexVisualizer extends StatefulWidget {
  const SimplicialComplexVisualizer({super.key});

  @override
  State<SimplicialComplexVisualizer> createState() =>
      _SimplicialComplexVisualizerState();
}

class _SimplicialComplexVisualizerState
    extends State<SimplicialComplexVisualizer> {
  // Vertices
  final List<Offset> _vertices = [
    const Offset(0.5, 0.2), // 0: Top
    const Offset(0.2, 0.7), // 1: Bottom-left
    const Offset(0.8, 0.7), // 2: Bottom-right
    const Offset(0.5, 0.55), // 3: Center
  ];

  // Edges (pairs of vertex indices)
  final Set<List<int>> _edges = {
    [0, 1], [1, 2], [0, 2], // Outer triangle
    [0, 3], [1, 3], [2, 3], // Inner edges
  };

  // Faces (triples of vertex indices)
  final Set<List<int>> _faces = {};

  final bool _showLabels = true;

  int get _numVertices => _vertices.length;
  int get _numEdges => _edges.length;
  int get _numFaces => _faces.length;

  // Euler characteristic
  int get _eulerCharacteristic => _numVertices - _numEdges + _numFaces;

  // Betti numbers (simplified)
  int get _b0 => 1; // Assuming connected
  int get _b1 => _numEdges - _numVertices + _b0 - _numFaces; // 1-holes

  void _toggleFace(int a, int b, int c) {
    final face = [a, b, c]..sort();
    final exists = _faces.any(
      (f) => f[0] == face[0] && f[1] == face[1] && f[2] == face[2],
    );

    setState(() {
      if (exists) {
        _faces.removeWhere(
          (f) => f[0] == face[0] && f[1] == face[1] && f[2] == face[2],
        );
      } else {
        _faces.add(face);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accentPink.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          // Visualization
          SizedBox(
            height: 250,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return GestureDetector(
                  onTapDown: (details) {
                    // Check if tapping on a potential face
                    final pos = details.localPosition;
                    final w = constraints.maxWidth;
                    final h = constraints.maxHeight;

                    // Check center of outer triangle
                    final centerOuter = Offset(
                      (_vertices[0].dx + _vertices[1].dx + _vertices[2].dx) /
                          3 *
                          w,
                      (_vertices[0].dy + _vertices[1].dy + _vertices[2].dy) /
                          3 *
                          h,
                    );

                    if ((pos - centerOuter).distance < 30) {
                      _toggleFace(0, 1, 2);
                    }
                  },
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                    child: CustomPaint(
                      size: Size.infinite,
                      painter: _SimplicialPainter(
                        vertices: _vertices,
                        edges: _edges,
                        faces: _faces,
                        showLabels: _showLabels,
                      ),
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
                Text('Simplicial Complex', style: AppTheme.headingSmall),
                const SizedBox(height: 8),

                // Counts
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildCountChip('V', _numVertices, Colors.cyan),
                    _buildCountChip('E', _numEdges, Colors.orange),
                    _buildCountChip('F', _numFaces, Colors.green),
                  ],
                ),

                const SizedBox(height: 12),

                // Euler characteristic
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.accentPink.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    children: [
                      Text(
                        'χ = V - E + F = $_eulerCharacteristic',
                        style: AppTheme.bodyMedium.copyWith(
                          color: AppTheme.accentPink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'H₀ ≅ ℤ (connected), H₁ ≅ ℤ^$_b1 ($_b1 hole${_b1 != 1 ? "s" : ""})',
                        style: AppTheme.bodyMedium.copyWith(
                          color: Colors.white70,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  'Tap the center of the triangle to fill/unfill it!',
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

  Widget _buildCountChip(String label, int value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$label = $value',
        style: AppTheme.bodyMedium.copyWith(color: color),
      ),
    );
  }
}

class _SimplicialPainter extends CustomPainter {
  final List<Offset> vertices;
  final Set<List<int>> edges;
  final Set<List<int>> faces;
  final bool showLabels;

  _SimplicialPainter({
    required this.vertices,
    required this.edges,
    required this.faces,
    required this.showLabels,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Convert normalized coords to screen coords
    List<Offset> screenVerts = vertices
        .map((v) => Offset(v.dx * size.width, v.dy * size.height))
        .toList();

    // Draw faces
    for (final face in faces) {
      final path = Path()
        ..moveTo(screenVerts[face[0]].dx, screenVerts[face[0]].dy)
        ..lineTo(screenVerts[face[1]].dx, screenVerts[face[1]].dy)
        ..lineTo(screenVerts[face[2]].dx, screenVerts[face[2]].dy)
        ..close();

      canvas.drawPath(
        path,
        Paint()..color = AppTheme.accentGreen.withValues(alpha: 0.3),
      );
    }

    // Draw edges
    for (final edge in edges) {
      canvas.drawLine(
        screenVerts[edge[0]],
        screenVerts[edge[1]],
        Paint()
          ..color = AppTheme.accentOrange
          ..strokeWidth = 3,
      );
    }

    // Draw vertices
    for (int i = 0; i < screenVerts.length; i++) {
      canvas.drawCircle(
        screenVerts[i],
        10,
        Paint()..color = AppTheme.accentCyan,
      );

      if (showLabels) {
        final textPainter = TextPainter(
          text: TextSpan(
            text: '$i',
            style: const TextStyle(
              color: Colors.black,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        textPainter.paint(
          canvas,
          screenVerts[i] -
              Offset(textPainter.width / 2, textPainter.height / 2),
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SimplicialPainter oldDelegate) {
    return oldDelegate.faces.length != faces.length;
  }
}
