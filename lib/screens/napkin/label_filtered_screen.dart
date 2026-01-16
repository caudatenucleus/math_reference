import 'package:flutter/material.dart';
import '../../core/content/content_registry.dart';
import '../../core/content/content_models.dart';
import '../../core/labels/label.dart';
import '../../core/theme/app_theme.dart';
import '../shell/state/shell_state.dart';
import 'subject_screen.dart';
import 'section_screen.dart';
import 'data/napkin_data.dart' as napkin;
import '../../core/widgets/latex_content.dart';

class LabelFilteredScreen extends StatelessWidget {
  const LabelFilteredScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ShellState(),
      builder: (context, _) {
        final selectedLabels = ShellState().selectedLabels;

        if (selectedLabels.isEmpty) {
          return const Center(
            child: Text(
              'Select one or more labels to view content.',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          );
        }

        final registry = ContentRegistry();

        // Combine results for all selected labels (Union)
        // Or simpler: filter everything against the set?
        // Registry `filterByLabels` takes a set of IDs. Perfect.
        final filter = LabelFilter(
          includedLabelIds: selectedLabels.map((l) => l.id).toSet(),
        );
        final result = registry.filterByLabels(filter);

        // Broader filtering logic maintained
        final subjects = result.subjects.where((s) {
          // Show if any of its labels matches ANY selected label
          return s.allLabels.any(
            (l) =>
                selectedLabels.any((sl) => sl.id == l.id || sl.name == l.name),
          );
        }).toList();

        final sections = result.sections.where((s) {
          return s.allLabels.any(
            (l) =>
                selectedLabels.any((sl) => sl.id == l.id || sl.name == l.name),
          );
        }).toList();

        final blocks = result.blocks.where((b) {
          return b.allLabels.any(
            (l) =>
                selectedLabels.any((sl) => sl.id == l.id || sl.name == l.name),
          );
        }).toList();

        final mode = ShellState().labelViewMode;

        return Scaffold(
          backgroundColor: AppTheme.background,
          body: LayoutBuilder(
            builder: (context, constraints) {
              // Reader Mode: Centered content with max width 900px
              // 16px margins on mobile/tablet
              const double contentMaxWidth = 900;
              final double horizontalPadding =
                  (constraints.maxWidth - contentMaxWidth) / 2;

              // No margins on mobile/tablet (screen < contentMaxWidth)
              final double effectivePadding = horizontalPadding < 0
                  ? 0
                  : horizontalPadding;

              return CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: EdgeInsets.symmetric(
                      horizontal: effectivePadding + 24,
                      vertical: 32,
                    ),
                    sliver: SliverList(
                      delegate: SliverChildListDelegate([
                        // Header
                        Row(
                          children: [
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                // Header Row
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        'LABELS',
                                        style: AppTheme.headingSmall.copyWith(
                                          fontSize: 12,
                                          letterSpacing: 1.5,
                                          color: AppTheme.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      // Visually consistent Sort Icon
                                      InkWell(
                                        onTap: () {},
                                        borderRadius: BorderRadius.circular(4),
                                        child: Padding(
                                          padding: const EdgeInsets.all(4),
                                          child: Icon(
                                            Icons.sort,
                                            size: 16,
                                            color: AppTheme.textSecondary,
                                          ),
                                        ),
                                      ),
                                      const Spacer(), // Toggles always on right
                                      // View Mode Toggles
                                      Container(
                                        height: 28,
                                        decoration: BoxDecoration(
                                          color: Colors.black12,
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                          border: Border.all(
                                            color: AppTheme.border,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            _buildViewToggle(
                                              LabelViewMode.full,
                                              Icons.view_stream,
                                              "Full",
                                              mode,
                                            ),
                                            const VerticalDivider(
                                              width: 1,
                                              color: AppTheme.border,
                                            ),
                                            _buildViewToggle(
                                              LabelViewMode.cards,
                                              Icons.view_module,
                                              "Cards",
                                              mode,
                                            ),
                                            const VerticalDivider(
                                              width: 1,
                                              color: AppTheme.border,
                                            ),
                                            _buildViewToggle(
                                              LabelViewMode.compact,
                                              Icons.view_list,
                                              "Compact",
                                              mode,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  // Header with Selected Labels Summary
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'FILTERED BY',
                                        style: AppTheme.headingSmall.copyWith(
                                          fontSize: 10,
                                          letterSpacing: 1.5,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      _LabelWrap(
                                        labels: selectedLabels.toList(),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 32),

                        if (subjects.isEmpty &&
                            sections.isEmpty &&
                            blocks.isEmpty)
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.all(32),
                              child: Text(
                                'No content found with this label.',
                                style: TextStyle(color: AppTheme.textSecondary),
                              ),
                            ),
                          ),

                        // Subjects
                        if (subjects.isNotEmpty) ...[
                          _SectionHeader(
                            title: 'Subjects (${subjects.length})',
                          ),
                          if (mode == LabelViewMode.compact)
                            _buildCompactTable(context, subjects)
                          else
                            ...subjects.map(
                              (s) => _SubjectTile(subject: s, mode: mode),
                            ),
                          const SizedBox(height: 24),
                        ],

                        // Sections
                        if (sections.isNotEmpty) ...[
                          _SectionHeader(
                            title: 'Sections (${sections.length})',
                          ),
                          if (mode == LabelViewMode.compact)
                            _buildCompactTable(context, sections)
                          else
                            ...sections.map(
                              (s) => _SectionTile(section: s, mode: mode),
                            ),
                          const SizedBox(height: 24),
                        ],

                        // Blocks
                        if (blocks.isNotEmpty) ...[
                          _SectionHeader(
                            title: 'Content Blocks (${blocks.length})',
                          ),
                          if (mode == LabelViewMode.compact)
                            _buildCompactTable(context, blocks)
                          else
                            ...blocks.map(
                              (b) => _BlockTile(block: b, mode: mode),
                            ),
                          const SizedBox(height: 24),
                        ],
                      ]),
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

Widget _buildCompactTable(BuildContext context, List<dynamic> items) {
  return Container(
    decoration: BoxDecoration(
      border: Border.all(color: AppTheme.border),
      borderRadius: BorderRadius.circular(4),
    ),
    child: Column(
      children: items.asMap().entries.map((entry) {
        final index = entry.key;
        final item = entry.value;
        final isLast = index == items.length - 1;

        Widget tile;
        if (item is Subject) {
          tile = _SubjectTile(subject: item, mode: LabelViewMode.compact);
        } else if (item is Section) {
          tile = _SectionTile(section: item, mode: LabelViewMode.compact);
        } else {
          tile = _BlockTile(block: item, mode: LabelViewMode.compact);
        }

        return Column(
          children: [
            tile,
            if (!isLast) const Divider(height: 1, color: AppTheme.border),
          ],
        );
      }).toList(),
    ),
  );
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: AppTheme.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.0,
        ),
      ),
    );
  }
}

class _SubjectTile extends StatelessWidget {
  final Subject subject;
  final LabelViewMode mode;
  const _SubjectTile({required this.subject, required this.mode});

  @override
  Widget build(BuildContext context) {
    if (mode == LabelViewMode.compact) {
      return InkWell(
        onTap: () => _openSubject(subject),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Icon(
                subject.icon ?? Icons.folder,
                size: 16,
                color: AppTheme.primaryBlue,
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: Text(
                  subject.name,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: _LabelWrap(labels: subject.allLabels),
                ),
              ),
              const SizedBox(width: 12),
              const Icon(
                Icons.chevron_right,
                size: 16,
                color: AppTheme.textSecondary,
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: mode == LabelViewMode.cards ? 2 : 0,
      color: mode == LabelViewMode.cards ? null : Colors.transparent,
      shape: mode == LabelViewMode.cards ? null : const Border(),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: Icon(
          subject.icon ?? Icons.folder,
          color: AppTheme.primaryBlue,
        ),
        title: Text(
          subject.name,
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              subject.description,
              style: const TextStyle(color: AppTheme.textSecondary),
              maxLines: mode == LabelViewMode.full ? null : 2,
              overflow: mode == LabelViewMode.full
                  ? null
                  : TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            _LabelWrap(labels: subject.allLabels),
          ],
        ),
        onTap: () => _openSubject(subject),
      ),
    );
  }

  void _openSubject(Subject subject) {
    ShellState().openTab(
      ContentTab(
        id: subject.id,
        title: subject.name,
        content: SubjectScreen(subject: subject),
      ),
    );
  }
}

class _SectionTile extends StatelessWidget {
  final Section section;
  final LabelViewMode mode;
  const _SectionTile({required this.section, required this.mode});

  @override
  Widget build(BuildContext context) {
    if (mode == LabelViewMode.compact) {
      return InkWell(
        onTap: () => _openSection(section),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              const Icon(
                Icons.article_outlined,
                size: 16,
                color: AppTheme.textSecondary,
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: Text(
                  section.title,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: _LabelWrap(labels: section.allLabels),
                ),
              ),
              const SizedBox(width: 12),
              const Icon(
                Icons.chevron_right,
                size: 16,
                color: AppTheme.textSecondary,
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: mode == LabelViewMode.cards ? 2 : 0,
      color: mode == LabelViewMode.cards ? null : Colors.transparent,
      shape: mode == LabelViewMode.cards ? null : const Border(),
      child: ListTile(
        leading: const Icon(
          Icons.article_outlined,
          color: AppTheme.textSecondary,
        ),
        title: Text(
          section.title,
          style: const TextStyle(color: AppTheme.textPrimary),
        ),
        subtitle: section.subtitle != null
            ? Text(
                section.subtitle!,
                style: const TextStyle(color: AppTheme.textSecondary),
              )
            : null,
        onTap: () => _openSection(section),
      ),
    );
  }

  void _openSection(Section section) {
    final registry = ContentRegistry();
    final parentSubject = registry.parentSubjectForSection(section.id);

    Widget content = Center(child: Text("Loading ${section.title}..."));

    if (parentSubject != null) {
      final chapter = napkin.napkinChapters.firstWhere(
        (c) => c.id == parentSubject.id,
        orElse: () => napkin.napkinChapters.first,
      );
      final napkinSection = chapter.sections.firstWhere(
        (s) => s.id == section.id,
        orElse: () => chapter.sections.first,
      );
      content = SectionScreen(chapter: chapter, section: napkinSection);
    }

    ShellState().openTab(
      ContentTab(
        id: section.id,
        title: section.title,
        content: content,
        icon: Icons.article_outlined,
      ),
    );
  }
}

class _BlockTile extends StatelessWidget {
  final ContentBlock block;
  final LabelViewMode mode;
  const _BlockTile({required this.block, required this.mode});

  @override
  Widget build(BuildContext context) {
    if (mode == LabelViewMode.full) {
      // Full view rendering: Title + Content + Tags
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (block.title != null) ...[
              Text(block.title!, style: AppTheme.headingSmall),
              const SizedBox(height: 8),
            ],
            LatexContent(
              content: block.content,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 12),
            _buildLabels(block),
          ],
        ),
      );
    }

    if (mode == LabelViewMode.compact) {
      return InkWell(
        onTap: () => _openBlock(block),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Icon(block.type.icon, size: 16, color: block.type.color),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: Text(
                  block.title ?? block.content.split('\n').first,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: _LabelWrap(
                    labels: ContentRegistry().getDeepLabelsForBlock(block.id),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // REMOVED redundant text
              // Text(
              //   block.type.name.toUpperCase(),
              //   style: const TextStyle(
              //     fontSize: 10,
              //     color: AppTheme.textSecondary,
              //   ),
              // ),
            ],
          ),
        ),
      );
    }

    // Card View (Original)
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(block.type.icon, color: block.type.color),
        title: Text(
          block.title ?? block.content.split('\n').first,
          style: const TextStyle(color: AppTheme.textPrimary),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        // REMOVED redundant trailing text
        // trailing: Text(
        //   block.type.name.toUpperCase(),
        //   style: const TextStyle(fontSize: 10, color: AppTheme.textSecondary),
        // ),
        // Adding labels row for card view as well if demanded 'all tags visible', but user said 'Compact resemble tables', 'Cards ... jetbrains style'.
        // For 'Full', user said 'content visible... with all their tags'.
        // Let's add tags to Cards too but keep it subtle.
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: _buildLabels(block),
        ),
        onTap: () => _openBlock(block),
      ),
    );
  }

  Widget _buildLabels(ContentBlock block) {
    return _LabelWrap(
      labels: ContentRegistry().getDeepLabelsForBlock(block.id),
    );
  }

  void _openBlock(ContentBlock block) {
    final registry = ContentRegistry();
    final section = registry.parentSectionForBlock(block.id);
    if (section != null) {
      final parentSubject = registry.parentSubjectForSection(section.id);
      if (parentSubject != null) {
        final chapter = napkin.napkinChapters.firstWhere(
          (c) => c.id == parentSubject.id,
          orElse: () => napkin.napkinChapters.first,
        );
        final napkinSection = chapter.sections.firstWhere(
          (s) => s.id == section.id,
          orElse: () => chapter.sections.first,
        );

        ShellState().openTab(
          ContentTab(
            id: section.id,
            title: section.title,
            content: SectionScreen(
              chapter: chapter,
              section: napkinSection,
              targetBlockId: block.id,
            ),
            icon: Icons.article_outlined,
          ),
        );
      }
    }
  }
}

class _LabelWrap extends StatelessWidget {
  final List<Label> labels;
  const _LabelWrap({required this.labels});

  @override
  Widget build(BuildContext context) {
    if (labels.isEmpty) return const SizedBox.shrink();

    // Deduplicate labels by name (to merge visually identical labels with different IDs)
    final uniqueLabels = <String, Label>{};
    for (final l in labels) {
      if (!uniqueLabels.containsKey(l.name)) {
        uniqueLabels[l.name] = l;
      }
    }

    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: uniqueLabels.values
          .map(
            (l) => GestureDetector(
              onTap: () {
                // Toggle this label and navigate to filtered view
                ShellState().toggleLabel(l);
                // Switch to Labels panel to show filtered results
                ShellState().setRightPanelMode(RightPanelMode.labels);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: l.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(4),
                  border: Border.all(color: l.color.withValues(alpha: 0.3)),
                ),
                child: Text(
                  l.name,
                  style: TextStyle(fontSize: 10, color: l.color),
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

Widget _buildViewToggle(
  LabelViewMode mode,
  IconData icon,
  String tooltip,
  LabelViewMode currentMode,
) {
  final isSelected = mode == currentMode;
  return InkWell(
    onTap: () => ShellState().setLabelViewMode(mode),
    child: Container(
      width: 32,
      alignment: Alignment.center,
      color: isSelected
          ? AppTheme.primaryBlue.withValues(alpha: 0.2)
          : Colors.transparent,
      child: Tooltip(
        message: tooltip,
        child: Icon(
          icon,
          size: 16,
          color: isSelected ? AppTheme.primaryBlue : AppTheme.textSecondary,
        ),
      ),
    ),
  );
}
