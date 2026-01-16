import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/geometry_nodes/core/field_nodes.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/core/node_evaluator.dart';
import 'package:math_reference/screens/geometry_nodes/core/primitive_nodes.dart';
import 'package:vector_math/vector_math_64.dart';

void main() {
  group('Math Operations', () {
    late NodeEvaluator evaluator;
    late NodeTree tree;

    setUp(() {
      tree = NodeTree();
      tree.clear();
      evaluator = NodeEvaluator();
    });

    test('ValueNode returns value', () async {
      final node = ValueNode();
      tree.addNode(node);

      // Set value 10.0
      node.outputs[0].value = 10.0; // It acts as storage

      final result = await evaluator.evaluateNodeTest(node);
      expect(result['value'], equals(10.0));
    });

    test('MathNode Addition', () async {
      final mathNode = MathNode();
      tree.addNode(mathNode);

      // Inputs: A=5, B=3, Op=0 (Add)
      mathNode.inputs.firstWhere((s) => s.id == 'a').value = 5.0;
      mathNode.inputs.firstWhere((s) => s.id == 'b').value = 3.0;
      mathNode.inputs.firstWhere((s) => s.id == 'operation').value = 0.0;

      final result = await evaluator.evaluateNodeTest(mathNode);
      final field = result['output'] as Field<double>;
      final val = field.evaluate(0, EvaluationContext(tree: tree));
      expect(val, equals(8.0));
    });

    test('MathNode Power', () async {
      final mathNode = MathNode();
      tree.addNode(mathNode);

      // Inputs: A=2, B=3, Op=6 (Power)
      mathNode.inputs.firstWhere((s) => s.id == 'a').value = 2.0;
      mathNode.inputs.firstWhere((s) => s.id == 'b').value = 3.0;
      mathNode.inputs.firstWhere((s) => s.id == 'operation').value = 6.0;

      final result = await evaluator.evaluateNodeTest(mathNode);
      final field = result['output'] as Field<double>;
      final val = field.evaluate(0, EvaluationContext(tree: tree));
      expect(val, equals(8.0));
    });

    test('VectorMathNode Addition', () async {
      final vecNode = VectorMathNode();
      tree.addNode(vecNode);

      // Op=0 (Add)
      vecNode.inputs.firstWhere((s) => s.id == 'vec1').value = Vector3(1, 0, 0);
      vecNode.inputs.firstWhere((s) => s.id == 'vec2').value = Vector3(0, 1, 0);
      vecNode.inputs.firstWhere((s) => s.id == 'operation').value = 0.0;

      final result = await evaluator.evaluateNodeTest(vecNode);
      // Determine if output is field or value. VectorMathNode likely returns logic.
      // Checking primitive_nodes.dart line 783: return {'vector': resultVec, 'float': resultFloat};
      // It returns raw values, NOT fields (because it takes inputs, calculates, returns. It evaluates inputs to values first).
      // Wait, VectorMathNode implementation at Step 6296 line 731:
      // final v1 = inputs['vec1'] as Vector3? ?? Vector3.zero();
      // It reads INPUTS as VALUES. So it is NOT a field node?
      // Does it support fields?
      // If it reads inputs as Vector3, then it assumes they are already evaluated.
      // But MathNode used `getField`.
      // VectorMathNode implementation seems to be "Primitive"/Immediate, not Field-based?
      // If so, result['vector'] IS Vector3.

      expect(result['vector'], equals(Vector3(1, 1, 0)));
    });

    test('VectorMathNode Dot Product', () async {
      final vecNode = VectorMathNode();
      tree.addNode(vecNode);

      // Op=5 (Dot)
      vecNode.inputs.firstWhere((s) => s.id == 'vec1').value = Vector3(1, 0, 0);
      vecNode.inputs.firstWhere((s) => s.id == 'vec2').value = Vector3(0, 1, 0);
      vecNode.inputs.firstWhere((s) => s.id == 'operation').value = 5.0;

      final result = await evaluator.evaluateNodeTest(vecNode);
      expect(result['float'], equals(0.0));

      // Parallel
      vecNode.inputs.firstWhere((s) => s.id == 'vec2').value = Vector3(1, 0, 0);
      final result2 = await evaluator.evaluateNodeTest(vecNode);
      expect(result2['float'], equals(1.0));
    });
  });
}

extension on NodeEvaluator {
  Future<Map<String, dynamic>> evaluateNodeTest(GeometryNode node) async {
    // Manually construct inputs map from sockets
    final inputs = <String, dynamic>{};
    for (final socket in node.inputs) {
      inputs[socket.id] = socket.value;
    }
    // Create context
    final context = EvaluationContext(tree: NodeTree());

    final res = await node.execute(inputs, context);
    if (res is Map<String, dynamic>) return res;
    // Inspect result
    print('Result from ${node.name}: $res');
    return {'output': res};
  }
}
