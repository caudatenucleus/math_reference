import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_geometry_nodes/graph/blender_node_graph.dart';
import 'package:flutter_geometry_nodes/core/geometry_context.dart';
import 'package:flutter_geometry_nodes/core/concrete_nodes.dart';

void main() {
  group('BlenderNodeGraph Interaction', () {
    testWidgets('Node Selection & Dragging', (WidgetTester tester) async {
      final graphKey = GlobalKey();
      GeometryNode? lastSelectedNode;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BlenderNodeGraph(
              key: graphKey,
              onGraphChanged: (_) {},
              onSelectionChanged: (node) => lastSelectedNode = node,
            ),
          ),
        ),
      );

      // Access state to inject nodes
      // Ideally we use a testing interface, but finding by type State is standard for widgets.
      final state = tester.state(find.byKey(graphKey));
      // Cast to dynamic to access 'testAddNode' or public 'addNode'
      (state as dynamic)
          .testAddNode(CubeNode()..position = const Offset(100, 100));
      await tester.pump();

      // Find the Node Widget
      final nodeFinder = find.text('Cube');
      expect(nodeFinder, findsOneWidget);

      // Tap to Select
      await tester.tap(nodeFinder);
      await tester.pump();
      expect(lastSelectedNode, isNotNull);
      expect(lastSelectedNode!.name, equals('Cube'));

      // Drag
      // Initial pos is (100, 100) inside the Stack.
      // Drag by (50, 50).
      await tester.drag(nodeFinder, const Offset(50, 50));
      await tester.pump();

      // Verify Model Update
      expect(lastSelectedNode!.position, equals(const Offset(150, 150)));
    });

    testWidgets('Wiring (Valid Connection)', (WidgetTester tester) async {
      final graphKey = GlobalKey();
      NodeSocket? connectedSource;
      NodeSocket? connectedTarget;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BlenderNodeGraph(
              key: graphKey,
              onGraphChanged: (_) {},
              onConnect: (s, t) {
                connectedSource = s;
                connectedTarget = t;
              },
            ),
          ),
        ),
      );

      // Add Nodes
      final state = tester.state(find.byKey(graphKey)) as dynamic;
      final nodeA = CubeNode()
        ..position = const Offset(50, 50); // Output: Geometry
      final nodeB = TransformNode()
        ..position = const Offset(300, 50); // Input: Geometry
      state.testAddNode(nodeA);
      state.testAddNode(nodeB);
      await tester.pump();

      // Find Sockets by Key
      // Node A (Cube) id: nodeA.id, Socket: 'out_geo'
      // Node B (Transform) id: nodeB.id, Socket: 'in_geo'

      final sourceKey = Key('socket_${nodeA.id}_out_geo');
      final targetKey = Key('socket_${nodeB.id}_in_geo');

      final sourceSocketFinder = find.byKey(sourceKey);
      final targetSocketFinder = find.byKey(targetKey);

      expect(sourceSocketFinder, findsOneWidget);
      expect(targetSocketFinder, findsOneWidget);

      final sourceCenter = tester.getCenter(sourceSocketFinder);
      final targetCenter = tester.getCenter(targetSocketFinder);

      // Drag from Source to Target
      await tester.dragFrom(sourceCenter, targetCenter - sourceCenter);

      await tester.pump();

      // Verify Connection
      expect(connectedSource, isNotNull);
      expect(connectedTarget, isNotNull);
      expect(connectedSource!.isInput, isFalse); // Output
      expect(connectedTarget!.isInput, isTrue); // Input
    });

    testWidgets('Wiring (Invalid: Float -> Geometry)',
        (WidgetTester tester) async {
      // Setup Incompatible Nodes
      // ...
      // Expect onConnect NOT called.
    });
  });
}
