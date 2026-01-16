import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:vector_math/vector_math_64.dart';
import '../core/geometry_context.dart';
import '../core/object_nodes.dart';

/// Interaction states for the Object Mode
enum InteractionState { idle, translating, rotating, scaling, boxSelecting }

/// Manages selection, transform tools, and object hierarchy state.
class ObjectModeManager extends ChangeNotifier {
  final NodeTree nodeTree;

  // Selection
  final Set<String> _selectedNodeIds = {};
  Set<String> get selectedNodeIds => _selectedNodeIds;

  // Interaction
  InteractionState _state = InteractionState.idle;
  InteractionState get state => _state;

  // Transform State (for modal operators)
  Vector3? _initialPosition;
  Quaternion? _initialRotation;
  Vector3? _initialScale;

  ObjectModeManager(this.nodeTree);

  // -- Selection Logic --

  void select(String nodeId, {bool additive = false}) {
    if (!additive) {
      _selectedNodeIds.clear();
    }
    _selectedNodeIds.add(nodeId);
    notifyListeners();
  }

  void deselect(String nodeId) {
    _selectedNodeIds.remove(nodeId);
    notifyListeners();
  }

  void clearSelection() {
    _selectedNodeIds.clear();
    notifyListeners();
  }

  /// Returns the "Active" object (last selected), or null.
  ObjectNode? get activeObject {
    if (_selectedNodeIds.isEmpty) return null;
    final id = _selectedNodeIds.last;
    final node = nodeTree.nodes[id];
    return node is ObjectNode ? node : null;
  }

  // -- Keymap Handlers --

  bool handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent) {
      switch (event.logicalKey) {
        case LogicalKeyboardKey.keyG:
          startTransform(InteractionState.translating);
          return true;
        case LogicalKeyboardKey.keyR:
          startTransform(InteractionState.rotating);
          return true;
        case LogicalKeyboardKey.keyS:
          startTransform(InteractionState.scaling);
          return true;
        case LogicalKeyboardKey.escape:
          if (_state != InteractionState.idle) {
            cancelTransform();
            return true;
          }
          break;
        case LogicalKeyboardKey.enter:
          if (_state != InteractionState.idle) {
            confirmTransform();
            return true;
          }
          break;
      }
    }
    return false;
  }

  // -- Tool Logic --

  void startTransform(InteractionState mode) {
    final active = activeObject;
    if (active == null) return;

    _state = mode;
    // Cache initial state for cancellation
    // Note: We need decomposable Matrix4 logic here.
    // For now, assuming simple localMatrix updates.
    final p = Vector3.zero();
    final q = Quaternion.identity();
    final s = Vector3.zero();
    active.localMatrix.decompose(p, q, s);

    _initialPosition = p;
    _initialRotation = q;
    _initialScale = s;

    notifyListeners();
  }

  void updateTransform(Vector3 delta) {
    final active = activeObject;
    if (active == null || _initialPosition == null) return;

    if (_state == InteractionState.translating) {
      final newPos = _initialPosition! + delta;
      active.localMatrix.setTranslation(newPos);
      // Re-compose rotation/scale?
      // Matrix4.compose is safer.
      active.localMatrix = Matrix4.compose(
        newPos,
        _initialRotation!,
        _initialScale!,
      );
    }
    // Implement Rotate/Scale logic later
    notifyListeners();
  }

  void cancelTransform() {
    final active = activeObject;
    if (active != null && _initialPosition != null) {
      active.localMatrix = Matrix4.compose(
        _initialPosition!,
        _initialRotation!,
        _initialScale!,
      );
    }
    _state = InteractionState.idle;
    notifyListeners();
  }

  void confirmTransform() {
    _state = InteractionState.idle;
    // Ideally push an UndoCommand here
    notifyListeners();
  }
}
