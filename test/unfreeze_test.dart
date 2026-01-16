import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/shell/app_shell.dart';
import 'package:math_reference/core/services/blender_service.dart';
import 'package:flutter_geometry_nodes/ui/node_search_palette.dart';

// Reuse Mock from stability_smoke_test or define here
class MockBlenderService extends BlenderService {
  @override
  void init() {}

  @override
  void updateEntityScript(dynamic entity, String script) {}
}

void main() {
  group('Phase 22.5 Unfreeze Tests', () {
    testWidgets('Shift+A triggers palette with Intent pattern', (tester) async {
      await tester.pumpWidget(const MaterialApp(home: AppShell()));

      // 1. Initial State
      expect(find.byType(NodeSearchPalette), findsNothing);

      // 2. Trigger Shortcut (Shift + A)
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // 3. Verify Palette Opens
      expect(find.byType(NodeSearchPalette), findsOneWidget);
      expect(find.text('Search...'), findsOneWidget);
    });

    testWidgets('Node Spawn does not freeze UI (Microtask check)', (
      tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: AppShell()));

      // Open Palette
      await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);
      await tester.pump(const Duration(milliseconds: 50));
      await tester.pump(const Duration(milliseconds: 50));

      // Find text field and type "Cube"
      final field = find.descendant(
        of: find.byType(NodeSearchPalette),
        matching: find.byType(TextField),
      );
      await tester.enterText(field, 'Cube');
      await tester.pump(const Duration(milliseconds: 50));

      // Tap Cube
      await tester.tap(find.text('Cube').last);

      // Dispatch happens on microtask, wait for it and close animation
      await tester.pump();
      await tester.pumpAndSettle();

      // Palette should close
      expect(find.byType(NodeSearchPalette), findsNothing);

      // Node should appear (2 found: 1 default, 1 added)
      expect(find.text('Cube'), findsNWidgets(2));
    });
  });
}
