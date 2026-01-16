import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/models/learning/course_module.dart';
import '../../content/napkin_chapter_3.dart';
import 'vector_transformation_visualizer.dart';
import 'eigen_visualizer.dart';
import 'determinant_visualizer.dart';
import 'basis_visualizer.dart';

class LinearAlgebraBasicsScreen extends StatelessWidget {
  final CourseModule module;

  const LinearAlgebraBasicsScreen({super.key, required this.module});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Linear Algebra'),
        backgroundColor: AppTheme.surfaceDark,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Render Markdown Content
            MarkdownBody(
              data: napkinChapter3Content,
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
              'Explore the concepts hands-on. Drag, slide, and experiment!',
              style: AppTheme.bodyMedium.copyWith(color: Colors.white70),
            ),

            const SizedBox(height: 24),

            // --- Basis Visualizer ---
            _buildVisualizerSection(
              title: '§3.3 Basis & Span Visualizer',
              description:
                  'Drag the two basis vectors. Watch how they span the plane. If they become parallel (linearly dependent), they can no longer span 2D!',
              child: const BasisVisualizer(),
            ),

            const SizedBox(height: 24),

            // --- Transformation Visualizer ---
            _buildVisualizerSection(
              title: '§3.4 Linear Transformation Visualizer',
              description:
                  'Adjust the 2×2 matrix entries and watch how the entire grid warps. Every linear map is just matrix multiplication!',
              child: const VectorTransformationVisualizer(),
            ),

            const SizedBox(height: 24),

            // --- Eigen Visualizer ---
            _buildVisualizerSection(
              title: '§3.5 Eigenvalue & Eigenvector Visualizer',
              description:
                  'Eigenvectors are "fixed directions" — they only get scaled, not rotated. The colored lines show eigenvectors. Press Animate to see other vectors move while eigenvectors stay fixed in direction.',
              child: const EigenVisualizer(),
            ),

            const SizedBox(height: 24),

            // --- Determinant Visualizer ---
            _buildVisualizerSection(
              title: '§3.6 Determinant Visualizer',
              description:
                  'The determinant measures area scaling. Watch the blue unit square transform. Green = positive det (same orientation). Red = negative det (flipped). Zero = collapsed!',
              child: const DeterminantVisualizer(),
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
        border: Border.all(color: AppTheme.accentOrange.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.accentOrange.withValues(alpha: 0.1),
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
