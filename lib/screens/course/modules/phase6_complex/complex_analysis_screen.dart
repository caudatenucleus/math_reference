import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/models/learning/course_module.dart';
import '../../content/napkin_chapter_8.dart';
import 'conformal_mapping_visualizer.dart';

class ComplexAnalysisScreen extends StatelessWidget {
  final CourseModule module;

  const ComplexAnalysisScreen({super.key, required this.module});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Complex Analysis'),
        backgroundColor: AppTheme.surfaceDark,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Render Markdown Content
            MarkdownBody(
              data: napkinChapter8Content,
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
              'Watch the complex plane transform under analytic functions!',
              style: AppTheme.bodyMedium.copyWith(color: Colors.white70),
            ),

            const SizedBox(height: 24),

            // --- Conformal Mapping Visualizer ---
            _buildVisualizerSection(
              title: '§8.3 Conformal Mapping Visualizer',
              description:
                  'Choose a function and watch animated transformation of the grid. Notice how angles are preserved at every intersection — that\'s what "conformal" means!',
              child: const ConformalMappingVisualizer(),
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
