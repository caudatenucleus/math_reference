import 'package:flutter/material.dart';

/// Represents a label that can be attached to any content object.
/// Labels enable cross-referencing, filtering, and navigation.
class Label {
  final String id;
  final String name;
  final LabelCategory category;
  final Color color;
  final IconData? icon;
  final String? iconAsset;
  final bool isUserCreated;
  final DateTime? createdAt;
  final String? description;

  const Label({
    required this.id,
    required this.name,
    required this.category,
    required this.color,
    this.icon,
    this.iconAsset,
    this.isUserCreated = false,
    this.createdAt,
    this.description,
  });

  /// Creates a copy with modified fields
  Label copyWith({
    String? id,
    String? name,
    LabelCategory? category,
    Color? color,
    IconData? icon,
    String? iconAsset,
    bool? isUserCreated,
    DateTime? createdAt,
    String? description,
  }) {
    return Label(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      iconAsset: iconAsset ?? this.iconAsset,
      isUserCreated: isUserCreated ?? this.isUserCreated,
      createdAt: createdAt ?? this.createdAt,
      description: description ?? this.description,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Label && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

/// Categories of labels for color-coding and filtering
enum LabelCategory {
  /// Type of content: Definition, Theorem, Axiom, Lemma, etc.
  objectType,

  /// Proper noun name: "Fundamental Theorem of Calculus"
  properNoun,

  /// Subject area: Analysis, Algebra, Topology
  subject,

  /// Section within a subject: Convergence, Continuity
  section,

  /// Historical researcher: Euler, Gauss, Riemann
  researcher,

  /// Award association: Nobel Prize, Fields Medal
  award,

  /// Time period: Ancient Greece, 18th Century
  timePeriod,

  /// Mathematical problem: Hilbert Problems, Millennium Problems
  problem,

  /// Cross-reference: Concepts this content uses
  dependency,

  /// User-created custom label
  userCreated,

  /// Saved/bookmarked by user
  saved,

  /// Folder for organizing labels
  folder,
}

/// Extension to get display properties for label categories
extension LabelCategoryExtension on LabelCategory {
  String get displayName {
    switch (this) {
      case LabelCategory.objectType:
        return 'Type';
      case LabelCategory.properNoun:
        return 'Name';
      case LabelCategory.subject:
        return 'Subject';
      case LabelCategory.section:
        return 'Section';
      case LabelCategory.researcher:
        return 'Researcher';
      case LabelCategory.award:
        return 'Award';
      case LabelCategory.timePeriod:
        return 'Period';
      case LabelCategory.problem:
        return 'Problem';
      case LabelCategory.dependency:
        return 'Uses';
      case LabelCategory.userCreated:
        return 'Custom';
      case LabelCategory.saved:
        return 'Saved';
      case LabelCategory.folder:
        return 'Folder';
    }
  }

  Color get defaultColor {
    switch (this) {
      case LabelCategory.objectType:
        return const Color(0xFF4FC3F7); // Light Blue
      case LabelCategory.properNoun:
        return const Color(0xFFFFB74D); // Orange
      case LabelCategory.subject:
        return const Color(0xFF81C784); // Green
      case LabelCategory.section:
        return const Color(0xFF64B5F6); // Blue
      case LabelCategory.researcher:
        return const Color(0xFFBA68C8); // Purple
      case LabelCategory.award:
        return const Color(0xFFFFD54F); // Gold
      case LabelCategory.timePeriod:
        return const Color(0xFF90A4AE); // Blue Grey
      case LabelCategory.problem:
        return const Color(0xFFE57373); // Red
      case LabelCategory.dependency:
        return const Color(0xFF4DB6AC); // Teal
      case LabelCategory.userCreated:
        return const Color(0xFFF06292); // Pink
      case LabelCategory.saved:
        return const Color(0xFFAED581); // Light Green
      case LabelCategory.folder:
        return const Color(0xFFFFCC80); // Amber
    }
  }

  IconData get defaultIcon {
    switch (this) {
      case LabelCategory.objectType:
        return Icons.category;
      case LabelCategory.properNoun:
        return Icons.label;
      case LabelCategory.subject:
        return Icons.school;
      case LabelCategory.section:
        return Icons.bookmark;
      case LabelCategory.researcher:
        return Icons.person;
      case LabelCategory.award:
        return Icons.emoji_events;
      case LabelCategory.timePeriod:
        return Icons.history;
      case LabelCategory.problem:
        return Icons.help_outline;
      case LabelCategory.dependency:
        return Icons.link;
      case LabelCategory.userCreated:
        return Icons.create;
      case LabelCategory.saved:
        return Icons.star;
      case LabelCategory.folder:
        return Icons.folder;
    }
  }
}
