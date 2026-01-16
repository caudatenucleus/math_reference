import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/core/primitive_nodes.dart';

void main() {
  test('SwitchNode selects True input when condition is true', () async {
    final node = SwitchNode();
    final tree = NodeTree();
    final context = EvaluationContext(tree: tree);

    // Inputs: condition=true, false=Cube, true=Sphere (strings for simplicity here)
    final inputs = {'condition': true, 'false': 'Cube', 'true': 'Sphere'};

    final result = await node.execute(inputs, context);
    expect(result, 'Sphere');
  });

  test('SwitchNode selects False input when condition is false', () async {
    final node = SwitchNode();
    final tree = NodeTree();
    final context = EvaluationContext(tree: tree);

    final inputs = {'condition': false, 'false': 'Cube', 'true': 'Sphere'};

    final result = await node.execute(inputs, context);
    expect(result, 'Cube');
  });
}
