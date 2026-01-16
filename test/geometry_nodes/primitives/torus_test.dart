import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/core/primitive_nodes.dart';
import 'dart:typed_data';

void main() {
  group('Torus Generation', () {
    test('GeoMesh.torus vertex count and UVs', () {
      final majorSegments = 4;
      final minorSegments = 4;
      // Expect (major + 1) * (minor + 1) vertices for UV seam
      final expectedVertices = (majorSegments + 1) * (minorSegments + 1);

      final mesh = GeoMesh.torus(
        majorSegments: majorSegments,
        minorSegments: minorSegments,
        majorRadius: 1.0,
        minorRadius: 0.25,
      );

      expect(mesh.vertexCount, expectedVertices);

      // Check UV attribute
      expect(mesh.attributes.containsKey('uv'), true);
      final uvs = mesh.attributes['uv'] as Float32List;
      expect(uvs.length, expectedVertices * 2);

      // First vertex (u=0, v=0)
      expect(uvs[0], 0.0);
      expect(uvs[1], 0.0);

      // Last vertex (u=1, v=1)
      final lastIdx = (expectedVertices - 1) * 2;
      expect(uvs[lastIdx], 1.0);
      expect(uvs[lastIdx + 1], 1.0);
    });

    test('TorusNode socket', () {
      final node = TorusNode();
      // Outputs: Mesh, UV Map?
      expect(node.outputs.any((s) => s.id == 'mesh'), true);
      // Verify UV Map socket exists
      expect(node.outputs.any((s) => s.id == 'uv_map'), true);
    });
  });
}
