import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/core/mesh_operations.dart';

void main() {
  test('Triangulate Mesh - Cube', () async {
    // 1. Create a Cube (6 Quads, 8 Vertices)
    final cube = GeoMesh.cube();
    expect(cube.faces.length, 6);
    expect(cube.faces.every((f) => f.vertexIndices.length == 4), isTrue);

    // 2. Triangulate
    // Each Quad (4 vertices) -> 2 Triangles.
    // Total Faces should be 6 * 2 = 12.
    final triangulated = MeshOperations.triangulateMesh(cube);

    expect(triangulated.faces.length, 12);
    expect(
      triangulated.faces.every((f) => f.vertexIndices.length == 3),
      isTrue,
    );

    // Vertex count should be unchanged (reusing existing vertices)
    expect(triangulated.vertexCount, 8);
  });
}
