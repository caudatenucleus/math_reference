import 'package:vector_math/vector_math_64.dart';

/// Utility functions for 3D ray calculations.
class RayUtils {
  /// Convert a screen position to a world-space ray.
  /// Returns a tuple of (rayOrigin, rayDirection).
  static (Vector3 origin, Vector3 direction) screenToWorldRay({
    required double screenX,
    required double screenY,
    required double screenWidth,
    required double screenHeight,
    required Matrix4 viewMatrix,
    required Matrix4 projMatrix,
  }) {
    // Convert screen coordinates to Normalized Device Coordinates (NDC)
    // NDC ranges from -1 to 1
    final ndcX = (2.0 * screenX / screenWidth) - 1.0;
    final ndcY = 1.0 - (2.0 * screenY / screenHeight); // Y is inverted

    // Near and far points in NDC
    final nearPoint = Vector4(ndcX, ndcY, -1.0, 1.0);
    final farPoint = Vector4(ndcX, ndcY, 1.0, 1.0);

    // Inverse of view-projection matrix
    final viewProj = projMatrix * viewMatrix;
    final invViewProj = Matrix4.identity()..copyInverse(viewProj);

    // Transform NDC points to world space
    invViewProj.transform(nearPoint);
    invViewProj.transform(farPoint);

    // Perspective divide
    if (nearPoint.w != 0) {
      nearPoint.scale(1.0 / nearPoint.w);
    }
    if (farPoint.w != 0) {
      farPoint.scale(1.0 / farPoint.w);
    }

    final rayOrigin = Vector3(nearPoint.x, nearPoint.y, nearPoint.z);
    final rayEnd = Vector3(farPoint.x, farPoint.y, farPoint.z);
    final rayDirection = (rayEnd - rayOrigin).normalized();

    return (rayOrigin, rayDirection);
  }

  /// Find the intersection point of a ray and a plane.
  /// Returns null if the ray is parallel to the plane.
  static Vector3? rayPlaneIntersection({
    required Vector3 rayOrigin,
    required Vector3 rayDirection,
    required Vector3 planeNormal,
    required Vector3 planePoint,
  }) {
    // Plane equation: dot(normal, point - planePoint) = 0
    // Ray equation: point = rayOrigin + t * rayDirection
    // Substituting: dot(normal, rayOrigin + t * rayDirection - planePoint) = 0
    // Solving for t: t = dot(normal, planePoint - rayOrigin) / dot(normal, rayDirection)

    final denom = planeNormal.dot(rayDirection);

    // Check if ray is parallel to plane (or nearly so)
    if (denom.abs() < 1e-6) {
      return null;
    }

    final t = planeNormal.dot(planePoint - rayOrigin) / denom;

    // Only return intersection if it's in front of the ray origin
    if (t < 0) {
      return null;
    }

    return rayOrigin + rayDirection * t;
  }

  /// Find intersection with the XZ plane (Y = planeY).
  static Vector3? rayXZPlaneIntersection({
    required Vector3 rayOrigin,
    required Vector3 rayDirection,
    double planeY = 0.0,
  }) {
    return rayPlaneIntersection(
      rayOrigin: rayOrigin,
      rayDirection: rayDirection,
      planeNormal: Vector3(0, 1, 0), // Y-up
      planePoint: Vector3(0, planeY, 0),
    );
  }

  /// Test if a ray intersects an Axis-Aligned Bounding Box (AABB).
  /// Returns true if the ray hits the box.
  static bool rayAABBIntersection({
    required Vector3 rayOrigin,
    required Vector3 rayDirection,
    required Vector3 boxMin,
    required Vector3 boxMax,
  }) {
    // Slab method for ray-AABB intersection
    double tMin = double.negativeInfinity;
    double tMax = double.infinity;

    for (int i = 0; i < 3; i++) {
      final origin = [rayOrigin.x, rayOrigin.y, rayOrigin.z][i];
      final dir = [rayDirection.x, rayDirection.y, rayDirection.z][i];
      final min = [boxMin.x, boxMin.y, boxMin.z][i];
      final max = [boxMax.x, boxMax.y, boxMax.z][i];

      if (dir.abs() < 1e-8) {
        // Ray is parallel to this slab
        if (origin < min || origin > max) {
          return false; // No intersection
        }
      } else {
        double t1 = (min - origin) / dir;
        double t2 = (max - origin) / dir;

        if (t1 > t2) {
          final temp = t1;
          t1 = t2;
          t2 = temp;
        }

        tMin = tMin > t1 ? tMin : t1;
        tMax = tMax < t2 ? tMax : t2;

        if (tMin > tMax) {
          return false;
        }
      }
    }

    return tMax >= 0; // Intersection is in front of ray
  }
}
