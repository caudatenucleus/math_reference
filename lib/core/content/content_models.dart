import 'package:flutter/material.dart';
import '../labels/label.dart';

/// A Subject is the top-level content category (e.g., Analysis, Algebra, Topology)
class Subject {
  final String id;
  final String name;
  final String description;
  final List<Label> labels;
  final List<Section> sections;
  final IconData? icon;
  final String? iconAsset;
  final Widget Function(BuildContext)? animatedIconBuilder;
  final Color accentColor;
  final int order;

  const Subject({
    required this.id,
    required this.name,
    required this.description,
    required this.sections,
    this.labels = const [],
    this.icon,
    this.iconAsset,
    this.animatedIconBuilder,
    this.accentColor = const Color(0xFF4FC3F7),
    this.order = 0,
  });

  /// Get the subject's label
  Label get subjectLabel => Label(
    id: 'subject_$id',
    name: name,
    category: LabelCategory.subject,
    color: accentColor,
    icon: icon,
  );

  /// Get all labels including the subject label itself
  List<Label> get allLabels => [subjectLabel, ...labels];

  /// Total number of content blocks across all sections
  int get totalBlocks => sections.fold(0, (sum, s) => sum + s.blocks.length);

  /// Total number of visualizations across all sections
  int get totalVisualizations => sections.fold(
    0,
    (sum, s) =>
        sum + s.blocks.where((b) => b.type == BlockType.visualization).length,
  );

  Subject copyWith({
    String? id,
    String? name,
    String? description,
    List<Label>? labels,
    List<Section>? sections,
    IconData? icon,
    String? iconAsset,
    Widget Function(BuildContext)? animatedIconBuilder,
    Color? accentColor,
    int? order,
  }) {
    return Subject(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      labels: labels ?? this.labels,
      sections: sections ?? this.sections,
      icon: icon ?? this.icon,
      iconAsset: iconAsset ?? this.iconAsset,
      animatedIconBuilder: animatedIconBuilder ?? this.animatedIconBuilder,
      accentColor: accentColor ?? this.accentColor,
      order: order ?? this.order,
    );
  }
}

/// A Section is a topic within a Subject (e.g., Convergence within Analysis)
class Section {
  final String id;
  final String subjectId;
  final String title;
  final String? subtitle;
  final List<Label> labels;
  final List<ContentBlock> blocks;
  final int order;

  const Section({
    required this.id,
    required this.subjectId,
    required this.title,
    this.subtitle,
    this.labels = const [],
    this.blocks = const [],
    this.order = 0,
  });

  /// Get the section's label
  Label get sectionLabel => Label(
    id: 'section_$id',
    name: title,
    category: LabelCategory.section,
    color: LabelCategory.section.defaultColor,
  );

  /// Get all labels including the section label
  List<Label> get allLabels => [sectionLabel, ...labels];

  /// Get blocks of a specific type
  List<ContentBlock> blocksOfType(BlockType type) =>
      blocks.where((b) => b.type == type).toList();

  /// Get all visualizations in this section
  List<ContentBlock> get visualizations =>
      blocksOfType(BlockType.visualization);

  /// Get all definitions in this section
  List<ContentBlock> get definitions => blocksOfType(BlockType.definition);

  /// Get all theorems in this section
  List<ContentBlock> get theorems => blocksOfType(BlockType.theorem);

  Section copyWith({
    String? id,
    String? subjectId,
    String? title,
    String? subtitle,
    List<Label>? labels,
    List<ContentBlock>? blocks,
    int? order,
  }) {
    return Section(
      id: id ?? this.id,
      subjectId: subjectId ?? this.subjectId,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      labels: labels ?? this.labels,
      blocks: blocks ?? this.blocks,
      order: order ?? this.order,
    );
  }
}

/// Types of content blocks within a section
enum BlockType {
  introduction,
  explanation,
  visualization,
  definition,
  axiom,
  theorem,
  proposition,
  corollary,
  lemma,
  proof,
  insight,
  intuition,
  example,
  formula,
  note,
}

/// Extension for BlockType display properties
extension BlockTypeExtension on BlockType {
  String get displayName {
    switch (this) {
      case BlockType.introduction:
        return 'Introduction';
      case BlockType.explanation:
        return 'Explanation';
      case BlockType.visualization:
        return 'Visualization';
      case BlockType.definition:
        return 'Definition';
      case BlockType.axiom:
        return 'Axiom';
      case BlockType.theorem:
        return 'Theorem';
      case BlockType.proposition:
        return 'Proposition';
      case BlockType.corollary:
        return 'Corollary';
      case BlockType.lemma:
        return 'Lemma';
      case BlockType.proof:
        return 'Proof';
      case BlockType.insight:
        return 'Insight';
      case BlockType.intuition:
        return 'Intuition';
      case BlockType.example:
        return 'Example';
      case BlockType.formula:
        return 'Formula';
      case BlockType.note:
        return 'Note';
    }
  }

