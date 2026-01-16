import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/shell/app_shell.dart';
import 'package:provider/provider.dart';
import 'package:flutter_geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/library/library_controller.dart';
import 'package:math_reference/core/logging/logging.dart';

void main() {
  testWidgets('Library Label View Freeze Test (Programmatic)', (
    WidgetTester tester,
  ) async {
    // Set decent size
    tester.view.physicalSize = const Size(1200, 800);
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

    // 1. Get Controller from a child widget context (TextField is inside LibraryScreen)
    final LibraryController controller = Provider.of<LibraryController>(
      tester.element(find.byType(TextField)),
      listen: false,
    );

    // 2. Switch to Labels Mode programmatically
    appLogger.info("Switching to Labels view programmatically...");
    controller.setViewMode(LibraryViewMode.labels);

    // 3. Pump and wait - this is where the freeze would happen
    // We expect a frame to be scheduled.
    await tester.pump();

    // If infinite loop occurs, this will timeout
    await tester.pumpAndSettle(const Duration(seconds: 5));

    appLogger.info("Successfully switched to Labels View without freeze.");

    // Verify we are actually in Labels mode (check for presence of Filter Panel)
    expect(find.text("LABELS"), findsOneWidget);

    // 4. Test Interaction: Select a section
    // Manually set selection in controller to mock user clicking an item
    // We just want to test that filtering resets it.
    final dummySection = controller.filteredItems.first.section;
    controller.selectSection(dummySection);
    await tester.pump();

    // 5. Toggle a filter and ensure selection is cleared
    appLogger.info("Simulating Filter Toggle (Definition)...");
    controller.toggleTypeFilter("Definition");
    await tester.pump();

    expect(
      controller.selectedSection,
      isNull,
      reason: "Selection should be cleared when filter is toggled",
    );
    appLogger.info("Selection cleared successfully on filter toggle.");
  });
}
