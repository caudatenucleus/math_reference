import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/shell/app_shell.dart';
import 'package:provider/provider.dart';
import 'package:flutter_geometry_nodes/core/geometry_context.dart';

void main() {
  testWidgets('Library Math Layout Overflow Test (Narrow Width)', (
    WidgetTester tester,
  ) async {
    // 1. Set a very narrow surface size to simulate a small split panel
    // 250px is the width mentioned in the error log (251.2)
    tester.view.physicalSize = const Size(300, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    // Initialize Exception tracking
    final List<FlutterErrorDetails> errors = [];
    final originalOnError = FlutterError.onError;
    FlutterError.onError = (FlutterErrorDetails details) {
      errors.add(details);
      originalOnError?.call(details);
    };
    addTearDown(() {
      FlutterError.onError = originalOnError;
    });

    await tester.pumpWidget(
      MaterialApp(
        home: MultiProvider(
          providers: [ChangeNotifierProvider(create: (_) => NodeTree())],
          child: const AppShell(),
        ),
      ),
    );

    await tester.pumpAndSettle();

    // 2. Open Library and Navigate to Math Content
    // Use "2.5 Product Metric" as it was the source of the reported overflow (Inline Math)
    final sectionFinder = find.textContaining('2.5 Product Metric');
    // If not found, we might need to expand groups. But currently tree is flat or auto-expanded?
    // Based on previous logs, the tree seems visible.

    if (sectionFinder.evaluate().isEmpty) {
      // Fallback to "1.1 Sets" if 1.3 is not visible, but we really want 1.3
      // Maybe scroll?
      await tester.scrollUntilVisible(sectionFinder, 100);
    }

    expect(
      sectionFinder,
      findsOneWidget,
      reason: "Section 2.5 should be visible",
    );
    await tester.tap(sectionFinder);
    await tester.pump();
    await tester.pumpAndSettle();

    // 3. Verify no Overflows
    // The mere act of layout during pump would trigger the error if overflow exists.
    // We check our captured errors list.

    final overflowErrors = errors
        .where(
          (e) =>
              e.toString().contains('overflowed') ||
              e.exception.toString().contains('overflowed'),
        )
        .toList();

    if (overflowErrors.isNotEmpty) {
      fail("Layout Overflow detected:\n${overflowErrors.first.toString()}");
    }
  });
}
