import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/core/primitive_nodes.dart';
import 'dart:typed_data';

void main() {
  group('Cylinder Generation', () {
    test('GeoMesh.cylinder vertex count and attributes', () {
      final segments = 4;
      // Side: (segments+1)*2 = 10
      // Top Cap: segments+1 = 5
      // Bot Cap: segments+1 = 5
      // Total: 20
      final mesh = GeoMesh.cylinder(
        vertices: segments,
        radius: 1.0,
        depth: 2.0,
      );

      expect(mesh.vertexCount, 20);

      // Check UV attribute
      expect(mesh.attributes.containsKey('uv'), true);
      final uvs = mesh.attributes['uv'] as Float32List;
      expect(uvs.length, 20 * 2); // 2 floats per vertex

      // Check Side Seam
      // Vertex 0 (Side Top Start) -> u=0
      expect(uvs[0], 0.0);
      expect(uvs[1], 1.0); // v=1 (Top)

      // Vertex (segments)*2 (Side Top End) -> Index = 4*2 = 8
      // Wait, storing Top then Bottom in loop.
      // i=0: Top(0), Bot(1)
      // i=segments: Top(2*segments), Bot(2*segments+1)
      // Index for Top at end: 2*segments. (2*4=8).
      // UV index: 8*2 = 16.
      expect(uvs[segments * 2 * 2], 1.0); // u=1

      // Top Cap Center
      // Start index = side count = 10.
      final topCapStart = (segments + 1) * 2;
      expect(uvs[topCapStart * 2], 0.5);
      expect(uvs[topCapStart * 2 + 1], 0.5);
    });

    test('CylinderNode socket', () {
      final node = CylinderNode();
      // Outputs: Mesh, UV Map?
      expect(node.outputs.any((s) => s.id == 'mesh'), true);
      // Verify UV Map socket exists
      expect(node.outputs.any((s) => s.id == 'uv_map'), true);
    });
  });
}
