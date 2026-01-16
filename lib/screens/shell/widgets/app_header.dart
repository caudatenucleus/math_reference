import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';
import 'package:math_reference/screens/shell/state/shell_state.dart';

class AppHeader extends StatelessWidget {
  const AppHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 28, // Minimally tall
      decoration: const BoxDecoration(
        color: AppTheme.surface,
        border: Border(bottom: BorderSide(color: AppTheme.border)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          // 2. Navigation History (Back/Forward)
          AnimatedBuilder(
            animation: ShellState(),
            builder: (context, _) => Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back),
                  color: ShellState().canGoBack
                      ? AppTheme.textPrimary
                      : AppTheme.textSecondary.withValues(alpha: 0.3),
                  tooltip: 'Back',
                  onPressed: ShellState().canGoBack
                      ? () => ShellState().goBack()
                      : null,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  padding: EdgeInsets.zero,
                  iconSize: 18,
                ),
                IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  color: ShellState().canGoForward
                      ? AppTheme.textPrimary
                      : AppTheme.textSecondary.withValues(alpha: 0.3),
                  tooltip: 'Forward',
                  onPressed: ShellState().canGoForward
                      ? () => ShellState().goForward()
                      : null,
                  constraints: const BoxConstraints(
                    minWidth: 32,
                    minHeight: 32,
                  ),
                  padding: EdgeInsets.zero,
                  iconSize: 18,
                ),
              ],
            ),
          ),
          // 3. Title Tab (Right Aligned)
          const Spacer(),
          const Text(
            "Math Reference",
            style: TextStyle(fontSize: 11, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }
}
