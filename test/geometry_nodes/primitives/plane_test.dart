import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/core/primitive_nodes.dart';
import 'dart:typed_data';

void main() {
  group('Plane Generation', () {
    test('GeoMesh.grid vertex count and attributes', () {
      final vertsX = 3;
      final vertsY = 3;
      // Grid: 3x3 vertices
      final mesh = GeoMesh.grid(verticesX: vertsX, verticesY: vertsY);

      expect(mesh.vertexCount, 9);
      expect(mesh.faces.length, 4); // 2x2 quads

      // Check UV attribute
      expect(mesh.attributes.containsKey('uv'), true);
      final uvs = mesh.attributes['uv'] as Float32List;
      expect(uvs.length, 9 * 2); // 2 floats per vertex

      // Check corners
      // TL (Y=2, X=0) -> v=1, u=0 (depending on order)
      // Actually loop is Y then X.
      // Index 0: Y=0, X=0 -> u=0, v=0 (Bottom-Left)
      expect(uvs[0], 0.0);
      expect(uvs[1], 0.0);

      // Index last: Y=2, X=2 -> u=1, v=1 (Top-Right)
      expect(uvs[uvs.length - 2], 1.0);
      expect(uvs[uvs.length - 1], 1.0);
    });

    test('PlaneNode socket', () {
      final node = PlaneNode();
      // Outputs: Mesh, UV Map?
      expect(node.outputs.any((s) => s.id == 'mesh'), true);
      // Verify UV Map socket exists
      expect(node.outputs.any((s) => s.id == 'uv_map'), true);
    });
  });
}
