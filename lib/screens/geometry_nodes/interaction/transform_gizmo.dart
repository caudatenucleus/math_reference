import 'dart:math';
import 'package:vector_math/vector_math_64.dart';

/// Handles 3D rotation logic using Quaternions to avoid Gimbal Lock.
/// Maps 2D screen interactions to 3D Arcball rotations.
class TransformGizmo {
  Quaternion _rotation = Quaternion.identity();

  Quaternion get rotation => _rotation;

  /// Get the current rotation as a Matrix4 (Column-Major)
  Matrix4 get rotationMatrix {
    return Matrix4.identity()..setRotation(_rotation.asRotationMatrix());
  }

  void setRotation(Quaternion q) {
    _rotation = q;
  }

  /// Maps screen delta to 3D axis-angle rotation.
  /// [delta] is the 2D mouse drag delta.
  /// [viewForward] is the camera's look direction.
  /// [viewUp] is the camera's up vector.
  /// [sensitivity] adjusts the rotation speed.
  void rotateFromScreenDelta(
    Vector2 delta,
    Vector3 viewForward,
    Vector3 viewUp, {
    double sensitivity = 0.01,
  }) {
    // 1. Calculate the rotation axis (perpendicular to mouse movement and view)
    // If mouse moves X (right), we rotate around Camera UP.
    // If mouse moves Y (up), we rotate around Camera RIGHT.
    final viewRight = viewForward.cross(viewUp).normalized();

    // Map screen movement to rotation axis
    // delta.x -> rotates around viewUp
    // delta.y -> rotates around viewRight
    final axis = (viewUp * -delta.x + viewRight * -delta.y).normalized();

    // 2. Magnitude determines angle
    final angle = delta.length * sensitivity;

    if (angle == 0) return;

    // 3. Construct Delta Quaternion (Dunn Eq 10.4)
    final qDelta = Quaternion.axisAngle(axis, angle);

    // 4. Accumulate: q_new = q_delta * q_current
    _rotation = qDelta * _rotation;
    _rotation.normalize(); // Prevent floating point drift
  }

  /// Snaps the current rotation to the nearest 90-degree axis.
  /// Uses NLERP (Normalized Linear Interpolation) for smooth transition.
  Quaternion snapToNearestAxis(Quaternion current, {double t = 0.2}) {
    // Define cardinal rotations (Identity, 90 deg X, etc.)
    // We check 6 main directions: +/- X, Y, Z
    final List<Quaternion> candidates = [
      Quaternion.identity(), // 0
      Quaternion.axisAngle(Vector3(1, 0, 0), pi / 2), // X 90
      Quaternion.axisAngle(Vector3(1, 0, 0), -pi / 2), // X -90
      Quaternion.axisAngle(Vector3(1, 0, 0), pi), // X 180
      Quaternion.axisAngle(Vector3(0, 1, 0), pi / 2), // Y 90
      Quaternion.axisAngle(Vector3(0, 1, 0), -pi / 2), // Y -90
      Quaternion.axisAngle(Vector3(0, 1, 0), pi), // Y 180
      Quaternion.axisAngle(Vector3(0, 0, 1), pi / 2), // Z 90
      Quaternion.axisAngle(Vector3(0, 0, 1), -pi / 2), // Z -90
      Quaternion.axisAngle(Vector3(0, 0, 1), pi), // Z 180
    ];

    // Find quaternion with max dot product (closest orientation)
    // Dot product of quaternions measures similarity (cosine of half-angle)
    double maxDot = -1.0;
    Quaternion target = current;

    for (final candidate in candidates) {
      // q . p = q.x*p.x + ...
      // But we need to account for double cover (q = -q)
      // So use abs(dot)
      double dot =
          (current.storage[0] * candidate.storage[0] +
                  current.storage[1] * candidate.storage[1] +
                  current.storage[2] * candidate.storage[2] +
                  current.storage[3] * candidate.storage[3])
              .abs();

      if (dot > maxDot) {
        maxDot = dot;
        target = candidate;
      }
    }

    // Interpolate towards best fit using NLERP
    // q_t = (1-t)*q1 + t*q2
    // We must ensure shortest path (dot > 0)
    // already checked maxDot logic, but for interpolation direction:
    double dot =
        current.storage[0] * target.storage[0] +
        current.storage[1] * target.storage[1] +
        current.storage[2] * target.storage[2] +
        current.storage[3] * target.storage[3];

    Quaternion correctedTarget = target;
    if (dot < 0.0) {
      correctedTarget = -target;
    }

    // Basic lerp using explicit methods to avoid operator overloading issues
    // result = q1 + (q2 - q1) * t

    // 1. diff = target - current
    Quaternion diff = correctedTarget.clone();
    diff.sub(current);

    // 2. diff = diff * t
    diff.scale(t);

    // 3. result = current + diff
    Quaternion result = current.clone();
    result.add(diff);

    return result..normalize();
  }
}
