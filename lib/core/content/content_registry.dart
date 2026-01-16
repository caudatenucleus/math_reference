import '../labels/label.dart';
import 'content_models.dart';

/// Central registry for all content in the application.
/// Provides search, filter, and navigation capabilities.
class ContentRegistry {
  static final ContentRegistry _instance = ContentRegistry._internal();
  factory ContentRegistry() => _instance;
  ContentRegistry._internal();

  final Map<String, Subject> _subjects = {};
  final Map<String, Section> _sections = {};
  final Map<String, ContentBlock> _blocks = {};

  /// All registered subjects
  List<Subject> get subjects =>
      _subjects.values.toList()..sort((a, b) => a.order.compareTo(b.order));

  /// All sections across all subjects
  List<Section> get allSections => _sections.values.toList();

  /// All content blocks across all subjects
  List<ContentBlock> get allBlocks => _blocks.values.toList();

  /// Register a subject with all its sections and blocks
  void registerSubject(Subject subject) {
    _subjects[subject.id] = subject;
    for (final section in subject.sections) {
      _sections[section.id] = section;
      for (final block in section.blocks) {
        _blocks[block.id] = block;
      }
    }
  }

  /// Register multiple subjects
  void registerAll(List<Subject> subjects) {
    for (final subject in subjects) {
      registerSubject(subject);
    }
  }

  /// Get subject by ID
  Subject? getSubject(String id) => _subjects[id];

  /// Get section by ID
  Section? getSection(String id) => _sections[id];

  /// Get content block by ID
  ContentBlock? getBlock(String id) => _blocks[id];

  /// Get all sections for a subject
  List<Section> sectionsForSubject(String subjectId) =>
      _sections.values.where((s) => s.subjectId == subjectId).toList()
        ..sort((a, b) => a.order.compareTo(b.order));

  /// Search all content by query
  ContentSearchResult search(String query) {
    if (query.isEmpty) {
      return ContentSearchResult(
        subjects: subjects,
        sections: allSections,
        blocks: allBlocks,
      );
    }

    final lowerQuery = query.toLowerCase();

    final matchingSubjects = _subjects.values
        .where(
          (s) =>
              s.name.toLowerCase().contains(lowerQuery) ||
              s.description.toLowerCase().contains(lowerQuery),
        )
        .toList();

    final matchingSections = _sections.values
        .where(
          (s) =>
              s.title.toLowerCase().contains(lowerQuery) ||
              (s.subtitle?.toLowerCase().contains(lowerQuery) ?? false),
        )
        .toList();

    final matchingBlocks = _blocks.values
        .where(
          (b) =>
              (b.title?.toLowerCase().contains(lowerQuery) ?? false) ||
              b.content.toLowerCase().contains(lowerQuery),
        )
        .toList();

    return ContentSearchResult(
      subjects: matchingSubjects,
      sections: matchingSections,
      blocks: matchingBlocks,
    );
  }

  /// Filter content by labels
  LabelFilterResult filterByLabels(LabelFilter filter) {
    final matchingBlocks = <ContentBlock>{};
    final matchingSections = <Section>{};
    final matchingSubjects = <Subject>{};

    for (final subject in subjects) {
      // Check if subject itself matches (Top-down inheritance)
      final subjectMatches = filter.matches(subject.allLabels);
      bool subjectHasMatchingChildren = false;

      for (final section in subject.sections) {
        // Section matches if it specifically matches OR if parent subject matched
        // Note: we re-check matches to respect exclusions, but logically if parent is included, child is too unless excluded?
        // Simple OR for inclusion is sufficient for 'tag' semantics.
        final sectionDirectMatch = filter.matches(section.allLabels);
        final sectionMatches = subjectMatches || sectionDirectMatch;
        bool sectionHasMatchingChildren = false;

        for (final block in section.blocks) {
          final blockDirectMatch = filter.matches(block.allLabels);
          final blockMatches = sectionMatches || blockDirectMatch;

          if (blockMatches) {
            matchingBlocks.add(block);
            sectionHasMatchingChildren = true;
          }
        }

        // Add section if it matches or contains matching blocks (Bottom-up context)
        if (sectionMatches || sectionHasMatchingChildren) {
          matchingSections.add(section);
          subjectHasMatchingChildren = true;
        }
      }

      // Add subject if it matches or contains matching content (Bottom-up context)
      if (subjectMatches || subjectHasMatchingChildren) {
        matchingSubjects.add(subject);
      }
    }

    return LabelFilterResult(
      subjects: matchingSubjects.toList(),
      sections: matchingSections.toList(),
      blocks: matchingBlocks.toList(),
    );
  }

  /// Get all blocks of a specific type
  List<ContentBlock> blocksOfType(BlockType type) =>
      _blocks.values.where((b) => b.type == type).toList();

  /// Get all visualizations
  List<ContentBlock> get visualizations =>
      blocksOfType(BlockType.visualization);

  /// Get all definitions
  List<ContentBlock> get definitions => blocksOfType(BlockType.definition);

  /// Get all theorems
  List<ContentBlock> get theorems => blocksOfType(BlockType.theorem);

  /// Get all formulas
  List<ContentBlock> get formulas => blocksOfType(BlockType.formula);

  /// Get all examples
  List<ContentBlock> get examples => blocksOfType(BlockType.example);

  /// Get the parent section for a block
  Section? parentSectionForBlock(String blockId) {
    for (final section in _sections.values) {
      if (section.blocks.any((b) => b.id == blockId)) {
        return section;
      }
    }
    return null;
  }

