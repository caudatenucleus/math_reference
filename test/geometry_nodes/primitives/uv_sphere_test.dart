import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/core/primitive_nodes.dart';
import 'dart:typed_data';

void main() {
  group('UVSphere Generation', () {
    test('GeoMesh.uvSphere vertex count', () {
      final segments = 4;
      final rings = 2;
      // Grid: (rings+1) * (segments+1)
      // (2+1) * (4+1) = 3 * 5 = 15 vertices
      final mesh = GeoMesh.uvSphere(
        segments: segments,
        rings: rings,
        radius: 1.0,
      );

      expect(mesh.vertexCount, 15);
      expect(mesh.faces.length, rings * segments); // 8 quads

      // Check UV attribute
      expect(mesh.attributes.containsKey('uv'), true);
      final uvs = mesh.attributes['uv'] as Float32List;
      expect(uvs.length, 15 * 2); // 2 floats per vertex

      // Check Seam (Seg 0 vs Seg 4)
      // Vertex 0 (Ring 0, Seg 0) vs Vertex 4 (Ring 0, Seg 4)
      // UV at 0: u=0. UV at 4: u=1.
      expect(uvs[0], 0.0);
      expect(uvs[4 * 2], 1.0); // Index 4 (5th vertex), u component
    });

    test('UVSphereNode socket', () {
      final node = UVSphereNode();
      // Outputs: Mesh, UV Map?
      expect(node.outputs.any((s) => s.id == 'mesh'), true);
      // We haven't successfully added 'uv_map' yet, so this might fail if we run it now.
      // But we plan to fix it.
      expect(node.outputs.any((s) => s.id == 'uv_map'), true);
    });
  });
}
