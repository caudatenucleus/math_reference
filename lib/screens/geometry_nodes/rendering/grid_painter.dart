import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart' hide Colors;
import 'dart:math' as math;

class GridPainter extends CustomPainter {
  final Vector3 cameraPosition;
  final Vector3 cameraTarget;
  final double fov;
  final Size viewportSize;
  final bool isOrthographic;

  GridPainter({
    required this.cameraPosition,
    required this.cameraTarget,
    this.fov = 60.0,
    required this.viewportSize,
    this.isOrthographic = false,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (viewportSize.width == 0 || viewportSize.height == 0) return;

    final viewMatrix = _makeViewMatrix(
      cameraPosition,
      cameraTarget,
      Vector3(0, 1, 0),
    );

    final Matrix4 projMatrix;
    if (isOrthographic) {
      final distance = (cameraPosition - cameraTarget).length;
      final orthoSize = distance * 0.5;
      final aspect = viewportSize.width / viewportSize.height;
      projMatrix = _makeOrthographicMatrix(
        -orthoSize * aspect,
        orthoSize * aspect,
        -orthoSize,
        orthoSize,
        0.1,
        1000.0,
      );
    } else {
      projMatrix = _makePerspectiveMatrix(
        _radians(fov),
        viewportSize.width / viewportSize.height,
        0.1,
        1000.0,
      );
    }

    final viewProj = projMatrix * viewMatrix;

    // 1. Calculate Grid Spacing based on camera height/distance
    // Logarithmic scale to switch between 0.1, 1, 10, 100...
    final distanceToGround = math.max(cameraPosition.y.abs(), 1.0);
    final logDist = (math.log(distanceToGround) / math.log(10.0)).floor();
    final primarySpacing = math.pow(10.0, logDist).toDouble();
    final secondarySpacing = primarySpacing * 10.0;

    // Draw far enough to cover horizon roughly for this height
    // Actually, frustum culling is better.
    // Re-implement frustum intersection logic properly.

    final corners = [
      const Offset(0, 0),
      Offset(viewportSize.width, 0),
      Offset(viewportSize.width, viewportSize.height),
      Offset(0, viewportSize.height),
    ];

    double minX = double.infinity, maxX = double.negativeInfinity;
    double minZ = double.infinity, maxZ = double.negativeInfinity;
    bool anyHit = false;

    // Pre-calculate inverse matrices once
    final invProj = Matrix4.copy(projMatrix)..invert();
    final invView = Matrix4.copy(viewMatrix)..invert();

    for (final corner in corners) {
      final rayDir = _getRayFromScreen(corner, viewportSize, invProj, invView);
      if (rayDir.y.abs() > 0.0001) {
        final t = -cameraPosition.y / rayDir.y;
        if (t > 0) {
          // We only care about forward intersection, but if looking up, t < 0.
          // However, if we see the horizon, some rays won't hit.
          // If we see horizon, we need to clamp to a "far" distance appropriately.
          final hit = cameraPosition + rayDir * t;
          if (!anyHit) {
            minX = hit.x;
            maxX = hit.x;
            minZ = hit.z;
            maxZ = hit.z;
            anyHit = true;
          } else {
            minX = math.min(minX, hit.x);
            maxX = math.max(maxX, hit.x);
            minZ = math.min(minZ, hit.z);
            maxZ = math.max(maxZ, hit.z);
          }
        }
      }
    }

    // Fallback or Expand
    const maxGridRadius = 2000.0; // Dynamic based on height?
    final centerX = cameraPosition.x;
    final centerZ = cameraPosition.z;

    if (!anyHit) {
      // Looking parallel or up
      minX = centerX - maxGridRadius;
      maxX = centerX + maxGridRadius;
      minZ = centerZ - maxGridRadius;
      maxZ = centerZ + maxGridRadius;
    } else {
      // Clamp to avoid drawing to infinity
      // If horizon is visible, the hit points are extremely far.
      // We should clamp the box to a reasonable radius around the camera anchor.
      minX = minX.clamp(centerX - maxGridRadius, centerX + maxGridRadius);
      maxX = maxX.clamp(centerX - maxGridRadius, centerX + maxGridRadius);
      minZ = minZ.clamp(centerZ - maxGridRadius, centerZ + maxGridRadius);
      maxZ = maxZ.clamp(centerZ - maxGridRadius, centerZ + maxGridRadius);
    }

    // Round to spacing
    minX = (minX / secondarySpacing).floor() * secondarySpacing;
    maxX = (maxX / secondarySpacing).ceil() * secondarySpacing;
    minZ = (minZ / secondarySpacing).floor() * secondarySpacing;
    maxZ = (maxZ / secondarySpacing).ceil() * secondarySpacing;

    // Draw Primary
    _drawGridLines(
      canvas,
      viewProj,
      minX,
      maxX,
      minZ,
      maxZ,
      primarySpacing,
      0.3,
      distanceToGround * 10.0,
    );
    // Draw Secondary (Major)
    _drawGridLines(
      canvas,
      viewProj,
      minX,
      maxX,
      minZ,
      maxZ,
      secondarySpacing,
      0.6,
      distanceToGround * 20.0,
      isMajor: true,
    );

    // Axes - Draw all three world axes
    _drawAxis(canvas, viewProj, Vector3(1, 0, 0), Colors.red); // X = Red
    _drawAxis(canvas, viewProj, Vector3(0, 1, 0), Colors.green); // Y = Green
    _drawAxis(canvas, viewProj, Vector3(0, 0, 1), Colors.blue); // Z = Blue
  }

  // Updated Raycast
  Vector3 _getRayFromScreen(
    Offset screenPos,
    Size size,
    Matrix4 invProj,
    Matrix4 invView,
  ) {
    final ndcX = (screenPos.dx / size.width) * 2 - 1;
    final ndcY = 1 - (screenPos.dy / size.height) * 2;

    // 1. Clip Space
    final clip = Vector4(ndcX, ndcY, -1.0, 1.0); // Point on near plane

    // 2. View Space
    final eye = invProj * clip;
    eye.z = -1.0; // Logic for "forward"?
    // Actually standard Unproject direction is:
    // ray_clip = (x, y, -1, 1) -> ray_eye = invProj * ray_clip -> ray_eye.z = -1, ray_eye.w = 0
    // This is a common simplification for direction-only.
    // But strictly:
    eye.w = 0.0;

    // 3. World Space
    final world = invView * eye;
    return Vector3(world.x, world.y, world.z).normalized();
  }

  void _drawGridLines(
    Canvas canvas,
    Matrix4 viewProj,
    double minX,
    double maxX,
    double minZ,
    double maxZ,
    double spacing,
    double baseAlpha,
    double fadeDist, {
    bool isMajor = false,
  }) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = isMajor ? 1.0 : 0.0; // hairline

    // X Lines (Z varies)
    for (double x = minX; x <= maxX; x += spacing) {
      if (x.abs() < 0.001) continue; // Skip Axis

      // Distance based alpha calc
      // Shortest distance from camera to line x=C is |camX - C|
      final dist = (x - cameraPosition.x).abs();
      if (dist > fadeDist) continue;

      double alpha = baseAlpha * (1.0 - dist / fadeDist);
      alpha = alpha.clamp(0.0, 1.0);
      if (alpha <= 0.0) continue;

      paint.color = (isMajor ? Colors.grey : Colors.grey[700]!).withValues(
        alpha: alpha,
      );

      _drawLine(
        canvas,
        viewProj,
        Vector3(x, 0, minZ),
        Vector3(x, 0, maxZ),
        paint,
      );
    }

    // Z Lines (X varies)
    for (double z = minZ; z <= maxZ; z += spacing) {
      if (z.abs() < 0.001) continue;

      final dist = (z - cameraPosition.z).abs();
      if (dist > fadeDist) continue;

      double alpha = baseAlpha * (1.0 - dist / fadeDist);
      alpha = alpha.clamp(0.0, 1.0);
      if (alpha <= 0.0) continue;

      paint.color = (isMajor ? Colors.grey : Colors.grey[700]!).withValues(
        alpha: alpha,
      );

      _drawLine(
        canvas,
        viewProj,
        Vector3(minX, 0, z),
        Vector3(maxX, 0, z),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant GridPainter oldDelegate) {
    return oldDelegate.cameraPosition != cameraPosition ||
        oldDelegate.cameraTarget != cameraTarget ||
        oldDelegate.fov != fov ||
        oldDelegate.viewportSize != viewportSize ||
        oldDelegate.isOrthographic != isOrthographic;
  }

  // --- Drawing Helpers ---
  void _drawAxis(Canvas canvas, Matrix4 viewProj, Vector3 axis, Color color) {
    final start = Vector3.zero();
    final end = axis * 1000.0;
    final negEnd = axis * -1000.0;

    final paint = Paint()
      ..color = color
      ..strokeWidth = 2.0;
    _drawLine(canvas, viewProj, start, end, paint);

    paint.strokeWidth = 1.0;
    _drawLine(canvas, viewProj, start, negEnd, paint);
  }

  void _drawLine(
    Canvas canvas,
    Matrix4 viewProj,
    Vector3 p1,
    Vector3 p2,
    Paint paint,
  ) {
    final s1 = _toScreen(p1, viewProj, viewportSize);
    final s2 = _toScreen(p2, viewProj, viewportSize);
    if (s1 != null && s2 != null) {
      canvas.drawLine(s1, s2, paint);
    }
  }

  Offset? _toScreen(Vector3 v, Matrix4 mvp, Size size) {
    final p = Vector4(v.x, v.y, v.z, 1.0);
    mvp.transform(p);
    if (p.w <= 0) return null; // Behind camera
    final ndcX = p.x / p.w;
    final ndcY = p.y / p.w;
    return Offset(
      (ndcX + 1) * 0.5 * size.width,
      (1 - ndcY) * 0.5 * size.height,
    );
  }

  // --- Math Helpers ---
  Matrix4 _makeViewMatrix(Vector3 pos, Vector3 target, Vector3 up) {
    final m = Matrix4.zero();
    setViewMatrix(m, pos, target, up);
    return m;
  }

  Matrix4 _makePerspectiveMatrix(
    double fovRadians,
    double aspect,
    double near,
    double far,
  ) {
    final m = Matrix4.zero();
    setPerspectiveMatrix(m, fovRadians, aspect, near, far);
    return m;
  }

  Matrix4 _makeOrthographicMatrix(
    double left,
    double right,
    double bottom,
    double top,
    double near,
    double far,
  ) {
    final m = Matrix4.identity();
    final rml = right - left;
    final tmb = top - bottom;
    final fmn = far - near;
    m[0] = 2.0 / rml;
    m[5] = 2.0 / tmb;
    m[10] = -2.0 / fmn;
    m[12] = -(right + left) / rml;
    m[13] = -(top + bottom) / tmb;
    m[14] = -(far + near) / fmn;
    return m;
  }

  double _radians(double degrees) {
    return degrees * (math.pi / 180.0);
  }
}
