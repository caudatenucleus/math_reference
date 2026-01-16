import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/radicals/circle_area_screen.dart';

void main() {
  testWidgets('Golden test for CircleAreaScreen', (WidgetTester tester) async {
    // Best-effort instantiation. If this fails, the user will see a failure
    // but we try to generate as much coverage as possible.
    // We wrap in a MaterialApp/Scaffold to provide basic context.

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: Center(child: CircleAreaScreen())),
      ),
    );

    await tester.pump(const Duration(milliseconds: 500));

    await expectLater(
      find.byType(CircleAreaScreen),
      matchesGoldenFile('goldens/CircleAreaScreen.png'),
    );
  });
}
