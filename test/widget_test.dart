import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/main.dart';

void main() {
  testWidgets('Math Visualizer app loads correctly', (
    WidgetTester tester,
  ) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MathVisualizerApp());

    // Allow animations to settle
    await tester.pumpAndSettle();

    // Verify that the home screen loads with the app title
    expect(find.text('Math Visualizer'), findsOneWidget);
    expect(find.text('Learn through visualization'), findsOneWidget);

    // Verify category cards are present
    expect(find.text('Trigonometry'), findsOneWidget);
    expect(find.text('Integration'), findsOneWidget);
    expect(find.text('Games & Quiz'), findsOneWidget);
  });
}
