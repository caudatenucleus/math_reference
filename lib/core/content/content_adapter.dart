import 'package:flutter/material.dart';
import 'package:math_reference/core/labels/label.dart';
import 'content_models.dart' as models;
import 'package:math_reference/core/content/content_registry.dart';
import 'package:math_reference/core/labels/label_registry.dart';
import 'package:math_reference/screens/napkin/data/napkin_data.dart' as napkin;

/// Adapter that bridges existing NapkinData to the new content models.
/// Converts NapkinChapters → Subjects, NapkinSections → Sections, etc.
class ContentAdapter {
  static final ContentAdapter _instance = ContentAdapter._internal();
  factory ContentAdapter() => _instance;
  ContentAdapter._internal();

  bool _initialized = false;

  /// Reset initialization state (for testing)
  void reset() {
    _initialized = false;
  }

  /// Initialize the ContentRegistry with all content
  void initializeFromNapkinData() {
    if (_initialized) {
      return;
    }

    final registry = ContentRegistry();
    final labelRegistry = LabelRegistry();

    // Initialize default system labels
    labelRegistry.initializeDefaults();

    // Register Napkin chapters
    for (int i = 0; i < napkin.napkinChapters.length; i++) {
      final chapter = napkin.napkinChapters[i];
      final subject = _convertChapterToSubject(chapter, i);
      registry.registerSubject(subject);
    }

    // Register all other content categories
    _registerAdditionalContent(registry);

    // Populate LabelRegistry with all labels from content
    for (final subject in registry.subjects) {
      labelRegistry.registerAll(subject.labels);
      for (final section in subject.sections) {
        labelRegistry.registerAll(section.labels);
        for (final block in section.blocks) {
          labelRegistry.registerAll(block.labels);
        }
      }
    }

    _initialized = true;
  }

