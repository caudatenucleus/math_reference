import 'package:flutter/material.dart';
import 'package:math_reference/core/theme/app_theme.dart';
import 'package:math_reference/screens/shell/state/shell_state.dart';

class RightActivityBar extends StatelessWidget {
  const RightActivityBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(left: BorderSide(color: AppTheme.border)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 8),

          // Search Toggle
          AnimatedBuilder(
            animation: ShellState(),
            builder: (context, _) {
              final mode = ShellState().rightPanelMode;
              return Column(
                children: [
                  _ActivityItem(
                    icon: Icons.search,
                    tooltip: 'Search',
                    isActive: mode == RightPanelMode.search,
                    onTap: () {
                      if (mode == RightPanelMode.search) {
                        ShellState().setRightPanelMode(RightPanelMode.none);
                      } else {
                        ShellState().setRightPanelMode(RightPanelMode.search);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  _ActivityItem(
                    icon: Icons.label_outline,
                    tooltip: 'Labels',
                    isActive: mode == RightPanelMode.labels,
                    onTap: () {
                      if (mode == RightPanelMode.labels) {
                        ShellState().setRightPanelMode(RightPanelMode.none);
                      } else {
                        ShellState().setRightPanelMode(RightPanelMode.labels);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  _ActivityItem(
                    icon: Icons.view_in_ar,
                    tooltip: 'Viewport',
                    isActive: mode == RightPanelMode.viewport,
                    onTap: () {
                      if (mode == RightPanelMode.viewport) {
                        ShellState().setRightPanelMode(RightPanelMode.none);
                      } else {
                        ShellState().setRightPanelMode(RightPanelMode.viewport);
                      }
                    },
                  ),
                ],
              );
            },
          ),

          const Spacer(),
        ],
      ),
    );
  }
}

class _ActivityItem extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool isActive;
  final VoidCallback onTap;

  const _ActivityItem({
    required this.icon,
    required this.tooltip,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: isActive ? AppTheme.background : Colors.transparent,
            borderRadius: BorderRadius.circular(4),
            border: isActive ? Border.all(color: AppTheme.border) : null,
          ),
          child: Icon(
            icon,
            color: isActive ? AppTheme.textPrimary : AppTheme.textSecondary,
            size: 18,
          ),
        ),
      ),
    );
  }
}
