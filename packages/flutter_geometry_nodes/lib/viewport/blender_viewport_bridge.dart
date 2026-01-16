import 'package:flutter/foundation.dart';
import 'package:vector_math/vector_math_64.dart' as vm;
import '../core/geometry_context.dart';

enum ViewportMode {
  object,
  edit,
}

enum TransformMode {
  none,
  translate,
  rotate,
  scale,
}

enum AxisConstraint {
  none,
  x,
  y,
  z,
  xy, // Lock Z (Move on XY)
  xz, // Lock Y (Move on XZ)
  yz, // Lock X (Move on YZ)
}

class ViewportController extends ChangeNotifier {
  ViewportMode _mode = ViewportMode.object;
  TransformMode _transformMode = TransformMode.none;
  AxisConstraint _axisConstraint = AxisConstraint.none;
  final bool _localCoordinates = false;

  // 3D Cursor
  vm.Vector3 _cursorPosition = vm.Vector3.zero();

  ViewportMode get mode => _mode;
  TransformMode get transformMode => _transformMode;
  AxisConstraint get axisConstraint => _axisConstraint;
  bool get localCoordinates => _localCoordinates;
  vm.Vector3 get cursorPosition => _cursorPosition;

  // Camera hooks
  vm.Vector3? _cameraPosition;
  vm.Vector3? _cameraTarget;
  vm.Vector3? get cameraPosition => _cameraPosition;
  vm.Vector3? get cameraTarget => _cameraTarget;

  final Set<String> _selectedNodes = {};
  final Set<int> _selectedVertices = {};

  Set<String> get selectedNodes => _selectedNodes;
  Set<int> get selectedVertices => _selectedVertices;

  // Stored state for modal operations
  // For simplicity, we just track current delta.
  vm.Vector3 _currentDelta = vm.Vector3.zero();
  vm.Vector3 get currentDelta => _currentDelta;

  GeoMesh? _activeMesh;
  GeoMesh? get activeMesh => _activeMesh;

  void setMode(ViewportMode newMode) {
    if (_mode == newMode) return;
    _mode = newMode;
    if (_mode == ViewportMode.object) {
      _selectedVertices.clear();
      _activeMesh = null;
    }
    cancelTransform(); // Exit transform mode on main mode switch/
    notifyListeners();
  }

  void toggleMode() {
    setMode(
        _mode == ViewportMode.object ? ViewportMode.edit : ViewportMode.object);
  }

  // --- Transform Operators ---

  void startTransform(TransformMode mode) {
    _transformMode = mode;
    _axisConstraint = AxisConstraint.none;
    _currentDelta = vm.Vector3.zero();
    notifyListeners();
  }

  void setAxisConstraint(AxisConstraint axis) {
    if (_transformMode == TransformMode.none) return;
    // Toggle: if same, turn off
    if (_axisConstraint == axis) {
      _axisConstraint = AxisConstraint.none;
    } else {
      _axisConstraint = axis;
    }
    notifyListeners();
  }

  void updateTransformDelta(vm.Vector3 delta) {
    if (_transformMode == TransformMode.none) return;
    _currentDelta = delta;

    // Apply constraint logic here
    if (_axisConstraint == AxisConstraint.x) {
      _currentDelta = vm.Vector3(_currentDelta.x, 0, 0);
    } else if (_axisConstraint == AxisConstraint.y) {
      _currentDelta = vm.Vector3(0, _currentDelta.y, 0);
    } else if (_axisConstraint == AxisConstraint.z) {
      _currentDelta = vm.Vector3(0, 0, _currentDelta.z);
    } else if (_axisConstraint == AxisConstraint.xy) {
      _currentDelta = vm.Vector3(_currentDelta.x, _currentDelta.y, 0);
    } else if (_axisConstraint == AxisConstraint.xz) {
      _currentDelta = vm.Vector3(_currentDelta.x, 0, _currentDelta.z);
    } else if (_axisConstraint == AxisConstraint.yz) {
      _currentDelta = vm.Vector3(0, _currentDelta.y, _currentDelta.z);
    }

    notifyListeners();
  }

  void confirmTransform() {
    endTransform();
  }

  void cancelTransform() {
    endTransform();
  }

  void endTransform() {
    _transformMode = TransformMode.none;
    _axisConstraint = AxisConstraint.none;
    _currentDelta = vm.Vector3.zero();
    notifyListeners();
  }

  void setCursorPosition(vm.Vector3 pos) {
    _cursorPosition = pos;
    notifyListeners();
  }

  // ... Selection methods ...
  void selectNode(String nodeId, {bool additive = false}) {
    if (!additive) _selectedNodes.clear();
    _selectedNodes.add(nodeId);
    notifyListeners();
  }

  void selectVertex(int index, {bool additive = false}) {
    if (!additive) _selectedVertices.clear();
    _selectedVertices.add(index);
    notifyListeners();
  }

  void clearSelection() {
    if (_mode == ViewportMode.object) {
      _selectedNodes.clear();
    } else {
      _selectedVertices.clear();
    }
    notifyListeners();
  }

  void setCamera({vm.Vector3? position, vm.Vector3? target}) {
    if (position != null) _cameraPosition = position;
    if (target != null) _cameraTarget = target;
    notifyListeners();
  }

  void setActiveMesh(GeoMesh? mesh) {
    _activeMesh = mesh;
    notifyListeners();
  }
}
