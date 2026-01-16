import 'package:flutter/material.dart';
import 'package:math_reference/core/content/content_registry.dart';
import 'package:math_reference/core/content/content_models.dart';
import 'package:math_reference/core/theme/app_theme.dart';
import 'package:math_reference/screens/shell/state/shell_state.dart';
import 'package:flutter/services.dart';
// Will need to verify if ChapterScreen/SectionScreen are available or need standard wrappers
import '../../../screens/napkin/data/napkin_data.dart' as napkin;

import '../../../screens/napkin/section_screen.dart';

// Placeholder "File" icons
class LibrarySidebar extends StatefulWidget {
  const LibrarySidebar({super.key});

  @override
  State<LibrarySidebar> createState() => _LibrarySidebarState();
}

class _LibrarySidebarState extends State<LibrarySidebar> {
  final _registry = ContentRegistry();
  final FocusNode _focusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();

  // _selectedIndex is now derived from ShellState.selectedSidebarNodeId
  final _SortOption _sortOption = _SortOption.defaultOrder;
  bool _isSearching = false;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _handleKeyEvent(KeyEvent event) {
    if (event is KeyDownEvent) {
      final visibleItems = _getVisibleItems(ShellState().expandedNodes);
      final selectedId = ShellState().selectedSidebarNodeId;
      int currentIndex = -1;

      if (selectedId != null) {
        currentIndex = visibleItems.indexWhere((item) {
          if (item.subject != null) {
            return item.subject!.id == selectedId;
          }
          if (item.section != null && item.block == null) {
            return item.section!.id == selectedId;
          }
          if (item.block != null) {
            return '${item.section!.id}:${item.block!.id}' == selectedId;
          }
          return false;
        });
      }

      // If nothing selected, start at -1 so Down goes to 0
      int newIndex = currentIndex;

      if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
        newIndex = (currentIndex + 1).clamp(0, visibleItems.length - 1);
      } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
        newIndex = (currentIndex - 1).clamp(0, visibleItems.length - 1);
      } else if (event.logicalKey == LogicalKeyboardKey.enter) {
        if (currentIndex != -1) {
          _handleSelection(visibleItems[currentIndex]);
        }
        return;
      }

