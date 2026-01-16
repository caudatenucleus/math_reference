import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/core/advanced_nodes.dart';
import 'package:vector_math/vector_math_64.dart';

void main() {
  group('Scattering Nodes', () {
    test('RandomPointsNode generates correct count and range', () async {
      final node = RandomPointsNode();
      final context = EvaluationContext(tree: NodeTree());

      final result = await node.execute({
        'count': 50.0,
        'min': Vector3(0, 0, 0),
        'max': Vector3(10, 10, 10),
        'seed': 42.0,
      }, context);

      expect(result, isA<GeoPoints>());
      final points = result as GeoPoints;
      expect(points.count, 50);

      for (final p in points.positions) {
        expect(p.x, greaterThanOrEqualTo(0));
        expect(p.x, lessThanOrEqualTo(10));
        expect(p.y, greaterThanOrEqualTo(0));
        expect(p.y, lessThanOrEqualTo(10));
        expect(p.z, greaterThanOrEqualTo(0));
        expect(p.z, lessThanOrEqualTo(10));
      }
    });

    test('DistributePointsOnFacesNode generates points on mesh', () async {
      final node = DistributePointsOnFacesNode();
      final context = EvaluationContext(tree: NodeTree());

      // Create a simple quad mesh
      final mesh = GeoMesh.grid(
        sizeX: 2,
        sizeY: 2,
        verticesX: 2,
        verticesY: 2,
      ); // 1 quad

      final result = await node.execute({
        'mesh': mesh,
        'mode': 0.0, // Random
        'density': 20.0, // High density to ensure points
        'seed': 123.0,
      }, context);

      expect(result, isA<GeoPoints>());
      final points = result as GeoPoints;
      expect(points.count, greaterThan(0));

      // Check attributes
      expect(points.attributes.containsKey('normal'), true);
      expect(points.attributes.containsKey('rotation'), true);
    });

    test('Poisson Disk Mode respects minimum distance (Basic Check)', () async {
      final node = DistributePointsOnFacesNode();
      final context = EvaluationContext(tree: NodeTree());
      final mesh = GeoMesh.grid(
        sizeX: 10,
        sizeY: 10,
        verticesX: 2,
        verticesY: 2,
      );

      final result = await node.execute({
        'mesh': mesh,
        'mode': 1.0, // Poisson
        'density': 100.0, // High density request
        'dist_min': 1.0, // Stiff constraint
        'seed': 999.0,
      }, context);

      final points = result as GeoPoints;
      final positions = points.positions;

      // Verify no two points are closer than dist_min
      for (int i = 0; i < positions.length; i++) {
        for (int j = i + 1; j < positions.length; j++) {
          final dist = positions[i].distanceTo(positions[j]);
          expect(dist, greaterThanOrEqualTo(0.99)); // Allow slight float error
        }
      }
    });
  });
}
