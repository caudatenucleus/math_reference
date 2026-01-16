import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/core/concrete_nodes.dart';
import 'package:math_reference/screens/linin/linin_parser.dart';
import 'package:math_reference/screens/linin/linin_runtime.dart';
import 'package:math_reference/screens/linin/linin_bindings.dart';

void main() {
  group('Linin Integration', () {
    test('Script builds Node Graph', () async {
      final tree = NodeTree();
      tree.clear(); // Ensure empty

      final runtime = LininRuntime();
      bindGeometryNodes(runtime, tree);

      final script = '''
      c = mesh.cube(size: vec3(2, 2, 2))
      t = geometry.transform(geometry: c, translation: vec3(0, 0, 5))
      output(t)
      ''';

      final parser = LininParser(script);
      final program = parser.parse();

      await runtime.execute(program);

      // Verification
      expect(tree.nodes.length, 3); // Cube, Transform, Output

      final cube = tree.nodes.values.whereType<CubeNode>().first;
      final xform = tree.nodes.values.whereType<TransformNode>().first;
      final output = tree.nodes.values.whereType<GroupOutputNode>().first;

      // Connections
      // Cube -> Transform
      expect(
        tree.links.any(
          (l) => l.fromNodeId == cube.id && l.toNodeId == xform.id,
        ),
        true,
      );

      // Transform -> Output
      expect(
        tree.links.any(
          (l) => l.fromNodeId == xform.id && l.toNodeId == output.id,
        ),
        true,
      );
    });
  });
}
