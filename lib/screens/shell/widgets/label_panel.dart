import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/labels/labels.dart';
import 'package:math_reference/screens/shell/state/shell_state.dart';
import '../../napkin/label_filtered_screen.dart';

class LabelPanel extends StatefulWidget {
  const LabelPanel({super.key});

  @override
  State<LabelPanel> createState() => _LabelPanelState();
}

class _LabelPanelState extends State<LabelPanel> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  bool _sortByCount = false; // Sort state

  void _onLabelTap(Label label) {
    ShellState().toggleLabel(label);

    // Ensure the filter tab is open
    // We use a constant ID so we update the existing tab instead of opening new ones
    ShellState().openTab(
      const ContentTab(
        id: 'label-filter-view',
        title: 'Filtered Content',
        content: LabelFilteredScreen(),
        icon: Icons.filter_list,
      ),
    );
  }

  // Track expanded state for each category
  final Map<LabelCategory, bool> _expandedState = {
    LabelCategory.subject: true, // Default open
    LabelCategory.section: false,
    LabelCategory.objectType: true, // Default open
  };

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
    _searchController.dispose();
    super.dispose();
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
        width: 32, // Compact fixed width
        alignment: Alignment.center,
        color: isSelected
            ? AppTheme.primaryBlue.withValues(alpha: 0.2)
            : Colors.transparent,
        child: Icon(
          icon,
          size: 16,
          color: isSelected ? AppTheme.primaryBlue : AppTheme.textSecondary,
          semanticLabel: tooltip,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final registry = LabelRegistry();
    // 1. Filter labels based on search
    final allLabels = registry.allLabels;
    final filteredLabels = _searchQuery.isEmpty
        ? allLabels
        : allLabels
              .where((l) => l.name.toLowerCase().contains(_searchQuery))
              .toList();

    // 2. Group by category
    final labelsByCategory = <LabelCategory, List<Label>>{};
    for (final label in filteredLabels) {
      if (!labelsByCategory.containsKey(label.category)) {
        labelsByCategory[label.category] = [];
      }
      labelsByCategory[label.category]!.add(label);
    }

    // Sort labels alphabetically within each category
    for (final category in labelsByCategory.keys) {
      labelsByCategory[category]!.sort((a, b) => a.name.compareTo(b.name));
    }

    // 3. Sort categories
    final categories = labelsByCategory.keys.toList();
    if (_sortByCount) {
      categories.sort((a, b) {
        final countA = labelsByCategory[a]!.length;
        final countB = labelsByCategory[b]!.length;
        if (countA != countB) return countB.compareTo(countA); // Descending
        return a.index.compareTo(b.index);
      });
    } else {
      categories.sort((a, b) => a.index.compareTo(b.index));
    }

    return Container(
      width: 220,
      color: AppTheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header - JetBrains Style
          Container(
            height: 28,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppTheme.border)),
            ),
            child: Row(
              children: [
                const Text(
                  'Labels',
                  style: TextStyle(fontSize: 12, color: AppTheme.textPrimary),
                ),
                const SizedBox(width: 4),
                // Sort Toggle
                InkWell(
                  onTap: () => setState(() => _sortByCount = !_sortByCount),
                  borderRadius: BorderRadius.circular(4),
                  child: Padding(
                    padding: const EdgeInsets.all(2),
                    child: Icon(
                      Icons.sort,
                      size: 14,
                      color: _sortByCount
                          ? AppTheme.primaryBlue
                          : AppTheme.textSecondary,
                    ),
                  ),
                ),
                const Spacer(),
                // View Mode Toggles
                AnimatedBuilder(
                  animation: ShellState(),
                  builder: (context, _) {
                    final currentMode = ShellState().labelViewMode;
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildViewToggle(
                          LabelViewMode.full,
                          Icons.view_stream,
                          "Full",
                          currentMode,
                        ),
                        _buildViewToggle(
                          LabelViewMode.cards,
                          Icons.view_module,
                          "Cards",
                          currentMode,
                        ),
                        _buildViewToggle(
                          LabelViewMode.compact,
                          Icons.view_list,
                          "Compact",
                          currentMode,
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),

          // Search & Selected Labels
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                // Search Field
                TextField(
                  controller: _searchController,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textPrimary,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Filter labels...',
                    hintStyle: const TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                    prefixIcon: const Icon(
                      Icons.filter_list,
                      size: 14,
                      color: AppTheme.textSecondary,
                    ),
                    filled: true,
                    fillColor: Colors.black12,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 6,
                      horizontal: 8,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(4),
                      borderSide: BorderSide.none,
                    ),
                    isDense: true,
                  ),
                ),
                // Selected Label Chips
                AnimatedBuilder(
                  animation: ShellState(),
                  builder: (context, _) {
                    final selectedLabels = ShellState().selectedLabels;
                    if (selectedLabels.isEmpty) return const SizedBox.shrink();

                    return Column(
                      children: [
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: selectedLabels
                              .map(
                                (label) => Container(
                                  padding: const EdgeInsets.fromLTRB(
                                    6,
                                    2,
                                    2,
                                    2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: label.color.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(
                                      color: label.color.withValues(alpha: 0.3),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        label.name,
                                        style: TextStyle(
                                          color: label.color,
                                          fontSize: 10,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(width: 2),
                                      InkWell(
                                        onTap: () =>
                                            ShellState().toggleLabel(label),
                                        child: Icon(
                                          Icons.close,
                                          size: 12,
                                          color: label.color,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                        if (selectedLabels.isNotEmpty)
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: () => ShellState().clearLabels(),
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 2,
                                ),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text(
                                'Clear All',
                                style: TextStyle(fontSize: 10),
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),

          // Content List
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final category = categories[index];
                final labels = labelsByCategory[category]!;

                // If searching, always expand. Else use state.
                final isExpanded = _searchQuery.isNotEmpty
                    ? true
                    : (_expandedState[category] ?? false);

                return Column(
                  children: [
                    // Category Header (Clickable)
                    InkWell(
                      onTap: _searchQuery.isNotEmpty
                          ? null // Disable toggle during search
                          : () {
                              setState(() {
                                _expandedState[category] = !isExpanded;
                              });
                            },
                      hoverColor: Colors.white.withValues(alpha: 0.05),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              // Using core extension implicitly or explicitly if needed
                              category.defaultIcon,
                              size: 14,
                              color: isExpanded
                                  ? AppTheme.textPrimary
                                  : AppTheme.textSecondary,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                category.displayName.toUpperCase(),
                                style: TextStyle(
                                  color: isExpanded
                                      ? AppTheme.textPrimary
                                      : AppTheme.textSecondary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                            if (_searchQuery.isEmpty)
                              Icon(
                                isExpanded
                                    ? Icons.expand_more
                                    : Icons.chevron_right,
                                size: 16,
                                color: AppTheme.textSecondary,
                              ),
                            if (labels.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: isExpanded
                                      ? AppTheme.primaryBlue.withValues(
                                          alpha: 0.2,
                                        )
                                      : Colors.white10,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '${labels.length}',
                                  style: TextStyle(
                                    color: isExpanded
                                        ? AppTheme.primaryBlue
                                        : Colors.white54,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),

                    // Expanded Content
                    if (isExpanded)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        child: LabelRow(
                          labels: labels,
                          collapsedCount:
                              9999, // Always show all when expanded category
                          chipHeight: 22,
                          fontSize: 11,
                          onLabelTap: _onLabelTap,
                        ),
                      ),

                    if (isExpanded)
                      const Divider(height: 1, color: AppTheme.border),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// Conflicting extension removed. Using core implementation.
