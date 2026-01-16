import 'package:flutter/material.dart';
import 'package:math_reference/core/theme/app_theme.dart';
import 'package:math_reference/core/content/content_models.dart';
import 'package:math_reference/screens/shell/logic/search_logic.dart';
import 'package:math_reference/screens/shell/state/shell_state.dart';
import 'filter_dialog.dart';

class SearchDialog extends StatefulWidget {
  const SearchDialog({super.key});

  @override
  State<SearchDialog> createState() => _SearchDialogState();
}

class _SearchDialogState extends State<SearchDialog> {
  final _logic = SearchLogic();
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    // Auto-focus search field
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _focusNode.requestFocus(),
    );
    _logic.addListener(() => setState(() {}));
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent, // Floating feel
      alignment: Alignment.topCenter,
      insetPadding: const EdgeInsets.only(top: 100),
      child: Container(
        width: 600,
        constraints: const BoxConstraints(maxHeight: 600),
        decoration: BoxDecoration(
          color: AppTheme.background,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: AppTheme.border),
          boxShadow: const [
            BoxShadow(
              color: Colors.black26,
              blurRadius: 20,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            // Search Bar
            Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  const Icon(Icons.search, color: AppTheme.textSecondary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      focusNode: _focusNode,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 14,
                      ),
                      decoration: const InputDecoration(
                        border: InputBorder.none,
                        hintText: 'Search everywhere...',
                        hintStyle: TextStyle(color: AppTheme.textSecondary),
                      ),
                      onChanged: (val) => _logic.setQuery(val),
                    ),
                  ),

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
                          Navigator.pop(context); // Close search
                          // Currently treating subjects as Folders, so expand in tree
                          ShellState().openTab(
                            ContentTab(
                              id: s.id,
                              title: s.name,
                              content: Center(
                                child: Text("Subject Overview: ${s.name}"),
                              ), // Placeholder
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
                          Navigator.pop(context);
                          ShellState().openSection(s);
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
                          Navigator.pop(context);
                          ShellState().openBlock(b);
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

            // Footer hint
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: const BoxDecoration(
                color: AppTheme.surface,
                border: Border(top: BorderSide(color: AppTheme.border)),
              ),
              child: const Row(
                children: [
                  Text(
                    'Type to search',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                  Spacer(),
                  Text(
                    'ESC to close',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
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
        style: const TextStyle(color: AppTheme.textPrimary),
      ),
      trailing: Text(
        '${subject.sections.length} items',
        style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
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
        style: const TextStyle(color: AppTheme.textPrimary),
      ),
      subtitle: section.subtitle != null
          ? Text(
              section.subtitle!,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 11,
              ),
            )
          : null,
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
        width: 4,
        height: 24,
        color: _getColorForType(block.type),
      ),
      title: Text(
        block.title ?? block.content.split('\n').first,
        style: const TextStyle(color: AppTheme.textPrimary),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        _getLabelForType(block.type),
        style: TextStyle(
          color: _getColorForType(block.type),
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    );
  }
}
