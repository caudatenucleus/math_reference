import 'dart:math' as math;
import 'dart:typed_data';
import 'package:vector_math/vector_math_64.dart';
import 'geometry_context.dart';

/// Generates a straight Poly or Bezier line.
class CurveLineNode extends GeometryNode {
  CurveLineNode()
    : super(
        id: 'curve_line_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Curve Line',
        inputs: [
          NodeSocket(
            id: 'start',
            name: 'Start',
            type: SocketType.vector,
            isInput: true,
            value: Vector3.zero(),
          ),
          NodeSocket(
            id: 'end',
            name: 'End',
            type: SocketType.vector,
            isInput: true,
            value: Vector3(0, 0, 1),
          ),
        ],
        outputs: [
          NodeSocket(
            id: 'curve',
            name: 'Curve',
            type: SocketType.geometry,
            isInput: false,
          ),
        ],
      );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    final start = inputs['start'] as Vector3? ?? Vector3.zero();
    final end = inputs['end'] as Vector3? ?? Vector3(0, 0, 1);

    // Simple 2-point poly curve
    return GeoCurve(controlPoints: [start, end], type: CurveType.poly);
  }
}

/// Generates a Circle Curve (Poly).
class CurveCircleNode extends GeometryNode {
  CurveCircleNode()
    : super(
        id: 'curve_circle_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Curve Circle',
        inputs: [
          NodeSocket(
            id: 'radius',
            name: 'Radius',
            type: SocketType.float,
            isInput: true,
            value: 1.0,
          ),
          NodeSocket(
            id: 'resolution',
            name: 'Resolution',
            type: SocketType.float,
            isInput: true,
            value: 32.0,
          ),
        ],
        outputs: [
          NodeSocket(
            id: 'curve',
            name: 'Curve',
            type: SocketType.geometry,
            isInput: false,
          ),
        ],
      );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    final radius = inputs['radius'] as double? ?? 1.0;
    final res = (inputs['resolution'] as double? ?? 32.0).toInt();

    final points = <Vector3>[];
    for (int i = 0; i < res; i++) {
      final theta = (i / res) * 2 * math.pi;
      final x = radius * math.cos(theta);
      final y = radius * math.sin(theta);
      points.add(Vector3(x, y, 0.0));
    }

    // Add first point to close loop if not using 'cyclic' flag?
    // GeoCurve has 'cyclic' property.
    return GeoCurve(controlPoints: points, cyclic: true, type: CurveType.poly);
  }
}

/// Converts a Curve to a Mesh (Sweep).
class CurveToMeshNode extends GeometryNode {
  CurveToMeshNode()
    : super(
        id: 'curve_to_mesh_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Curve to Mesh',
        inputs: [
          NodeSocket(
            id: 'curve',
            name: 'Curve',
            type: SocketType.geometry,
            isInput: true,
          ),
          NodeSocket(
            id: 'profile',
            name: 'Profile Curve',
            type: SocketType.geometry,
            isInput: true,
          ),
          // Fill caps?
        ],
        outputs: [
          NodeSocket(
            id: 'mesh',
            name: 'Mesh',
            type: SocketType.geometry,
            isInput: false,
          ),
        ],
      );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    final GeoCurve? mainCurve = inputs['curve'] as GeoCurve?;
    final GeoCurve? profileCurve = inputs['profile'] as GeoCurve?;

    if (mainCurve == null) {
      return null;
    }

    // If no profile, just return wireframe mesh of main curve?
    // Or return nothing? Blender returns nothing if profile missing (unless "Fill Caps" logic).
    // Let's implement basic wireframe if no profile (Line strip).
    if (profileCurve == null) {
      // Convert curve points to Mesh Vertices
      // Faces = edges (actually edges only). GeoMesh supports edges list (TODO).
      // For now, return mesh with no faces, just vertices and maybe edges if we implemented explicit Edge class.
      // But our GeoMesh is face-based primarily for rendering.
      // We'll skip wireframe-only return for now and only support swept mesh.
      return null;
    }

    // Sweep algorithm
    // For each point on mainCurve, place profileCurve oriented to tangent.
    // Connect corresponding profile vertices.

    // 1. Calculate tangents for main curve
    // Simplified: T[i] = P[i+1] - P[i-1] normalized

    final frames = <Matrix4>[];
    final count = mainCurve.count;

