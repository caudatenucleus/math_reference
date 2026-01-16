import 'dart:math' as math;
import 'dart:typed_data';
import 'package:vector_math/vector_math_64.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';

/// Applies geometric deformations like Bend, Twist, and Taper.
///
/// This is a simplified implementation that operates on the mesh vertices directly.
class DeformNode extends GeometryNode {
  DeformNode()
    : super(
        id: 'deform_node_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Simple Deform',
        inputs: [
          NodeSocket(
            id: 'geometry',
            name: 'Geometry',
            type: SocketType.geometry,
            isInput: true,
          ),
          NodeSocket(
            id: 'bend',
            name: 'Bend (Rad)',
            type: SocketType.float,
            isInput: true,
            value: 0.0,
          ),
          NodeSocket(
            id: 'twist',
            name: 'Twist (Rad)',
            type: SocketType.float,
            isInput: true,
            value: 0.0,
          ),
          NodeSocket(
            id: 'taper',
            name: 'Taper',
            type: SocketType.float,
            isInput: true,
            value: 1.0,
          ),
        ],
        outputs: [
          NodeSocket(
            id: 'geometry',
            name: 'Geometry',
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
    final geometry = inputs['geometry'];
    if (geometry is! GeoMesh) return geometry;

    final double bend = inputs['bend'] ?? 0.0;
    final double twist = inputs['twist'] ?? 0.0;
    final double taper = inputs['taper'] ?? 1.0;

    // Optimization: If no deformation, return original.
    if (bend == 0.0 && twist == 0.0 && taper == 1.0) return geometry;

    // Clone vertices for modification
    final Float32List oldVertices = geometry.vertices;
    final Float32List newVertices = Float32List.fromList(oldVertices);

    for (int i = 0; i < newVertices.length; i += 3) {
      double x = newVertices[i];
      double y = newVertices[i + 1];
      double z = newVertices[i + 2];

      // 1. Taper (along Z axis typically, scaling X/Y)
      if (taper != 1.0) {
        double scale = 1.0 + (z * (taper - 1.0) * 0.5);
        x *= scale;
        y *= scale;
      }

      // 2. Twist (rotate around Z based on Z height)
      if (twist != 0.0) {
        double angle = z * twist;
        double cosA = math.cos(angle);
        double sinA = math.sin(angle);
        double tx = x * cosA - y * sinA;
        double ty = x * sinA + y * cosA;
        x = tx;
        y = ty;
      }

      // 3. Bend (Bend X around Y axis, or Z around Y)
      if (bend != 0.0) {
        if (bend.abs() > 0.001) {
          double r = 1.0 / bend;
          double theta = z / r;
          double xPrime = (r + x) * math.sin(theta);
          double zPrime = (r + x) * math.cos(theta) - r;

          x = xPrime;
          z = zPrime;
        }
      }

      newVertices[i] = x;
      newVertices[i + 1] = y;
      newVertices[i + 2] = z;
    }

    // GeoMesh uses positional args in my view? Or named?
    // Based on lints: "The named parameter 'vertices' is required".
    // So it uses named parameters.
    return GeoMesh(
      vertices: newVertices,
      faces: geometry.faces,
      colors: geometry.colors,
      attributes: geometry.attributes,
    );
  }
}

/// Simulates particle physics (velocity/gravity) on mesh vertices.
class PhysicsModifierNode extends GeometryNode {
  PhysicsModifierNode()
    : super(
        id: 'physics_node_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Particle Physics',
        inputs: [
          NodeSocket(
            id: 'geometry',
            name: 'Geometry',
            type: SocketType.geometry,
            isInput: true,
          ),
          NodeSocket(
            id: 'gravity',
            name: 'Gravity',
            type: SocketType.vector,
            isInput: true,
            value: Vector3(0, -9.8, 0),
          ),
          NodeSocket(
            id: 'drag',
            name: 'Drag',
            type: SocketType.float,
            isInput: true,
            value: 0.01,
          ),
        ],
        outputs: [
          NodeSocket(
            id: 'geometry',
            name: 'Geometry',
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
    final geometry = inputs['geometry'];
    if (geometry is! GeoMesh) return geometry;

    final Vector3 gravity = inputs['gravity'] ?? Vector3(0, -9.8, 0);
    final double drag = inputs['drag'] ?? 0.01;
    final double dt = context.deltaTime;

    final int vertexCount = geometry.vertices.length ~/ 3;

    List<Vector3> velocities;
    if (geometry.attributes.containsKey('velocity') &&
        geometry.attributes['velocity'] is List<Vector3>) {
      velocities = geometry.attributes['velocity'];
    } else {
      velocities = List.generate(vertexCount, (_) => Vector3.zero());
      geometry.attributes['velocity'] = velocities;
    }

    final Float32List positions = geometry.vertices;
    final Float32List newPositions = Float32List.fromList(positions);
    final List<Vector3> newVelocities = List.from(
      velocities.map((v) => v.clone()),
    );

    final Vector3 frameGravity = gravity * dt;

    for (int i = 0; i < vertexCount; i++) {
      // v += gravity * dt
      newVelocities[i].add(frameGravity);

      // drag
      newVelocities[i].scale(1.0 - drag);

      // p += v * dt
      final dx = newVelocities[i].x * dt;
      final dy = newVelocities[i].y * dt;
      final dz = newVelocities[i].z * dt;

      newPositions[i * 3] += dx;
      newPositions[i * 3 + 1] += dy;
      newPositions[i * 3 + 2] += dz;

      // Simple Ground Collision (Y = 0)
      if (newPositions[i * 3 + 1] < -2.0) {
        newPositions[i * 3 + 1] = -2.0;
        newVelocities[i].y *= -0.5;
      }
    }

    final newAttributes = Map<String, dynamic>.from(geometry.attributes);
    newAttributes['velocity'] = newVelocities;

    return GeoMesh(
      vertices: newPositions,
      faces: geometry.faces,
      colors: geometry.colors,
      attributes: newAttributes,
    );
  }
}
