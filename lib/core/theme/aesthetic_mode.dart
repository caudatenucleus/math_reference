// Aesthetic Mode Provider
// Manages the three visual aesthetics: Bioluminescent, Crystalline, Parchment

import 'package:flutter/material.dart';

/// The three aesthetic modes for the visual engine
enum AestheticMode {
  bioluminescent, // Flowing organic fields
  crystalline, // Sharp geometric lattices
  parchment, // Ink-on-paper historical
}

/// Extension for aesthetic-specific properties
extension AestheticModeExtension on AestheticMode {
  String get displayName {
    switch (this) {
      case AestheticMode.bioluminescent:
        return 'Bioluminescent';
      case AestheticMode.crystalline:
        return 'Crystalline';
      case AestheticMode.parchment:
        return 'Parchment';
    }
  }

  String get description {
    switch (this) {
      case AestheticMode.bioluminescent:
        return 'Flowing organic fields of light';
      case AestheticMode.crystalline:
        return 'Sharp geometric lattices';
      case AestheticMode.parchment:
        return 'Ink on ancient scrolls';
    }
  }

  String get shaderName {
    switch (this) {
      case AestheticMode.bioluminescent:
        return 'bioluminescent';
      case AestheticMode.crystalline:
        return 'crystalline';
      case AestheticMode.parchment:
        return 'parchment';
    }
  }

  IconData get icon {
    switch (this) {
      case AestheticMode.bioluminescent:
        return Icons.water_drop;
      case AestheticMode.crystalline:
        return Icons.diamond;
      case AestheticMode.parchment:
        return Icons.auto_stories;
    }
  }

  Color get accentColor {
    switch (this) {
      case AestheticMode.bioluminescent:
        return const Color(0xFF00E5FF); // Cyan
      case AestheticMode.crystalline:
        return const Color(0xFFAA00FF); // Purple
      case AestheticMode.parchment:
        return const Color(0xFFFFB74D); // Orange/Sepia
    }
  }

  /// Best suited content type
  String get bestFor {
    switch (this) {
      case AestheticMode.bioluminescent:
        return 'Fluid dynamics, vector fields, continuous systems';
      case AestheticMode.crystalline:
        return 'Group theory, topology, discrete logic';
      case AestheticMode.parchment:
        return 'Historical proofs, narrative, derivations';
    }
  }
}

/// Provider for managing aesthetic mode across the app
class AestheticProvider extends ChangeNotifier {
  AestheticMode _mode = AestheticMode.bioluminescent;

  AestheticMode get mode => _mode;

  void setMode(AestheticMode mode) {
    if (_mode != mode) {
      _mode = mode;
      notifyListeners();
    }
  }

  void cycle() {
    final values = AestheticMode.values;
    final nextIndex = (values.indexOf(_mode) + 1) % values.length;
    setMode(values[nextIndex]);
  }
}
