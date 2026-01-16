import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/shell/app_shell.dart';
import 'package:provider/provider.dart';
import 'package:flutter_geometry_nodes/core/geometry_context.dart';

void main() {
  testWidgets('Library Selection Freeze Test', (WidgetTester tester) async {
    // Set surface size large enough to avoid layout overflows hiding content
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      MaterialApp(
        home: MultiProvider(
          providers: [ChangeNotifierProvider(create: (_) => NodeTree())],
          child: const AppShell(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // 1. Ensure Library is visible
    expect(find.textContaining('Library'), findsWidgets);

    // 2. Find a section to click.
    // We look for the "book" icon which represents a section in our new Tree View.
    final sections = find.byIcon(Icons.book);
    expect(sections, findsWidgets, reason: "No sections found in tree view");

    // 3. Tap the section with Math (1.1 Sets)
    // "1.1 Sets & Maps"
    final mathSection = find.textContaining('1.1');
    expect(mathSection, findsOneWidget);

    await tester.tap(mathSection);
    await tester.pump();

    // 4. Measure time to settle. If this times out or hangs, we reproduced the freeze.
    // .pumpAndSettle will throw if it takes too long.
    await tester.pumpAndSettle(const Duration(seconds: 5));

    // 5. Verify Content Area loaded
    // "Select a section to view content" should NOT be present.
    expect(find.text("Select a section to view content"), findsNothing);

    // In "Safe Mode" we render raw text. Let's check for some raw latex content.
    // e.g. "$$" should be visible if we are rendering raw text.
    // Note: Depends on which section we clicked. The first chapter is "0. Prologue" -> "0.1 What is this?".
    // Does it have math? Maybe.
  });
}
