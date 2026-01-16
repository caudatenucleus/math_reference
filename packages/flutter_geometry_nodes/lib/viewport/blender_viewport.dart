import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:vector_math/vector_math_64.dart' as vm;
import 'blender_viewport_bridge.dart';
import 'geometry_painter.dart';

class BlenderViewport extends StatefulWidget {
  final ViewportController? controller; // Injected for testing/state sharing

  const BlenderViewport({super.key, this.controller});

  @override
  State<BlenderViewport> createState() => _BlenderViewportState();
}

class _BlenderViewportState extends State<BlenderViewport> {
  late final ViewportController _controller;

  // Camera State
  double _radius = 5.0;
  double _theta = 0.0; // Azimuth
  double _phi = 0.0; // Elevation

  vm.Matrix4 _viewMatrix = vm.Matrix4.identity();
  vm.Matrix4 _projMatrix = vm.Matrix4.identity();

  @override
  void initState() {
    super.initState();
    _controller = widget.controller ?? ViewportController();
    _controller.addListener(_onControllerChanged);
    _updateCamera();
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    if (widget.controller == null) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _onControllerChanged() {
    setState(() {}); // Repaint on mode change / selection change
  }

  void _updateCamera() {
    // Simple Orbit Camera
    final pos = vm.Vector3(0, 0, _radius);
    pos.applyMatrix3(vm.Matrix3.rotationY(_theta) * vm.Matrix3.rotationX(_phi));

    _viewMatrix = vm.makeViewMatrix(
      pos,
      vm.Vector3.zero(),
      vm.Vector3(0, 1, 0),
    );

    // Override if controller has explicit camera set (Mocking camera sync)
    if (_controller.cameraPosition != null) {
      _viewMatrix = vm.makeViewMatrix(
        _controller.cameraPosition!,
        _controller.cameraTarget ?? vm.Vector3.zero(),
        vm.Vector3(0, 1, 0),
      );
    }
  }

  void _onPan(double dx, double dy) {
    if (_controller.transformMode != TransformMode.none) {
      // Transform Mode: Calculate Delta
      // Scale down pixel delta to world units roughly
      final sensitivity = 0.05 * (_radius / 10.0);

      // Simple screen-space mapping for now
      // Real Blender projects mouse ray to plane, but this suffices for "G"
      final delta = vm.Vector3(dx * sensitivity, -dy * sensitivity, 0);

      // Accumulate or set? Controller expects absolute delta from start?
      // Controller says "updateTransformDelta". Let's assume it's additive in UI but state is absolute.
      // actually _currentDelta is state.

      vm.Vector3 newDelta = _controller.currentDelta + delta;
      _controller.updateTransformDelta(newDelta);
      return;
    }

    setState(() {
      _theta += dx * 0.01;
      _phi += dy * 0.01;
      _updateCamera();
    });
  }

  void _onZoom(double scale) {
    setState(() {
      _radius /= scale;
      if (_radius < 0.1) _radius = 0.1;
      _updateCamera();
    });
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent) {
      final logicalKey = event.logicalKey;

      // 1. Mode Toggling
      if (logicalKey == LogicalKeyboardKey.tab) {
        _controller.toggleMode();
        return;
      }

      // 2. Cancel / Confirm via Esc / Enter
      if (logicalKey == LogicalKeyboardKey.escape) {
        _controller.cancelTransform();
        return;
      }
      if (logicalKey == LogicalKeyboardKey.enter) {
        _controller.confirmTransform();
        return;
      }

      // 3. Transform Initiation (if not already transforming)
      if (_controller.transformMode == TransformMode.none) {
        if (logicalKey == LogicalKeyboardKey.keyG) {
          _controller.startTransform(TransformMode.translate);
        } else if (logicalKey == LogicalKeyboardKey.keyR) {
          _controller.startTransform(TransformMode.rotate);
        } else if (logicalKey == LogicalKeyboardKey.keyS) {
          _controller.startTransform(TransformMode.scale);
        }
      } else {
        // 4. Transform Constraints (while transforming)
        AxisConstraint constraint = AxisConstraint.none;
        final bool isShift = HardwareKeyboard.instance.isShiftPressed;

        if (logicalKey == LogicalKeyboardKey.keyX) {
          constraint = isShift ? AxisConstraint.yz : AxisConstraint.x;
        } else if (logicalKey == LogicalKeyboardKey.keyY) {
          constraint = isShift ? AxisConstraint.xz : AxisConstraint.y;
        } else if (logicalKey == LogicalKeyboardKey.keyZ) {
          constraint = isShift ? AxisConstraint.xy : AxisConstraint.z;
        }

        if (constraint != AxisConstraint.none) {
          _controller.setAxisConstraint(constraint);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final aspect = constraints.maxWidth / constraints.maxHeight;
        _projMatrix =
            vm.makePerspectiveMatrix(vm.radians(60), aspect, 0.1, 100.0);

        return Focus(
          autofocus: true,
          onKeyEvent: (node, event) {
            _handleKeyEvent(event);
            return KeyEventResult.handled;
          },
          child: GestureDetector(
            onPanUpdate: (details) {
              _onPan(details.delta.dx, details.delta.dy);
            },
            onTap: () {
              if (_controller.transformMode != TransformMode.none) {
                _controller.confirmTransform();
              } else {
                // Selection logic (placeholder)
              }
            },
            onSecondaryTap: () {
              if (_controller.transformMode != TransformMode.none) {
                _controller.cancelTransform();
              }
            },
            child: MouseRegion(
              cursor: _controller.transformMode != TransformMode.none
                  ? SystemMouseCursors.move
                  : SystemMouseCursors.basic,
              onHover: (event) {
                if (_controller.transformMode != TransformMode.none) {
                  _onPan(event.delta.dx, event.delta.dy);
                }
              },
              child: CustomPaint(
                painter: GeometryPainter(
                  mode: _controller.mode,
                  selectedNodes: _controller.selectedNodes,
                  selectedVertices: _controller.selectedVertices,
                  activeMesh: _controller.activeMesh,
                  viewMatrix: _viewMatrix,
                  projMatrix: _projMatrix,
                  transformMode: _controller.transformMode,
                  axisConstraint: _controller.axisConstraint,
                  cursorPosition: _controller.cursorPosition,
                  currentDelta: _controller.currentDelta,
                ),
                foregroundPainter: _GizmoOverlayPainter(
                  controller: _controller,
                  viewMatrix: _viewMatrix,
                  projMatrix: _projMatrix,
                ),
                child: Container(color: Colors.transparent),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _GizmoOverlayPainter extends CustomPainter {
  final ViewportController controller;
  final vm.Matrix4 viewMatrix;
  final vm.Matrix4 projMatrix;

  _GizmoOverlayPainter({
    required this.controller,
    required this.viewMatrix,
    required this.projMatrix,
  }) : super(repaint: controller);

  @override
  void paint(Canvas canvas, Size size) {
    if (controller.transformMode == TransformMode.none) return;

    // Draw simple text overlay at top-left
    final String modeText = controller.transformMode.name.toUpperCase();
    final String axisText = controller.axisConstraint == AxisConstraint.none
        ? ''
        : ' ${controller.axisConstraint.name.toUpperCase()}';

    final textSpan = TextSpan(
      text: '$modeText$axisText\nDelta: ${controller.currentDelta}',
      style: const TextStyle(
        color: Colors.white,
        fontSize: 14,
        fontWeight: FontWeight.bold,
        shadows: [Shadow(blurRadius: 2, color: Colors.black)],
      ),
    );

    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, const Offset(20, 20));
  }

  @override
  bool shouldRepaint(covariant _GizmoOverlayPainter oldDelegate) => true;
}
