import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/geometry_nodes/core/node_project_state.dart';
import 'package:math_reference/screens/geometry_nodes/node_graph_editor.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('Features Demo Golden Test', (WidgetTester tester) async {
    // Setup NodeProjectState with features demo
    final projectState = NodeProjectState(); // This inits demos
    projectState.setActiveTree('features');

    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: MultiProvider(
          providers: [
            ChangeNotifierProvider.value(value: projectState),
            // GeometryNodesPanel likely listens to projectState or provides its own tree handling
          ],
          child: Scaffold(
            body: NodeGraphEditor(tree: projectState.trees['features']!),
          ),
        ),
      ),
    );

    // Wait for everything to settle
    await tester.pumpAndSettle();

    // Check if key widgets are present
    expect(find.text('Switch'), findsOneWidget);
    expect(find.text('Boolean'), findsOneWidget);
    expect(find.text('Vector'), findsOneWidget);
    expect(find.byType(Checkbox), findsOneWidget);

    // Golden File Verification
    await expectLater(
      find.byType(NodeGraphEditor),
      matchesGoldenFile('goldens/features_demo.png'),
    );
  });
}
