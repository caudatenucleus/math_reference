import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/core/mesh_operations.dart';

void main() {
  test('Subdivide Mesh - Quad Split', () async {
    // 1. Create a Cube (6 faces, 8 vertices)
    final cube = GeoMesh.cube();
    expect(cube.faces.length, 6);
    expect(cube.vertexCount, 8);

    // 2. Subdivide Level 1
    // Each quad face splits into 4 quads.
    // Total faces should be 6 * 4 = 24.
    final subdiv1 = MeshOperations.subdivideMesh(cube, 1);
    expect(subdiv1.faces.length, 24);

    // Vertex count verification:
    // Original vertices: 8
    // Edge midpoints: Cube has 12 edges. Each split once -> 12 new vertices.
    // Face centers: 6 faces. Each gets 1 center -> 6 new vertices.
    // Total = 8 + 12 + 6 = 26.
    expect(subdiv1.vertexCount, 26);

    // 3. Subdivide Level 2 (Subdivide the result)
    // 24 faces * 4 = 96 faces.
    final subdiv2 = MeshOperations.subdivideMesh(subdiv1, 1);
    // Or MeshOperations.subdivideMesh(cube, 2);
    expect(subdiv2.faces.length, 96);
  });
}