  IconData get icon {
    switch (this) {
      case BlockType.introduction:
        return Icons.auto_stories;
      case BlockType.explanation:
        return Icons.lightbulb_outline;
      case BlockType.visualization:
        return Icons.insights;
      case BlockType.definition:
        return Icons.book;
      case BlockType.axiom:
        return Icons.foundation;
      case BlockType.theorem:
        return Icons.stars;
      case BlockType.proposition:
        return Icons.check_circle_outline;
      case BlockType.corollary:
        return Icons.arrow_forward;
      case BlockType.lemma:
        return Icons.build;
      case BlockType.proof:
        return Icons.verified;
      case BlockType.insight:
        return Icons.psychology;
      case BlockType.intuition:
        return Icons.emoji_objects;
      case BlockType.example:
        return Icons.edit;
      case BlockType.formula:
        return Icons.functions;
      case BlockType.note:
        return Icons.note;
    }
  }

  Color get color {
    switch (this) {
      case BlockType.introduction:
        return const Color(0xFF4FC3F7);
      case BlockType.explanation:
        return const Color(0xFF4FC3F7);
      case BlockType.visualization:
        return const Color(0xFFEF5350);
      case BlockType.definition:
        return const Color(0xFF29B6F6);
      case BlockType.axiom:
        return const Color(0xFF26C6DA);
      case BlockType.theorem:
        return const Color(0xFFAB47BC);
      case BlockType.proposition:
        return const Color(0xFF7E57C2);
      case BlockType.corollary:
        return const Color(0xFF5C6BC0);
      case BlockType.lemma:
        return const Color(0xFF42A5F5);
      case BlockType.proof:
        return const Color(0xFF66BB6A);
      case BlockType.insight:
        return const Color(0xFFFFCA28);
      case BlockType.intuition:
        return const Color(0xFFFF7043);
      case BlockType.example:
        return const Color(0xFF8BC34A);
      case BlockType.formula:
        return const Color(0xFFFFA726);
      case BlockType.note:
        return const Color(0xFF78909C);
    }
  }

  /// Get the corresponding label ID
  String get labelId => 'type_$name';
}

/// Information about a researcher associated with content
class ResearcherInfo {
  final String name;
  final String? birthYear;
  final String? deathYear;
  final String? nationality;
  final String? timePeriod;
  final List<String> awards;
  final String? imageAsset;
  final String? contribution;

  const ResearcherInfo({
    required this.name,
    this.birthYear,
    this.deathYear,
    this.nationality,
    this.timePeriod,
    this.awards = const [],
    this.imageAsset,
    this.contribution,
  });

  /// Create a label for this researcher
  Label toLabel() => Label(
    id: 'researcher_${name.toLowerCase().replaceAll(' ', '_')}',
    name: name,
    category: LabelCategory.researcher,
    color: LabelCategory.researcher.defaultColor,
    icon: Icons.person,
    description: contribution,
  );

  String get lifeSpan {
    if (birthYear == null) return '';
    if (deathYear == null) return '($birthYear–)';
    return '($birthYear–$deathYear)';
  }
}

/// A content block within a section
class ContentBlock {
  final String id;
  final BlockType type;
  final String? title;
  final String content;
  final List<Label> labels;
  final List<String> usesConceptIds; // Cross-references to other concepts
  final String? visualizerId;
  final ResearcherInfo? researcher;
  final String? formulaLatex;
  final Map<String, dynamic>? metadata;

  const ContentBlock({
    required this.id,
    required this.type,
    required this.content,
    this.title,
    this.labels = const [],
    this.usesConceptIds = const [],
    this.visualizerId,
    this.researcher,
    this.formulaLatex,
    this.metadata,
  });

  /// Get all labels including the block type label
  List<Label> get allLabels => [
    Label(
      id: type.labelId,
      name: type.displayName,
      category: LabelCategory.objectType,
      color: type.color,
      icon: type.icon,
    ),
    if (title != null)
      Label(
        id: 'name_$id',
        name: title!,
        category: LabelCategory.properNoun,
        color: LabelCategory.properNoun.defaultColor,
      ),
    if (researcher != null) researcher!.toLabel(),
    ...labels,
  ];

  /// Check if this is a visualization block
  bool get isVisualization => type == BlockType.visualization;

  /// Check if this is a definition
  bool get isDefinition => type == BlockType.definition;

  /// Check if this is a theorem-like block
  bool get isTheoremLike => [
    BlockType.theorem,
    BlockType.proposition,
    BlockType.corollary,
    BlockType.lemma,
  ].contains(type);

  ContentBlock copyWith({
    String? id,
    BlockType? type,
    String? title,
    String? content,
    List<Label>? labels,
    List<String>? usesConceptIds,
    String? visualizerId,
    ResearcherInfo? researcher,
    String? formulaLatex,
    Map<String, dynamic>? metadata,
  }) {
    return ContentBlock(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      content: content ?? this.content,
      labels: labels ?? this.labels,
      usesConceptIds: usesConceptIds ?? this.usesConceptIds,
      visualizerId: visualizerId ?? this.visualizerId,
      researcher: researcher ?? this.researcher,
      formulaLatex: formulaLatex ?? this.formulaLatex,
      metadata: metadata ?? this.metadata,
    );
  }
}
