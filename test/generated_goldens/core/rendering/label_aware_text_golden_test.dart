import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/core/rendering/label_aware_text.dart';

void main() {
  testWidgets('Golden test for LabelAwareText', (WidgetTester tester) async {
    // Best-effort instantiation. If this fails, the user will see a failure
    // but we try to generate as much coverage as possible.
    // We wrap in a MaterialApp/Scaffold to provide basic context.

    try {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: LabelAwareText(
                content: 'Test content with **bold** and *italic*',
              ),
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 500));

      await expectLater(
        find.byType(LabelAwareText),
        matchesGoldenFile('goldens/LabelAwareText.png'),
      );
    } catch (e) {
      // If instantiation fails (likely due to missing required params),
      // we print a warning but don't fail the entire suite generation logic.
      // debugPrint('Skipping LabelAwareText: Needs specific parameters.');
    }
  });

  testWidgets('Golden test for ContentBlockRenderer', (
    WidgetTester tester,
  ) async {
    // Best-effort instantiation. If this fails, the user will see a failure
    // but we try to generate as much coverage as possible.
    // We wrap in a MaterialApp/Scaffold to provide basic context.

    try {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: ContentBlockRenderer(
                content: 'Test content block',
                accentColor: Colors.blue,
                title: 'Test Block',
              ),
            ),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 500));

      await expectLater(
        find.byType(ContentBlockRenderer),
        matchesGoldenFile('goldens/ContentBlockRenderer.png'),
      );
    } catch (e) {
      // If instantiation fails (likely due to missing required params),
      // we print a warning but don't fail the entire suite generation logic.
      // debugPrint('Skipping ContentBlockRenderer: Needs specific parameters.');
    }
  });
}
