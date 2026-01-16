import 'package:flutter/material.dart';
import 'package:math_reference/core/content/content_models.dart';
import 'package:math_reference/core/labels/label_registry.dart';
import 'package:math_reference/core/labels/label.dart'; // Ensure Label is imported
import 'package:math_reference/core/theme/app_theme.dart';
import 'package:math_reference/screens/shell/logic/search_logic.dart';

class FilterDialog extends StatefulWidget {
  final FilterState initialState;
  final Function(FilterState) onApply;

  const FilterDialog({
    super.key,
    required this.initialState,
    required this.onApply,
  });

  @override
  State<FilterDialog> createState() => _FilterDialogState();
}

class _FilterDialogState extends State<FilterDialog> {
  late FilterState _state;
  final _labelRegistry =
      LabelRegistry(); // Should be passed or singleton? Singleton for now/default.

  @override
  void initState() {
    super.initState();
    _state = widget.initialState;
    _labelRegistry.initializeDefaults(); // Ensure loaded
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 500, // Limit width for desktop feel
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Dialog fit
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Filter Content', style: AppTheme.headingMedium),
              IconButton(
                icon: const Icon(Icons.close, color: AppTheme.textSecondary),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const Divider(color: AppTheme.border),

          SizedBox(
            height: 400,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Variables & Types'),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: BlockType.values
                        .where(
                          (t) =>
                              t != BlockType.introduction &&
                              t != BlockType.explanation,
                        )
                        .map((type) {
                          final isSelected = _state.selectedTypes.contains(
                            type,
                          );
                          String label = type.toString().split('.').last;
                          label = label[0].toUpperCase() + label.substring(1);
                          return FilterChip(
                            label: Text(label),
                            selected: isSelected,
                            onSelected: (selected) {
                              final newTypes = Set<BlockType>.from(
                                _state.selectedTypes,
                              );
                              if (selected) {
                                newTypes.add(type);
                              } else {
                                newTypes.remove(type);
                              }
                              setState(
                                () => _state = _state.copyWith(
                                  selectedTypes: newTypes,
                                ),
                              );
                            },
                            backgroundColor: AppTheme.surface,
                            selectedColor: AppTheme.primaryBlue,
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                              side: BorderSide(
                                color: isSelected
                                    ? Colors.transparent
                                    : AppTheme.border,
                              ),
                            ),
                          );
                        })
                        .toList(),
                  ),
                  const SizedBox(height: 24),

                  _buildCategorySection(
                    'Researchers',
                    LabelCategory.researcher,
                  ),
                  _buildCategorySection(
                    'Time Periods',
                    LabelCategory.timePeriod,
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: () {
                  setState(() => _state = FilterState());
                },
                child: const Text(
                  'Clear All',
                  style: TextStyle(color: AppTheme.textSecondary),
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: () => widget.onApply(_state),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Apply Filters'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: AppTheme.textSecondary,
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _buildCategorySection(String title, LabelCategory category) {
    final labels = _labelRegistry.filterByCategory(category);
    if (labels.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle(title),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: labels.map((label) {
            final isSelected = _state.activeLabels.contains(label);
            return FilterChip(
              label: Text(label.name),
              selected: isSelected,
              onSelected: (selected) {
                final newLabels = Set<Label>.from(_state.activeLabels);
                if (selected) {
                  newLabels.add(label);
                } else {
                  newLabels.remove(label);
                }
                setState(
                  () => _state = _state.copyWith(activeLabels: newLabels),
                );
              },
              backgroundColor: AppTheme.surface,
              selectedColor: label.color.withValues(
                alpha: 0.2,
              ), // Muted for labels
              labelStyle: TextStyle(
                color: isSelected ? label.color : AppTheme.textSecondary,
                fontSize: 12,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
                side: BorderSide(
                  color: isSelected
                      ? label.color.withValues(alpha: 0.5)
                      : AppTheme.border,
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
