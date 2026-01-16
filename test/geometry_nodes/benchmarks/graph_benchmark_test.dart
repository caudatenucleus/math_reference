import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/core/concrete_nodes.dart';
import 'package:math_reference/screens/geometry_nodes/core/advanced_nodes.dart';

void main() {
  test('Node Graph Benchmark', () async {
    final tree = NodeTree();
    tree.clear();

    // 1. Setup Complex Graph
    // 10x10 Grid -> Transform -> Noise Deform -> Output
    final grid = GridNode();
    grid.inputs.firstWhere((s) => s.name == 'Vertices X').value = 50.0;
    grid.inputs.firstWhere((s) => s.name == 'Vertices Y').value = 50.0;

    // (Note: in checking pure overhead, 50x50 = 2500 verts is minimal,
    // but dart vm test might take longer if we go too high without optimized build)

    final transform = TransformNode();
    final output = GroupOutputNode();

    tree.addNode(grid);
    tree.addNode(transform);
    tree.addNode(output);

    tree.addLink(grid.id, 'out_geo', transform.id, 'in_geo');
    tree.addLink(transform.id, 'out_geo', output.id, 'in_geo');

    // 2. Warmup
    final context = EvaluationContext(tree: tree);
    await output.execute({}, context);

    // 3. Measure
    final stopwatch = Stopwatch()..start();
    const iterations = 50;

    for (int i = 0; i < iterations; i++) {
      // Create fresh context to force revalidation?
      // Current implementation doesn't cache across contexts usually.
      final runContext = EvaluationContext(tree: tree);
      await output.execute({}, runContext);
    }

    stopwatch.stop();
    // print(
    //   'Benchmark: ${stopwatch.elapsedMilliseconds} ms for $iterations iterations',
    // );
    // print('Average: ${stopwatch.elapsedMilliseconds / iterations} ms/frame');
  });
}
