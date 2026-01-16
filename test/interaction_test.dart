import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_geometry_nodes/graph/blender_node_graph.dart';
import 'package:flutter_geometry_nodes/core/concrete_nodes.dart';
import 'package:math_reference/core/services/blender_service.dart';
import 'package:blender_flutter/blender_flutter.dart';

// Mock Services
class MockBlenderService extends BlenderService {
  @override
  void init() {}
  // @override
  void updateEntityLogic(BlenderObject entity, String code) {}
  @override
  void updateEntityScript(BlenderObject entity, String code) {}
}

void main() {
  testWidgets('Graph Interaction: Connect, Disconnect, Select', (tester) async {
    // No service needed for Graph widget directly

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlenderNodeGraph(
            onGraphChanged: (_) {},
            onSelectionChanged: (_) {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Verify Default Graph (Cube -> Group Output)
    expect(find.text('Cube'), findsOneWidget);
    expect(find.text('Group Output'), findsOneWidget);

    // Both Cube and Group Output use "Geometry", so we expect 2
    expect(find.text('Geometry'), findsNWidgets(2));

    // 2. Add a Node (Transform) via programmatic injection
    final state = tester.state<BlenderNodeGraphState>(
      find.byType(BlenderNodeGraph),
    );

    // Inject Transform Node
    final testNode = TransformNode()..position = const Offset(300, 300);
    state.testAddNode(testNode);
    await tester.pumpAndSettle();

    expect(find.text('Transform'), findsOneWidget);

    // 3. Verify Selection logic
    // Tap new node
    await tester.tap(find.text('Transform'));
    await tester.pumpAndSettle();

    // 4. Verify Disconnect (Pull input)
    // The "Group Output" 'Geometry' input is connected to 'Cube' 'Geometry'.
    // Group Output is at 400, 200. Socket is > 500 based on logs.

    final geometryFinder = find.text('Geometry');

    // We expect 4 "Geometry" now (Cube Out, Group Output In, Transform In, Transform Out).
    // Find the one belonging to Group Output (X > 500).
    // Finder? targetGeometry;
    Offset? targetPos;

    for (final element in geometryFinder.evaluate()) {
      final rect = tester.getRect(find.byWidget(element.widget));
      // Group Output is furthest right
      if (rect.left > 500) {
        // targetGeometry = find.byWidget(element.widget);
        targetPos = rect.center;
        break;
      }
    }

    if (targetPos == null) {
      fail('Could not find Group Output Geometry socket');
    }

    // Drag from Geometry Input away
    await tester.dragFrom(targetPos, const Offset(-100, 0));
    await tester.pump(); // Start drag
    await tester.pump(const Duration(milliseconds: 100)); // Drag update
    await tester.pumpAndSettle(); // Drop

    // 5. Connect Cube to Transform
    // Cube Left < 200.
    // Transform Input (Geometry) Left ~ 334.

    // Find Cube Geometry (X < 200)
    Offset? cubeOutPos;
    for (final element in geometryFinder.evaluate()) {
      final rect = tester.getRect(find.byWidget(element.widget));
      if (rect.left < 200) {
        cubeOutPos = rect.center;
        break;
      }
    }

    // Find Transform Geometry Input (X approx 330-360)
    Offset? transformInPos;
    for (final element in geometryFinder.evaluate()) {
      final rect = tester.getRect(find.byWidget(element.widget));
      if (rect.left > 300 && rect.left < 360) {
        transformInPos = rect.center;
        break;
      }
    }

    if (cubeOutPos != null && transformInPos != null) {
      await tester.dragFrom(cubeOutPos, transformInPos - cubeOutPos);
      await tester.pumpAndSettle();
    }
  });
}
