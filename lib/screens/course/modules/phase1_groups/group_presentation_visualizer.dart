import 'package:flutter/material.dart';
import 'dart:math';
import '../../../../core/theme/app_theme.dart';

class GroupPresentationVisualizer extends StatefulWidget {
  final String preset; // "D4", "Q8"

  const GroupPresentationVisualizer({super.key, this.preset = "D4"});

  @override
  State<GroupPresentationVisualizer> createState() =>
      _GroupPresentationVisualizerState();
}

class _GroupPresentationVisualizerState
    extends State<GroupPresentationVisualizer> {
  late GroupPresentation _presentation;

  @override
  void initState() {
    super.initState();
    _loadPreset();
  }

  void _loadPreset() {
    if (widget.preset == "D4") {
      _presentation = GroupPresentation(
        name: "Dihedral Group D8 (or D4)",
        generators: ["r", "s"],
        relations: ["r^4 = 1", "s^2 = 1", "srs = r^{-1}"],
        elements: _generateD4Elements(),
        connections: _generateD4Connections(),
      );
    } else if (widget.preset == "Q8") {
      _presentation = GroupPresentation(
        name: "Quaternion Group Q8",
        generators: ["i", "j"],
        relations: ["i^2=j^2=k^2=-1", "ijk = -1"],
        elements: _generateQ8Elements(),
        connections: _generateQ8Connections(),
      );
    } else if (widget.preset == "S3") {
      _presentation = GroupPresentation(
        name: "Symmetric Group S3",
        generators: ["r", "s"],
        relations: ["r^3 = 1", "s^2 = 1", "srs = r^{-1}"],
        elements: _generateS3Elements(),
        connections: _generateS3Connections(),
      );
    } else if (widget.preset == "Z6") {
      _presentation = GroupPresentation(
        name: "Cyclic Group Z/6Z",
        generators: ["1"],
        relations: ["1^6 = 0"],
        elements: _generateZ6Elements(),
        connections: _generateZ6Connections(),
      );
    } else if (widget.preset == "Z8") {
      _presentation = GroupPresentation(
        name: "Cyclic Group Z/8Z",
        generators: ["1"],
        relations: ["1^8 = 0"],
        elements: _generateZ8Elements(),
        connections: _generateZ8Connections(),
      );
    } else if (widget.preset == "D5") {
      _presentation = GroupPresentation(
        name: "Dihedral Group D10 (or D5)",
        generators: ["r", "s"],
        relations: ["r^5 = 1", "s^2 = 1", "srs = r^{-1}"],
        elements: _generateD5Elements(),
        connections: _generateD5Connections(),
      );
    } else if (widget.preset == "V4") {
      _presentation = GroupPresentation(
        name: "Klein Four Group V4",
        generators: ["a", "b"],
        relations: ["a^2 = 1", "b^2 = 1", "ab = ba"],
        elements: _generateV4Elements(),
        connections: _generateV4Connections(),
      );
    }
  }

  // ... (V4 generation)

  List<GraphNode> _generateZ8Elements() {
    final nodes = <GraphNode>[];
    for (int i = 0; i < 8; i++) {
      final angle = -pi / 2 + i * 2 * pi / 8;
      nodes.add(
        GraphNode(
          label: "$i",
          x: 100 * cos(angle),
          y: 100 * sin(angle),
          isIdentity: i == 0,
        ),
      );
    }
    return nodes;
  }

  List<GraphEdge> _generateZ8Connections() {
    final edges = <GraphEdge>[];
    for (int i = 0; i < 8; i++) {
      edges.add(GraphEdge(from: i, to: (i + 1) % 8, color: Colors.red));
    }
    return edges;
  }

  List<GraphNode> _generateD5Elements() {
    final nodes = <GraphNode>[];
    // Inner pentagon (rotations) radius 70
    for (int i = 0; i < 5; i++) {
      final angle = -pi / 2 + i * 2 * pi / 5;
      nodes.add(
        GraphNode(
          label: i == 0 ? "1" : "r^$i",
          x: 70 * cos(angle),
          y: 70 * sin(angle),
          isIdentity: i == 0,
        ),
      );
    }
    // Outer pentagon (reflections) radius 130
    for (int i = 0; i < 5; i++) {
      final angle = -pi / 2 + i * 2 * pi / 5;
      nodes.add(
        GraphNode(
          label: i == 0 ? "s" : "r^${i}s",
          x: 130 * cos(angle),
          y: 130 * sin(angle),
        ),
      );
    }
    return nodes;
  }

  List<GraphEdge> _generateD5Connections() {
    final edges = <GraphEdge>[];
    // r cycles (Red)
    for (int i = 0; i < 5; i++) {
      edges.add(GraphEdge(from: i, to: (i + 1) % 5, color: Colors.red));
      edges.add(GraphEdge(from: 5 + i, to: 5 + (i + 1) % 5, color: Colors.red));
    }
    // s swaps (Blue)
    // s * r^k = r^-k s = r^(5-k) s
    // 0(1) <-> 5(s)
    // 1(r) <-> 9(r4s)
    // 2(r2) <-> 8(r3s)
    // 3(r3) <-> 7(r2s)
    // 4(r4) <-> 6(rs)
    for (int i = 0; i < 5; i++) {
      // k=i. target index = 5 + (5-i)%5
      int target = 5 + (5 - i) % 5;
      edges.add(GraphEdge(from: i, to: target, color: Colors.blue));
    }
    return edges;
  }

  List<GraphNode> _generateD4Elements() {
    final nodes = <GraphNode>[];
    // Inner square (rotations)
    for (int i = 0; i < 4; i++) {
      final angle = -pi / 2 + i * 2 * pi / 4;
      nodes.add(
        GraphNode(
          label: i == 0 ? "1" : "r^$i",
          x: 60 * cos(angle),
          y: 60 * sin(angle),
          isIdentity: i == 0,
        ),
      );
    }
    // Outer square (reflections)
    for (int i = 0; i < 4; i++) {
      final angle = -pi / 2 + i * 2 * pi / 4;
      nodes.add(
        GraphNode(
          label: i == 0 ? "s" : "r^${i}s",
          x: 120 * cos(angle),
          y: 120 * sin(angle),
        ),
      );
    }
    return nodes;
  }

  List<GraphEdge> _generateD4Connections() {
    final edges = <GraphEdge>[];
    // r cycles (Red)
    for (int i = 0; i < 4; i++) {
      edges.add(GraphEdge(from: i, to: (i + 1) % 4, color: Colors.red));
      edges.add(
        GraphEdge(from: 4 + i, to: 4 + (i + 1) % 4, color: Colors.blue),
      ); // Reflections often behave differently, but for D4, srs=r^-1 implies different connections.
      // Actually standard Cayley graph for D4 with r, s:
      // Inner cycle is r (red). Outer cycle is often not drawn as a cycle if we only show generator edges.
      // But let's stick to standard:
      // r moves i -> (i+1)%4
      // r moves 4+i -> 4 + (i-1)%4  (inverse because srs = r^-1 => rs = sr^-1)
      // Let's implement r edges:
      // inner: i -> i+1
      // outer: 4+i -> 4 + (i+3)%4
    }
    // Correcting r edges for outer (reflections):
    // r * (r^k s) = r^(k+1) s. NO.
    // The nodes are: 0:1, 1:r, 2:r2, 3:r3.
    // 4:s, 5:rs, 6:r2s, 7:r3s.
    // Generator r:
    // 0->1->2->3->0.
    // 4(s) * r = sr = r^-1 s = r^3 s = 7.
    // 5(rs) * r = rsr = s = 4.
    // 6(r2s) * r = r^2 sr = r^2 r^3 s = r s = 5.
    // 7(r3s) * r = r^2 s = 6.
    // So outer cycle goes 4->7->6->5->4 (reverse).

    return [
      // Inner r (Red)
      GraphEdge(from: 0, to: 1, color: Colors.red),
      GraphEdge(from: 1, to: 2, color: Colors.red),
      GraphEdge(from: 2, to: 3, color: Colors.red),
      GraphEdge(from: 3, to: 0, color: Colors.red),
      // Outer r (Red) - reverse direction
      GraphEdge(from: 4, to: 7, color: Colors.red),
      GraphEdge(from: 7, to: 6, color: Colors.red),
      GraphEdge(from: 6, to: 5, color: Colors.red),
      GraphEdge(from: 5, to: 4, color: Colors.red),
      // s (Blue) - swaps corresponding
      for (int i = 0; i < 4; i++)
        GraphEdge(from: i, to: i + 4, color: Colors.blue),
    ];
  }

  List<GraphNode> _generateQ8Elements() {
    // 1, i, j, k, -1, -i, -j, -k
    // Let's arrange them on a circle or 2 squares.
    // Inner: 1, i, -1, -i (Generated by i) -> like Z4
    // Outer: j, k, -j, -k (Coset)
    final nodes = <GraphNode>[];
    final labels = [
      "1",
      "i",
      "-1",
      "-i",
      "j",
      "k",
      "-j",
      "-k",
    ]; // Note: order matters for connections
    // 0:1, 1:i, 2:-1, 3:-i
    // 4:j, 5:k, 6:-j, 7:-k

    // Inner
    for (int i = 0; i < 4; i++) {
      double angle = -pi / 2 + i * pi / 2;
      nodes.add(
        GraphNode(
          label: labels[i],
          x: 60 * cos(angle),
          y: 60 * sin(angle),
          isIdentity: i == 0,
        ),
      );
    }
    // Outer
    for (int i = 0; i < 4; i++) {
      double angle = -pi / 2 + i * pi / 2;
      nodes.add(
        GraphNode(
          label: labels[4 + i],
          x: 120 * cos(angle),
          y: 120 * sin(angle),
        ),
      );
    }
    return nodes;
  }

  List<GraphEdge> _generateQ8Connections() {
    // i (Red), j (Blue)
    // 0:1, 1:i, 2:-1, 3:-i
    // 4:j, 5:k, 6:-j, 7:-k

    // i edges:
    // 1->i->-1->-i->1 : 0->1->2->3->0
    // j->-k->-j->k->j : 4->7->6->5->4 (j*i = -k)

    // j edges:
    // 1->j->-1->-j->1 : 0->4->2->6->0
    // i->k->-i->-k->i : 1->5->3->7->1

    return [
      // i (Red)
      GraphEdge(from: 0, to: 1, color: Colors.red),
      GraphEdge(from: 1, to: 2, color: Colors.red),
      GraphEdge(from: 2, to: 3, color: Colors.red),
      GraphEdge(from: 3, to: 0, color: Colors.red),

      GraphEdge(from: 4, to: 7, color: Colors.red),
      GraphEdge(from: 7, to: 6, color: Colors.red),
      GraphEdge(from: 6, to: 5, color: Colors.red),
      GraphEdge(from: 5, to: 4, color: Colors.red),

      // j (Blue)
      GraphEdge(from: 0, to: 4, color: Colors.blue),
      GraphEdge(from: 4, to: 2, color: Colors.blue),
      GraphEdge(from: 2, to: 6, color: Colors.blue),
      GraphEdge(from: 6, to: 0, color: Colors.blue),

      GraphEdge(from: 1, to: 5, color: Colors.blue),
      GraphEdge(from: 5, to: 3, color: Colors.blue),
      GraphEdge(from: 3, to: 7, color: Colors.blue),
      GraphEdge(from: 7, to: 1, color: Colors.blue),
    ];
  }

  // ... (existing generators)

  List<GraphNode> _generateV4Elements() {
    // V4: {1, a, b, ab}
    // Rectangle shape
    return [
      GraphNode(label: "1", x: -50, y: -50, isIdentity: true), // Top-left
      GraphNode(label: "a", x: 50, y: -50), // Top-right
      GraphNode(label: "b", x: -50, y: 50), // Bottom-left
      GraphNode(label: "ab", x: 50, y: 50), // Bottom-right
    ];
  }

  List<GraphEdge> _generateV4Connections() {
    final edges = <GraphEdge>[];
    // a connections (Red): 1 <-> a, b <-> ab
    // Horizontal
    edges.add(GraphEdge(from: 0, to: 1, color: Colors.blue));
    edges.add(GraphEdge(from: 1, to: 0, color: Colors.blue));
    edges.add(GraphEdge(from: 2, to: 3, color: Colors.blue));
    edges.add(GraphEdge(from: 3, to: 2, color: Colors.blue));

    // b connections (Blue): 1 <-> b, a <-> ab
    // Vertical
    edges.add(GraphEdge(from: 0, to: 2, color: Colors.red));
    edges.add(GraphEdge(from: 2, to: 0, color: Colors.red));
    edges.add(GraphEdge(from: 1, to: 3, color: Colors.red));
    edges.add(GraphEdge(from: 3, to: 1, color: Colors.red));

    return edges;
  }

  // ... (D4 and Q8 generation methods remain same)

  List<GraphNode> _generateS3Elements() {
    final nodes = <GraphNode>[];
    // Inner triangle (rotations)
    for (int i = 0; i < 3; i++) {
      final angle = -pi / 2 + i * 2 * pi / 3;
      nodes.add(
        GraphNode(
          label: i == 0 ? "1" : "r^$i",
          x: 50 * cos(angle),
          y: 50 * sin(angle),
          isIdentity: i == 0,
        ),
      );
    }
    // Outer triangle (reflections)
    for (int i = 0; i < 3; i++) {
      final angle = -pi / 2 + i * 2 * pi / 3;
      nodes.add(
        GraphNode(
          label: i == 0 ? "s" : "r^${i}s",
          x: 100 * cos(angle),
          y: 100 * sin(angle),
        ),
      );
    }
    return nodes;
  }

  List<GraphEdge> _generateS3Connections() {
    final edges = <GraphEdge>[];
    // r cycles (Red)
    for (int i = 0; i < 3; i++) {
      edges.add(GraphEdge(from: i, to: (i + 1) % 3, color: Colors.red));
      edges.add(GraphEdge(from: 3 + i, to: 3 + (i + 1) % 3, color: Colors.red));
    }
    // s swaps (Blue)
    // s * r^k.  Using relation s r = r^-1 s = r^2 s.
    // 0(1) <-> 3(s)
    // 1(r) <-> 5(r2s)  (since s*r = r^2 s)
    // 2(r2) <-> 4(rs) (since s*r^2 = r s)
    edges.add(GraphEdge(from: 0, to: 3, color: Colors.blue));
    edges.add(GraphEdge(from: 1, to: 5, color: Colors.blue));
    edges.add(GraphEdge(from: 2, to: 4, color: Colors.blue));
    return edges;
  }

  List<GraphNode> _generateZ6Elements() {
    final nodes = <GraphNode>[];
    for (int i = 0; i < 6; i++) {
      final angle = -pi / 2 + i * 2 * pi / 6;
      nodes.add(
        GraphNode(
          label: "$i",
          x: 80 * cos(angle),
          y: 80 * sin(angle),
          isIdentity: i == 0,
        ),
      );
    }
    return nodes;
  }

  List<GraphEdge> _generateZ6Connections() {
    final edges = <GraphEdge>[];
    for (int i = 0; i < 6; i++) {
      edges.add(GraphEdge(from: i, to: (i + 1) % 6, color: Colors.red));
    }
    return edges;
  }

  // ... (build method update)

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
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _presentation.name,
                        style: AppTheme.headingSmall.copyWith(fontSize: 18),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    Text(
                      "Gen: < ${_presentation.generators.join(', ')} >",
                      style: const TextStyle(
                        fontFamily: 'monospace',
                        color: AppTheme.accentCyan,
                      ),
                    ),
                    ..._presentation.relations.map(
                      (r) => Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white10,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          r,
                          style: const TextStyle(
                            fontFamily: 'monospace',
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: Center(
              child: SizedBox(
                width: 300,
                height: 300,
                child: CustomPaint(
                  painter: _CayleyGraphPainter(
                    nodes: _presentation.elements,
                    edges: _presentation.connections,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildLegendItem(
                  "Gen 1 (${_presentation.generators[0]})",
                  Colors.red,
                ),
                if (_presentation.generators.length > 1) ...[
                  const SizedBox(width: 24),
                  _buildLegendItem(
                    "Gen 2 (${_presentation.generators[1]})",
                    Colors.blue,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem(String label, Color color) {
    return Row(
      children: [
        Container(width: 20, height: 4, color: color),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }
}

class GroupPresentation {
  final String name;
  final List<String> generators;
  final List<String> relations;
  final List<GraphNode> elements;
  final List<GraphEdge> connections;

  GroupPresentation({
    required this.name,
    required this.generators,
    required this.relations,
    required this.elements,
    required this.connections,
  });
}

class GraphNode {
  final String label;
  final double x;
  final double y;
  final bool isIdentity;

  GraphNode({
    required this.label,
    required this.x,
    required this.y,
    this.isIdentity = false,
  });
}

class GraphEdge {
  final int from;
  final int to;
  final Color color;

  GraphEdge({required this.from, required this.to, required this.color});
}

class _CayleyGraphPainter extends CustomPainter {
  final List<GraphNode> nodes;
  final List<GraphEdge> edges;

  _CayleyGraphPainter({required this.nodes, required this.edges});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    final linePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Draw Edges
    for (final edge in edges) {
      final p1 = offsetOf(nodes[edge.from], center);
      final p2 = offsetOf(nodes[edge.to], center);

      linePaint.color = edge.color;

      // Draw arrow
      _drawArrow(canvas, p1, p2, linePaint);
    }

    // Draw Nodes
    for (final node in nodes) {
      final p = offsetOf(node, center);
      // Background circle
      canvas.drawCircle(p, 14, Paint()..color = AppTheme.cardDark);
      // Border
      canvas.drawCircle(
        p,
        14,
        Paint()
          ..color = node.isIdentity ? Colors.white : Colors.white24
          ..style = PaintingStyle.stroke
          ..strokeWidth = node.isIdentity ? 2 : 1,
      );

      // Text
      final textSpan = TextSpan(
        text: node.label,
        style: TextStyle(
          color: node.isIdentity ? Colors.white : Colors.white70,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      );
      final tp = TextPainter(
        text: textSpan,
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      );
      tp.layout();
      tp.paint(canvas, p - Offset(tp.width / 2, tp.height / 2));
    }
  }

  Offset offsetOf(GraphNode node, Offset center) {
    return center + Offset(node.x, node.y);
  }

  void _drawArrow(Canvas canvas, Offset p1, Offset p2, Paint paint) {
    final d = p2 - p1;
    final dist = d.distance;
    final unit = d / dist;

    // Gap for node radius
    final start = p1 + unit * 14.0;
    final end = p2 - unit * 14.0;

    if ((end - start).distance <= 0) return;

    final path = Path();
    path.moveTo(start.dx, start.dy);
    path.lineTo(end.dx, end.dy);
    canvas.drawPath(path, paint);

    // Arrowhead
    const arrowSize = 6.0;
    final arrowPath = Path();
    arrowPath.moveTo(end.dx, end.dy);
    arrowPath.lineTo(
      end.dx - unit.dx * arrowSize - unit.dy * arrowSize * 0.5,
      end.dy - unit.dy * arrowSize + unit.dx * arrowSize * 0.5,
    );
    arrowPath.moveTo(end.dx, end.dy);
    arrowPath.lineTo(
      end.dx - unit.dx * arrowSize + unit.dy * arrowSize * 0.5,
      end.dy - unit.dy * arrowSize - unit.dx * arrowSize * 0.5,
    );
    canvas.drawPath(arrowPath, paint);
  }

  @override
  bool shouldRepaint(covariant _CayleyGraphPainter oldDelegate) {
    return true; // Simplified
  }
}