  /// Register Trigonometry, Integration, Calculus, etc.
  void _registerAdditionalContent(ContentRegistry registry) {
    int order = napkin.napkinChapters.length;

    // Trigonometry
    registry.registerSubject(
      models.Subject(
        id: 'trig',
        name: 'Trigonometry',
        description: 'Unit circle, trig functions, identities, and waves',
        sections: [
          _createSection('unit_circle', 'trig', 'Unit Circle', 0),
          _createSection('trig_functions', 'trig', 'Trig Functions', 1),
          _createSection('six_trig_functions', 'trig', 'Six Trig Functions', 2),
          _createSection('inverse_trig', 'trig', 'Inverse Trig', 3),
          _createSection('trig_identities', 'trig', 'Trig Identities', 4),
          _createSection('trig_waves', 'trig', 'Trig Waves', 5),
        ],
        icon: Icons.pie_chart,
        accentColor: const Color(0xFFE91E63),
        order: order++,
        labels: [
          Label(
            id: 'subject_trig',
            name: 'Trigonometry',
            category: LabelCategory.subject,
            color: const Color(0xFFE91E63),
          ),
        ],
      ),
    );

    // Integration
    registry.registerSubject(
      models.Subject(
        id: 'integration',
        name: 'Integration',
        description: 'Area, volume, techniques, and applications',
        sections: [
          _createSection('riemann_sum', 'integration', 'Riemann Sums', 0),
          _createSection('area_library', 'integration', 'Area Library', 1),
          _createSection('volumes_library', 'integration', 'Volume Library', 2),
          _createSection('substitution', 'integration', 'Substitution', 3),
          _createSection('by_parts', 'integration', 'Integration by Parts', 4),
          _createSection(
            'partial_fractions',
            'integration',
            'Partial Fractions',
            5,
          ),
          _createSection(
            'function_grapher',
            'integration',
            'Function Grapher',
            6,
          ),
          _createSection(
            'derivative_visualizer',
            'integration',
            'Derivative Visualizer',
            7,
          ),
        ],
        icon: Icons.area_chart,
        accentColor: const Color(0xFF2196F3),
        order: order++,
        labels: [
          Label(
            id: 'subject_integration',
            name: 'Integration',
            category: LabelCategory.subject,
            color: const Color(0xFF2196F3),
          ),
        ],
      ),
    );

    // Calculus
    registry.registerSubject(
      models.Subject(
        id: 'calculus',
        name: 'Calculus',
        description: 'Limits, series, diff equations, and volumes',
        sections: [
          _createSection(
            'limits_visualizer',
            'calculus',
            'Limits Visualizer',
            0,
          ),
          _createSection(
            'series_visualizer',
            'calculus',
            'Series Visualizer',
            1,
          ),
          _createSection(
            'diff_eq_visualizer',
            'calculus',
            'Diff Eq Visualizer',
            2,
          ),
          _createSection(
            'volumes_visualizer',
            'calculus',
            'Volumes Visualizer',
            3,
          ),
        ],
        icon: Icons.show_chart,
        accentColor: const Color(0xFF4CAF50),
        order: order++,
        labels: [
          Label(
            id: 'subject_calculus',
            name: 'Calculus',
            category: LabelCategory.subject,
            color: const Color(0xFF4CAF50),
          ),
        ],
      ),
    );

    // Exponential & Hyperbolic
    registry.registerSubject(
      models.Subject(
        id: 'exponential',
        name: 'Exponential Functions',
        description: 'Growth, decay, and oscillations',
        sections: [
          _createSection('growth_decay', 'exponential', 'Growth & Decay', 0),
          _createSection(
            'damped_oscillation',
            'exponential',
            'Damped Oscillation',
            1,
          ),
        ],
        icon: Icons.trending_up,
        accentColor: const Color(0xFFFF9800),
        order: order++,
        labels: [
          Label(
            id: 'subject_exp',
            name: 'Exponential',
            category: LabelCategory.subject,
            color: const Color(0xFFFF9800),
          ),
        ],
      ),
    );

    // Hyperbolic
    registry.registerSubject(
      models.Subject(
        id: 'hyperbolic',
        name: 'Hyperbolic Functions',
        description: 'Catenary curves and comparisons',
        sections: [
          _createSection('catenary', 'hyperbolic', 'Catenary', 0),
          _createSection(
            'hyperbolic_comparison',
            'hyperbolic',
            'Hyperbolic Comparison',
            1,
          ),
        ],
        icon: Icons.waves,
        accentColor: const Color(0xFF9C27B0),
        order: order++,
        labels: [
          Label(
            id: 'subject_hyp',
            name: 'Hyperbolic',
            category: LabelCategory.subject,
            color: const Color(0xFF9C27B0),
          ),
        ],
      ),
    );

    // Radicals
    registry.registerSubject(
      models.Subject(
        id: 'radicals',
        name: 'Radicals',
        description: 'Square roots and radical expressions',
        sections: [
          _createSection('circle_area', 'radicals', 'Circle Area', 0),
          _createSection('hyperbola', 'radicals', 'Hyperbola', 1),
          _createSection('sqrt_2au_u2', 'radicals', 'sqrt(2au-u²)', 2),
          _createSection('sqrt_sum_squares', 'radicals', 'sqrt(a²+b²)', 3),
        ],
        icon: Icons.square_foot,
        accentColor: const Color(0xFF795548),
        order: order++,
        labels: [
          Label(
            id: 'subject_rad',
            name: 'Radicals',
            category: LabelCategory.subject,
            color: const Color(0xFF795548),
          ),
        ],
      ),
    );

    // Visualizations
    registry.registerSubject(
      models.Subject(
        id: 'visualizations',
        name: 'Visualizations',
        description: 'Chaos theory and shader demos',
        sections: [
          _createSection(
            'lorenz_attractor',
            'visualizations',
            'Lorenz Attractor',
            0,
          ),
          _createSection('shader_demo', 'visualizations', 'Shader Demo', 1),
        ],
        icon: Icons.auto_awesome,
        accentColor: const Color(0xFFFF5722),
        order: order++,
        labels: [
          Label(
            id: 'subject_viz',
            name: 'Visualizations',
            category: LabelCategory.subject,
            color: const Color(0xFFFF5722),
          ),
        ],
      ),
    );

    // Simulations
    registry.registerSubject(
      models.Subject(
        id: 'simulations',
        name: 'Simulations',
        description: 'Physics simulations and interactive demos',
        sections: [
          _createSection(
            'simulations_hub',
            'simulations',
            'Simulations Hub',
            0,
          ),
        ],
        icon: Icons.science,
        accentColor: const Color(0xFF00BCD4),
        order: order++,
        labels: [
          Label(
            id: 'subject_sim',
            name: 'Simulations',
            category: LabelCategory.subject,
            color: const Color(0xFF00BCD4),
          ),
        ],
      ),
    );

    // Learn / Reference
    registry.registerSubject(
      models.Subject(
        id: 'learn',
        name: 'Learn & Reference',
        description: 'Formula explorer and lessons',
        sections: [
          _createSection('learn_hub', 'learn', 'Learn Hub', 0),
          _createSection('formula_explorer', 'learn', 'Formula Explorer', 1),
          _createSection('all_formulas', 'learn', 'All Formulas', 2),
          _createSection('lesson_viewer', 'learn', 'Lesson Viewer', 3),
        ],
        icon: Icons.menu_book,
        accentColor: const Color(0xFF607D8B),
        order: order++,
        labels: [
          Label(
            id: 'subject_learn',
            name: 'Learn',
            category: LabelCategory.subject,
            color: const Color(0xFF607D8B),
          ),
        ],
      ),
    );
  }