  /// Get the parent subject for a section
  Subject? parentSubjectForSection(String sectionId) {
    for (final subject in _subjects.values) {
      if (subject.sections.any((s) => s.id == sectionId)) {
        return subject;
      }
    }
    return null;
  }

  /// Get breadcrumb path for a block
  List<BreadcrumbItem> breadcrumbForBlock(String blockId) {
    final block = getBlock(blockId);
    if (block == null) return [];

    final section = parentSectionForBlock(blockId);
    if (section == null) return [];

    final subject = parentSubjectForSection(section.id);
    if (subject == null) return [];

    return [
      BreadcrumbItem(id: subject.id, name: subject.name, type: 'subject'),
      BreadcrumbItem(id: section.id, name: section.title, type: 'section'),
      BreadcrumbItem(
        id: block.id,
        name: block.title ?? block.type.displayName,
        type: 'block',
      ),
    ];
  }

  /// Get deep hierarchical labels for a block (Block + Section + Subject)
  List<Label> getDeepLabelsForBlock(String blockId) {
    final block = getBlock(blockId);
    if (block == null) return [];

    // Start with block's own labels (Type, Name, Extras)
    final labels = <Label>[...block.allLabels];

    // Add Section Label
    final section = parentSectionForBlock(blockId);
    if (section != null) {
      labels.add(section.sectionLabel);

      // Add Subject Label
      final subject = parentSubjectForSection(section.id);
      if (subject != null) {
        labels.add(subject.subjectLabel);
      }
    }

    return labels;
  }

  /// Get deep hierarchical labels for a section (Section + Subject)
  List<Label> getDeepLabelsForSection(String sectionId) {
    Section? section;
    // Find section in _sections values if map not keyed by ID directly or just traverse
    // Assuming _sections is Map<String, Section>
    if (_sections.containsKey(sectionId)) {
      section = _sections[sectionId];
    } else {
      // Fallback search
      try {
        section = _sections.values.firstWhere((s) => s.id == sectionId);
      } catch (_) {}
    }

    if (section == null) return [];

    final labels = <Label>[...section.allLabels];

    final subject = parentSubjectForSection(sectionId);
    if (subject != null) {
      labels.add(subject.subjectLabel);
    }

    return labels;
  }

  /// Clear all content
  void clear() {
    _subjects.clear();
    _sections.clear();
    _blocks.clear();
  }
}

/// Result of a content search
class ContentSearchResult {
  final List<Subject> subjects;
  final List<Section> sections;
  final List<ContentBlock> blocks;

  const ContentSearchResult({
    this.subjects = const [],
    this.sections = const [],
    this.blocks = const [],
  });

  bool get isEmpty => subjects.isEmpty && sections.isEmpty && blocks.isEmpty;

  int get totalCount => subjects.length + sections.length + blocks.length;
}

/// Filter for label-based content filtering
class LabelFilter {
  final Set<String> includedLabelIds;
  final Set<String> excludedLabelIds;
  final bool matchAll; // true = AND, false = OR

  const LabelFilter({
    this.includedLabelIds = const {},
    this.excludedLabelIds = const {},
    this.matchAll = false,
  });

  /// Check if a set of labels matches this filter
  bool matches(List<Label> labels) {
    final labelIds = labels.map((l) => l.id).toSet();

    // Check exclusions first
    if (excludedLabelIds.any((id) => labelIds.contains(id))) {
      return false;
    }

    // If no inclusions, match all non-excluded
    if (includedLabelIds.isEmpty) {
      return true;
    }

    // Check inclusions
    if (matchAll) {
      // AND: must have all included labels
      return includedLabelIds.every((id) => labelIds.contains(id));
    } else {
      // OR: must have at least one included label
      return includedLabelIds.any((id) => labelIds.contains(id));
    }
  }

  LabelFilter copyWith({
    Set<String>? includedLabelIds,
    Set<String>? excludedLabelIds,
    bool? matchAll,
  }) {
    return LabelFilter(
      includedLabelIds: includedLabelIds ?? this.includedLabelIds,
      excludedLabelIds: excludedLabelIds ?? this.excludedLabelIds,
      matchAll: matchAll ?? this.matchAll,
    );
  }

  /// Add an included label
  LabelFilter include(String labelId) =>
      copyWith(includedLabelIds: {...includedLabelIds, labelId});

  /// Remove an included label
  LabelFilter removeInclude(String labelId) => copyWith(
    includedLabelIds: includedLabelIds.where((id) => id != labelId).toSet(),
  );

  /// Add an excluded label
  LabelFilter exclude(String labelId) =>
      copyWith(excludedLabelIds: {...excludedLabelIds, labelId});

  /// Clear all filters
  LabelFilter clear() => const LabelFilter();
}

/// Result of label filtering
class LabelFilterResult {
  final List<Subject> subjects;
  final List<Section> sections;
  final List<ContentBlock> blocks;

  const LabelFilterResult({
    this.subjects = const [],
    this.sections = const [],
    this.blocks = const [],
  });

  bool get isEmpty => subjects.isEmpty && sections.isEmpty && blocks.isEmpty;

  int get totalCount => subjects.length + sections.length + blocks.length;
}

/// A breadcrumb navigation item
class BreadcrumbItem {
  final String id;
  final String name;
  final String type; // 'subject', 'section', 'block'

  const BreadcrumbItem({
    required this.id,
    required this.name,
    required this.type,
  });
}
