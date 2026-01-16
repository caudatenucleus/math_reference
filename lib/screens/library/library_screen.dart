import 'package:flutter/material.dart';
import 'package:math_reference/screens/library/library_content.dart';
import 'package:math_reference/screens/library/library_controller.dart';
import 'package:math_reference/screens/library/library_filters.dart';
import 'package:math_reference/ui/resizable_split_view.dart';
import 'package:math_reference/screens/library/library_tree_view.dart';
import 'package:math_reference/ui/jetbrains_menu.dart';
import 'package:provider/provider.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LibraryController(),
      child: Container(
        color: const Color(0xFF2B2D31),
        child: ResizableSplitView(
          vertical: false,
          persistenceKey: 'library_main_split',
          initialRatio: 0.3,
          left: const Column(
            children: [
              _LibraryHeader(),
              Expanded(child: _LibrarySidebarContent()),
            ],
          ),
          right: const LibraryContentArea(),
        ),
      ),
    );
  }
}

class _LibraryHeader extends StatelessWidget {
  const _LibraryHeader();
  @override
  Widget build(BuildContext context) {
    final controller = context.watch<LibraryController>();

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      decoration: const BoxDecoration(
        color: Color(0xFF2B2D31),
        border: Border(bottom: BorderSide(color: Color(0xFF1E1F22), width: 1)),
      ),
      child: Column(
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min, // Important for scroll view
              children: [
                const Flexible(
                  child: Text(
                    "Library",
                    style: TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 12),
                // View Mode Dropdown
                JetBrainsMenu<LibraryViewMode>(
                  value: controller.viewMode,
                  onChanged: (mode) => controller.setViewMode(mode),
                  items: const [
                    JetBrainsMenuItem(
                      value: LibraryViewMode.tree,
                      label: "List View",
                    ),
                    JetBrainsMenuItem(
                      value: LibraryViewMode.labels,
                      label: "Labels",
                    ),
                  ],
                ),
                const SizedBox(width: 8),
                // Expansion Controls
                IconButton(
                  icon: const Icon(
                    Icons.expand_less,
                    size: 16,
                    color: Colors.white54,
                  ),
                  tooltip: "Collapse",
                  onPressed: () => controller.collapseCurrent(),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(
                    Icons.keyboard_double_arrow_up,
                    size: 16,
                    color: Colors.white54,
                  ),
                  tooltip: "Collapse All",
                  onPressed: () => controller.collapseAll(),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(
                    Icons.expand_more,
                    size: 16,
                    color: Colors.white54,
                  ),
                  tooltip: "Expand",
                  onPressed: () => controller.expandCurrent(),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 4),
                IconButton(
                  icon: const Icon(
                    Icons.keyboard_double_arrow_down,
                    size: 16,
                    color: Colors.white54,
                  ),
                  tooltip: "Expand All",
                  onPressed: () => controller.expandAll(),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
          const SizedBox(height: 8),
          // Compact Search Bar
          SizedBox(
            height: 28,
            child: TextField(
              onChanged: controller.setSearchQuery,
              style: const TextStyle(fontSize: 12, color: Colors.white),
              decoration: InputDecoration(
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 0,
                ),
                hintText: "Search...",
                hintStyle: const TextStyle(color: Colors.white30, fontSize: 12),
                prefixIcon: const Icon(
                  Icons.search,
                  color: Colors.white54,
                  size: 14,
                ),
                filled: true,
                fillColor: const Color(0xFF1E1F22),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(4),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(4),
                  borderSide: const BorderSide(
                    color: Color(0xFF3574F0),
                    width: 1,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LibrarySidebarContent extends StatelessWidget {
  const _LibrarySidebarContent();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<LibraryController>();

    // Priority 1: View Mode
    if (controller.viewMode == LibraryViewMode.tree) {
      return const LibraryTreeSidebar();
    } else {
      // Label Mode: Just Filters
      return const LibraryFiltersPanel();
    }
  }
}
