import 'package:flutter/material.dart';
import 'label.dart';

/// Central registry for all labels in the application.
/// Provides search, filter, and management capabilities.
class LabelRegistry {
  static final LabelRegistry _instance = LabelRegistry._internal();
  factory LabelRegistry() => _instance;
  LabelRegistry._internal();

  final Map<String, Label> _labels = {};
  final List<Label> _userLabels = [];

  /// All registered labels
  List<Label> get allLabels => _labels.values.toList();

  /// User-created labels only
  List<Label> get userLabels => _userLabels.toList();

  /// System labels (non-user-created)
  List<Label> get systemLabels =>
      _labels.values.where((l) => !l.isUserCreated).toList();

  /// Register a label
  void register(Label label) {
    _labels[label.id] = label;
    if (label.isUserCreated) {
      _userLabels.add(label);
    }
  }

  /// Register multiple labels
  void registerAll(List<Label> labels) {
    for (final label in labels) {
      register(label);
    }
  }

  /// Get label by ID
  Label? get(String id) => _labels[id];

  /// Check if label exists
  bool exists(String id) => _labels.containsKey(id);

  /// Remove a label (only user-created)
  bool remove(String id) {
    final label = _labels[id];
    if (label != null && label.isUserCreated) {
      _labels.remove(id);
      _userLabels.removeWhere((l) => l.id == id);
      return true;
    }
    return false;
  }

  /// Search labels by name (case-insensitive)
  List<Label> search(String query) {
    if (query.isEmpty) return allLabels;
    final lowerQuery = query.toLowerCase();
    return _labels.values
        .where((l) => l.name.toLowerCase().contains(lowerQuery))
        .toList();
  }

  /// Filter labels by category
  List<Label> filterByCategory(LabelCategory category) {
    return _labels.values.where((l) => l.category == category).toList();
  }

  /// Filter labels by multiple categories
  List<Label> filterByCategories(Set<LabelCategory> categories) {
    return _labels.values
        .where((l) => categories.contains(l.category))
        .toList();
  }

  /// Get all subjects
  List<Label> get subjects => filterByCategory(LabelCategory.subject);

  /// Get all sections
  List<Label> get sections => filterByCategory(LabelCategory.section);

  /// Get all object type labels (Definition, Theorem, etc.)
  List<Label> get objectTypes => filterByCategory(LabelCategory.objectType);

  /// Get all researcher labels
  List<Label> get researchers => filterByCategory(LabelCategory.researcher);

  /// Clear all labels (use with caution)
  void clear() {
    _labels.clear();
    _userLabels.clear();
  }

  /// Initialize with default system labels
  void initializeDefaults() {
    // Object Type Labels
    registerAll([
      const Label(
        id: 'type_introduction',
        name: 'Introduction',
        category: LabelCategory.objectType,
        color: Color(0xFF4FC3F7),
        icon: Icons.auto_stories,
      ),
      const Label(
        id: 'type_explanation',
        name: 'Explanation',
        category: LabelCategory.objectType,
        color: Color(0xFF4FC3F7),
        icon: Icons.lightbulb_outline,
      ),
      const Label(
        id: 'type_definition',
        name: 'Definition',
        category: LabelCategory.objectType,
        color: Color(0xFF29B6F6),
        icon: Icons.book,
      ),
      const Label(
        id: 'type_axiom',
        name: 'Axiom',
        category: LabelCategory.objectType,
        color: Color(0xFF26C6DA),
        icon: Icons.foundation,
      ),
      const Label(
        id: 'type_theorem',
        name: 'Theorem',
        category: LabelCategory.objectType,
        color: Color(0xFFAB47BC),
        icon: Icons.stars,
      ),
      const Label(
        id: 'type_proposition',
        name: 'Proposition',
        category: LabelCategory.objectType,
        color: Color(0xFF7E57C2),
        icon: Icons.check_circle_outline,
      ),
      const Label(
        id: 'type_corollary',
        name: 'Corollary',
        category: LabelCategory.objectType,
        color: Color(0xFF5C6BC0),
        icon: Icons.arrow_forward,
      ),
      const Label(
        id: 'type_lemma',
        name: 'Lemma',
        category: LabelCategory.objectType,
        color: Color(0xFF42A5F5),
        icon: Icons.build,
      ),
      const Label(
        id: 'type_proof',
        name: 'Proof',
        category: LabelCategory.objectType,
        color: Color(0xFF66BB6A),
        icon: Icons.verified,
      ),
      const Label(
        id: 'type_example',
        name: 'Example',
        category: LabelCategory.objectType,
        color: Color(0xFF8BC34A),
        icon: Icons.edit,
      ),
      const Label(
        id: 'type_formula',
        name: 'Formula',
        category: LabelCategory.objectType,
        color: Color(0xFFFFA726),
        icon: Icons.functions,
      ),
      const Label(
        id: 'type_visualization',
        name: 'Visualization',
        category: LabelCategory.objectType,
        color: Color(0xFFEF5350),
        icon: Icons.insights,
      ),
      const Label(
        id: 'type_insight',
        name: 'Insight',
        category: LabelCategory.objectType,
        color: Color(0xFFFFCA28),
        icon: Icons.psychology,
      ),
      const Label(
        id: 'type_intuition',
        name: 'Intuition',
        category: LabelCategory.objectType,
        color: Color(0xFFFF7043),
        icon: Icons.emoji_objects,
      ),
      const Label(
        id: 'type_note',
        name: 'Note',
        category: LabelCategory.objectType,
        color: Color(0xFF78909C),
        icon: Icons.note,
      ),
    ]);

    // Award Labels
    registerAll([
      const Label(
        id: 'award_fields_medal',
        name: 'Fields Medal',
        category: LabelCategory.award,
        color: Color(0xFFFFD700),
        icon: Icons.emoji_events,
        description: 'Highest honor in mathematics',
      ),
      const Label(
        id: 'award_abel_prize',
        name: 'Abel Prize',
        category: LabelCategory.award,
        color: Color(0xFFC0C0C0),
        icon: Icons.emoji_events,
        description: 'Nobel equivalent for mathematics',
      ),
      const Label(
        id: 'award_nobel_physics',
        name: 'Nobel Prize (Physics)',
        category: LabelCategory.award,
        color: Color(0xFFFFD700),
        icon: Icons.emoji_events,
      ),
    ]);

    // Problem Labels
    registerAll([
      const Label(
        id: 'problem_hilbert',
        name: 'Hilbert Problem',
        category: LabelCategory.problem,
        color: Color(0xFFE57373),
        icon: Icons.help_outline,
        description: '23 problems posed by Hilbert in 1900',
      ),
      const Label(
        id: 'problem_millennium',
        name: 'Millennium Problem',
        category: LabelCategory.problem,
        color: Color(0xFFEF5350),
        icon: Icons.help,
        description: 'Clay Mathematics Institute prize problems',
      ),
    ]);
  }
}
