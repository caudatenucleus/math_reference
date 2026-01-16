import 'package:flutter/material.dart';
import 'package:math_reference/core/theme/app_theme.dart';
import 'package:math_reference/core/content/content_models.dart';
import 'package:math_reference/screens/shell/logic/search_logic.dart';
import 'package:math_reference/screens/shell/state/shell_state.dart';
import 'filter_dialog.dart';

// Will need wrappers to open content
import '../../napkin/section_screen.dart';
import '../../napkin/data/napkin_data.dart' hide BlockType, ContentBlock;
import 'package:math_reference/core/content/content_registry.dart';
import '../../napkin/subject_screen.dart';

class SearchPanel extends StatefulWidget {
  const SearchPanel({super.key});

  @override
  State<SearchPanel> createState() => _SearchPanelState();
}

class _SearchPanelState extends State<SearchPanel> {
  final _logic = SearchLogic();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // Auto-focus search field when panel opens
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _focusNode.requestFocus(),
    );
    _logic.addListener(() => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 220,
      decoration: const BoxDecoration(
        color: AppTheme.background,
        border: Border(left: BorderSide(color: AppTheme.border)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            height: 28,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppTheme.border)),
            ),
            alignment: Alignment.centerLeft,
            child: const Text(
              'Search',
              style: TextStyle(color: AppTheme.textPrimary, fontSize: 12),
            ),
          ),

          // Search Bar
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(4),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: TextField(
                      focusNode: _focusNode,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 12,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        isDense: true,
                        contentPadding: EdgeInsets.symmetric(vertical: 8),
                        hintText: 'Search...',
                        hintStyle: TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                        icon: Icon(
                          Icons.search,
                          size: 14,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                      onChanged: (val) => _logic.setQuery(val),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Filter Button
                IconButton(
                  icon: Icon(
                    _logic.filterState.isEmpty
                        ? Icons.filter_list
                        : Icons.filter_list_alt,
                    color: _logic.filterState.isEmpty
                        ? AppTheme.textSecondary
                        : AppTheme.primaryBlue,
                    size: 18,
                  ),
                  tooltip: 'Filter',
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  padding: EdgeInsets.zero,
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (_) => Dialog(
                        child: FilterDialog(
                          initialState: _logic.filterState,
                          onApply: (newState) {
                            _logic.setFilterState(newState);
                            Navigator.pop(context); // Close filter dialog
                          },
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppTheme.border),

          // Results List
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(8),
              children: [
                if (_logic.filteredSubjects.isNotEmpty) ...[
                  const _SectionHeader(title: 'Subjects'),
                  ..._logic.filteredSubjects.map(
                    (s) => _SubjectResultTile(
                      subject: s,
                      onTap: () {
                        // Do not close panel, just navigate
                        ShellState().openTab(
                          ContentTab(
                            id: s.id,
                            title: s.name,
                            content: SubjectScreen(subject: s),
                          ),
                        );
                      },
                    ),
                  ),
                ],

                if (_logic.filteredSections.isNotEmpty) ...[
                  const _SectionHeader(title: 'Sections'),
                  ..._logic.filteredSections.map(
                    (s) => _SectionResultTile(
                      section: s,
                      onTap: () {
                        _openSection(s);
                      },
                    ),
                  ),
                ],

                if (_logic.filteredBlocks.isNotEmpty) ...[
                  const _SectionHeader(title: 'Content'),
                  ..._logic.filteredBlocks.map(
                    (b) => _BlockResultTile(
                      block: b,
                      onTap: () {
                        _openBlock(b);
                      },
                    ),
                  ),
                ],

                if (_logic.filteredSubjects.isEmpty &&
                    _logic.filteredSections.isEmpty &&
                    _logic.filteredBlocks.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(
                      child: Text(
                        'No results found',
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openSection(Section section, {String? targetBlockId}) {
    final registry = ContentRegistry();
    final parentSubject = registry.parentSubjectForSection(section.id);

    Widget content = Center(child: Text("Loading ${section.title}..."));

    if (parentSubject != null) {
      final chapter = napkinChapters.firstWhere(
        (c) => c.id == parentSubject.id,
        orElse: () => napkinChapters.first,
      );
      final napkinSection = chapter.sections.firstWhere(
        (s) => s.id == section.id,
        orElse: () => chapter.sections.first,
      );
      content = SectionScreen(
        chapter: chapter,
        section: napkinSection,
        targetBlockId: targetBlockId,
      );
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

  void _openBlock(ContentBlock block) {
    final registry = ContentRegistry();
    for (final subject in registry.subjects) {
      for (final section in subject.sections) {
        bool found =
            section.blocks.contains(block) ||
            section.definitions.contains(block) ||
            section.theorems.contains(block);
        if (found) {
          _openSection(section, targetBlockId: block.id);
          return;
        }
      }
    }
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 4),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: AppTheme.textSecondary,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

class _SubjectResultTile extends StatelessWidget {
  final Subject subject;
  final VoidCallback onTap;
  const _SubjectResultTile({required this.subject, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      hoverColor: AppTheme.primaryBlue.withValues(alpha: 0.1),
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      leading: Icon(
        subject.icon ?? Icons.folder,
        color: subject.accentColor,
        size: 16,
      ),
      title: Text(
        subject.name,
        style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13),
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    );
  }
}

class _SectionResultTile extends StatelessWidget {
  final Section section;
  final VoidCallback onTap;
  const _SectionResultTile({required this.section, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      hoverColor: AppTheme.primaryBlue.withValues(alpha: 0.1),
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      leading: const Icon(
        Icons.article_outlined,
        color: AppTheme.textSecondary,
        size: 16,
      ),
      title: Text(
        section.title,
        style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13),
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    );
  }
}

class _BlockResultTile extends StatelessWidget {
  final ContentBlock block;
  final VoidCallback onTap;
  const _BlockResultTile({required this.block, required this.onTap});

  Color _getColorForType(BlockType type) {
    switch (type) {
      case BlockType.theorem:
        return const Color(0xFFAB47BC);
      case BlockType.definition:
        return const Color(0xFF29B6F6);
      case BlockType.visualization:
        return const Color(0xFFEF5350);
      case BlockType.formula:
        return const Color(0xFFFFA726);
      default:
        return Colors.white54;
    }
  }

  String _getLabelForType(BlockType type) {
    final s = type.toString().split('.').last;
    return s[0].toUpperCase() + s.substring(1);
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      dense: true,
      hoverColor: AppTheme.primaryBlue.withValues(alpha: 0.1),
      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
      leading: Container(
        width: 3,
        height: 16,
        color: _getColorForType(block.type),
      ),
      title: Text(
        block.title ?? block.content.split('\n').first,
        style: const TextStyle(color: AppTheme.textPrimary, fontSize: 13),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        _getLabelForType(block.type),
        style: TextStyle(
          color: _getColorForType(block.type),
          fontSize: 8,
          fontWeight: FontWeight.bold,
        ),
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    );
  }
}