  /// Helper to create a section
  models.Section _createSection(
    String id,
    String subjectId,
    String title,
    int order,
  ) {
    return models.Section(
      id: id,
      subjectId: subjectId,
      title: title,
      blocks: [],
      order: order,
      labels: [
        Label(
          id: 'section_$id',
          name: title,
          category: LabelCategory.section,
          color: Colors.grey,
        ),
      ],
    );
  }

  /// Convert a NapkinChapter to a Subject
  models.Subject _convertChapterToSubject(
    napkin.NapkinChapter chapter,
    int index,
  ) {
    final accentColor = _getChapterColor(index);

    // Convert all sections
    final sections = <models.Section>[];
    for (int i = 0; i < chapter.sections.length; i++) {
      final napkinSection = chapter.sections[i];
      sections.add(
        _convertNapkinSection(napkinSection, chapter.id, i, accentColor),
      );
    }

    return models.Subject(
      id: chapter.id,
      name: chapter.title,
      description: chapter.subtitle,
      sections: sections,
      icon: _getChapterIcon(chapter.title),
      accentColor: accentColor,
      order: index,
      labels: [
        Label(
          id: 'subject_${chapter.id}',
          name: chapter.title,
          category: LabelCategory.subject,
          color: accentColor,
        ),
      ],
    );
  }

  /// Convert a NapkinSection to a Section
  models.Section _convertNapkinSection(
    napkin.NapkinSection napkinSection,
    String subjectId,
    int index,
    Color accentColor,
  ) {
    // Convert all content blocks
    final blocks = <models.ContentBlock>[];

    if (napkinSection.hasBlocks && napkinSection.blocks != null) {
      for (int i = 0; i < napkinSection.blocks!.length; i++) {
        final block = napkinSection.blocks![i];
        blocks.add(_convertNapkinBlock(block, napkinSection.id, i));
      }
    } else {
      // Legacy: Create a single explanation block from content string
      blocks.add(
        models.ContentBlock(
          id: '${napkinSection.id}_content',
          type: models.BlockType.explanation,
          content: napkinSection.content,
        ),
      );

      // Add visualizers as separate blocks
      for (int i = 0; i < napkinSection.visualizerIds.length; i++) {
        blocks.add(
          models.ContentBlock(
            id: '${napkinSection.id}_viz_$i',
            type: models.BlockType.visualization,
            content: 'Interactive visualization',
            visualizerId: napkinSection.visualizerIds[i],
          ),
        );
      }
    }

    return models.Section(
      id: napkinSection.id,
      subjectId: subjectId,
      title: napkinSection.title,
      blocks: blocks,
      order: index,
      labels: [
        Label(
          id: 'section_${napkinSection.id}',
          name: napkinSection.title,
          category: LabelCategory.section,
          color: accentColor,
        ),
      ],
    );
  }

  /// Convert a napkin ContentBlock to new ContentBlock
  models.ContentBlock _convertNapkinBlock(
    napkin.ContentBlock block,
    String sectionId,
    int index,
  ) {
    // Infer the detailed type first, as it affects label generation
    final detailedType = _inferDetailedType(block, index);

    return models.ContentBlock(
      id: '${sectionId}_${block.id}_$index',
      type: detailedType,
      title: block.title,
      content: block.content,
      visualizerId: block.visualizerId,
      labels: _inferLabelsFromDetailedType(block, detailedType),
    );
  }

  /// Map the existing napkin BlockType to new BlockType enum with heuristics
  models.BlockType _inferDetailedType(napkin.ContentBlock block, int index) {
    // 1. Check for specific keywords in Title
    if (block.title != null) {
      final titleLower = block.title!.toLowerCase();
      if (titleLower.contains('axiom')) {
        return models.BlockType.axiom;
      }
      if (titleLower.contains('proposition')) {
        return models.BlockType.proposition;
      }
      if (titleLower.contains('corollary')) {
        return models.BlockType.corollary;
      }
      if (titleLower.contains('lemma')) {
        return models.BlockType.lemma;
      }
      if (titleLower.contains('proof')) {
        return models.BlockType.proof;
      }
      if (titleLower.contains('insight')) {
        return models.BlockType.insight;
      }
      if (titleLower.contains('intuition')) {
        return models.BlockType.intuition;
      }
      if (titleLower.contains('formula')) {
        return models.BlockType.formula;
      }
    }

    // 2. Check content heuristics
    if (block.content.startsWith('Key insight:')) {
      return models.BlockType.insight;
    }
    // Heuristic: Heavy math content = Formula
    if (block.content.contains(r'$$') || block.content.contains(r'\[')) {
      // Only if not already a defined types like Theorem/Axiom in original data
      // But if title didn't catch it, and type is generic 'theory', it's likely a formula block.
      // We'll let specific types (Definition, Theorem) take precedence in the switch below.
      if (block.type == napkin.BlockType.theory ||
          block.type == napkin.BlockType.note) {
        return models.BlockType.formula;
      }
    }

    // 3. Fallback to mapping based on original type
    switch (block.type) {
      case napkin.BlockType.theory:
        // First block is usually introduction
        if (index == 0) {
          return models.BlockType.introduction;
        }
        return models.BlockType.explanation;
      case napkin.BlockType.definition:
        return models.BlockType.definition;
      case napkin.BlockType.theorem:
        return models.BlockType.theorem; // Specifics handled above
      case napkin.BlockType.example:
        return models.BlockType.example;
      case napkin.BlockType.visualizer:
        return models.BlockType.visualization;
      case napkin.BlockType.note:
        return models.BlockType.note;
    }
  }

