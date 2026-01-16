import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/core/selection/selection_manager.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:flutter_geometry_nodes/viewport/blender_viewport_bridge.dart';
import 'package:math_reference/screens/shell/widgets/viewport_sync_manager.dart';
import 'package:math_reference/screens/geometry_nodes/core/concrete_nodes.dart'; // Real definition
import 'package:provider/provider.dart';
import 'package:vector_math/vector_math_64.dart' as vm;

void main() {
  testWidgets('Viewport Transform updates Node Translation', (tester) async {
    // 1. Setup
    final nodeTree = NodeTree();
    final selectionManager = SelectionManager();
    final viewportController = ViewportController();

    // Create Real Node
    final transformNode = TransformNode();
    nodeTree.addNode(transformNode);

    // 2. Select the node
    selectionManager.select(transformNode.id);

    // 3. Pump the Widget Tree
    await tester.pumpWidget(
      MaterialApp(
        home: MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: nodeTree),
            ChangeNotifierProvider.value(value: selectionManager),
          ],
          child: ViewportSyncManager(
            controller: viewportController,
            child: Container(),
          ),
        ),
      ),
    );

    // 4. Simulate Viewport Action
    // Start G (Grab)
    viewportController.startTransform(TransformMode.translate);

    // Move mouse (simulated by updating delta)
    final delta = vm.Vector3(5.0, 2.0, 0.0);
    viewportController.updateTransformDelta(delta);

    // Wait for debounce (16ms in SyncManager)
    await tester.pump(const Duration(milliseconds: 100));

    // 5. Verify Node Socket Update
    final socket = transformNode.inputs.firstWhere(
      (s) => s.name == 'Translation',
    );
    final val = socket.value as vm.Vector3;

    // Expect match
    expect(val.x, equals(5.0));
    expect(val.y, equals(2.0));

    // 6. Confirm Transform
    viewportController.confirmTransform();
    await tester.pump();

    // Ensure viewport delta is reset
    expect(viewportController.transformMode, equals(TransformMode.none));
    expect(viewportController.currentDelta, equals(vm.Vector3.zero()));

    // Ensure node value PERSISTS
    expect((socket.value as vm.Vector3).x, equals(5.0));
  });
}
