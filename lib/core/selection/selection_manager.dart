import 'package:flutter/foundation.dart';

/// Central manager for object selection synchronization across:
/// 1. 3D Viewport (Meshes)
/// 2. Node Graph (Nodes)
/// 3. Linin Editor (Code Lines)
class SelectionManager extends ChangeNotifier {
  final Set<String> _selectedIds = {};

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