  /// Infer labels from block using the already-inferred detailed type
  List<Label> _inferLabelsFromDetailedType(
    napkin.ContentBlock block,
    models.BlockType type,
  ) {
    final labels = <Label>[];

    // Add type label
    labels.add(
      Label(
        id: type.labelId,
        name: type.displayName,
        category: LabelCategory.objectType,
        color: type.color,
      ),
    );

    // Add name label if block has a title
    if (block.title != null && block.title!.isNotEmpty) {
      labels.add(
        Label(
          id: 'name_${block.title!.toLowerCase().replaceAll(' ', '_')}',
          name: block.title!,
          category: LabelCategory.properNoun,
          color: LabelCategory.properNoun.defaultColor,
        ),
      );
    }

    return labels;
  }

  /// Get accent color for chapter index
  Color _getChapterColor(int index) {
    final colors = [
      const Color(0xFFAB47BC), // Purple - Groups
      const Color(0xFF4FC3F7), // Cyan - Metric Spaces
      const Color(0xFFFFA726), // Orange - Linear Algebra
      const Color(0xFF66BB6A), // Green - Rings & Fields
      const Color(0xFFEF5350), // Red - Topology
      const Color(0xFF29B6F6), // Blue - Complex Analysis
      const Color(0xFFFFCA28), // Yellow - Calculus
      const Color(0xFF78909C), // Grey Blue - Differential Equations
      const Color(0xFFFF7043), // Deep Orange - Number Theory
      const Color(0xFF7E57C2), // Deep Purple - Algebraic Topology
      const Color(0xFF26C6DA), // Teal - Category Theory
      const Color(0xFFF06292), // Pink - Set Theory
      const Color(0xFF8BC34A), // Light Green - Measure Theory
      const Color(0xFFBA68C8), // Light Purple - Representation Theory
      const Color(0xFFFF8A65), // Light Deep Orange - Fourier Analysis
      const Color(0xFF4DB6AC), // Teal Accent - Algebraic Geometry
    ];
    return colors[index % colors.length];
  }

  /// Get icon for chapter based on title
  IconData _getChapterIcon(String title) {
    final lowered = title.toLowerCase();
    if (lowered.contains('group')) {
      return Icons.group_work;
    }
    if (lowered.contains('metric') || lowered.contains('space')) {
      return Icons.space_dashboard;
    }
    if (lowered.contains('linear') || lowered.contains('algebra')) {
      return Icons.grid_3x3;
    }
    if (lowered.contains('ring') || lowered.contains('field')) {
      return Icons.circle_outlined;
    }
    if (lowered.contains('topology')) {
      return Icons.shape_line;
    }
    if (lowered.contains('complex')) {
      return Icons.auto_graph;
    }
    if (lowered.contains('calculus')) {
      return Icons.show_chart;
    }
    if (lowered.contains('differential')) {
      return Icons.timeline;
    }
    if (lowered.contains('number')) {
      return Icons.tag;
    }
    if (lowered.contains('algebraic topology')) {
      return Icons.lens_blur;
    }
    if (lowered.contains('category')) {
      return Icons.account_tree;
    }
    if (lowered.contains('set')) {
      return Icons.layers;
    }
    if (lowered.contains('measure')) {
      return Icons.straighten;
    }
    if (lowered.contains('representation')) {
      return Icons.view_in_ar;
    }
    if (lowered.contains('fourier')) {
      return Icons.waves;
    }
    if (lowered.contains('geometry')) {
      return Icons.hexagon;
    }
    return Icons.school;
  }
}

/// Convenience function to get all subjects from napkin data
List<models.Subject> getAllSubjects() {
  ContentAdapter().initializeFromNapkinData();
  return ContentRegistry().subjects;
}

/// Get subject count
int getSubjectCount() {
  ContentAdapter().initializeFromNapkinData();
  return ContentRegistry().subjects.length;
}
