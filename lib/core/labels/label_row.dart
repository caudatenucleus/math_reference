import 'package:flutter/material.dart';
import 'label.dart';
import '../../screens/shell/state/shell_state.dart';
import '../../screens/napkin/label_filtered_screen.dart';

/// Helper to navigate when a label is tapped
class LabelNavigation {
  /// Navigate based on label category - selects the label and opens filtered content in a tab
  static void onTap(BuildContext context, Label label) {
    // Clear existing labels and select only this one for focused filtering
    ShellState().clearLabels();
    ShellState().toggleLabel(label);

    // Open a tab with the filtered content
    ShellState().openTab(
      ContentTab(
        id: 'label_${label.id}',
        title: 'Filter: ${label.name}',
        content: const LabelFilteredScreen(),
        icon: Icons.label_outline,
      ),
    );
  }
}

/// Expandable row of label chips with click navigation
class LabelRow extends StatefulWidget {
  final List<Label> labels;
  final bool initiallyExpanded;
  final int collapsedCount;
  final Function(Label)? onLabelTap;
  final double chipHeight;
  final double fontSize;

  const LabelRow({
    super.key,
    required this.labels,
    this.initiallyExpanded = false,
    this.collapsedCount = 2,
    this.onLabelTap,
    this.chipHeight = 20,
    this.fontSize = 10,
  });

  @override
  State<LabelRow> createState() => _LabelRowState();
}

class _LabelRowState extends State<LabelRow> {
  late bool _expanded;

  @override
  void initState() {
    super.initState();
    _expanded = widget.initiallyExpanded;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.labels.isEmpty) return const SizedBox.shrink();

    final displayLabels = _expanded
        ? widget.labels
        : widget.labels.take(widget.collapsedCount).toList();
    final hiddenCount = widget.labels.length - widget.collapsedCount;

    return Wrap(
      spacing: 4,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ...displayLabels.map(
          (label) => _LabelChip(
            label: label,
            height: widget.chipHeight,
            fontSize: widget.fontSize,
            onTap: () {
              if (widget.onLabelTap != null) {
                widget.onLabelTap!(label);
              } else {
                LabelNavigation.onTap(context, label);
              }
            },
          ),
        ),
        if (!_expanded && hiddenCount > 0)
          GestureDetector(
            onTap: () => setState(() => _expanded = true),
            child: Container(
              height: widget.chipHeight,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Center(
                child: Text(
                  '+$hiddenCount',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: widget.fontSize,
                  ),
                ),
              ),
            ),
          ),
        if (_expanded && widget.labels.length > widget.collapsedCount)
          GestureDetector(
            onTap: () => setState(() => _expanded = false),
            child: Container(
              height: widget.chipHeight,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: BoxDecoration(
                color: Colors.white10,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Center(
                child: Icon(
                  Icons.unfold_less,
                  size: widget.fontSize + 2,
                  color: Colors.white54,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Single label chip with category-based coloring
class _LabelChip extends StatelessWidget {
  final Label label;
  final double height;
  final double fontSize;
  final VoidCallback? onTap;

  const _LabelChip({
    required this.label,
    required this.height,
    required this.fontSize,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: height,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: label.color.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: label.color.withValues(alpha: 0.4),
            width: 0.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              label.category.defaultIcon,
              size: fontSize,
              color: Colors.white.withValues(alpha: 0.9),
            ),
            const SizedBox(width: 3),
            Text(
              label.name,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.9),
                fontSize: fontSize,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Compact label display for inline use
class InlineLabel extends StatelessWidget {
  final Label label;
  final VoidCallback? onTap;

  const InlineLabel({super.key, required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
        decoration: BoxDecoration(
          color: label.color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(3),
        ),
        child: Text(
          label.name,
          style: TextStyle(
            color: label.color,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}

/// Block header with title and expandable labels
class LabeledBlockHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Label> labels;
  final IconData? icon;
  final Color? accentColor;
  final Function(Label)? onLabelTap;

  const LabeledBlockHeader({
    super.key,
    required this.title,
    this.subtitle,
    required this.labels,
    this.icon,
    this.accentColor,
    this.onLabelTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = accentColor ?? const Color(0xFF4FC3F7);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (icon != null) ...[
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: color,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        if (subtitle != null) ...[
          const SizedBox(height: 2),
          Text(
            subtitle!,
            style: const TextStyle(color: Colors.white54, fontSize: 12),
          ),
        ],
        if (labels.isNotEmpty) ...[
          const SizedBox(height: 6),
          LabelRow(labels: labels, onLabelTap: onLabelTap),
        ],
      ],
    );
  }
}
