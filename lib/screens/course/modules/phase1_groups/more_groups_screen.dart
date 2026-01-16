import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/models/learning/course_module.dart';
import '../../content/napkin_chapter_6.dart';
import 'quotient_group_visualizer.dart';
import 'group_action_visualizer.dart';

class MoreGroupsScreen extends StatelessWidget {
  final CourseModule module;

  const MoreGroupsScreen({super.key, required this.module});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('More on Groups'),
        backgroundColor: AppTheme.surfaceDark,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Render Markdown Content
            MarkdownBody(
              data: napkinChapter6Content,
              selectable: true,
              styleSheet: MarkdownStyleSheet(
                h1: AppTheme.headingLarge,
                h2: AppTheme.headingMedium.copyWith(
                  color: AppTheme.accentOrange,
                ),
                h3: AppTheme.headingSmall.copyWith(color: AppTheme.accentCyan),
                p: AppTheme.bodyLarge.copyWith(height: 1.6),
                listBullet: TextStyle(color: AppTheme.accentOrange),
                blockSpacing: 16,
              ),
            ),

            const SizedBox(height: 32),

            // ===== VISUALIZER SECTION =====
            Text('Interactive Visualizers', style: AppTheme.headingMedium),
            const SizedBox(height: 8),
            Text(
              'Explore advanced group theory concepts hands-on!',
              style: AppTheme.bodyMedium.copyWith(color: Colors.white70),
            ),

            const SizedBox(height: 24),

            // --- Quotient Group Visualizer ---
            _buildVisualizerSection(
              title: '§6.2 Quotient Group Visualizer',
              description:
                  'See how Z/12Z divides into cosets. Elements in the same coset (same color) collapse into a single element in G/N. The quotient group is shown on the right.',
              child: const QuotientGroupVisualizer(),
            ),

            const SizedBox(height: 24),

            // --- Group Action Visualizer ---
            _buildVisualizerSection(
              title: '§6.4 Group Action Visualizer',
              description:
                  'D₄ (symmetries of a square) acts on the 4 vertices. Select a vertex, apply group elements, and watch the Orbit-Stabilizer theorem in action!',
              child: const GroupActionVisualizer(),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildVisualizerSection({
    required String title,
    required String description,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accentCyan.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.accentCyan.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(16),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTheme.headingSmall),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: AppTheme.bodyMedium.copyWith(color: Colors.white70),
                ),
              ],
            ),
          ),
          // Visualizer
          Padding(padding: const EdgeInsets.all(16), child: child),
        ],
      ),
    );
  }
}
