import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/core/concrete_nodes.dart';
import 'package:math_reference/screens/geometry_nodes/core/advanced_nodes.dart';
import 'package:math_reference/screens/geometry_nodes/core/field_nodes.dart';
import 'package:math_reference/screens/geometry_nodes/core/node_evaluator.dart';

void main() {
  group('Instancing Tests', () {
    late NodeEvaluator evaluator;
    late NodeTree tree;

    setUp(() {
      evaluator = NodeEvaluator();
      tree = NodeTree();
      tree.clear();
    });

    test('Instance on Points with Implicit Constant Scale', () async {
      // Grid -> Distribute -> Instance(Cube) -> Output
      final grid = GridNode();
      final dist = DistributePointsOnFacesNode();
      final cube = CubeNode();
      final instancer = InstanceOnPointsNode();
      final output = GroupOutputNode();

      tree.addNode(grid);
      tree.addNode(dist);
      tree.addNode(cube);
      tree.addNode(instancer);
      tree.addNode(output);

      // Grid -> Distribute
      tree.addLink(grid.id, 'out_geo', dist.id, 'mesh');
      // Distribute -> Points of Instancer
      tree.addLink(dist.id, 'points', instancer.id, 'points');
      // Cube -> Instance of Instancer
      tree.addLink(cube.id, 'out_geo', instancer.id, 'instance');
      // Instancer -> Output
      // Note: Output expects 'geometry'. GeoInstances logic in OutputNode?
      // OutputNode usually just passes through.
      // But wait, GroupOutputNode has input 'in_geo' type 'geometry'.
      // GeoInstances is NOT GeoMesh (it doesn't inherit GeoMesh).
      // We might need RealizeInstancesNode to convert it to Mesh or update OutputNode to accept instances.
      // Current GroupOutputNode assumes Geometry input.
      // Let's use RealizeInstancesNode to check final mesh.

      final realize = RealizeInstancesNode();
      tree.addNode(realize);

      tree.addLink(instancer.id, 'instances', realize.id, 'instances');
      tree.addLink(realize.id, 'geometry', output.id, 'in_geo');

      final result = await evaluator.evaluate(tree);
      expect(result, isA<GeoMesh>());
      final mesh = result as GeoMesh;

      // Grid default 2x2 cells (3x3 verts) -> 4 faces.
      // Distribute 1 point per face -> 4 points.
      // Cube has 8 verts.
      // 4 instances * 8 verts = 32 verts.
      expect(mesh.vertexCount, equals(32));
    });

    test('Instance on Points with Field Scale (Attribute)', () async {
      // Distribute -> Points with "scale" attribute?
      // Or AttributeInput("position") -> Scale?
      // Let's scale instances based on their Position.
      // Positions from Distribute are centers of faces.
      // Grid is centered at Origin.
      // Scale = Position.

      final grid = GridNode();
      final dist = DistributePointsOnFacesNode();
      final cube = CubeNode();
      final instancer = InstanceOnPointsNode();
      final realize = RealizeInstancesNode();
      final output = GroupOutputNode();
      final attrInput = AttributeInputNode(); // "position" by default

      tree.addNode(grid);
      tree.addNode(dist);
      tree.addNode(cube);
      tree.addNode(instancer);
      tree.addNode(realize);
      tree.addNode(output);
      tree.addNode(attrInput);

      tree.addLink(grid.id, 'out_geo', dist.id, 'mesh');
      tree.addLink(dist.id, 'points', instancer.id, 'points');
      tree.addLink(cube.id, 'out_geo', instancer.id, 'instance');
      tree.addLink(attrInput.id, 'attribute', instancer.id, 'scale');
      tree.addLink(instancer.id, 'instances', realize.id, 'instances');
      tree.addLink(realize.id, 'geometry', output.id, 'in_geo');

      final result = await evaluator.evaluate(tree);
      // Just check it doesn't crash and returns valid mesh
      expect(result, isA<GeoMesh>());
      final mesh = result as GeoMesh;
      expect(mesh.vertexCount, equals(32));

      // Optionally verify vertex positions?
      // Instance at (0.5, 0.5) scaled by (0.5, 0.5, 0).
      // Z scale is 0 because grid is flat at Z=0?
      // Yes, Grid Z=0. Position.z = 0.
      // If scale.z = 0, the instance is flat.
      // Check if bounding box Z height is 0.
      // Normal cube bounds: -1 to 1.
      // Scaled by 0 in Z -> Z=0.
      // So all vertices should have Z=0.
      for (int i = 0; i < mesh.vertexCount; i += 3) {
        // Vertices are X, Y, Z tuple in list? No, explicit components in getVertex logic?
        // GeoMesh stores interleaved or not?
        // GeoMesh stores x,y,z,x,y,z...
        final z = mesh.vertices[i * 3 + 2];
        // Due to floating point math, should be close to 0.
        expect(z, closeTo(0.0, 0.0001));
      }
    });
  });
}
