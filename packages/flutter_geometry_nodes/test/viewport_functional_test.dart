import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_geometry_nodes/viewport/blender_viewport.dart';
import 'package:flutter_geometry_nodes/viewport/blender_viewport_bridge.dart';

void main() {
  group('Viewport Functional Tests', () {
    testWidgets('Renders within App Shell', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Scaffold(
          body: BlenderViewport(controller: ViewportController()),
        ),
      ));
      expect(find.byType(BlenderViewport), findsOneWidget);
    });

    testWidgets('Mode Toggle updates state', (tester) async {
      final controller = ViewportController();
      await tester.pumpWidget(MaterialApp(
        home: BlenderViewport(controller: controller),
      ));

      expect(controller.mode, ViewportMode.object);
      controller.toggleMode();
      expect(controller.mode, ViewportMode.edit);
    });
  });
}
