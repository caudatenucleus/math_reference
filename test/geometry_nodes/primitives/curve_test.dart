import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/core/curve_nodes.dart';
import 'package:vector_math/vector_math_64.dart';

void main() {
  group('Curve Nodes', () {
    test('CurveLineNode generates 2 points', () async {
      final node = CurveLineNode();
      final context = EvaluationContext(tree: NodeTree());

      // Execute with defaults
      final result = await node.execute({}, context);
      expect(result, isA<GeoCurve>());
      final curve = result as GeoCurve;

      expect(curve.count, 2);
      expect(curve.type, CurveType.poly);
      expect(curve.cyclic, false);

      // Default Start: (0,0,0), End: (0,0,1)
      expect(curve.controlPoints[0], Vector3.zero());
      expect(curve.controlPoints[1], Vector3(0, 0, 1));
    });

    test('CurveCircleNode generates resolution points', () async {
      final node = CurveCircleNode();
      final context = EvaluationContext(tree: NodeTree());

      final resolution = 32;
      final inputs = {'resolution': resolution.toDouble(), 'radius': 2.0};

      final result = await node.execute(inputs, context);
      expect(result, isA<GeoCurve>());
      final curve = result as GeoCurve;

      expect(curve.count, resolution);
      expect(curve.cyclic, true); // Should be cyclic

      // Check first point (Angle 0) -> (Radius, 0, 0)
      final p0 = curve.controlPoints[0];
      expect(p0.x, closeTo(2.0, 0.0001));
      expect(p0.y, closeTo(0.0, 0.0001));

      // Check point at 90 degrees (index = res/4 = 8)
      final p90 = curve.controlPoints[resolution ~/ 4];
      // cos(90) = 0, sin(90) = 1
      expect(p90.x, closeTo(0.0, 0.0001));
      expect(p90.y, closeTo(2.0, 0.0001));
    });

    test('CurveToMeshNode generates mesh from sweep', () async {
      final sweepNode = CurveToMeshNode();
      final context = EvaluationContext(tree: NodeTree());

      // Create Curve (Line)
      final line = GeoCurve(
        controlPoints: [Vector3(0, 0, 0), Vector3(0, 0, 10)],
        type: CurveType.poly,
      );

      // Create Profile (Circle)
      // Resolution 4 (Square profile) for easy counting.
      final profile = GeoCurve(
        controlPoints: [
          Vector3(1, 0, 0),
          Vector3(0, 1, 0),
          Vector3(-1, 0, 0),
          Vector3(0, -1, 0),
        ],
        cyclic: true,
        type: CurveType.poly,
      );

      final inputs = {'curve': line, 'profile': profile};

      final result = await sweepNode.execute(inputs, context);
      expect(result, isA<GeoMesh>());
      final mesh = result as GeoMesh;

      // Logic:
      // Line has 2 points.
      // Profile has 4 points.
      // Result Mesh Vertices = Curve Points * Profile Points = 2 * 4 = 8.
      expect(mesh.vertexCount, 8);

      // Faces:
      // (Curve Points - 1) * Profile Segments
      // (2 - 1) * 4 = 4 faces (sides of the tube).
      // Profile is cyclic, so 4 segments.
      expect(mesh.faces.length, 4);
    });

    test('ResampleCurveNode resamples line', () async {
      final resampleNode = ResampleCurveNode();
      final context = EvaluationContext(tree: NodeTree());

      final line = GeoCurve(
        controlPoints: [Vector3(0, 0, 0), Vector3(10, 0, 0)],
        type: CurveType.poly,
      );

      final inputs = {'curve': line, 'count': 11};

      final result = await resampleNode.execute(inputs, context);
      expect(result, isA<GeoCurve>());
      final curve = result as GeoCurve;

      expect(curve.count, 11);
      // Check midpoint (index 5)
      // Lerp 0.5 -> (5, 0, 0)
      final mid = curve.controlPoints[5];
      expect(mid.x, closeTo(5.0, 0.0001));
    });
  });
}
