import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_geometry_nodes/viewport/blender_viewport.dart';

void main() {
  testWidgets('BlenderViewport Golden Test', (WidgetTester tester) async {
    // 1. Setup
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: BlenderViewport())),
    );

    // 2. Wait for "GPU Init" text or actual render (Mocked text in previous phase)
    await tester.pumpAndSettle();

    // 3. Find the widget
    final viewportFinder = find.byType(BlenderViewport);
    expect(viewportFinder, findsOneWidget);

    // 4. Capture Golden
    // Note: On actual Flutter GPU output, this would capture the rendered texture.
    // Currently checks the helper text/container.
    await expectLater(
      viewportFinder,
      matchesGoldenFile('goldens/blender_viewport_init.png'),
    );
  });
}
