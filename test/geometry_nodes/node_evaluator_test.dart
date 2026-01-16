import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/core/concrete_nodes.dart';
import 'package:math_reference/screens/geometry_nodes/core/advanced_nodes.dart';
import 'package:math_reference/screens/geometry_nodes/core/node_evaluator.dart';

void main() {
  group('NodeEvaluator Tests', () {
    late NodeEvaluator evaluator;
    late NodeTree tree;

    setUp(() {
      evaluator = NodeEvaluator();
      tree = NodeTree();
      tree.clear(); // Start fresh
    });

    test(
      'Evaluates Grid -> Distribute -> Instance -> Realize -> Output flow',
      () async {
        // 1. Create Nodes
        final grid = GridNode();
        final distribute = DistributePointsOnFacesNode();
        final cube = CubeNode(); // The instance
        final instanceOnPoints = InstanceOnPointsNode();
        final realize = RealizeInstancesNode();
        final output = GroupOutputNode();

        tree.addNode(grid);
        tree.addNode(distribute);
        tree.addNode(cube);
        tree.addNode(instanceOnPoints);
        tree.addNode(realize);
        tree.addNode(output);

        // 2. Connect Nodes
        // Grid -> Distribute (Mesh)
        tree.addLink(grid.id, 'out_geo', distribute.id, 'mesh');

        // Distribute (Points) -> InstanceOnPoints (Points)
        tree.addLink(distribute.id, 'points', instanceOnPoints.id, 'points');

        // Cube (Geometry) -> InstanceOnPoints (Instance)
        tree.addLink(cube.id, 'out_geo', instanceOnPoints.id, 'instance');

        // InstanceOnPoints (Instances) -> Realize (Instances)
        tree.addLink(instanceOnPoints.id, 'instances', realize.id, 'instances');

        // Realize (Geometry) -> Output (Geometry)
        tree.addLink(realize.id, 'geometry', output.id, 'in_geo');

        // 3. Evaluate
        final result = await evaluator.evaluate(tree);

        // 4. Verify
        expect(result, isNotNull);
        expect(result, isA<GeoMesh>());
        final mesh = result as GeoMesh;

        // Grid 2x2 cells (3x3 verts) -> 4 faces
        // Distribute 1 point per face -> 4 points
        // Instance Cube (8 verts) on 4 points -> 32 verts total
        // Realize -> Single mesh with 32 verts
        expect(mesh.vertexCount, equals(32));
      },
    );

    test('Evaluates simple Cube -> Output flow', () async {
      final cube = CubeNode();
      final output = GroupOutputNode();

      tree.addNode(cube);
      tree.addNode(output);

      tree.addLink(cube.id, 'out_geo', output.id, 'in_geo');

      final result = await evaluator.evaluate(tree);

      expect(result, isA<GeoMesh>());
      expect((result as GeoMesh).vertexCount, equals(8));
    });
  });
}
