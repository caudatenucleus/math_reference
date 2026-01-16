import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/models/learning/course_module.dart';
import '../../content/napkin_chapter_5.dart';
import 'gluing_diagram_visualizer.dart';
import 'path_homotopy_visualizer.dart';

class TopologyBasicsScreen extends StatelessWidget {
  final CourseModule module;

  const TopologyBasicsScreen({super.key, required this.module});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Topology'),
        backgroundColor: AppTheme.surfaceDark,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Render Markdown Content
            MarkdownBody(
              data: napkinChapter5Content,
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
              'Explore topology hands-on. Glue edges and drag loops!',
              style: AppTheme.bodyMedium.copyWith(color: Colors.white70),
            ),

            const SizedBox(height: 24),

            // --- Gluing Diagram Visualizer ---
            _buildVisualizerSection(
              title: '§5.4 Quotient Space (Gluing) Visualizer',
              description:
                  'Glue edges of a square to create different surfaces. Set both edges to "Same" direction for a Torus. Try "Opposite" for a Klein Bottle!',
              child: const GluingDiagramVisualizer(),
            ),

            const SizedBox(height: 24),

            // --- Path Homotopy Visualizer ---
            _buildVisualizerSection(
              title: '§5.7 Fundamental Group Visualizer',
              description:
                  'Choose a surface and adjust the winding number. See if the loop can be contracted to a point. On a circle, only winding number 0 can contract!',
              child: const PathHomotopyVisualizer(),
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
        border: Border.all(color: AppTheme.accentPink.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.accentPink.withValues(alpha: 0.1),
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
