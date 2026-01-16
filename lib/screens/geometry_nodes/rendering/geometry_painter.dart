import 'package:flutter/material.dart';
import 'dart:ui' as ui;
import 'dart:typed_data';
import 'package:vector_math/vector_math_64.dart' hide Colors;
import '../core/geometry_context.dart';
import '../../../core/selection/selection_manager.dart';

enum RenderMode { solid, wireframe, cyber, rendered }

/// Paints the geometry using hardware-accelerated [canvas.drawVertices].
/// Now handles World->Screen projection internally for smooth navigation.

class ObjectOverlay {
  final Matrix4 matrix;
  final bool selected;
  final String id;
  ObjectOverlay({
    required this.matrix,
    required this.selected,
    required this.id,
  });
}

class GeometryPainter extends CustomPainter {
  final GeoMesh? mesh; // World Space
  final GeoPoints? points; // Point Cloud
  final Vector3 cameraPosition;
  final Vector3 cameraTarget;
  final double fov;
  final bool showGridXY;
  final bool showGridXZ;
  final bool showGridYZ;
  final bool showAxes;
  final RenderMode mode;
  final bool isOrthographic;
  final Vector3? cursor3DPosition;
  final bool isSelected;
  // Tansform Constraint Visuals
  final Vector3? constraintAxis; // If set, draw infinite line
  final Vector3? constraintPlaneNormal; // If set, draw plane indicator
  final Vector3? constraintOrigin; // Center of constraint
  final List<ObjectOverlay> objectOverlays;
  final Matrix4 modelMatrix; // Transform for the main mesh

  // Selection State
  final InteractionMode interactionMode;
  final ElementSelectionMode elementMode;
  final Set<int> selectedElements;

  GeometryPainter({
    required this.mesh,
    this.points,
    required this.cameraPosition,
    required this.cameraTarget,
    this.fov = 60.0,
    this.showGridXY = false,
    this.showGridXZ = true,
    this.showGridYZ = false,
    this.showAxes = true,
    this.mode = RenderMode.solid,
    this.isOrthographic = false,
    this.cursor3DPosition,
    this.isSelected = false,
    this.constraintAxis,
    this.constraintPlaneNormal,
    this.constraintOrigin,
    this.objectOverlays = const [],
    Matrix4? modelMatrix,
    this.interactionMode = InteractionMode.object,
    this.elementMode = ElementSelectionMode.vertex,
    this.selectedElements = const {},
  }) : modelMatrix = modelMatrix ?? Matrix4.identity();

