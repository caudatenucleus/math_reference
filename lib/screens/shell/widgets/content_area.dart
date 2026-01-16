import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import 'package:math_reference/screens/shell/state/shell_state.dart';

class ContentArea extends StatelessWidget {
  const ContentArea({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ShellState(),
      builder: (context, _) {
        final tabs = ShellState().tabs;
        final activeIndex = ShellState().activeTabIndex;
        final activeTab = ShellState().activeTab;

        if (tabs.isEmpty) {
          return const _EmptyContentState();
        }

        return Column(
          children: [
            // Tab Bar Area
            Container(
              height: 32,
              decoration: const BoxDecoration(
                color: AppTheme.background,
                border: Border(bottom: BorderSide(color: AppTheme.border)),
              ),
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: tabs.length,
                itemBuilder: (context, index) {
                  final tab = tabs[index];
                  final isActive = index == activeIndex;
                  return _ContentTabWidget(
                    tab: tab,
                    isActive: isActive,
                    onTap: () => ShellState().setActiveTab(index),
                    onClose: () => ShellState().closeTab(tab.id),
                  );
                },
              ),
            ),

            // Content Body
            Expanded(
              child: activeTab != null
                  ? IndexedStack(
                      index: activeIndex,
                      children: tabs.map((t) => t.content).toList(),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        );
      },
    );
  }
}

class _ContentTabWidget extends StatelessWidget {
  final ContentTab tab;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback onClose;

  const _ContentTabWidget({
    required this.tab,
    required this.isActive,
    required this.onTap,
    required this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        constraints: const BoxConstraints(minWidth: 80, maxWidth: 180),
        padding: const EdgeInsets.only(left: 8, right: 4),
        decoration: BoxDecoration(
          // Active tab matches content background (surface), inactive is darker (background)
          color: isActive ? AppTheme.surface : Colors.transparent,
          border: Border(
            right: const BorderSide(color: AppTheme.border),
            top: isActive
                ? const BorderSide(color: AppTheme.primaryBlue, width: 2)
                : BorderSide.none,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (tab.icon != null) ...[
              Icon(
                tab.icon,
                size: 12,
                color: tab.iconColor ?? AppTheme.textSecondary,
              ),
              const SizedBox(width: 6),
            ],

            Expanded(
              child: Text(
                tab.title,
                style: TextStyle(
                  color: isActive
                      ? AppTheme.textPrimary
                      : AppTheme.textSecondary,
                  fontSize: 12,
                  fontStyle: tab.isPreview
                      ? FontStyle.italic
                      : FontStyle.normal,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),

            // Close Button - always show
            _TabCloseButton(onPressed: onClose),
          ],
        ),
      ),
    );
  }
}

class _TabCloseButton extends StatelessWidget {
  final VoidCallback onPressed;

  const _TabCloseButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(4),
      hoverColor: Colors.white10,
      child: const Padding(
        padding: EdgeInsets.all(4),
        child: Icon(Icons.close, size: 12, color: AppTheme.textSecondary),
      ),
    );
  }
}

class _EmptyContentState extends StatelessWidget {
  const _EmptyContentState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.library_books_outlined,
            size: 64,
            color: AppTheme.border,
          ),
          const SizedBox(height: 16),
          Text(
            'Math Reference',
            style: AppTheme.headingMedium.copyWith(
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Select a topic from the library to begin.',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}
