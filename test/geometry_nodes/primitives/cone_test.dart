import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/core/primitive_nodes.dart';
import 'dart:typed_data';

void main() {
  group('Cone Generation', () {
    test('GeoMesh.cone vertex count (Apex)', () {
      final vertices = 4;
      // Side: (vertices+1)*2 = 10 (collapsed top row, but distinct vertices)
      // Bot Cap: vertices+1 = 5
      // Total: 15
      final mesh = GeoMesh.cone(
        vertices: vertices,
        radiusTop: 0.0,
        radiusBottom: 1.0,
        depth: 2.0,
      );

      expect(mesh.vertexCount, 15);

      // Check UV attribute
      expect(mesh.attributes.containsKey('uv'), true);
      final uvs = mesh.attributes['uv'] as Float32List;

      // Side Top (Apex)
      // i=0 -> u=0, v=1
      expect(uvs[1], 1.0);
      // i=1 -> u=0.25, v=1
      // Index for next top vertex in side loop: 2
      // vertices+1 in, index i*2. i=1 -> 2.
      // UV at index 2:
      expect(uvs[2 * 2], 0.25);
      expect(uvs[2 * 2 + 1], 1.0);
    });

    test('GeoMesh.cone vertex count (Truncated)', () {
      final vertices = 4;
      // Side: 10
      // Top Cap: 5 (radiusTop > 0)
      // Bot Cap: 5
      // Total: 20
      final mesh = GeoMesh.cone(
        vertices: vertices,
        radiusTop: 0.5,
        radiusBottom: 1.0,
        depth: 2.0,
      );
      expect(mesh.vertexCount, 20);
    });

    test('ConeNode socket', () {
      final node = ConeNode();
      // Outputs: Mesh, UV Map?
      expect(node.outputs.any((s) => s.id == 'mesh'), true);
      // Verify UV Map socket exists
      expect(node.outputs.any((s) => s.id == 'uv_map'), true);
    });
  });
}
