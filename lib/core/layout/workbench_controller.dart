import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum WorkbenchPosition {
  leftTopUpper,
  leftTopLower,
  leftBottomUpper,
  leftBottomLower,
  rightTopUpper,
  rightTopLower,
  rightBottomUpper,
  rightBottomLower,
}

class ToolWindow {
  final String id;
  final String title;
  final IconData icon;
  final WorkbenchPosition position;

  const ToolWindow({
    required this.id,
    required this.title,
    required this.icon,
    required this.position,
  });
}

class WorkbenchController extends ChangeNotifier {
  WorkbenchController();

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  // State: Active tool ID for each position (null if none)
  final Map<WorkbenchPosition, String?> _activeTools = {};

  final Map<String, ToolWindow> _registry = {};

  Map<String, ToolWindow> get registry => _registry;
  final Map<String, double> _proportions = {};
  Map<String, double> get panelProportions => _proportions;

  void init() {
    _registry.clear();
    _activeTools.clear();
    _proportions.clear();
    registerTool(
      const ToolWindow(
        id: 'library',
        title: 'Library',
        icon: Icons.library_books,
        position: WorkbenchPosition.leftTopUpper,
      ),
    );
    registerTool(
      const ToolWindow(
        id: 'editor',
        title: 'Editor',
        icon: Icons.code,
        position: WorkbenchPosition.leftTopLower, // Second slot on Left Top
      ),
    );
    registerTool(
      const ToolWindow(
        id: 'docs',
        title: 'Docs',
        icon: Icons.description,
        position: WorkbenchPosition.leftBottomUpper, // Move docs down
      ),
    );
    registerTool(
      const ToolWindow(
        id: 'guides',
        title: 'Guides',
        icon: Icons.help_outline,
        position: WorkbenchPosition.leftBottomUpper,
      ),
    );

    // LB/RB Bottom tools placeholders
    registerTool(
      const ToolWindow(
        id: 'terminal',
        title: 'Terminal',
        icon: Icons.terminal,
        position: WorkbenchPosition.leftBottomLower,
      ),
    );
    registerTool(
      const ToolWindow(
        id: 'log',
        title: 'Log',
        icon: Icons.list,
        position: WorkbenchPosition.rightBottomLower,
      ),
    );

    // Right Top tools
    registerTool(
      const ToolWindow(
        id: 'properties',
        title: 'Properties',
        icon: Icons.tune,
        position: WorkbenchPosition.rightTopUpper,
      ),
    );

    // Set default active tools as requested
    _activeTools.clear();
    _activeTools[WorkbenchPosition.leftTopUpper] = 'library';
    _activeTools[WorkbenchPosition.leftTopLower] = 'editor';
    _activeTools[WorkbenchPosition.rightTopUpper] = 'properties';

    _proportions.clear();
  }

  void registerTool(ToolWindow tool) {
    _registry[tool.id] = tool;
  }

  String? getActiveToolId(WorkbenchPosition position) => _activeTools[position];

  ToolWindow? getActiveTool(WorkbenchPosition position) {
    final id = _activeTools[position];
    return id != null ? _registry[id] : null;
  }

  bool isToolActive(String id) {
    return _activeTools.values.contains(id);
  }

  void toggleTool(String id) {
    final tool = _registry[id];
    if (tool == null) return;

    if (_activeTools[tool.position] == id) {
      _activeTools[tool.position] = null;
    } else {
      _activeTools[tool.position] = id;
    }
    if (!_disposed) notifyListeners();
    _saveState();
  }

  void setTool(WorkbenchPosition position, String? id) {
    _activeTools[position] = id;
    notifyListeners();
    _saveState();
  }

  void updateProportion(String side, double value) {
    _proportions[side] = value;
    notifyListeners();
    // In a real app, you'd save this too.
  }

  // Logic: Is the "Left Area" visible at all?
  bool get isLeftAreaVisible =>
      _activeTools[WorkbenchPosition.leftTopUpper] != null ||
      _activeTools[WorkbenchPosition.leftTopLower] != null ||
      _activeTools[WorkbenchPosition.leftBottomUpper] != null;

  // Logic: Is the "Left Secondary Area" (next to it) visible?
  bool get isLeftSecondaryVisible => false; // Simplifying for overlays

  // Logic: Is the "Right Area" visible?
  bool get isRightAreaVisible =>
      _activeTools[WorkbenchPosition.rightTopUpper] != null ||
      _activeTools[WorkbenchPosition.rightTopLower] != null ||
      _activeTools[WorkbenchPosition.rightBottomUpper] != null ||
      _activeTools[WorkbenchPosition.rightBottomLower] != null;

  // Logic: Is the "Bottom Area" visible?
  bool get isBottomAreaVisible =>
      _activeTools[WorkbenchPosition.leftBottomLower] != null ||
      _activeTools[WorkbenchPosition.rightBottomLower] != null;

  // Logic: Should LT Upper be split horizontally?
  bool get isLeftTopSplit =>
      _activeTools[WorkbenchPosition.leftTopUpper] != null &&
      _activeTools[WorkbenchPosition.leftBottomUpper] !=
          null; // actually logic needs check

  Future<void> loadState() async {
    final prefs = await SharedPreferences.getInstance();
    for (var pos in WorkbenchPosition.values) {
      _activeTools[pos] = prefs.getString('wb_active_${pos.name}');
    }
    if (!_disposed) notifyListeners();
  }

  Future<void> _saveState() async {
    final prefs = await SharedPreferences.getInstance();
    for (var entry in _activeTools.entries) {
      if (entry.value == null) {
        prefs.remove('wb_active_${entry.key.name}');
      } else {
        prefs.setString('wb_active_${entry.key.name}', entry.value!);
      }
    }
  }
}
