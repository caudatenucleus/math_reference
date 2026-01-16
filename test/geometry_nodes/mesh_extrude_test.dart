import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/core/mesh_operations.dart';
import 'package:vector_math/vector_math_64.dart';

void main() {
  test('Extrude Mesh - Top Face of Cube', () async {
    // 1. Create a Cube (2x2x2)
    final cube = GeoMesh.cube();
    expect(cube.vertexCount, 8);
    expect(cube.faces.length, 6);

    // Cube Top Face is usually Index 4 or 5?
    // GeoMesh.cube():
    // 3, 2, 6, 7 (Top) -> Index 4 in array? Ref: GeoMesh.cube() implementation
    // faces[0]: Front
    // faces[1]: Back
    // faces[2]: Left
    // faces[3]: Right
    // faces[4]: Top ([3, 2, 6, 7])
    // faces[5]: Bottom

    // Select the Top Face (Index 4)
    final selection = List.filled(6, false);
    selection[4] = true;

    // Extrude by (0, 1, 0) - Up
    final offset = Vector3(0, 1, 0);

    final extruded = MeshOperations.extrudeMesh(cube, selection, offset);

    // Verification
    // Vertices: 8 original + 4 duplicated for top face = 12
    expect(extruded.vertexCount, 12);

    // Faces:
    // 6 original faces.
    // Top face (index 4) was selected. Its vertices mapped to new ones.
    // It remains 1 face.
    // Unselected (5 faces) remain 5 faces.
    // Side faces added:
    // Top face has 4 edges. All are boundary (since neighbors are unselected).
    // So 4 side faces added.
    // Total = 6 + 4 = 10.
    expect(extruded.faces.length, 10);

    // Check Top Face Position
    // Original Top Z = 1.0 (since size 2, centered at origin)
    // Offset +1 Y? Wait, cube is Y-up?
    // GeoMesh.cube vertices: -1, -1, 1 (Z=1).
    // Let's assume Z is Up for Blender convention, but let's check code.
    // In GeoMesh.cube: [-1,-1,1]...
    // Z seems to be up.
    // If I offset by (0,1,0), I am moving Y.
    // Top face vertices (3,2,6,7):
    // 3: -1, 1, 1
    // 2: 1, 1, 1
    // 6: 1, 1, -1
    // 7: -1, 1, -1
    // All have Y=1.
    // Move by +1 Y -> Y=2.
    // Z remains 1 or -1.

    // Let's check a vertex from the new top face.
    // New top face should be the 5th (since we just modified existing list and appended sides).
    // Wait, mesh operations recreates list.
    // Index 4 should still correspond to the "Top" face logically (same order).
    final topFace = extruded.faces[4];
    final v0 = extruded.getVertex(topFace.vertexIndices[0]);
    // Should be Original + Offset.
    // Original 3 (-1, 1, 1) + (0, 1, 0) = (-1, 2, 1)
    expect(v0.y, 2.0);
  });
}
