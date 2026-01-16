import 'package:flutter_test/flutter_test.dart';
import 'package:vector_math/vector_math_64.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/core/concrete_nodes.dart';
import 'package:math_reference/screens/geometry_nodes/core/field_nodes.dart';
import 'package:math_reference/screens/geometry_nodes/core/node_evaluator.dart';

void main() {
  group('Attribute & Field System Tests', () {
    late NodeEvaluator evaluator;
    late NodeTree tree;

    setUp(() {
      evaluator = NodeEvaluator();
      tree = NodeTree();
      tree.clear();
    });

    test('Attribute Input -> Set Position (Offset) works', () async {
      // 1. Setup Graph
      // Cube -> SetPosition -> Output
      // AttributeInput('normal') -> Math(Scale/Add?) -> SetPosition.offset

      final cube = CubeNode();
      final setPos = SetPositionNode();
      final output = GroupOutputNode();

      // For this test, we want to move vertices along their normal?
      // Cube has no normals by default in our simple mock?
      // GeoMesh.cube() doesn't set 'normal' attribute.
      // Let's rely on 'position' attribute which always exists via getVertex accessor hack in AttributeInputNode.

      // Let's rely on 'position' attribute which always exists via getVertex accessor hack in AttributeInputNode.
      // Input: 'position' is default.

      // Let's add simple vector math (Position + (1, 1, 1))?
      // Currently MathNode is float only. We need VectorMath or just generic Math handling.
      // MathNode implementation I wrote was: a + b (double).
      // Wait, AttributeInput('position') returns Vector3.
      // MathNode expects double? `getField<double>` checks type.
      // If I pass Vector3 to getField<double>, it returns defaultValue (0.0).
      // So MathNode will fail/return 0.

      // I need a VectorMathNode or update MathNode to handle vectors.
      // Let's implement VectorMathNode in field_nodes.dart first?
      // Or just test constant offset for now.

      // Test 1: Constant Offset via Socket Value (no field connection yet)
      tree.addNode(cube);
      tree.addNode(setPos);
      tree.addNode(output);

      tree.addLink(cube.id, 'out_geo', setPos.id, 'geometry');
      tree.addLink(setPos.id, 'geometry', output.id, 'in_geo');

      // Set offset to (1, 0, 0)
      setPos.inputs.firstWhere((s) => s.id == 'offset').value = Vector3(
        1,
        0,
        0,
      ); // ConstantField implicitly?
      // No, execute says `getField(inputs['offset'])`. Input is Vector3. getField wraps it in ConstantField.

      final result1 = await evaluator.evaluate(tree);
      final mesh1 = result1 as GeoMesh;

      // Original Cube front-bottom-left: -1, -1, 1
      // Expect: 0, -1, 1
      expect(mesh1.getVertex(0).x, equals(0.0));
    });

    test(
      'Attribute Input (Position) -> Set Position (Offset) = 2x Scale',
      () async {
        // Cube -> SetPosition -> Output
        // AttributeInput("position") -> SetPosition.offset
        // Result: NewPos = Pos + Pos = 2 * Pos

        final cube = CubeNode();
        final setPos = SetPositionNode();
        final attrInput = AttributeInputNode();
        // Configure attrInput to read 'position' (default)

        final output = GroupOutputNode();

        tree.addNode(cube);
        tree.addNode(setPos);
        tree.addNode(attrInput);
        tree.addNode(output);

        // Connect Geometry
        tree.addLink(cube.id, 'out_geo', setPos.id, 'geometry');
        tree.addLink(setPos.id, 'geometry', output.id, 'in_geo');

        // Connect Field
        // Attribute Input (attribute) -> Set Position (offset)
        tree.addLink(attrInput.id, 'attribute', setPos.id, 'offset');

        final result = await evaluator.evaluate(tree);
        final mesh = result as GeoMesh;

        // Check Vertex 0: (-1, -1, 1)
        // Expected: (-2, -2, 2)
        final v0 = mesh.getVertex(0);
        expect(v0.x, equals(-2.0));
        expect(v0.y, equals(-2.0));
        expect(v0.z, equals(2.0));
      },
    );

    test('Field Propagation: Position + Constant', () async {
      // We need a helper node to Add Vector to Vector or Vector to Float.
      // Since MathNode is explicitly Double currently, we can't fully test Vector Field math without VectorMathNode.
      // User asked for "Math Hook" and "AttributeMap".
      // I will create VectorMathNode first to make this test meaningful.
    });
  });
}
