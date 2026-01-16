import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/core/concrete_nodes.dart';
import 'package:math_reference/screens/geometry_nodes/core/curve_nodes.dart';
import 'package:math_reference/screens/geometry_nodes/core/node_evaluator.dart';

void main() {
  group('Curve Primitives Tests', () {
    late NodeEvaluator evaluator;
    late NodeTree tree;

    setUp(() {
      evaluator = NodeEvaluator();
      tree = NodeTree();
      tree.clear();
    });

    test('Curve Line generates 2 points', () async {
      final lineNode = CurveLineNode();
      // Outputs 'curve' type.

      // We can't connect 'curve' to GroupOutputNode because GroupOutput input is 'in_geo' which expects GeoMesh?
      // Does GroupOutput support GeoCurve?
      // execute() returns dynamic. If we return GeoCurve, we can inspect it.

      // Let's create a specialized test evaluator or just check execute() directly?
      // But we prefer integration test via evaluator.

      tree.addNode(lineNode);
      // We need to capture the output.
      // Since GroupOutputNode returns whatever is plugged in, let's plug it.
      final output = GroupOutputNode();
      tree.addNode(output);

      tree.addLink(lineNode.id, 'curve', output.id, 'in_geo');

      final result = await evaluator.evaluate(tree);
      expect(result, isA<GeoCurve>());
      final curve = result as GeoCurve;
      expect(curve.count, equals(2));
      expect(curve.type, equals(CurveType.poly));
    });

    test('Curve Circle generates N points', () async {
      final circle = CurveCircleNode();
      // Set resolution to 8
      circle.inputs.firstWhere((s) => s.id == 'resolution').value = 8.0;

      final output = GroupOutputNode();
      tree.addNode(circle);
      tree.addNode(output);
      tree.addLink(circle.id, 'curve', output.id, 'in_geo');

      final result = await evaluator.evaluate(tree);
      expect(result, isA<GeoCurve>());
      final curve = result as GeoCurve;
      expect(curve.count, equals(8));
      expect(curve.cyclic, isTrue);
    });

    test('Curve to Mesh (Sweeping)', () async {
      // 1. Line (Path)
      final line = CurveLineNode();
      // 2. Circle (Profile) - Small
      final circle = CurveCircleNode();
      circle.inputs.firstWhere((s) => s.id == 'radius').value = 0.1;
      circle.inputs.firstWhere((s) => s.id == 'resolution').value =
          4.0; // 4 points (Diamond/Square)

      // 3. CurveToMesh
      final toMesh = CurveToMeshNode();

      final output = GroupOutputNode();

      tree.addNode(line);
      tree.addNode(circle);
      tree.addNode(toMesh);
      tree.addNode(output);

      // Connect
      tree.addLink(line.id, 'curve', toMesh.id, 'curve');
      tree.addLink(circle.id, 'curve', toMesh.id, 'profile');
      tree.addLink(toMesh.id, 'mesh', output.id, 'in_geo');

      final result = await evaluator.evaluate(tree);
      expect(result, isA<GeoMesh>());
      final mesh = result as GeoMesh;

      // 2 path points * 4 profile points = 8 vertices
      expect(mesh.vertexCount, equals(8));

      // 4 faces (quads) connecting ring 1 to ring 2
      // Since it is NOT cyclic path, strict sweep has segments = points - 1 = 1 segment.
      // 1 segment * 4 faces = 4 faces.
      expect(mesh.faces.length, equals(4));
    });
  });
}