  @override
  void paint(Canvas canvas, Size size) {
    // 0. Setup Matrices
    final up = Vector3(0, 1, 0);
    final viewMatrix = makeViewMatrix(cameraPosition, cameraTarget, up);

    // Projection matrix
    final Matrix4 projMatrix;
    if (isOrthographic) {
      final distance = (cameraPosition - cameraTarget).length;
      final orthoSize = distance * 0.5;
      final aspect = size.width / size.height;
      projMatrix = makeOrthographicMatrix(
        -orthoSize * aspect,
        orthoSize * aspect,
        -orthoSize,
        orthoSize,
        0.1,
        100.0,
      );
    } else {
      projMatrix = makePerspectiveMatrix(
        radians(fov),
        size.width / size.height,
        0.1,
        100.0,
      );
    }

    // MVP for the active mesh
    final mvpMatrix = projMatrix * viewMatrix * modelMatrix;
    // ViewProj for world-space drawing (Grid, Axes, etc)
    final viewProj = projMatrix * viewMatrix;

    final w = size.width;
    final h = size.height;
    final w2 = w / 2;
    final h2 = h / 2;
    final v4 = Vector4.zero();

    // Helper: World -> Screen (Using ViewProj)
    Offset? toScreen(double x, double y, double z) {
      v4.setValues(x, y, z, 1.0);
      viewProj.transform(v4);
      if (v4.w == 0) {
        return null;
      }
      final invW = 1.0 / v4.w;
      v4.x *= invW;
      v4.y *= invW;
      if (v4.w < 0.1) {
        return null;
      }
      return Offset((v4.x * w2) + w2, (1.0 - v4.y) * h2);
    }

    // Helper: Model -> Screen (Using MVP)
    // Used for the Main Mesh vertices
    Offset? toScreenModel(double x, double y, double z) {
      v4.setValues(x, y, z, 1.0);
      mvpMatrix.transform(v4);
      if (v4.w == 0) {
        return null;
      }
      final invW = 1.0 / v4.w;
      v4.x *= invW;
      v4.y *= invW;
      if (v4.w < 0.1) {
        return null;
      }
      return Offset((v4.x * w2) + w2, (1.0 - v4.y) * h2);
    }

    // Helper to transform a list of lines
    void drawWorldLines(List<double> points, Paint paint) {
      final List<Offset> screenPoints = [];
      for (int i = 0; i < points.length; i += 3) {
        final pt = toScreen(points[i], points[i + 1], points[i + 2]);
        if (pt != null) {
          screenPoints.add(pt);
        } else {
          // If clipped, we might need to break the strip.
          // For simplify, add NaN or handle RawPoints limits.
          // drawRawPoints pairs points. If one is missing, the line is skipped?
          // Actually ui.PointMode.lines takes pairs. If we lose one, we mess up pairing.
          // We should only add if BOTH in a segment are valid?
          // Or simple: Add it, if out of bounds it's fine.
          // If behind camera, projection flips. This is the tricky part of software rasterizers.
          // We will skip complex clipping for now.
          screenPoints.add(const Offset(-9999, -9999));
        }
      }
      canvas.drawPoints(ui.PointMode.lines, screenPoints, paint);
    }

    // 1. Draw Grids
    const int gridSize = 10;

    // Helper to generate grid lines
    // uAxis, vAxis are indices (0=x, 1=y, 2=z)
    // zeroAxis is index of the axis that is 0.
    void drawGridPlane(int uIdx, int vIdx, int zeroIdx, Color color) {
      final gridPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0
        ..color = color.withValues(alpha: 0.2);

      final List<double> lines = [];
      for (int i = -gridSize; i <= gridSize; i++) {
        if (i == 0) {
          continue;
        }

        // Line varying u, constant v
        // Start: u=-max, v=i, z=0
        final p1 = [0.0, 0.0, 0.0];
        p1[uIdx] = -gridSize.toDouble();
        p1[vIdx] = i.toDouble();

        final p2 = [0.0, 0.0, 0.0];
        p2[uIdx] = gridSize.toDouble();
        p2[vIdx] = i.toDouble();

        lines.addAll([p1[0], p1[1], p1[2], p2[0], p2[1], p2[2]]);

        // Line varying v, constant u
        final p3 = [0.0, 0.0, 0.0];
        p3[uIdx] = i.toDouble();
        p3[vIdx] = -gridSize.toDouble();

        final p4 = [0.0, 0.0, 0.0];
        p4[uIdx] = i.toDouble();
        p4[vIdx] = gridSize.toDouble();

        lines.addAll([p3[0], p3[1], p3[2], p4[0], p4[1], p4[2]]);
      }
      drawWorldLines(lines, gridPaint);
    }

    if (showGridXY) {
      drawGridPlane(0, 1, 2, Colors.blue); // Z=0 plane (Blue)
    }
    if (showGridXZ) {
      drawGridPlane(0, 2, 1, Colors.green); // Y=0 plane (Green)
    }
    if (showGridYZ) {
      drawGridPlane(1, 2, 0, Colors.red); // X=0 plane (Red)
    }

    // Draw filled grid plane surfaces (very transparent)
    void drawGridPlaneSurface(
      int uIdx,
      int vIdx,
      Color color, {
      double alpha = 0.05,
    }) {
      final fillPaint = Paint()
        ..style = PaintingStyle.fill
        ..color = color.withValues(alpha: alpha);

      final corners = <Offset>[];
      for (var u = -1; u <= 1; u += 2) {
        for (var v = -1; v <= 1; v += 2) {
          final pt = [0.0, 0.0, 0.0];
          pt[uIdx] = u * gridSize.toDouble();
          pt[vIdx] = v * gridSize.toDouble();
          final screenPt = toScreen(pt[0], pt[1], pt[2]);
          if (screenPt != null) corners.add(screenPt);
        }
      }
      if (corners.length == 4) {
        final path = Path()
          ..moveTo(corners[0].dx, corners[0].dy)
          ..lineTo(corners[1].dx, corners[1].dy)
          ..lineTo(corners[3].dx, corners[3].dy)
          ..lineTo(corners[2].dx, corners[2].dy)
          ..close();
        canvas.drawPath(path, fillPaint);
      }
    }

    if (showGridXY) {
      drawGridPlaneSurface(0, 1, Colors.blue);
    }

    // Custom gradient drawing for XZ plane (Ground)
    if (showGridXZ) {
      // Vertices: (-X, -Z), (X, -Z), (X, Z), (-X, Z)
      final g = gridSize.toDouble();
      final pts = [
        Vector3(-g, 0, -g),
        Vector3(g, 0, -g),
        Vector3(g, 0, g),
        Vector3(-g, 0, g),
      ];
      final screenPts = pts.map((v) => toScreen(v.x, v.y, v.z)).toList();

      if (!screenPts.any((p) => p == null)) {
        final colors = [
          Colors.black.withValues(alpha: 0.1), // -X, -Z
          Colors.red.withValues(alpha: 0.4), // +X, -Z
          Colors.purple.withValues(alpha: 0.4), // +X, +Z
          Colors.blue.withValues(alpha: 0.4), // -X, +Z
        ];

        canvas.drawVertices(
          ui.Vertices(
            ui.VertexMode.triangleFan,
            screenPts.cast<Offset>(),
            colors: colors,
          ),
          BlendMode.dstOver,
          Paint(),
        );
      }
    }

    if (showGridYZ) {
      drawGridPlaneSurface(1, 2, Colors.red);
    }

    // 1.5 Draw Constraint Visuals
    if (constraintAxis != null || constraintPlaneNormal != null) {
      final origin = constraintOrigin ?? Vector3.zero();

      if (constraintAxis != null) {
        // Draw Axis Line with axis-appropriate color
        Color axisColor = Colors.white;
        if (constraintAxis!.x.abs() > 0.9) {
          axisColor = Colors.red;
        } else if (constraintAxis!.y.abs() > 0.9) {
          axisColor = Colors.green;
        } else if (constraintAxis!.z.abs() > 0.9) {
          axisColor = Colors.blue;
        }

        final p = Paint()
          ..color = axisColor
          ..strokeWidth = 3.0
          ..style = PaintingStyle.stroke;
        // Draw long line through origin along axis
        const bigLen = 100.0;
        final start = origin - constraintAxis! * bigLen;
        final end = origin + constraintAxis! * bigLen;
        drawWorldLines([start.x, start.y, start.z, end.x, end.y, end.z], p);
      }
      if (constraintPlaneNormal != null) {
        // Draw Plane Visual (Grid on plane?)
        // Or just a quad? Transparent
        // Let's draw a 10x10 grid on this plane
        // Find basis vectors perpendicular to normal
        Vector3 u, v;
        if (constraintPlaneNormal!.x.abs() > 0.9) {
          u = Vector3(0, 1, 0);
          v = Vector3(0, 0, 1);
        } else if (constraintPlaneNormal!.y.abs() > 0.9) {
          u = Vector3(1, 0, 0);
          v = Vector3(0, 0, 1);
        } else {
          u = Vector3(1, 0, 0);
          v = Vector3(0, 1, 0);
        }

        Color planeColor = Colors.yellow;
        if (constraintPlaneNormal!.x.abs() > 0.9) {
          planeColor = Colors.red;
        } else if (constraintPlaneNormal!.y.abs() > 0.9) {
          planeColor = Colors.green;
        } else if (constraintPlaneNormal!.z.abs() > 0.9) {
          planeColor = Colors.blue;
        }

        // Draw simple bounds
        final p = Paint()
          ..color = planeColor.withValues(alpha: 0.2)
          ..style = PaintingStyle.fill;

        final pts = [
          origin - u * 10 - v * 10,
          origin + u * 10 - v * 10,
          origin + u * 10 + v * 10,
          origin - u * 10 + v * 10,
        ];
        // Project all
        final sPts = pts.map((pt) => toScreen(pt.x, pt.y, pt.z)).toList();
        if (!sPts.any((p) => p == null)) {
          final path = Path()..moveTo(sPts[0]!.dx, sPts[0]!.dy);
          for (int i = 1; i < 4; i++) {
            path.lineTo(sPts[i]!.dx, sPts[i]!.dy);
          }
          path.close();
          canvas.drawPath(path, p);
        }
      }
    }

    // 2. Draw Axes (if present)
    if (showAxes) {
      // Positive axes (thick, colored)
      final axisPaint = Paint()
        ..strokeWidth = 3.0
        ..style = PaintingStyle.stroke;
      const len = 5.0;
      // X+ (Red)
      drawWorldLines([0, 0, 0, len, 0, 0], axisPaint..color = Colors.redAccent);
      // Y+ (Green)
      drawWorldLines([
        0,
        0,
        0,
        0,
        len,
        0,
      ], axisPaint..color = Colors.greenAccent);
      // Z+ (Blue)
      drawWorldLines([
        0,
        0,
        0,
        0,
        0,
        len,
      ], axisPaint..color = Colors.blueAccent);

      // Negative axes (thin, same colors as positive)
      final negAxisPaint = Paint()
        ..strokeWidth =
            1.0 // Same as gridlines
        ..style = PaintingStyle.stroke;
      // X- (Red, thin)
      drawWorldLines([
        0,
        0,
        0,
        -len,
        0,
        0,
      ], negAxisPaint..color = Colors.redAccent);
      // Y- (Green, thin)
      drawWorldLines([
        0,
        0,
        0,
        0,
        -len,
        0,
      ], negAxisPaint..color = Colors.greenAccent);
      // Z- (Blue, thin)
      drawWorldLines([
        0,
        0,
        0,
        0,
        0,
        -len,
      ], negAxisPaint..color = Colors.blueAccent);
    }

    // 3. Draw Main Geometry
    if (mesh == null) {
      return;
    }

    // Transform Mesh Vertices using MVP
    final count = mesh!.vertices.length ~/ 3;
    final positions = Float32List(count * 2);

    for (int i = 0; i < mesh!.vertices.length; i += 3) {
      final screenPos = toScreenModel(
        mesh!.vertices[i],
        mesh!.vertices[i + 1],
        mesh!.vertices[i + 2],
      );

      // If clipped, we might produce artifacts.
      // For now, if null, we just use 0,0 or last valid?
      // ui.Vertices expects valid positions.
      // If any vertex of a triangle is clipped, the triangle is distorted.
      // Proper clipping is hard. We'll use a far-off point (infinity) to hide it?
      // Or just 0,0 (top left).
      // Let's use the raw result or 0,0.
      if (screenPos != null) {
        final vIdx = i ~/ 3;
        positions[vIdx * 2] = screenPos.dx;
        positions[vIdx * 2 + 1] = screenPos.dy;
      } else {
        // Clipped.
        final vIdx = i ~/ 3;
        positions[vIdx * 2] = -9999;
        positions[vIdx * 2 + 1] = -9999;
      }
    }

    final paint = Paint();

    switch (mode) {
      case RenderMode.wireframe:
        // TRUE Wireframe: Draw edges of each triangle as lines
        paint.style = PaintingStyle.stroke;
        paint.color = Colors.white;
        paint.strokeWidth = 1.0;

        // Extract edges from triangles
        final indices = mesh!.indices;
        for (int i = 0; i < indices.length; i += 3) {
          final i0 = indices[i];
          final i1 = indices[i + 1];
          final i2 = indices[i + 2];

          final p0 = Offset(positions[i0 * 2], positions[i0 * 2 + 1]);
          final p1 = Offset(positions[i1 * 2], positions[i1 * 2 + 1]);
          final p2 = Offset(positions[i2 * 2], positions[i2 * 2 + 1]);

          // Draw 3 edges of the triangle
          canvas.drawLine(p0, p1, paint);
          canvas.drawLine(p1, p2, paint);
          canvas.drawLine(p2, p0, paint);
        }
        break;

      case RenderMode.solid:
        // Solid: NO vertex colors, uniform gray
        final solidVertices = ui.Vertices.raw(
          ui.VertexMode.triangles,
          positions,
          indices: mesh!.indices,
        );
        paint.style = PaintingStyle.fill;
        paint.color = Colors.grey[600]!;
        canvas.drawVertices(solidVertices, ui.BlendMode.src, paint);
        break;

      case RenderMode.rendered:
        // Rendered: USE vertex colors (the colorful cube)
        final coloredVertices = ui.Vertices.raw(
          ui.VertexMode.triangles,
          positions,
          colors: mesh!.colors,
          indices: mesh!.indices,
        );
        paint.style = PaintingStyle.fill;
        canvas.drawVertices(coloredVertices, ui.BlendMode.srcOver, paint);
        break;

      case RenderMode.cyber:
        // Cyber: Glow effect + cyan outline
        final cyberVertices = ui.Vertices.raw(
          ui.VertexMode.triangles,
          positions,
          indices: mesh!.indices,
        );
        paint.style = PaintingStyle.fill;
        paint.color = Colors.white.withValues(alpha: 0.8);
        paint.maskFilter = const MaskFilter.blur(BlurStyle.outer, 5);
        canvas.drawVertices(cyberVertices, ui.BlendMode.src, paint);
        paint.maskFilter = null;
        paint.style = PaintingStyle.stroke;
        paint.color = Colors.cyanAccent;
        paint.strokeWidth = 1.5;
        canvas.drawVertices(cyberVertices, ui.BlendMode.src, paint);
        break;
    }

    // 4. Draw Selection Outline & Origin (if selected)
    // "The gray cube... orange outline... orange dot"
    // 4. Draw Selection Outline & Origin
    if (mesh != null && isSelected) {
      final orange = const Color(0xFFFF8800);
      final orangePaint = Paint()
        ..color = orange
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0;
      final vertexSelectedPaint = Paint()
        ..color = orange
        ..style = PaintingStyle.fill;
      final vertexUnselectedPaint = Paint()
        ..color = Colors.black
        ..style = PaintingStyle.fill;

      if (interactionMode == InteractionMode.object) {
        // --- OBJECT MODE: Outline + Origin ---
        // Draw orange edge wireframe overlay
        for (final edge in mesh!.edges) {
          final v0 = mesh!.getVertex(edge.$1);
          final v1 = mesh!.getVertex(edge.$2);
          final p0 = toScreen(v0.x, v0.y, v0.z);
          final p1 = toScreen(v1.x, v1.y, v1.z);
          if (p0 != null && p1 != null) {
            canvas.drawLine(p0, p1, orangePaint);
          }
        }
        // Draw origin marker
        _drawOriginDot(canvas, toScreen(0, 0, 0));
      } else {
        // --- EDIT MODE: Element Selection ---

        // 1. Draw Edges (Wireframe base)
        final wirePaint = Paint()
          ..color = Colors.black.withOpacity(0.5)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.0;

        for (int i = 0; i < mesh!.edges.length; i++) {
          final edge = mesh!.edges[i];
          final isEdgeSelected =
              elementMode == ElementSelectionMode.edge &&
              selectedElements.contains(i);

          final v0 = mesh!.getVertex(edge.$1);
          final v1 = mesh!.getVertex(edge.$2);
          final p0 = toScreen(v0.x, v0.y, v0.z);
          final p1 = toScreen(v1.x, v1.y, v1.z);

          if (p0 != null && p1 != null) {
            canvas.drawLine(p0, p1, isEdgeSelected ? orangePaint : wirePaint);
          }
        }

        // 2. Draw Vertices (if in Vertex Mode)
        if (elementMode == ElementSelectionMode.vertex) {
          for (int i = 0; i < mesh!.vertexCount; i++) {
            final v = mesh!.getVertex(i);
            final p = toScreen(v.x, v.y, v.z);
            if (p != null) {
              final isVertSelected = selectedElements.contains(i);
              canvas.drawCircle(
                p,
                isVertSelected ? 4.0 : 3.0,
                isVertSelected ? vertexSelectedPaint : vertexUnselectedPaint,
              );
            }
          }
        }

        // 3. Draw Faces (if in Face Mode)
        // Highlight selected faces
        if (elementMode == ElementSelectionMode.face) {
          final faceFillPaint = Paint()
            ..color = orange.withOpacity(0.4)
            ..style = PaintingStyle.fill;

          // Iterate triangles
          final indices = mesh!.indices;
          for (int i = 0; i < indices.length; i += 3) {
            final triIdx = i ~/ 3;
            if (selectedElements.contains(triIdx)) {
              final i0 = indices[i];
              final i1 = indices[i + 1];
              final i2 = indices[i + 2];

              final v0 = mesh!.getVertex(i0);
              final v1 = mesh!.getVertex(i1);
              final v2 = mesh!.getVertex(i2);

              final p0 = toScreen(v0.x, v0.y, v0.z);
              final p1 = toScreen(v1.x, v1.y, v1.z);
              final p2 = toScreen(v2.x, v2.y, v2.z);

              if (p0 != null && p1 != null && p2 != null) {
                final path = Path()
                  ..moveTo(p0.dx, p0.dy)
                  ..lineTo(p1.dx, p1.dy)
                  ..lineTo(p2.dx, p2.dy)
                  ..close();
                canvas.drawPath(path, faceFillPaint);
              }
            }

            // Draw Face Center dot (optional, typical in Blender)
            // Calculate center...
            final v0 = mesh!.getVertex(indices[i]);
            final v1 = mesh!.getVertex(indices[i + 1]);
            final v2 = mesh!.getVertex(indices[i + 2]);
            final center = (v0 + v1 + v2) / 3.0;
            final pc = toScreen(center.x, center.y, center.z);
            if (pc != null) {
              // If selected, maybe color it?
              // For now just small black dot
              canvas.drawCircle(
                pc,
                2.0,
                Paint()..color = Colors.black.withOpacity(0.5),
              );
            }
          }
        }
      }
    }

    // 4.5 Draw 3D Cursor (if set)
    if (cursor3DPosition != null) {
      _draw3DCursor(canvas, toScreen, cursor3DPosition!);
    }

    // 5. Draw Scene Gizmos (Light & Camera objects)
    // "Concentric black circles... Light"
    // "Pyramid with big triangle... Camera"
    // We visualize them at fixed positions for now to match the description.
    _drawLightGizmo(canvas, toScreen(4, 4, 4)); // Standard Key Light pos
    _drawCameraGizmo(
      canvas,
      toScreen(-6, -6, 4),
    ); // Arbitrary Camera Object pos
    // 3.5 Draw Point Cloud
    if (points != null) {
      final pointPaint = Paint()
        ..style = PaintingStyle.fill
        ..color = Colors.white; // Default color

      for (int i = 0; i < points!.count; i++) {
        final pos = points!.positions[i];
        final screenPos = toScreen(pos.x, pos.y, pos.z);

        if (screenPos != null) {
          double radius = 3.0;
          if (points!.radii != null && i < points!.radii!.length) {
            radius = points!.radii![i] * 5.0;
          }
          canvas.drawCircle(screenPos, radius, pointPaint);
        }
      }
    }

    // 6. Draw Object Overlays (Wireframe Cubes for ObjectNodes)
    for (final overlay in objectOverlays) {
      // Draw Axes/Cube at overlay.matrix
      final center = overlay.matrix.getTranslation();
      final screenCenter = toScreen(center.x, center.y, center.z);
      if (screenCenter != null) {
        // Draw Dot
        final dotPaint = Paint()
          ..color = overlay.selected ? const Color(0xFFFF8800) : Colors.black
          ..style = PaintingStyle.fill;
        canvas.drawCircle(screenCenter, 4, dotPaint);

        if (overlay.selected) {
          // Draw Wireframe Cube (Unit Size 2.0 scaled?)
          // Let's draw axes for orientation
          final x = overlay.matrix.transformed3(Vector3(1, 0, 0));
          final y = overlay.matrix.transformed3(Vector3(0, 1, 0));
          final z = overlay.matrix.transformed3(Vector3(0, 0, 1));

          final origin = center;
          // Draw 3 lines
          final px = origin + x;
          final py = origin + y;
          final pz = origin + z;

          final p = Paint()
            ..strokeWidth = 2.0
            ..style = PaintingStyle.stroke;

          drawWorldLines([
            origin.x,
            origin.y,
            origin.z,
            px.x,
            px.y,
            px.z,
          ], p..color = Colors.red);
          drawWorldLines([
            origin.x,
            origin.y,
            origin.z,
            py.x,
            py.y,
            py.z,
          ], p..color = Colors.green);
          drawWorldLines([
            origin.x,
            origin.y,
            origin.z,
            pz.x,
            pz.y,
            pz.z,
          ], p..color = Colors.blue);

          // Draw Selection Bracket (Orange) - Simplified as Cube
          final paintSel = Paint()
            ..color = const Color(0xFFFF8800)
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.0;
          // Corners of a 2x2x2 cube
          // This is expensive to calculate every frame in Dart, but fine for N < 100
          final corners = [
            Vector3(-1, -1, -1),
            Vector3(1, -1, -1),
            Vector3(1, 1, -1),
            Vector3(-1, 1, -1),
            Vector3(-1, -1, 1),
            Vector3(1, -1, 1),
            Vector3(1, 1, 1),
            Vector3(-1, 1, 1),
          ].map((v) => overlay.matrix.transform3(v)).toList();

          // Draw edges
          // Bottom
          drawWorldLines([
            corners[0].x,
            corners[0].y,
            corners[0].z,
            corners[1].x,
            corners[1].y,
            corners[1].z,
          ], paintSel);
          drawWorldLines([
            corners[1].x,
            corners[1].y,
            corners[1].z,
            corners[2].x,
            corners[2].y,
            corners[2].z,
          ], paintSel);
          drawWorldLines([
            corners[2].x,
            corners[2].y,
            corners[2].z,
            corners[3].x,
            corners[3].y,
            corners[3].z,
          ], paintSel);
          drawWorldLines([
            corners[3].x,
            corners[3].y,
            corners[3].z,
            corners[0].x,
            corners[0].y,
            corners[0].z,
          ], paintSel);
          // Top
          drawWorldLines([
            corners[4].x,
            corners[4].y,
            corners[4].z,
            corners[5].x,
            corners[5].y,
            corners[5].z,
          ], paintSel);
          drawWorldLines([
            corners[5].x,
            corners[5].y,
            corners[5].z,
            corners[6].x,
            corners[6].y,
            corners[6].z,
          ], paintSel);
          drawWorldLines([
            corners[6].x,
            corners[6].y,
            corners[6].z,
            corners[7].x,
            corners[7].y,
            corners[7].z,
          ], paintSel);
          drawWorldLines([
            corners[7].x,
            corners[7].y,
            corners[7].z,
            corners[4].x,
            corners[4].y,
            corners[4].z,
          ], paintSel);
          // Pillars
          drawWorldLines([
            corners[0].x,
            corners[0].y,
            corners[0].z,
            corners[4].x,
            corners[4].y,
            corners[4].z,
          ], paintSel);
          drawWorldLines([
            corners[1].x,
            corners[1].y,
            corners[1].z,
            corners[5].x,
            corners[5].y,
            corners[5].z,
          ], paintSel);
          drawWorldLines([
            corners[2].x,
            corners[2].y,
            corners[2].z,
            corners[6].x,
            corners[6].y,
            corners[6].z,
          ], paintSel);
          drawWorldLines([
            corners[3].x,
            corners[3].y,
            corners[3].z,
            corners[7].x,
            corners[7].y,
            corners[7].z,
          ], paintSel);
        }
      }
    }
  }

