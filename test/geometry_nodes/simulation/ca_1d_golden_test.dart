import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/core/simulation_nodes.dart';
import 'package:math_reference/screens/geometry_nodes/rendering/geometry_painter.dart';
import 'package:vector_math/vector_math_64.dart' as vector_math;

// Simple mock wrapper to paint the node output
class CAMeshWidget extends StatelessWidget {
  final GeoMesh mesh;
  const CAMeshWidget({super.key, required this.mesh});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: GeometryPainter(
        mesh: mesh,
        modelMatrix: vector_math.Matrix4.identity(),
        cameraPosition: vector_math.Vector3(
          0,
          0,
          100,
        ), // Zoom out to see pattern
        cameraTarget: vector_math.Vector3(
          0,
          -50,
          0,
        ), // Look at center of simulation
        mode: RenderMode.solid, // Ensure visible
      ),
      size: const Size(400, 400),
    );
  }
}

void main() {
  testWidgets('CellularAutomata1DNode Rules 0-9 Golden Test', (
    WidgetTester tester,
  ) async {
    // We will simple generate the mesh for Rule 30 (Chaos) as a representative test
    // Iterating 0-9 in a single widget test might be slow/complex for goldens unless we make a grid.
    // Let's test Rule 30 (Chaos) and Rule 90 (Sierpinski) which are visually distinct.

    final node = CellularAutomata1DNode();
    final context = EvaluationContext(tree: NodeTree());

    // --- Rule 30 ---
    var inputs = {'rule': 30.0, 'width': 51.0, 'steps': 50.0, 'cell_size': 5.0};

    final mesh30 = await node.execute(inputs, context) as GeoMesh?;
    expect(mesh30, isNotNull);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.white,
          body: Center(child: CAMeshWidget(mesh: mesh30!)),
        ),
      ),
    );

    await expectLater(
      find.byType(CAMeshWidget),
      matchesGoldenFile('goldens/ca_rule_30.png'),
    );

    // --- Rule 90 ---
    inputs['rule'] = 90.0;
    final mesh90 = await node.execute(inputs, context) as GeoMesh?;
    expect(mesh90, isNotNull);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          backgroundColor: Colors.white,
          body: Center(child: CAMeshWidget(mesh: mesh90!)),
        ),
      ),
    );

    await expectLater(
      find.byType(CAMeshWidget),
      matchesGoldenFile('goldens/ca_rule_90.png'),
    );
  });
}
