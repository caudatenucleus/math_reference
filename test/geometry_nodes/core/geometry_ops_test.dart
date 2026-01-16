import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/geometry_nodes/core/concrete_nodes.dart';
import 'package:math_reference/screens/geometry_nodes/core/field_nodes.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/core/node_evaluator.dart';
import 'package:vector_math/vector_math_64.dart';

void main() {
  group('Geometry Operations', () {
    test('SetPositionNode offsets all vertices', () async {
      final tree = NodeTree();
      tree.clear(); // Clear default graph

      final cube = CubeNode();
      tree.addNode(cube);

      final setPos = SetPositionNode();
      tree.addNode(setPos);

      final output = GroupOutputNode();
      tree.addNode(output);

      // Connect Cube -> SetPosition
      tree.addLink(cube.id, cube.outputs[0].id, setPos.id, setPos.inputs[0].id);

      // Connect SetPosition -> GroupOutput
      tree.addLink(
        setPos.id,
        setPos.outputs[0].id,
        output.id,
        output.inputs[0].id,
      );

      // Set Offset to (1, 0, 0)
      final offsetSocket = setPos.inputs.firstWhere((s) => s.id == 'offset');
      offsetSocket.value = Vector3(1, 0, 0);

      // Evaluate
      final evaluator = NodeEvaluator();
      final result = await evaluator.evaluate(tree);

      expect(result, isNotNull);
      expect(result, isA<GeoMesh>());
      final mesh = result as GeoMesh;

      // Check vertices
      expect(mesh.vertexCount, greaterThan(0));
      // Basic Cube is centered at 0, size 1 (min -0.5, max 0.5)
      // New range should be min 0.5, max 1.5 in X.

      double minX = double.infinity;
      double maxX = double.negativeInfinity;

      for (int i = 0; i < mesh.vertices.length; i += 3) {
        final x = mesh.vertices[i];
        if (x < minX) minX = x;
        if (x > maxX) maxX = x;
      }

      expect(minX, closeTo(0.0, 0.001));
      expect(maxX, closeTo(2.0, 0.001));
    });

    test('TransformNode applies T/R/S', () async {
      final tree = NodeTree();
      tree.clear();

      final cube = CubeNode();
      tree.addNode(cube);

      final trans = TransformNode();
      tree.addNode(trans);

      final output = GroupOutputNode();
      tree.addNode(output);

      // Connect Cube -> Transform -> Output
      tree.addLink(cube.id, cube.outputs[0].id, trans.id, trans.inputs[0].id);
      tree.addLink(
        trans.id,
        trans.outputs[0].id,
        output.id,
        output.inputs[0].id,
      );

      // Translate (2,0,0)
      trans.inputs.firstWhere((s) => s.id == 'in_translation').value = Vector3(
        2,
        0,
        0,
      );

      // Scale (2,2,2)
      trans.inputs.firstWhere((s) => s.id == 'in_scale').value = Vector3(
        2,
        2,
        2,
      );

      final evaluator = NodeEvaluator();
      final result = await evaluator.evaluate(tree);

      expect(result, isA<GeoMesh>());
      final mesh = result as GeoMesh;

      // Cube Size 2.0 (-1.0 to 1.0)
      // Scale 2 -> Size 4.0 (-2.0 to 2.0)
      // Translate 2 -> Range (0.0 to 4.0)

      double minX = double.infinity;
      double maxX = double.negativeInfinity;

      for (int i = 0; i < mesh.vertices.length; i += 3) {
        final x = mesh.vertices[i];
        if (x < minX) minX = x;
        if (x > maxX) maxX = x;
      }

      expect(minX, closeTo(0.0, 0.001));
      expect(maxX, closeTo(4.0, 0.001));
    });
  });
}