  void _drawOriginDot(Canvas canvas, Offset? screenPos) {
    if (screenPos == null) {
      return;
    }
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..color = const Color(0xFFFF8800);
    canvas.drawCircle(screenPos, 4.0, paint);
  }

  /// Draws a 3D cursor as a crosshair with colored axes.
  void _draw3DCursor(
    Canvas canvas,
    Offset? Function(double x, double y, double z) toScreen,
    Vector3 position,
  ) {
    const cursorSize = 0.5; // World units

    // Get screen positions for cursor center and axis endpoints
    final center = toScreen(position.x, position.y, position.z);
    if (center == null) {
      return;
    }

    final xPos = toScreen(position.x + cursorSize, position.y, position.z);
    final xNeg = toScreen(position.x - cursorSize, position.y, position.z);
    final yPos = toScreen(position.x, position.y + cursorSize, position.z);
    final yNeg = toScreen(position.x, position.y - cursorSize, position.z);
    final zPos = toScreen(position.x, position.y, position.z + cursorSize);
    final zNeg = toScreen(position.x, position.y, position.z - cursorSize);

    // Draw red X axis
    final redPaint = Paint()
      ..color = Colors.redAccent
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    if (xPos != null && xNeg != null) {
      canvas.drawLine(xNeg, xPos, redPaint);
    }

    // Draw green Y axis
    final greenPaint = Paint()
      ..color = Colors.greenAccent
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    if (yPos != null && yNeg != null) {
      canvas.drawLine(yNeg, yPos, greenPaint);
    }

    // Draw blue Z axis
    final bluePaint = Paint()
      ..color = Colors.blueAccent
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;
    if (zPos != null && zNeg != null) {
      canvas.drawLine(zNeg, zPos, bluePaint);
    }

    // Draw center circle
    final centerPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    canvas.drawCircle(center, 5, centerPaint);

    // Inner dot
    final dotPaint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, 2, dotPaint);
  }

  void _drawLightGizmo(Canvas canvas, Offset? center) {
    if (center == null) return;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = Colors.black.withValues(alpha: 0.8);

    // Concentric dashed circles (Simplified as solid for now)
    canvas.drawCircle(center, 10, paint);
    canvas.drawCircle(center, 7, paint);

    // Dashed effect or "Sun" rays could be added, but concentric circles asked.
    // Inner dotted?
    final dotPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Colors.black;
    canvas.drawCircle(center, 2, dotPaint);
  }

  void _drawCameraGizmo(Canvas canvas, Offset? center) {
    if (center == null) return;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = Colors.black;

    // Simple Camera Icon (Pyramid-ish)
    final path = Path();
    // Triangle top
    path.moveTo(center.dx, center.dy - 10);
    path.lineTo(center.dx - 8, center.dy + 5);
    path.lineTo(center.dx + 8, center.dy + 5);
    path.close();

    // Lens box?
    // Let's just draw the "Pyramid with big triangle" abstractly
    // This is 2D billboarded. A real 3D gizmo would use drawWorldLines.

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant GeometryPainter oldDelegate) {
    // Repaint if camera changes OR mesh changes
    return oldDelegate.mesh != mesh ||
        oldDelegate.points != points ||
        oldDelegate.cameraPosition != cameraPosition ||
        oldDelegate.cameraTarget != cameraTarget ||
        oldDelegate.mode != mode ||
        oldDelegate.showGridXY != showGridXY ||
        oldDelegate.showGridXZ != showGridXZ ||
        oldDelegate.showGridYZ != showGridYZ ||
        oldDelegate.showAxes != showAxes ||
        oldDelegate.constraintAxis != constraintAxis ||
        oldDelegate.interactionMode != interactionMode ||
        oldDelegate.elementMode != elementMode ||
        oldDelegate.selectedElements != selectedElements;
  }
}
