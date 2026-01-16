import 'package:flutter/material.dart';
import 'package:math_reference/core/theme/app_theme.dart';
import 'package:math_reference/screens/shell/state/shell_state.dart';

class ActivityBar extends StatelessWidget {
  const ActivityBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(right: BorderSide(color: AppTheme.border)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 8),

          // Library Toggle (Top item)
          AnimatedBuilder(
            animation: ShellState(),
            builder: (context, _) {
              final isOpen = ShellState().isSidebarOpen;
              final currentMode = ShellState().leftSidebarMode;

              return Column(
                children: [
                  _ActivityItem(
                    icon: Icons.library_books,
                    tooltip: 'Library',
                    isActive: isOpen && currentMode == LeftSidebarMode.library,
                    onTap: () {
                      if (isOpen && currentMode == LeftSidebarMode.library) {
                        ShellState().toggleSidebar();
                      } else {
                        ShellState().setLeftSidebarMode(
                          LeftSidebarMode.library,
                        );
                      }
                    },
                  ),
                  const SizedBox(height: 8),
                  _ActivityItem(
                    icon: Icons.hexagon_outlined, // Geometry Nodes icon
                    tooltip: 'Geometry Nodes',
                    isActive:
                        isOpen && currentMode == LeftSidebarMode.geometryNodes,
                    onTap: () {
                      if (isOpen &&
                          currentMode == LeftSidebarMode.geometryNodes) {
                        ShellState().toggleSidebar();
                      } else {
                        ShellState().setLeftSidebarMode(
                          LeftSidebarMode.geometryNodes,
                        );
                      }
                    },
                  ),
                ],
              );
            },
          ),

          const Spacer(),

          // Settings
          _ActivityItem(
            icon: Icons.settings,
            tooltip: 'Settings',
            isActive: false,
            onTap: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Settings'),
                  content: const Text('Settings are coming soon!'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Close'),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 12),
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
