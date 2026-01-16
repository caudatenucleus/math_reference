import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/node_graph_editor.dart';
import 'package:math_reference/screens/geometry_nodes/core/concrete_nodes.dart';
import 'package:provider/provider.dart';
import 'package:math_reference/core/selection/selection_manager.dart';

void main() {
  testWidgets('Drag Connection from Output to Input', (tester) async {
    // 1. Setup Graph
    final tree = NodeTree();
    tree.clear();
    final selectionManager = SelectionManager();

    final cubeNode = CubeNode()..position = const Offset(100, 100);
    final transNode = TransformNode()..position = const Offset(400, 100);

    tree.addNode(cubeNode);
    tree.addNode(transNode);

    await tester.pumpWidget(
      MaterialApp(
        home: MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: tree),
            ChangeNotifierProvider.value(value: selectionManager),
          ],
          child: const Scaffold(body: NodeGraphEditor()),
        ),
      ),
    );

    // 2. Find Sockets via Draggables/Targets
    final cubeFinder = find.byKey(ValueKey(cubeNode.id));
    final transFinder = find.byKey(ValueKey(transNode.id));

    final sourceDraggable = find.descendant(
      of: cubeFinder,
      matching: find.byWidgetPredicate((widget) => widget is Draggable),
    );

    final targetDragTarget = find
        .descendant(
          of: transFinder,
          matching: find.byWidgetPredicate((widget) => widget is DragTarget),
        )
        .first; // Geometry Input

    expect(sourceDraggable, findsOneWidget);
    expect(targetDragTarget, findsOneWidget);

    final sourceCenter = tester.getCenter(sourceDraggable);
    final targetCenter = tester.getCenter(targetDragTarget);

    // 3. Perform Drag
    // Use dragFrom which encapsulates start, move, end
    await tester.dragFrom(sourceCenter, targetCenter - sourceCenter);
    await tester.pump();

    // Avoid pumpAndSettle in case of persistent animations (e.g. blinking cursors or unknown infinite anims)
    // Just pump enough time for any transitions.
    await tester.pump(const Duration(milliseconds: 500));

    // 4. Verify Connection
    expect(tree.links.length, equals(1));
    final link = tree.links.first;
    expect(link.fromNodeId, equals(cubeNode.id));
    expect(link.toNodeId, equals(transNode.id));
  });
}
