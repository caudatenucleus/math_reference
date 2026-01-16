import 'package:flutter/foundation.dart';

/// Central manager for object selection synchronization across:
/// 1. 3D Viewport (Meshes)
/// 2. Node Graph (Nodes)
/// 3. Linin Editor (Code Lines)
enum InteractionMode { object, edit }

enum ElementSelectionMode { vertex, edge, face }

class SelectionManager extends ChangeNotifier {
  final Set<String> _selectedIds = {};

  // Global Interaction Mode
  InteractionMode _interactionMode = InteractionMode.object;
  InteractionMode get interactionMode => _interactionMode;
  set interactionMode(InteractionMode mode) {
    if (_interactionMode != mode) {
      _interactionMode = mode;
      notifyListeners();
    }
  }

  // Element Selection Logic (Edit Mode)
  ElementSelectionMode _elementMode = ElementSelectionMode.vertex;
  ElementSelectionMode get elementMode => _elementMode;
  set elementMode(ElementSelectionMode mode) {
    if (_elementMode != mode) {
      _elementMode = mode;
      notifyListeners();
    }
  }

  // Selected Indices (Vertices/Edges/Faces)
  // For now, simple single-object edit support
  final Set<int> _selectedElementIndices = {};
  Set<int> get selectedElementIndices =>
      Set.unmodifiable(_selectedElementIndices);

  void selectElement(int index, {bool clearOthers = true}) {
    if (clearOthers) {
      _selectedElementIndices.clear();
    }
    if (_selectedElementIndices.add(index)) {
      notifyListeners();
    }
  }

  void deselectElement(int index) {
    if (_selectedElementIndices.remove(index)) {
      notifyListeners();
    }
  }

  void clearElements() {
    if (_selectedElementIndices.isNotEmpty) {
      _selectedElementIndices.clear();
      notifyListeners();
    }
  }

  Set<String> get selectedIds => Set.unmodifiable(_selectedIds);
  String? get primarySelectedId =>
      _selectedIds.isNotEmpty ? _selectedIds.first : null;

  void select(String id, {bool clearOthers = true}) {
    if (clearOthers) {
      _selectedIds.clear();
    }
    if (_selectedIds.add(id)) {
      notifyListeners();
    }
  }

  void deselect(String id) {
    if (_selectedIds.remove(id)) {
      notifyListeners();
    }
  }

  void toggle(String id) {
    if (_selectedIds.contains(id)) {
      deselect(id);
    } else {
      select(id, clearOthers: false);
    }
  }

  void clear() {
    if (_selectedIds.isNotEmpty) {
      _selectedIds.clear();
      notifyListeners();
    }
  }
}
