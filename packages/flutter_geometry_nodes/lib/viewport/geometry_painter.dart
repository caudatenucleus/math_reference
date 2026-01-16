import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart' as vm;
import '../core/geometry_context.dart';
import 'blender_viewport_bridge.dart';

class GeometryPainter extends CustomPainter {
  final ViewportMode mode;
  final Set<String> selectedNodes;
  final Set<int> selectedVertices;
  final GeoMesh? activeMesh;
  final vm.Matrix4 viewMatrix;
  final vm.Matrix4 projMatrix;
  final TransformMode transformMode;
  final AxisConstraint axisConstraint;
  final vm.Vector3 cursorPosition;
  final vm.Vector3 currentDelta;

  GeometryPainter({
    required this.mode,
    required this.selectedNodes,
    required this.selectedVertices,
    this.activeMesh,
    required this.viewMatrix,
    required this.projMatrix,
    this.transformMode = TransformMode.none,
    this.axisConstraint = AxisConstraint.none,
    required this.cursorPosition,
    required this.currentDelta,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Draw Grid
    _drawGrid(canvas, size);

    // 2. Draw Axes
    _drawAxes(canvas, size);

    // 3. Draw Objects
    _drawCube(canvas, size,
        isSelected: selectedNodes.contains('active_node_id'));

    // 4. Draw Cursor
    _drawCursor(canvas, size);

    // 5. Draw Edit Mode Overlays
    if (mode == ViewportMode.edit && activeMesh != null) {
      _drawVertices(canvas, size);
    }

    // 6. Draw Transform Overlay
    if (transformMode != TransformMode.none) {
      _drawTransformOverlay(canvas, size);
    }
  }

  void _drawAxes(Canvas canvas, Size size) {
    final origin = vm.Vector3.zero();
    final pOrigin = _project(origin, size);
    if (pOrigin == null) return;

    final length = 1.0;

    void drawAxis(vm.Vector3 dir, Color color) {
      final end = dir * length;
      final pEnd = _project(end, size);
      if (pEnd != null) {
        canvas.drawLine(
            pOrigin,
            pEnd,
            Paint()
              ..color = color
              ..strokeWidth = 2);
      }
    }

    drawAxis(vm.Vector3(1, 0, 0), Colors.red);
    drawAxis(vm.Vector3(0, 1, 0), Colors.green);
    drawAxis(vm.Vector3(0, 0, 1), Colors.blue);
  }

  void _drawCursor(Canvas canvas, Size size) {
    final center = _project(cursorPosition, size);
    if (center == null) return;

    final paint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;

    // Dashed circle look
    canvas.drawCircle(center, 10, paint);
    canvas.drawLine(
        center + const Offset(-12, 0), center + const Offset(12, 0), paint);
    canvas.drawLine(
        center + const Offset(0, -12), center + const Offset(0, 12), paint);
  }

  void _drawTransformOverlay(Canvas canvas, Size size) {
    // Draw axis line if constrained
    if (axisConstraint != AxisConstraint.none) {
      final origin =
          _project(vm.Vector3.zero(), size); // Or selected object center
      if (origin == null) return;

      void drawMsgAxis(vm.Vector3 axis, Color color) {
        final p1 = _project(axis * 100, size);
        final p2 = _project(axis * -100, size);
        if (p1 != null && p2 != null) {
          canvas.drawLine(
              p1, p2, Paint()..color = color.withValues(alpha: 0.5));
        }
      }

      if (axisConstraint == AxisConstraint.x ||
          axisConstraint == AxisConstraint.xy ||
          axisConstraint == AxisConstraint.xz) {
        drawMsgAxis(vm.Vector3(1, 0, 0), Colors.red);
      }
      if (axisConstraint == AxisConstraint.y ||
          axisConstraint == AxisConstraint.xy ||
          axisConstraint == AxisConstraint.yz) {
        drawMsgAxis(vm.Vector3(0, 1, 0), Colors.green);
      }
      if (axisConstraint == AxisConstraint.z ||
          axisConstraint == AxisConstraint.xz ||
          axisConstraint == AxisConstraint.yz) {
        drawMsgAxis(vm.Vector3(0, 0, 1), Colors.blue);
      }
    }

    // Text overlay
    final textPainter = TextPainter(
      text: TextSpan(
        text:
            'Transforming: ${transformMode.name} ${axisConstraint != AxisConstraint.none ? axisConstraint.name : ''} \nDelta: $currentDelta',
        style: const TextStyle(color: Colors.white, fontSize: 14),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, const Offset(10, 50));
  }

  void _drawGrid(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.1)
      ..strokeWidth = 1;

    // Simple 2D grid for now, but really should be projected 3D grid
    // For "Blender feel" let's just draw a crosshair
    final center = Offset(size.width / 2, size.height / 2);
    canvas.drawLine(Offset(center.dx - 20, center.dy),
        Offset(center.dx + 20, center.dy), gridPaint);
    canvas.drawLine(Offset(center.dx, center.dy - 20),
        Offset(center.dx, center.dy + 20), gridPaint);
  }

  void _drawCube(Canvas canvas, Size size, {bool isSelected = false}) {
    // Project 8 corners of a unit cube
    final corners = [
      vm.Vector3(-1, -1, -1),
      vm.Vector3(1, -1, -1),
      vm.Vector3(1, 1, -1),
      vm.Vector3(-1, 1, -1),
      vm.Vector3(-1, -1, 1),
      vm.Vector3(1, -1, 1),
      vm.Vector3(1, 1, 1),
      vm.Vector3(-1, 1, 1),
    ];

    final projected = corners.map((v) => _project(v, size)).toList();
    if (projected.any((p) => p == null)) return; // Clipping

    final points = projected.cast<Offset>();

    final wirePaint = Paint()
      ..color = isSelected ? Colors.orange : Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = isSelected ? 2 : 1;

    // Draw edges
    final edges = [
      [0, 1], [1, 2], [2, 3], [3, 0], // Bottom
      [4, 5], [5, 6], [6, 7], [7, 4], // Top
      [0, 4], [1, 5], [2, 6], [3, 7] // Sides
    ];

    for (var edge in edges) {
      canvas.drawLine(points[edge[0]], points[edge[1]], wirePaint);
    }
  }

  void _drawVertices(Canvas canvas, Size size) {
    if (activeMesh == null) return;

    final vertexPaint = Paint()..style = PaintingStyle.fill;

    for (int i = 0; i < activeMesh!.vertices.length; i++) {
      // Use the actual vertex position if available, otherwise origin
      final pos = vm.Vector3(0, 0, 0); // Placeholder
      final screenPos = _project(pos, size);
      if (screenPos == null) continue;

      final isSelected = selectedVertices.contains(i);
      vertexPaint.color = isSelected ? Colors.orange : Colors.black;

      canvas.drawCircle(screenPos, 4.0, vertexPaint);

      // Draw selection outline for visibility against black vertices
      if (!isSelected) {
        canvas.drawCircle(
            screenPos,
            4.0,
            Paint()
              ..color = Colors.white
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1);
      }
    }
  }

  Offset? _project(vm.Vector3 v, Size size) {
    // Model -> View -> Proj -> Screen
    // Assuming v is in World space

    final v4 = vm.Vector4(v.x, v.y, v.z, 1.0);
    final clip = projMatrix * viewMatrix * v4;

    if (clip.w <= 0) return null; // Behind camera

    final ndc = vm.Vector3(clip.x / clip.w, clip.y / clip.w, clip.z / clip.w);

    // NDC (-1 to 1) -> Screen (0 to w/h)
    // Y is usually up in NDC, down in Screen? Flutter is Y-down.
    return Offset(
      (ndc.x + 1) * 0.5 * size.width,
      (1 - ndc.y) * 0.5 * size.height,
    );
  }

  @override
  bool shouldRepaint(covariant GeometryPainter oldDelegate) {
    return mode != oldDelegate.mode ||
        selectedNodes != oldDelegate.selectedNodes ||
        selectedVertices != oldDelegate.selectedVertices ||
        viewMatrix != oldDelegate.viewMatrix ||
        transformMode != oldDelegate.transformMode ||
        axisConstraint != oldDelegate.axisConstraint ||
        currentDelta != oldDelegate.currentDelta ||
        cursorPosition != oldDelegate.cursorPosition;
  }
}
