import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:math_reference/screens/geometry_nodes/node_graph_editor.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/core/command.dart'; // Added NodeUndoManager

void main() {
  testWidgets('Add Object Menu Shift+A', (tester) async {
    final tree = NodeTree();
    final undoManager = NodeUndoManager();

    // Set fixed size
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1.0;

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: tree),
          ChangeNotifierProvider.value(value: undoManager),
        ],
        child: const MaterialApp(
          home: Scaffold(body: NodeGraphEditor()),
          debugShowCheckedModeBanner: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Initial State
    await expectLater(
      find.byType(NodeGraphEditor),
      matchesGoldenFile('goldens/node_editor_add_menu_initial.png'),
    );

    // Trigger Menu via Shortcut (Shift + A)
    await tester.sendKeyDownEvent(LogicalKeyboardKey.shift);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyA);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shift);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100)); // Animation

    await expectLater(
      find.byType(NodeGraphEditor),
      matchesGoldenFile('goldens/node_editor_add_menu_open.png'),
    );
  });
}
