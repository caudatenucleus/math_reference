import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Settings provider for graph size and other visual preferences
class VisualizationSettings extends ChangeNotifier {
  static const String _graphSizeKey = 'graph_size';

  double _graphSize =
      1.0; // 0.5 = small, 1.0 = medium, 1.5 = large, 2.0 = fullscreen
  bool _initialized = false;

  double get graphSize => _graphSize;
  bool get initialized => _initialized;

  // Graph height based on size setting
  double get graphHeight {
    switch (_graphSize.round()) {
      case 0:
        return 150; // Compact
      case 1:
        return 220; // Medium (default)
      case 2:
        return 300; // Large
      case 3:
        return 400; // Extra large
      default:
        return 220;
    }
  }

  String get graphSizeLabel {
    switch (_graphSize.round()) {
      case 0:
        return 'Compact';
      case 1:
        return 'Medium';
      case 2:
        return 'Large';
      case 3:
        return 'Fullscreen';
      default:
        return 'Medium';
    }
  }

  Future<void> init() async {
    if (_initialized) return;
    final prefs = await SharedPreferences.getInstance();
    _graphSize = prefs.getDouble(_graphSizeKey) ?? 1.0;
    _initialized = true;
    notifyListeners();
  }

  Future<void> setGraphSize(double size) async {
    _graphSize = size;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_graphSizeKey, size);
    notifyListeners();
  }
}
