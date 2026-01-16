import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/core/mesh_operations.dart';
import 'package:vector_math/vector_math_64.dart';

void main() {
  test('Scale Elements - Split Behavior', () async {
    // 1. Create a Cube
    final cube = GeoMesh.cube();
    expect(cube.vertexCount, 8);
    expect(cube.faces.length, 6);

    // 2. Select All Faces
    final selection = List.filled(6, true);

    // 3. Scale Elements by 0.5
    // Each face should shrink towards its center.
    // Since neighbors share vertices, but centers are different,
    // the vertices MUST split to satisfy the scale for each face.
    final scaled = MeshOperations.scaleElements(
      cube,
      selection,
      Vector3(0.5, 0.5, 0.5),
    );

    // Verification

    // Faces count should remain 6
    expect(scaled.faces.length, 6);

    // Vertex count should explode.
    // Original 8 vertices are abandoned (or kept unused in list? Code copies them).
    // New vertices: 6 faces * 4 verts/face = 24 new vertices.
    // Total in list = 8 (original) + 24 (new) = 32?
    // Let's check implementation.
    // We copy original 8. Then for each selected face (6), we add 4 new ones.
    // So 8 + 24 = 32.
    expect(scaled.vertexCount, 32);

    // Verify positions of Face 0 (Front)
    // Front face center: (0, 0, 1) (since Z=1 plane, X/Y range -1..1)
    // Original V0 of Front Face: (-1, -1, 1).
    // Vector to Center: (1, 1, 0).
    // Scale 0.5 -> (0.5, 0.5, 0).
    // New Pos = Center + ScaledDelta = (0,0,1) + (-0.5, -0.5, 0) = (-0.5, -0.5, 1).
    // Wait, original V0 is (-1, -1, 1). Center is (0,0,1).
    // Vector V0->Center = (1, 1, 0).
    // Vector Center->V0 = (-1, -1, 0).
    // We calculated `delta = originalPos - center` -> (-1, -1, 0).
    // scaledDelta = (-0.5, -0.5, 0).
    // newPos = center + scaledDelta = (0,0,1) + (-0.5, -0.5, 0) = (-0.5, -0.5, 1).

    // Let's check coordinates of first vertex of first face
    final f0 = scaled.faces[0];
    final v0_idx = f0.vertexIndices[0];
    final v0 = scaled.getVertex(v0_idx);

    expect(v0.x, closeTo(-0.5, 0.001));
    expect(v0.y, closeTo(-0.5, 0.001));
    expect(v0.z, closeTo(1.0, 0.001));
  });
}
