import 'package:flutter/material.dart';
import 'package:math_reference/core/theme/app_theme.dart';
import 'package:math_reference/screens/library/library_controller.dart';
import 'package:math_reference/screens/napkin/data/napkin_data.dart';
import 'package:math_reference/screens/visualizations/visualization_registry.dart';
import 'package:math_reference/screens/library/widgets/library_pills.dart';
import 'package:provider/provider.dart';

class LibrarySearchResultsList extends StatelessWidget {
  const LibrarySearchResultsList({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<LibraryController>();
    final items = controller.filteredItems;

    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Text(
          "No matching items found.",
          style: TextStyle(color: Colors.white30, fontSize: 12),
        ),
      );
    }

    // Check if we should use Grid View (Labels Mode + Visualizations)
    Widget content;
    if (controller.viewMode == LibraryViewMode.labels) {
      content = GridView.builder(
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.3,
        ),
        itemCount: items.length,
        itemBuilder: (context, index) {
          return _VisualizationGridItem(item: items[index]);
        },
      );
    } else {
      // Default List View (Search or flattened list)
      content = ListView.builder(
        itemCount: items.length,
        itemBuilder: (context, index) {
          return _CompactResultItem(item: items[index]);
        },
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Results Heading & Active Filters Header
        const _ActiveFiltersHeader(),

        Expanded(child: content),

        if (controller.selectedSection != null)
          _SelectionNavigationFooter(section: controller.selectedSection!),
      ],
    );
  }
}

