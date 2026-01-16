import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_geometry_nodes/graph/blender_node_graph.dart';
import 'package:flutter_geometry_nodes/viewport/blender_viewport.dart';
import 'package:flutter_geometry_nodes/viewport/blender_viewport_bridge.dart';
import 'package:flutter_geometry_nodes/core/geometry_context.dart';
import 'package:flutter_geometry_nodes/core/undo_manager.dart' as core;
import 'package:flutter_geometry_nodes/registry/node_registry.dart';

void main() {
  group('Viewport & Spawning Integration', () {
    setUpAll(() {
      // Ensure registry has a node
      NodeRegistry().register('cube', 'Cube', () => _MockNode());
    });

    testWidgets('Spawning Node updates Graph and Undo Stack', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: BlenderNodeGraph(onGraphChanged: (_) {})),
        ),
      );

      final fab = find.byType(FloatingActionButton);
      expect(fab, findsOneWidget);
      await tester.tap(fab);
      await tester.pumpAndSettle();

      expect(find.text('Search nodes...'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'Cube');
      await tester.pumpAndSettle();

      final nodeItem = find.text('Cube');
      expect(nodeItem, findsOneWidget);

      await tester.tap(nodeItem);
      await tester.pump(); // Close dialog

      expect(find.byType(Draggable<NodeSocket>), findsWidgets);
      expect(find.text('Cube'), findsOneWidget);

      expect(core.UndoManager.instance.canUndo, isTrue);
      core.UndoManager.instance.undo();
      await tester.pump();

      expect(find.text('Cube'), findsNothing);
    });

    testWidgets('Viewport Mode Toggling', (tester) async {
      final controller = ViewportController();

      await tester.pumpWidget(
        MaterialApp(home: BlenderViewport(controller: controller)),
      );

      expect(controller.mode, ViewportMode.object);

      // Send Tab key
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(controller.mode, ViewportMode.edit);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      expect(controller.mode, ViewportMode.object);
    });

    test('Selection Logic', () {
      final controller = ViewportController();

      controller.selectNode('node_1');
      expect(controller.selectedNodes, contains('node_1'));

      controller.setMode(ViewportMode.edit);
      expect(controller.selectedVertices, isEmpty);

      controller.selectVertex(0);
      expect(controller.selectedVertices, contains(0));

      controller.setMode(ViewportMode.object);
      expect(controller.selectedVertices, isEmpty);
    });
  });
}

class _MockNode extends GeometryNode {
  _MockNode()
    : super(
        id: 'mock',
        name: 'Cube',
        inputs: [
          NodeSocket(
            id: 'i',
            name: 'Val',
            type: SocketType.float,
            isInput: true,
          ),
        ],
        outputs: [],
      );

  @override
  Future execute(inputs, context) async {}
}
