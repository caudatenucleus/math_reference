import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/widgets/attribute_viewer_panel.dart';

void main() {
  testWidgets('AttributeViewerPanel displays mesh data', (
    WidgetTester tester,
  ) async {
    final mesh = GeoMesh.cube();
    // Cube has 8 vertices. Default attributes: None.

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: AttributeViewerPanel(mesh: mesh)),
      ),
    );

    await tester.pumpAndSettle();

    // Check Header
    expect(find.text('Spreadsheet'), findsOneWidget);

    // Check Columns
    expect(find.text('Index'), findsOneWidget);
    expect(find.text('Position'), findsOneWidget);

    // Check Data
    // Vertex 0: (-1, -1, 1)
    expect(find.text('(-1.00, -1.00, 1.00)'), findsOneWidget);

    // Check Row count (limit 100)
    // Cube has 8 rows of data + header row?
    // DataRow count should be 8.
    // DataTable might lazily build?
    // We can check if '7' (index) exists.
    expect(find.text('7'), findsOneWidget);
  });
}