class _SelectionNavigationFooter extends StatelessWidget {
  final NapkinSection section;
  const _SelectionNavigationFooter({required this.section});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        border: Border(
          top: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_stories, size: 12, color: Colors.white54),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "CURRENTLY VIEWING",
                      style: TextStyle(
                        color: Colors.white24,
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.5,
                      ),
                    ),
                    Text(
                      section.title,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 32,
            child: ElevatedButton(
              onPressed: () {
                context.read<LibraryController>().clearFilters();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryBlue.withValues(alpha: 0.1),
                foregroundColor: AppTheme.primaryBlue,
                elevation: 0,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(4),
                  side: BorderSide(
                    color: AppTheme.primaryBlue.withValues(alpha: 0.3),
                  ),
                ),
              ),
              child: const Text(
                "Return to Reading",
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveFiltersHeader extends StatelessWidget {
  const _ActiveFiltersHeader();

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<LibraryController>();
    final hasActiveFilters =
        controller.activeTypeFilters.isNotEmpty ||
        controller.activeSubjectFilters.isNotEmpty;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
      decoration: BoxDecoration(
        color: AppTheme.background,
        border: Border(
          bottom: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        "Search Results",
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.2,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        "(${controller.filteredItems.length})",
                        style: const TextStyle(
                          color: Colors.white24,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              if (hasActiveFilters)
                InkWell(
                  onTap: controller.clearFilters,
                  borderRadius: BorderRadius.circular(4),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 2,
                    ),
                    child: Text(
                      "Clear All",
                      style: TextStyle(
                        color: AppTheme.primaryBlue.withValues(alpha: 0.8),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          if (hasActiveFilters) ...[
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  const Icon(
                    Icons.filter_list,
                    size: 12,
                    color: Colors.white24,
                  ),
                  const SizedBox(width: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 0,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ...controller.activeTypeFilters.map(
                        (filter) => _RemovableFilterChip(
                          label: filter,
                          color: LibraryController.getTypeColor(filter),
                          onRemove: () => controller.toggleTypeFilter(filter),
                        ),
                      ),
                      ...controller.activeSubjectFilters.map(
                        (filter) => _RemovableFilterChip(
                          label: filter,
                          color: LibraryController.getSubjectColor(filter),
                          onRemove: () =>
                              controller.toggleSubjectFilter(filter),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RemovableFilterChip extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onRemove;

  const _RemovableFilterChip({
    required this.label,
    required this.color,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        border: Border.all(color: color.withValues(alpha: 0.5)),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(color: Colors.white, fontSize: 11),
          ),
          const SizedBox(width: 4),
          InkWell(
            onTap: onRemove,
            child: const Icon(Icons.close, size: 12, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class _VisualizationGridItem extends StatelessWidget {
  final LibraryItem item;
  const _VisualizationGridItem({required this.item});

  @override
  Widget build(BuildContext context) {
    final controller = context.read<LibraryController>();
    final isSelected = controller.selectedSection?.id == item.section.id;

    // Determine if we have a visualizer to show
    Widget? visualizerPreview;
    if (item.block?.type == BlockType.visualizer &&
        item.block!.visualizerId != null) {
      try {
        visualizerPreview = VisualizationRegistry().getVisualizer(
          item.block!.visualizerId!,
        );
      } catch (e) {
        visualizerPreview = Center(
          child: Icon(Icons.error, color: Colors.red.shade900),
        );
      }
    }

    return InkWell(
      onTap: () =>
          controller.selectSection(item.section, blockToHighlight: item.block),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surface,
          border: Border.all(
            color: isSelected ? AppTheme.primaryBlue : Colors.transparent,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            if (isSelected)
              BoxShadow(
                color: AppTheme.primaryBlue.withValues(alpha: 0.4),
                blurRadius: 16,
                spreadRadius: 1,
                offset: const Offset(0, 4),
              )
            else
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
          ],
        ),
        foregroundDecoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border(
            left: BorderSide(
              color: LibraryController.getTypeColor(
                item.type,
              ).withValues(alpha: 0.5),
              width: 3,
            ),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Content Area (Visualizer or Text Preview)
            Expanded(
              flex: 5, // More space for content
              child: Container(
                color: const Color(0xFF1E1F22), // Darker background for preview
                child: visualizerPreview != null
                    ? Stack(
                        children: [
                          Positioned.fill(
                            child: Opacity(
                              opacity:
                                  0.8, // Slight dim to make text pop if overlaying
                              child: IgnorePointer(
                                child: FittedBox(
                                  fit: BoxFit.cover,
                                  alignment: Alignment.center,
                                  child: SizedBox(
                                    width: 800,
                                    height: 600,
                                    child: visualizerPreview,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // Overlay gradient for text legibility at bottom
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            height: 40,
                            child: Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withValues(alpha: 0.7),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      )
                    : Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Center(
                          child: Text(
                            item.block?.content ?? "",
                            style: const TextStyle(
                              color: Colors.white30,
                              fontSize: 10,
                              fontStyle: FontStyle.italic,
                            ),
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
              ),
            ),
            // Footer Info
            Expanded(
              flex: 3,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                alignment: Alignment.centerLeft,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.block?.label ?? item.sectionTitle,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12, // Slightly larger
                          height: 1.2,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 2, // Allow 2 lines for title
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            item.block?.type == BlockType.visualizer
                                ? Icons.view_in_ar
                                : Icons.article,
                            size: 10,
                            color: Colors.white54,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            item.subject,
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 9,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      // Label Pills
                      Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: item.labels
                            .map(
                              (l) =>
                                  LabelPill(label: l, color: getPillColor(l)),
                            )
                            .toList(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactResultItem extends StatelessWidget {
  final LibraryItem item;
  const _CompactResultItem({required this.item});

  @override
  Widget build(BuildContext context) {
    final controller = context.read<LibraryController>();
    final isSelected = controller.selectedSection?.id == item.section.id;

    return InkWell(
      onTap: () =>
          controller.selectSection(item.section, blockToHighlight: item.block),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        color: isSelected ? const Color(0xFF2D2F35) : Colors.transparent,
        child: Row(
          children: [
            Icon(_getIcon(), size: 14, color: _getColor()),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.block?.label ?? item.sectionTitle,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFFBBBBBB),
                            fontSize: 12,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (item.block?.type == BlockType.visualizer)
                        const Padding(
                          padding: EdgeInsets.only(left: 4),
                          child: Icon(
                            Icons.circle,
                            size: 6,
                            color: Color(0xFF9876AA),
                          ),
                        ),
                    ],
                  ),
                  if (item.block != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Wrap(
                        spacing: 4,
                        runSpacing: 4,
                        children: item.labels
                            .map(
                              (l) =>
                                  LabelPill(label: l, color: getPillColor(l)),
                            )
                            .toList(),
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

  IconData _getIcon() {
    if (item.type == "Section") return Icons.folder;
    if (item.block?.type == BlockType.visualizer) return Icons.view_in_ar;
    return Icons.insert_drive_file;
  }

  Color _getColor() {
    if (item.type == "Section") {
      return const Color(0xFFC7C7C7);
    }
    if (item.block?.type == BlockType.visualizer) {
      return const Color(0xFF9876AA);
    }
    return const Color(0xFFA9B7C6);
  }
}
