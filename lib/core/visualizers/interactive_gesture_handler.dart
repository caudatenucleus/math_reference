import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';

import 'package:vector_math/vector_math_64.dart' show Vector3, Quaternion;

/// Mixin for stateful widgets that need interactive visualization gestures.
/// Provides grab-and-drag, pinch-zoom, and scroll pass-through.
mixin InteractiveVisualizerMixin<T extends StatefulWidget> on State<T> {
  // Transform state
  Offset _pan = Offset.zero;
  double _zoom = 1.0;

  // Gesture tracking
  Offset _lastFocalPoint = Offset.zero;
  double _lastZoom = 1.0;
  bool _isDragging = false;
  // Note: velocity saved for future momentum feature
  // Bounds
  double get minZoom => 0.5;
  double get maxZoom => 4.0;
  Offset? get panLowerBound => null;
  Offset? get panUpperBound => null;

  // State access
  Offset get pan => _pan;
  double get zoom => _zoom;
  bool get isDragging => _isDragging;

  /// Override to handle state updates
  void onTransformChanged() {}

  /// Override to reset to initial state
  void onReset() {
    _pan = Offset.zero;
    _zoom = 1.0;
  }

  /// Reset transform to initial state
  void resetTransform() {
    setState(() {
      onReset();
    });
  }

  /// Build the gesture wrapper around child content
  Widget buildGestureWrapper({required Widget child}) {
    return Listener(
      onPointerSignal: _handlePointerSignal,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onScaleStart: _handleScaleStart,
        onScaleUpdate: _handleScaleUpdate,
        onScaleEnd: _handleScaleEnd,
        child: MouseRegion(
          cursor: _isDragging
              ? SystemMouseCursors.grabbing
              : SystemMouseCursors.grab,
          child: child,
        ),
      ),
    );
  }

  /// Get the current transform matrix
  Matrix4 get transformMatrix {
    return Matrix4.compose(
      Vector3(_pan.dx, _pan.dy, 0.0),
      Quaternion.identity(),
      Vector3(_zoom, _zoom, 1.0),
    );
  }

  void _handlePointerSignal(PointerSignalEvent event) {
    if (event is PointerScrollEvent) {
      // Handle mouse wheel zoom
      if (event.scrollDelta.dy != 0) {
        final zoomDelta = event.scrollDelta.dy > 0 ? 0.9 : 1.1;
        setState(() {
          _zoom = (_zoom * zoomDelta).clamp(minZoom, maxZoom);
          onTransformChanged();
        });
      }
    }
  }

  void _handleScaleStart(ScaleStartDetails details) {
    _lastFocalPoint = details.focalPoint;
    _lastZoom = _zoom;
    setState(() => _isDragging = true);
  }

  void _handleScaleUpdate(ScaleUpdateDetails details) {
    setState(() {
      // Handle zoom (pinch)
      if (details.scale != 1.0) {
        _zoom = (_lastZoom * details.scale).clamp(minZoom, maxZoom);
      }

      // Handle pan (grab-and-drag)
      final delta = details.focalPoint - _lastFocalPoint;
      _pan += delta;
      _lastFocalPoint = details.focalPoint;

      // Apply bounds if specified
      if (panLowerBound != null && panUpperBound != null) {
        _pan = Offset(
          _pan.dx.clamp(panLowerBound!.dx, panUpperBound!.dx),
          _pan.dy.clamp(panLowerBound!.dy, panUpperBound!.dy),
        );
      }

      onTransformChanged();
    });
  }

  void _handleScaleEnd(ScaleEndDetails details) {
    setState(() => _isDragging = false);
    // Could add momentum here using _velocity
  }
}

/// A stateless gesture detector for simple visualizers
class InteractiveGestureDetector extends StatefulWidget {
  final Widget child;
  final Function(Offset pan, double zoom)? onTransformChanged;
  final VoidCallback? onReset;
  final double minZoom;
  final double maxZoom;
  final bool enabled;

  const InteractiveGestureDetector({
    super.key,
    required this.child,
    this.onTransformChanged,
    this.onReset,
    this.minZoom = 0.5,
    this.maxZoom = 4.0,
    this.enabled = true,
  });

  @override
  State<InteractiveGestureDetector> createState() =>
      _InteractiveGestureDetectorState();
}

class _InteractiveGestureDetectorState extends State<InteractiveGestureDetector>
    with InteractiveVisualizerMixin {
  @override
  double get minZoom => widget.minZoom;

  @override
  double get maxZoom => widget.maxZoom;

  @override
  void onTransformChanged() {
    widget.onTransformChanged?.call(_pan, _zoom);
  }

  @override
  void onReset() {
    super.onReset();
    widget.onReset?.call();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) {
      return widget.child;
    }

    return buildGestureWrapper(
      child: Transform(
        transform: transformMatrix,
        alignment: Alignment.center,
        child: widget.child,
      ),
    );
  }
}
