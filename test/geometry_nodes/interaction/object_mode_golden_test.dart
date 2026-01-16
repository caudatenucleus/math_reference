import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/core/object_nodes.dart';
import 'package:math_reference/screens/geometry_nodes/rendering/geometry_render_tab.dart';
import 'package:vector_math/vector_math_64.dart';

void main() {
  testWidgets('Object Mode Selection Golden Test', (WidgetTester tester) async {
    // 1. Setup Node Tree with 2 Objects
    final tree = NodeTree();
    final obj1 = ObjectNode(
      id: 'obj1',
      name: 'Cube 1',
      position: const Offset(100, 100),
      // Positioned at X=-2 (World)
      initialMatrix: Matrix4.translation(Vector3(-2, 0, 0)),
    );
    final obj2 = ObjectNode(
      id: 'obj2',
      name: 'Cube 2',
      position: const Offset(300, 100),
      // Positioned at X=2 (World)
      initialMatrix: Matrix4.translation(Vector3(2, 0, 0)),
    );
    tree.addNode(obj1);
    tree.addNode(obj2);

    // 2. Load Widget
    // Set a fixed surface size for consistent goldens
    tester.view.physicalSize = const Size(800, 600);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(MaterialApp(home: GeometryRenderTab(tree: tree)));
    await tester.pumpAndSettle();

    // 3. Verify Initial State (None Selected)
    await expectLater(
      find.byType(GeometryRenderTab),
      matchesGoldenFile('goldens/object_mode_initial.png'),
    );

    // 4. Tap on Object 1
    // Screen Center (400, 300).
    // Camera is at (10,10,10) looking at (0,0,0).
    // Viewport vector roughly (-1, -1, -1) normalized.
    // Right vector is roughly (-1, 0, 1) normalized?
    // Using simple logic: -2 is to the "Left".
    // Try tapping at (200, 350)
    await tester.tapAt(const Offset(200, 350));
    await tester.pumpAndSettle();

    // 5. Verify Selection State (Object 1 Selected -> Orange Outline)
    await expectLater(
      find.byType(GeometryRenderTab),
      matchesGoldenFile('goldens/object_mode_selected.png'),
    );
  });
}
