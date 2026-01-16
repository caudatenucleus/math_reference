import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/shell/app_shell.dart';
import 'package:math_reference/core/services/blender_service.dart';
import 'package:flutter_geometry_nodes/viewport/blender_viewport_bridge.dart';
import 'package:flutter_geometry_nodes/viewport/blender_viewport.dart'; // Added this
import 'package:flutter_geometry_nodes/graph/blender_node_graph.dart';
import 'package:flutter_geometry_nodes/editor/blender_code_editor.dart';

import 'package:provider/provider.dart';
import 'package:flutter_geometry_nodes/core/geometry_context.dart';

// --- Mocks ---

class MockViewportController extends ViewportController {
  @override
  ViewportMode get mode => ViewportMode.object;

  @override
  TransformMode get transformMode => TransformMode.none;

  @override
  AxisConstraint get axisConstraint => AxisConstraint.none;
}

void main() {
  group('AppShell Integration Smoke Test', () {
    late MockBlenderService mockService;

    setUp(() {
      mockService = MockBlenderService();
    });

    testWidgets('Boot Check: UI Composition', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MultiProvider(
            providers: [ChangeNotifierProvider(create: (_) => NodeTree())],
            child: AppShell(),
          ),
        ),
      );

      // Open Code Editor (Index 3)
      await tester.tap(find.byIcon(Icons.code));
      await tester.pumpAndSettle(); // Allow animation/rebuild

      // Verify 3 Panes
      expect(find.byType(BlenderViewport), findsOneWidget);
      expect(find.byType(BlenderNodeGraph), findsOneWidget);
      expect(find.byType(BlenderCodeEditor), findsOneWidget);
    });

    testWidgets('Wiring Check: Editor -> Engine', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MultiProvider(
            providers: [ChangeNotifierProvider(create: (_) => NodeTree())],
            child: AppShell(),
          ),
        ),
      );

      // Open Code Editor
      await tester.tap(find.byIcon(Icons.code));
      await tester.pump();

      // 1. Find Editor (TextField inside BlenderCodeEditor)
      // The Editor is wrapped in a Container, then TextField.
      // We look for the TextField specifically inside the code partition.
      // Since AppShell structure is complex, finding by descendant is safest.
      final editorFinder = find.descendant(
        of: find.byType(BlenderCodeEditor),
        matching: find.byType(TextField),
      );
      expect(editorFinder, findsOneWidget);

      // 2. Enter Text
      await tester.enterText(editorFinder, 'mesh.cube()');
      await tester.pump(); // Rebuild for text update

      // 3. Wait for Debounce (50ms in code, wait 100ms safe)
      await tester.pumpAndSettle(const Duration(milliseconds: 100));

      // 4. Verify Service Call
      expect(mockService.updateScriptCalls, contains('mesh.cube()'));
    });
  });
}
