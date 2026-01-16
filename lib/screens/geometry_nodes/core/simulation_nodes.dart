import 'dart:typed_data';
import 'package:vector_math/vector_math_64.dart';
import 'geometry_context.dart';

/// Simulates 1D Cellular Automata and generates a mesh representation.
class CellularAutomata1DNode extends GeometryNode {
  CellularAutomata1DNode()
    : super(
        id: 'ca_1d_${DateTime.now().millisecondsSinceEpoch}',
        name: '1D Cellular Automata',
        inputs: [
          NodeSocket(
            id: 'rule',
            name: 'Rule',
            type: SocketType.float, // Using float as int (0-255)
            isInput: true,
            value: 30.0,
          ),
          NodeSocket(
            id: 'width',
            name: 'Width',
            type: SocketType.float,
            isInput: true,
            value: 100.0,
          ),
          NodeSocket(
            id: 'steps',
            name: 'Steps',
            type: SocketType.float,
            isInput: true,
            value: 100.0,
          ),
          NodeSocket(
            id: 'cell_size',
            name: 'Cell Size',
            type: SocketType.float,
            isInput: true,
            value: 1.0,
          ),
        ],
        outputs: [
          NodeSocket(
            id: 'mesh',
            name: 'Mesh',
            type: SocketType.geometry,
            isInput: false,
          ),
        ],
      );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    final int rule = (inputs['rule'] as double? ?? 30.0).toInt().clamp(0, 255);
    final int width = (inputs['width'] as double? ?? 100.0).toInt();
    final int steps = (inputs['steps'] as double? ?? 100.0).toInt();
    final double cellSize = inputs['cell_size'] as double? ?? 1.0;

    if (width <= 0 || steps <= 0) {
      return null;
    }

    // Simulation Grid (Row x Col)
    // Current and Next generation buffers
    // Initialize with centered 1
    List<int> currentGen = List.filled(width, 0);
    currentGen[width ~/ 2] = 1;

    final List<Vector3> vertices = [];
    final List<int> faces = [];

    // Helper to add a quad
    void addQuad(double x, double y) {
      final int base = vertices.length;
      final double half = cellSize / 2;

      // 4 Vertices for the quad centered at x,y
      vertices.add(Vector3(x - half, y - half, 0)); // BL
      vertices.add(Vector3(x + half, y - half, 0)); // BR
      vertices.add(Vector3(x + half, y + half, 0)); // TR
      vertices.add(Vector3(x - half, y + half, 0)); // TL

      // 2 Triangles
      faces.addAll([base, base + 1, base + 2, base, base + 2, base + 3]);
    }

    // Simulate and Build Mesh
    for (int t = 0; t < steps; t++) {
      final List<int> nextGen = List.filled(width, 0);

      for (int i = 0; i < width; i++) {
        // Render cell if alive
        if (currentGen[i] == 1) {
          // Y goes down (negative) for time
          addQuad((i - width / 2) * cellSize, -t * cellSize);
        }

        // Calculate next state
        // Wrap around boundaries (Periodic)
        final int left = currentGen[(i - 1 + width) % width];
        final int center = currentGen[i];
        final int right = currentGen[(i + 1) % width];

        // Binary pattern to integer (L CR) -> 0..7
        final int pattern = (left << 2) | (center << 1) | right;

        // Check if pattern bit is set in rule
        if ((rule & (1 << pattern)) != 0) {
          nextGen[i] = 1;
        }
      }
      currentGen = nextGen;
    }

    if (vertices.isEmpty) {
      return null;
    }

    // Generate GeoFaces from quads (each quad is 2 triangles in 'faces' list)
    final List<GeoFace> geoFaces = [];
    // 'faces' currently has triangle indices: 0,1,2, 0,2,3
    for (int i = 0; i < faces.length; i += 6) {
      geoFaces.add(GeoFace([faces[i], faces[i + 1], faces[i + 2]]));
      geoFaces.add(GeoFace([faces[i + 3], faces[i + 4], faces[i + 5]]));
    }

    // Flatten vertices
    final Float32List vertexList = Float32List(vertices.length * 3);
    for (int i = 0; i < vertices.length; i++) {
      vertexList[i * 3] = vertices[i].x;
      vertexList[i * 3 + 1] = vertices[i].y;
      vertexList[i * 3 + 2] = vertices[i].z;
    }

    // Default white color
    final Int32List colors = Int32List(vertices.length);
    for (int i = 0; i < vertices.length; i++) {
      colors[i] = 0xFFFFFFFF;
    }

    return GeoMesh(vertices: vertexList, faces: geoFaces, colors: colors);
  }
}
