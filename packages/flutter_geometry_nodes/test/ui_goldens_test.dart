import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:blender_flutter/blender_flutter.dart';
import 'package:vector_math/vector_math_64.dart' as vm;
import 'package:flutter_geometry_nodes/editor/blender_code_editor.dart';
import 'package:flutter_geometry_nodes/graph/blender_node_graph.dart';
import 'package:flutter_geometry_nodes/viewport/blender_gizmo_overlay.dart';

// Mock BlenderObject since we can't create real FFI objects in widgets test easily without backend
// However, the widget accepts it. We can pass a dummy if the widget doesn't dereference it purely for UI.
// Or we relying on the widget structure to not dereference immediately.
import 'dart:ffi';

void main() {
  group('UI Visual Regression (Goldens)', () {
    testWidgets('Editor Syntax Highlighting', (WidgetTester tester) async {
      // Setup
      // We need to pass a valid-looking pointer or modify widget to accept nullable for testing?
      // The widget requires `required this.targetEntity`.
      // We'll create a dummy using a nullptr for now (unsafe if dereferenced, but unsafe logic is mocked in build).
      final dummyObject = BlenderObject(nullptr);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BlenderCodeEditor(
              targetEntity: dummyObject,
              initialCode: 'var x = mesh.cube();',
            ),
          ),
        ),
      );

      await tester.pumpAndSettle(); // Allow highlighting build

      await expectLater(
        find.byType(BlenderCodeEditor),
        matchesGoldenFile('goldens/editor_syntax.png'),
      );
    });

    testWidgets('Node Graph Wiring', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: BlenderNodeGraph(onGraphChanged: (code) {})),
        ),
      );

      // Programmatically add nodes (by tapping button)
      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();

      await expectLater(
        find.byType(BlenderNodeGraph),
        matchesGoldenFile('goldens/graph_wiring.png'),
      );
    });

    testWidgets('Gizmo Overlay Axes', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BlenderGizmoOverlay(
              selectedObject: BlenderObject(nullptr),
              onTransform: (_) {},
              viewMatrix: vm.Matrix4.identity(),
              projMatrix: vm.Matrix4.identity(),
            ),
          ),
        ),
      );

      await expectLater(
        find.byType(BlenderGizmoOverlay),
        matchesGoldenFile('goldens/gizmo_axes.png'),
      );
    });
  });
}
