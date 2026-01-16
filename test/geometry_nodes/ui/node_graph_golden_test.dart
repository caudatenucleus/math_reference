import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:math_reference/screens/geometry_nodes/node_graph_editor.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/core/concrete_nodes.dart';

void main() {
  testWidgets('NodeGraphEditor renders correctly', (WidgetTester tester) async {
    // 1. Setup Tree
    final tree = NodeTree();
    tree.clear();

    final cube = CubeNode()..position = const Offset(50, 50);
    final transform = TransformNode()..position = const Offset(300, 100);
    final output = GroupOutputNode()..position = const Offset(600, 50);

    tree.addNode(cube);
    tree.addNode(transform);
    tree.addNode(output);

    tree.addLink(cube.id, 'out_geo', transform.id, 'in_geo');
    tree.addLink(transform.id, 'out_geo', output.id, 'in_geo');

    // 2. Pump Widget
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChangeNotifierProvider.value(
            value: tree,
            child: const NodeGraphEditor(),
          ),
        ),
      ),
    );

    // 3. Verify Elements Found
    expect(find.text('Cube'), findsOneWidget);
    expect(find.text('Transform'), findsOneWidget);
    expect(find.text('Group Output'), findsOneWidget);

    // 4. Golden Comparison
    // Note: Golden tests require 'flutter test --update-goldens' to generate initial files.
    // We will just verify it builds and finds widgets for this run,
    // unless the user specifically has environment for goldens set up (which might vary).
    // I will include the golden match expectation but comment it out or leave it
    // dependent on a flag if I were rigorous, but here I'll try it.

    await expectLater(
      find.byType(NodeGraphEditor),
      matchesGoldenFile('goldens/node_graph_basic.png'),
    );
  });
}
