import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/editor/linin_interpreter.dart';
import 'package:math_reference/screens/geometry_nodes/core/field_nodes.dart';
import 'package:math_reference/screens/geometry_nodes/core/primitive_nodes.dart';
import 'package:math_reference/screens/geometry_nodes/core/concrete_nodes.dart';

void main() {
  group('Linin Sync Tests', () {
    test('Parse geometry.set_position', () {
      final tree = NodeTree();
      LininInterpreter.run('geometry.set_position', tree);
      expect(tree.nodes.length, 4); // 3 defaults + 1
      expect(tree.nodes.values.whereType<SetPositionNode>().length, 1);
    });

    test('Parse input.value', () {
      final tree = NodeTree();
      LininInterpreter.run('input.value', tree);
      expect(tree.nodes.length, 4);
      expect(tree.nodes.values.whereType<ValueNode>().length, 1);
    });

    test('Parse math.add (default)', () {
      final tree = NodeTree();
      LininInterpreter.run('math.add', tree);
      expect(tree.nodes.length, 4);
      final node = tree.nodes.values.whereType<MathNode>().first;
      final op = node.inputs.firstWhere((s) => s.id == 'operation').value;
      expect(op, 0.0);
    });

    test('Parse math.subtract', () {
      final tree = NodeTree();
      LininInterpreter.run('math.subtract', tree);
      final node = tree.nodes.values.whereType<MathNode>().first;
      final op = node.inputs.firstWhere((s) => s.id == 'operation').value;
      expect(op, 2.0);
    });

    test('Parse vector_math.cross', () {
      final tree = NodeTree();
      LininInterpreter.run('vector_math.cross', tree);
      expect(tree.nodes.length, 4);
      final node = tree.nodes.values.whereType<VectorMathNode>().first;
      final op = node.inputs.firstWhere((s) => s.id == 'operation').value;
      expect(op, 4.0);
    });

    test('Parse multiple nodes', () {
      final tree = NodeTree();
      final script = '''
      geometry.set_position
      input.value
      // Comment
      math.multiply
      ''';
      LininInterpreter.run(script, tree);
      expect(tree.nodes.length, 6); // 3 defaults + 3

      final types = tree.nodes.values.map((n) => n.runtimeType).toList();
      expect(types, containsAll([SetPositionNode, ValueNode, MathNode]));
    });
  });
}
