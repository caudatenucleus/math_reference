import 'package:flutter/material.dart';
import 'package:math_reference/core/theme/app_theme.dart';
import 'package:math_reference/screens/library/library_controller.dart';
import 'package:provider/provider.dart';

class LibraryFiltersPanel extends StatelessWidget {
  const LibraryFiltersPanel({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<LibraryController>();

    return Container(
      width: 300,
      color: const Color(0xFF1E1F22), // Deep sidebar color
      child: Column(
        children: [
          // Header
          Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.centerLeft,
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Colors.white10)),
            ),
            child: Row(
              children: [
                const Icon(Icons.label_outline, size: 16, color: Colors.grey),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    "LABELS",
                    style: AppTheme.darkTheme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const Spacer(),
                // Grid/List toggle placeholder
                const Icon(
                  Icons.grid_view,
                  size: 16,
                  color: AppTheme.primaryBlue,
                ),
                const SizedBox(width: 8),
                const Icon(Icons.list, size: 16, color: Colors.grey),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                _FilterSearchBox(onChanged: (v) {}),
                const SizedBox(height: 16),

                // Types Section
                _FilterSection(
                  title: "TYPE",
                  count: controller.typeCounts.length,
                  isExpanded: true,
                  children: controller.typeCounts.entries.map((e) {
                    final isSelected = controller.activeTypeFilters.contains(
                      e.key,
                    );
                    return _LabelChip(
                      label: e.key,
                      color: LibraryController.getTypeColor(e.key),
                      isSelected: isSelected,
                      onTap: () => controller.toggleTypeFilter(e.key),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 16),

                // Subjects Section
                _FilterSection(
                  title: "SUBJECT",
                  count: controller.subjectCounts.length,
                  isExpanded: true,
                  children: controller.subjectCounts.entries.map((e) {
                    final isSelected = controller.activeSubjectFilters.contains(
                      e.key,
                    );
                    return _LabelChip(
                      label: e.key,
                      color: LibraryController.getSubjectColor(e.key),
                      isSelected: isSelected,
                      onTap: () => controller.toggleSubjectFilter(e.key),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          // Footer / Status
          if (controller.activeTypeFilters.isNotEmpty ||
              controller.activeSubjectFilters.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: Colors.white10)),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    Text(
                      "${controller.filteredItems.length} results",
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                    const SizedBox(width: 8),
                    InkWell(
                      onTap: controller.clearFilters,
                      child: const Text(
                        "Clear All",
                        style: TextStyle(
                          color: AppTheme.primaryBlue,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FilterSearchBox extends StatelessWidget {
  final ValueChanged<String> onChanged;
  const _FilterSearchBox({required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      style: const TextStyle(fontSize: 13),
      onChanged: onChanged,
      decoration: InputDecoration(
        isDense: true,
        prefixIcon: const Icon(Icons.filter_list, size: 14, color: Colors.grey),
        hintText: "Filter labels...",
        hintStyle: const TextStyle(color: Colors.grey, fontSize: 13),
        filled: true,
        fillColor: Colors.black26,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class _FilterSection extends StatelessWidget {
  final String title;
  final int count;
  final bool isExpanded;
  final List<Widget> children;

  const _FilterSection({
    required this.title,
    required this.count,
    required this.children,
    this.isExpanded = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              isExpanded ? Icons.arrow_drop_down : Icons.arrow_right,
              color: Colors.white70,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                "$count",
                style: const TextStyle(color: Colors.white54, fontSize: 10),
              ),
            ),
          ],
        ),
        if (isExpanded)
          Padding(
            padding: const EdgeInsets.only(left: 8, top: 8),
            child: Wrap(spacing: 6, runSpacing: 6, children: children),
          ),
      ],
    );
  }
}

class _LabelChip extends StatelessWidget {
  final String label;
  final Color color; // Base color of the category
  final bool isSelected;
  final VoidCallback onTap;

  const _LabelChip({
    required this.label,
    required this.color,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // When selected, we use the Category Color as the background (High Contrast)
    // When not selected, we use a transparent background with colored text/icon
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? color : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(
            color: isSelected ? Colors.transparent : Colors.white12,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _getIconForLabel(label),
              size: 14, // Slightly larger icon
              color: isSelected ? Colors.white : color,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.white70,
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIconForLabel(String label) {
    if (label == 'Visualizer') {
      return Icons
          .view_in_ar; // Corrected label name 'Visualization' -> 'Visualizer' ? Check enum
    }
    if (label == 'Visualization') {
      return Icons.view_in_ar;
    }
    if (label == 'Theorem') return Icons.change_history; // Better theorem icon
    if (label == 'Definition') return Icons.menu_book;
    if (label == 'Example') return Icons.lightbulb_outline;
    if (label == 'Note') return Icons.sticky_note_2_outlined;
    return Icons.label_outline;
  }
}
