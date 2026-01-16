import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/node_graph_editor.dart';
import 'package:math_reference/screens/geometry_nodes/core/concrete_nodes.dart';
import 'package:math_reference/screens/geometry_nodes/core/command.dart';
import 'package:provider/provider.dart';
import 'package:math_reference/core/selection/selection_manager.dart';

void main() {
  testWidgets('Select Node on Tap', (tester) async {
    // 1. Setup
    final tree = NodeTree();
    tree.clear();
    final selectionManager = SelectionManager();
    final undoManager = NodeUndoManager();
    final controller = NodeGraphController();

    final cubeNode = CubeNode()..position = const Offset(100, 100);
    tree.addNode(cubeNode);

    await tester.pumpWidget(
      MaterialApp(
        home: MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: tree),
            ChangeNotifierProvider.value(value: selectionManager),
            ChangeNotifierProvider.value(value: undoManager),
            ChangeNotifierProvider.value(value: controller),
          ],
          child: const Scaffold(body: NodeGraphEditor()),
        ),
      ),
    );

    // 2. Find Node
    final nodeFinder = find.byKey(ValueKey(cubeNode.id));
    expect(nodeFinder, findsOneWidget);

    // 3. Verify Initial State
    expect(selectionManager.primarySelectedId, isNull);

    // Let widget build once more
    await tester.pump(const Duration(milliseconds: 100));

    // 4. Tap at fixed offset inside node (previously worked)
    await tester.tapAt(const Offset(200, 160));
    await tester.pump(const Duration(milliseconds: 100));

    // 5. Verify Selection
    expect(selectionManager.primarySelectedId, equals(cubeNode.id));
  });
}
