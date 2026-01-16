import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart' as vm;
import 'package:blender_flutter/blender_flutter.dart';

class BlenderGizmoOverlay extends StatelessWidget {
  final BlenderObject? selectedObject;
  final Function(vm.Matrix4) onTransform;
  final vm.Matrix4 viewMatrix;
  final vm.Matrix4 projMatrix;

  const BlenderGizmoOverlay({
    super.key,
    required this.selectedObject,
    required this.onTransform,
    required this.viewMatrix,
    required this.projMatrix,
  });

  @override
  Widget build(BuildContext context) {
    if (selectedObject == null) return const SizedBox.shrink();

    return GestureDetector(
      onPanUpdate: (details) {
        // Mocking Raycast delta
        final dx = details.delta.dx * 0.01;
        final dy = -details.delta.dy * 0.01;

        // Construct translation matrix
        final deltaMat = vm.Matrix4.translationValues(dx, dy, 0.0);

        // FFI Call (Immediate Mode)
        // selectedObject!.transform = selectedObject!.transform * deltaMat;
        // BlenderBridge.setTransform(selectedObject!.ptr, ...);

        onTransform(deltaMat);
      },
      child: CustomPaint(
        painter: _GizmoPainter(viewMatrix, projMatrix),
        size: Size.infinite,
      ),
    );
  }
}

class _GizmoPainter extends CustomPainter {
  final vm.Matrix4 view;
  final vm.Matrix4 proj;

  _GizmoPainter(this.view, this.proj);

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final paint = Paint()..strokeWidth = 3.0;

    // Draw X Axis (Red)
    paint.color = Colors.redAccent;
    canvas.drawLine(center, center + const Offset(50, 0), paint);

    // Draw Y Axis (Green)
    paint.color = Colors.greenAccent;
    canvas.drawLine(
      center,
      center + const Offset(0, -50),
      paint,
    ); // Up is -Y in Canvas, +Y in 3D usually mapped

    // Draw Z Axis (Blue)
    paint.color = Colors.blueAccent;
    // Perspective projection needed normally, simply mocking diagonal for 2D view
    canvas.drawLine(center, center + const Offset(30, 30), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