      if (newIndex != currentIndex &&
          newIndex >= 0 &&
          newIndex < visibleItems.length) {
        final newItem = visibleItems[newIndex];
        String? newId;
        if (newItem.subject != null) {
          newId = newItem.subject!.id;
        } else if (newItem.section != null && newItem.block == null) {
          newId = newItem.section!.id;
        } else if (newItem.block != null) {
          newId = '${newItem.section!.id}:${newItem.block!.id}';
        }

        if (newId != null) {
          ShellState().selectSidebarNode(newId);
          _scrollToIndex(newIndex);
          _handleSelection(newItem, asPreview: true);
        }
      }
    }
  }

  void _scrollToIndex(int index) {
    if (_scrollController.hasClients) {
      final double targetOffset = index * 28.0;
      final double height = _scrollController.position.viewportDimension;
      final double currentOffset = _scrollController.offset;

      if (targetOffset < currentOffset) {
        _scrollController.jumpTo(targetOffset);
      } else if (targetOffset + 28 > currentOffset + height) {
        _scrollController.jumpTo(targetOffset + 28 - height);
      }
    }
  }

  List<_LibraryNode> _getVisibleItems(Set<String> expanded) {
    final List<_LibraryNode> items = [];

    // 1. Get Root Subjects
    List<Subject> subjects = List.from(_registry.subjects);

    // 2. Sort Subjects
    if (_sortOption == _SortOption.alphabetical) {
      subjects.sort((a, b) => a.name.compareTo(b.name));
    }
    // Default is already ordered by 'order' index

    for (final subject in subjects) {
      // Filter Logic:
      // If search is active, only show if subject matches or contains matching children
      if (_searchQuery.isNotEmpty) {
        if (!_matchesSearch(subject)) continue;
      }

      // Add Subject
      items.add(_LibraryNode(subject: subject));

      // Expand Logic:
      // Always expand if searching, or if in expanded set
      bool isExpanded =
          _searchQuery.isNotEmpty || expanded.contains(subject.id);

      if (isExpanded) {
        // Sections
        List<Section> sections = List.from(subject.sections);
        if (_sortOption == _SortOption.alphabetical) {
          sections.sort((a, b) => a.title.compareTo(b.title));
        }

        for (final section in sections) {
          if (_searchQuery.isNotEmpty) {
            if (!_matchesSearch(section)) continue;
          }

          items.add(_LibraryNode(section: section));

          bool isSectionExpanded =
              _searchQuery.isNotEmpty || expanded.contains(section.id);
          if (isSectionExpanded) {
            // Blocks
            List<ContentBlock> blocks = List.from(section.blocks);
            // Blocks don't usually sort alphabetically? Maybe keep them in flow order for "reading".
            // But if user asks for generic sort... let's sort blocks too if alphanumeric.
            if (_sortOption == _SortOption.alphabetical) {
              blocks.sort((a, b) => (a.title ?? '').compareTo(b.title ?? ''));
            }

            for (final block in blocks) {
              if (_searchQuery.isNotEmpty && !_matchesBlock(block)) continue;
              items.add(_LibraryNode(block: block, section: section));
            }
          }
        }
      }
    }
    return items;
  }

  bool _matchesSearch(dynamic node) {
    // Recursive check for search visibility
    if (node is Subject) {
      if (node.name.toLowerCase().contains(_searchQuery)) return true;
      return node.sections.any((s) => _matchesSearch(s));
    } else if (node is Section) {
      if (node.title.toLowerCase().contains(_searchQuery)) return true;
      return node.blocks.any((b) => _matchesBlock(b));
    }
    return false;
  }

  bool _matchesBlock(ContentBlock block) {
    return (block.title?.toLowerCase().contains(_searchQuery) ?? false);
  }

  void _expandAll() {
    // Expensive but effective
    final allIds = <String>{};
    for (final s in _registry.subjects) {
      allIds.add(s.id);
      for (final sec in s.sections) {
        allIds.add(sec.id);
      }
    }
    ShellState().setExpandedNodes(allIds);
  }

  void _collapseAll() {
    ShellState().setExpandedNodes({});
  }

  void _handleSelection(_LibraryNode item, {bool asPreview = false}) {
    if (item.subject != null) {
      if (!asPreview) {
        ShellState().toggleNodeExpansion(item.subject!.id);
      }
    } else if (item.section != null && item.block == null) {
      if (!asPreview) {
        ShellState().toggleNodeExpansion(item.section!.id);
      }
      if (asPreview) {
        _openSection(item.section!, asPreview: true);
      }
    } else if (item.block != null) {
      _openSection(
        item.section!,
        blockId: item.block!.id,
        asPreview: asPreview,
      );
    }
  }

  void _openSection(
    Section section, {
    String? blockId,
    bool asPreview = false,
  }) {
    final registry = ContentRegistry();
    final parentSubject = registry.parentSubjectForSection(section.id);
    Widget content = const Center(child: Text("Section Content Loading..."));

    if (parentSubject != null) {
      final chapter = napkin.napkinChapters.firstWhere(
        (c) => c.id == parentSubject.id,
        orElse: () => napkin.napkinChapters.first,
      );
      final napkinSection = chapter.sections.firstWhere(
        (s) => s.id == section.id,
        orElse: () => chapter.sections.first,
      );
      content = SectionScreen(
        chapter: chapter,
        section: napkinSection,
        targetBlockId: blockId,
      );
    }

    final tab = ContentTab(
      id: section.id,
      title: section.title,
      content: content,
      icon: Icons.article_outlined,
    );

    if (asPreview) {
      ShellState().openPreviewTab(tab);
    } else {
      ShellState().openTab(tab);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      decoration: const BoxDecoration(
        color: AppTheme.background,
        border: Border(right: BorderSide(color: AppTheme.border)),
      ),
      child: Column(
        children: [
          // Sidebar Toolbar - JetBrains Style
          Container(
            height: 28,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppTheme.border)),
            ),
            child: Row(
              children: [
                // Title or Search Field
                if (_isSearching)
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      autofocus: true,
                      style: const TextStyle(fontSize: 12),
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(vertical: 6),
                        hintText: 'Filter...',
                        hintStyle: const TextStyle(fontSize: 12),
                        border: InputBorder.none,
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.close, size: 12),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: () {
                            setState(() {
                              _isSearching = false;
                              _searchController.clear();
                            });
                          },
                        ),
                      ),
                    ),
                  )
                else ...[
                  // Simple Library title
                  const Text(
                    'Library',
                    style: TextStyle(color: AppTheme.textPrimary, fontSize: 12),
                  ),
                  const Spacer(),
                  // Action Icons on right
                  _HeaderIcon(
                    icon: Icons.search,
                    tooltip: 'Filter',
                    onTap: () => setState(() => _isSearching = true),
                  ),
                  _HeaderIcon(
                    icon: Icons.unfold_more,
                    tooltip: 'Expand All',
                    onTap: _expandAll,
                  ),
                  _HeaderIcon(
                    icon: Icons.unfold_less,
                    tooltip: 'Collapse All',
                    onTap: _collapseAll,
                  ),
                ],
              ],
            ),
          ),

          Expanded(
            child: AnimatedBuilder(
              animation: ShellState(),
              builder: (context, _) {
                final shell = ShellState();
                final expanded = shell.expandedNodes;
                final visibleItems = _getVisibleItems(expanded);

                // Determine active ID from active tab
                String? activeId;
                if (shell.activeTab != null) {
                  activeId = shell.activeTab!.id;
                }

                // Sync selected index if activeId changes (optional but good)
                // If the user clicks, selectedIndex should update.
                // We'll simplisticly set it if we find the activeId in list and user hasn't moved?
                // Let's just highlight based on `activeId` AND `_selectedIndex`.
                // Actually, `_selectedIndex` is KEYBOARD selection. `activeId` is CONTENT selection.
                // In file trees, usually these are same.
                // Let's say: If I navigate with keys, I am "selecting" (highlighting). ENTER opens it (makes it active).
                // So we render visual selection for `_selectedIndex`.
                // AND we render "active" state for `activeId` (maybe bold text?).
                // User asked "Make selection movable by keyboard". So typical file tree behavior.

                return Focus(
                  focusNode: _focusNode,
                  autofocus: true,
                  onKeyEvent: (node, event) {
                    _handleKeyEvent(event);
                    return KeyEventResult.handled;
                  },
                  child: ListView.builder(
                    controller: _scrollController,
                    itemCount: visibleItems.length,
                    itemBuilder: (context, index) {
                      final item = visibleItems[index];

                      if (item.subject != null) {
                        // derived expansion check...
                        final subject = item.subject!;
                        bool containsActive = false;
                        if (activeId != null) {
                          if (subject.id == activeId) {
                            containsActive = true;
                          } else if (subject.sections.any(
                            (s) => s.id == activeId,
                          )) {
                            containsActive = true;
                          }
                        }
                        final isExpanded =
                            expanded.contains(subject.id) || containsActive;

                        return _SubjectTreeItem(
                          subject: subject,
                          isExpanded: isExpanded,
                          expandedNodes: expanded,
                          activeId: activeId,
                          isSelected: subject.id == shell.selectedSidebarNodeId,
                          onTap: () {
                            ShellState().selectSidebarNode(subject.id);
                            ShellState().toggleNodeExpansion(subject.id);
                          },
                        );
                      } else if (item.section != null && item.block == null) {
                        final section = item.section!;
                        final isExpanded = expanded.contains(section.id);
                        return _SectionTreeItem(
                          section: section,
                          isExpanded: isExpanded,
                          depth: 1,
                          activeId: activeId,
                          isSelected: section.id == shell.selectedSidebarNodeId,
                          onTap: () {
                            ShellState().selectSidebarNode(section.id);
                            ShellState().toggleNodeExpansion(section.id);
                            _openSection(section, asPreview: true);
                          },
                        );
                      } else {
                        // Block Item
                        final block = item.block!;
                        final section = item.section!;
                        // Use block.id directly (it's already the canonical registry ID)
                        final compositeId = block.id;
                        return _BlockTreeItem(
                          block: block,
                          depth: 2,
                          isActive: block.id == activeId,
                          isSelected:
                              compositeId == shell.selectedSidebarNodeId,
                          onTap: () {
                            ShellState().selectSidebarNode(compositeId);
                            _openSection(
                              section,
                              blockId: block.id,
                              asPreview: true, // Click opens preview
                            );
                          },
                        );
                      }
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SubjectTreeItem extends StatelessWidget {
  final Subject subject;
  final bool isExpanded;
  final Set<String> expandedNodes;
  final String? activeId;
  final bool isSelected;
  final VoidCallback onTap;

  const _SubjectTreeItem({
    required this.subject,
    required this.isExpanded,
    required this.expandedNodes,
    this.activeId,
    this.isSelected = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _TreeRow(
      icon: Icons.folder,
      iconColor: subject.accentColor,
      label: subject.name,
      depth: 0,
      isExpanded: isExpanded,
      hasChildren: subject.sections.isNotEmpty,
      onTap: onTap,
      isSelected: isSelected,
    );
  }
}

class _SectionTreeItem extends StatelessWidget {
  final Section section;
  final bool isExpanded;
  final int depth;
  final String? activeId;
  final bool isSelected;
  final VoidCallback onTap;

  const _SectionTreeItem({
    required this.section,
    required this.isExpanded,
    required this.depth,
    this.activeId,
    this.isSelected = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _TreeRow(
      icon: Icons.article,
      iconColor: AppTheme.textPrimary, // Or specific section color
      label: section.title,
      depth: depth,
      isExpanded: isExpanded,
      hasChildren: section.blocks.isNotEmpty,
      onTap: onTap,
      isSelected: isSelected,
    );
  }
}

class _BlockTreeItem extends StatelessWidget {
  final ContentBlock block;
  // Removed section from here, it's passed in the onTap callback from ListView.builder
  final int depth;
  final bool isActive;
  final bool isSelected; // Added for keyboard/click selection
  final VoidCallback onTap; // Added to pass click logic from parent

  const _BlockTreeItem({
    required this.block,
    required this.depth,
    this.isActive = false,
    this.isSelected = false,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return _TreeRow(
      icon: block.type.icon,
      iconColor: block.type.color,
      label: block.title ?? block.type.displayName,
      depth: depth,
      isExpanded: false,
      hasChildren: false,
      onTap: onTap, // Use the passed onTap callback
      isSelected: isSelected, // Use the passed isSelected
    );
  }
}

class _TreeRow extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String label;
  final int depth;
  final bool isExpanded;
  final bool hasChildren;
  final VoidCallback onTap;
  final bool isSelected;

  const _TreeRow({
    required this.icon,
    required this.label,
    required this.depth,
    required this.isExpanded,
    required this.hasChildren,
    required this.onTap,
    this.iconColor,
    this.isSelected = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: 32, // Compact fixed width
        padding: EdgeInsets.only(left: 12.0 + (depth * 14)),
        color: isSelected ? AppTheme.primaryBlue.withValues(alpha: 0.15) : null,
        child: Row(
          children: [
            // Caret for children
            SizedBox(
              width: 14,
              child: hasChildren
                  ? Icon(
                      isExpanded ? Icons.arrow_drop_down : Icons.arrow_right,
                      size: 14,
                      color: AppTheme.textSecondary,
                    )
                  : null,
            ),
            Icon(
              icon,
              size: 14,
              color: isSelected
                  ? AppTheme.primaryBlue
                  : (iconColor ?? AppTheme.textSecondary),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  color: isSelected
                      ? AppTheme.textPrimary
                      : AppTheme.textSecondary,
                  fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Helper Class for Flat List
class _LibraryNode {
  final Subject? subject;
  final Section? section;
  final ContentBlock? block;

  _LibraryNode({this.subject, this.section, this.block});
}

enum _SortOption { defaultOrder, alphabetical }

// Compact icon button for panel headers
class _HeaderIcon extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _HeaderIcon({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Icon(icon, size: 14, color: AppTheme.textSecondary),
        ),
      ),
    );
  }
}
