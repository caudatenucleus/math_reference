import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/node_graph_editor.dart';

// Since we are not actually generating goldens here (headless env),
// we will do a widget test that checks for presence of nodes.
void main() {
  testWidgets('Node Graph Editor renders nodes and connections', (
    WidgetTester tester,
  ) async {
    final tree = NodeTree();

    // Fix overlap: Set positions for default nodes
    final nodes = tree.nodes.values.toList();
    if (nodes.length >= 3) {
      nodes[0].position = const Offset(100, 100); // Cube
      nodes[1].position = const Offset(300, 100); // Transform
      nodes[2].position = const Offset(500, 100); // Output
    }

    await tester.pumpWidget(
      MaterialApp(
        home: MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: tree),
            ChangeNotifierProvider(create: (_) => NodeGraphController()),
          ],
          child: const Scaffold(body: NodeGraphEditor()),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // Verify Nodes are present
    expect(find.text('Cube'), findsOneWidget);
    expect(find.text('Transform'), findsOneWidget);
    expect(find.text('Group Output'), findsOneWidget);

    // Verify Sockets are present
    expect(find.text('Geometry'), findsAtLeastNWidgets(3));
    expect(find.text('Translation'), findsOneWidget);

    // Test Dragging logic (simulate drag)
    // Find the header of Cube Node
    final cubeFinder = find.text('Cube');
    final initialLoc = tester.getCenter(cubeFinder);

    await tester.drag(cubeFinder, const Offset(100, 50));
    await tester.pump();

    final newLoc = tester.getCenter(cubeFinder);
    expect(newLoc, equals(initialLoc + const Offset(100, 50)));
  });
}