    for (int i = 0; i < count; i++) {
      final current = mainCurve.controlPoints[i];

      // Next Point
      Vector3 next;
      if (i < count - 1) {
        next = mainCurve.controlPoints[i + 1];
      } else if (mainCurve.cyclic) {
        next = mainCurve.controlPoints[0];
      } else {
        next = current + Vector3(0, 0, 1); // Fallback tangent
      }

      // Tangent
      Vector3 tangent = (next - current).normalized();
      if (tangent.length == 0.0) {
        tangent = Vector3(0, 0, 1);
      }

      // Normal/Binormal (Frenet) - simplified Up vector Z
      final up = Vector3(0, 0, 1);
      var binormal = up.cross(tangent);
      if (binormal.length < 0.001) {
        binormal = Vector3(1, 0, 0).cross(tangent);
      }
      binormal.normalize();

      final normal = tangent.cross(binormal).normalized();

      // Matrix
      // Columns: Binormal, Normal, Tangent? Or X, Y, Z.
      // We want profile Z to align with Tangent? Or Profile usually is in XY plane.
      // Align Profile Z+ or Y+ with Curve Tangent.
      // Convention: Curve follows Z? Or Profile uses XY and is extruded along Z?
      // Let's assume Profile is in XY Plane. Extrusion direction is its Normal (Z).
      // So we align Profile Local Z to Curve Tangent.

      // Matrix3 rotation
      final rot = Matrix3(
        binormal.x,
        normal.x,
        tangent.x,
        binormal.y,
        normal.y,
        tangent.y,
        binormal.z,
        normal.z,
        tangent.z,
      );

      frames.add(
        Matrix4.compose(
          current,
          Quaternion.fromRotation(rot),
          Vector3(1, 1, 1),
        ),
      );
    }

    // 2. Generate Mesh
    final rawVertices = <double>[];
    final rawColors = <int>[];
    final faces = <GeoFace>[];

    final profileCount = profileCurve.count;

    // Vertices
    for (int i = 0; i < count; i++) {
      final mat = frames[i];
      for (int j = 0; j < profileCount; j++) {
        final p = profileCurve.controlPoints[j];
        final p4 = Vector4(p.x, p.y, p.z, 1.0);
        final worldP = mat * p4;
        rawVertices.addAll([worldP.x, worldP.y, worldP.z]);
        rawColors.add(0xFFFFFFFF);
      }
    }

    // Faces (Quads between rings)
    // If main curve is cyclic, close the loop.
    final loops = mainCurve.cyclic ? count : count - 1;

    for (int i = 0; i < loops; i++) {
      final currRing = i;
      final nextRing = (i + 1) % count;

      for (int j = 0; j < profileCount; j++) {
        // If profile is cyclic (it usually is if it's a circle)
        // But strict Poly Check needed? Assume cyclic profile for now if it looks closed?
        // Or just check profileCurve.cyclic.
        if (!profileCurve.cyclic && j == profileCount - 1) {
          continue;
        }

        final nextJ = (j + 1) % profileCount;

        final v0 = currRing * profileCount + j;
        final v1 = nextRing * profileCount + j;
        final v2 = nextRing * profileCount + nextJ;
        final v3 = currRing * profileCount + nextJ;

        // Quad winding? v0 -> v1 -> v2 -> v3
        // v0(curr, j), v1(next, j), v2(next, j+1), v3(curr, j+1)
        // Actually winding order matters for normals.
        faces.add(GeoFace([v0, v1, v2, v3]));
      }
    }

    return GeoMesh(
      vertices: Float32List.fromList(rawVertices),
      colors: Int32List.fromList(rawColors),
      faces: faces,
    );
  }
}

/// Resamples a curve to a specific count of points.
/// Currently supports Count mode.
class ResampleCurveNode extends GeometryNode {
  ResampleCurveNode()
    : super(
        id: 'resample_curve_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Resample Curve',
        inputs: [
          NodeSocket(
            id: 'curve',
            name: 'Curve',
            type: SocketType.geometry,
            isInput: true,
          ),
          NodeSocket(
            id: 'count',
            name: 'Count',
            type: SocketType.integer,
            isInput: true,
            value: 10,
          ),
        ],
        outputs: [
          NodeSocket(
            id: 'curve',
            name: 'Curve',
            type: SocketType.geometry,
            isInput: false,
          ),
        ],
      );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    final GeoCurve? inputCurve = inputs['curve'] as GeoCurve?;
    final count = (inputs['count'] as num?)?.toInt() ?? 10;

    if (inputCurve == null || count < 2) {
      return inputCurve;
    }

    // MVP Implementation:
    // If input is 2 points (Line), return 'count' points lerped.
    if (inputCurve.count == 2) {
         final start = inputCurve.controlPoints[0];
         final end = inputCurve.controlPoints[1];
         final newPoints = <Vector3>[];
         for (int i = 0; i < count; i++) {
             final t = i / (count - 1);
             final p = Vector3.zero()..setFrom(start * (1 - t) + end * t);
             newPoints.add(p);
         }
         return GeoCurve(controlPoints: newPoints, type: CurveType.poly);
    }

    // Fallback: Return original
    return inputCurve;
  }
}
