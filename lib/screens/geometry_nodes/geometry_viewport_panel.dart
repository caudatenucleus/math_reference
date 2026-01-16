import 'package:flutter/material.dart';
import 'core/node_project_state.dart';
import '../../core/theme/app_theme.dart';
import 'rendering/geometry_render_tab.dart';

class GeometryViewportPanel extends StatelessWidget {
  const GeometryViewportPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF1E1E1E),
      child: Column(
        children: [
          // Header
          SizedBox(
            height: 48, // Match standard header height
            child: Row(
              children: [
                const SizedBox(width: 8),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: const Text(
                      '3D Viewport',
                      style: TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                // We'll rely on the internal FAB for hard refresh,
                // or we could hoist state. For now just visual consistency.
                const SizedBox(width: 8),
              ],
            ),
          ),
          const Divider(height: 1, color: AppTheme.border),

          // Content
          // Listen to NodeProjectState to get the ACTIVE tree (Main, Scattering, etc.)
          AnimatedBuilder(
            animation: NodeProjectState(),
            builder: (context, _) {
              final tree = NodeProjectState().activeTree;
              return Expanded(child: GeometryRenderTab(tree: tree));
            },
          ),
        ],
      ),
    );
  }
}
