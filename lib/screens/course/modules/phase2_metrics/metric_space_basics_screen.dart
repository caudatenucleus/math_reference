import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/models/learning/course_module.dart';
import 'metric_ball_visualizer.dart';
import 'sequence_visualizer.dart';

class MetricSpaceBasicsScreen extends StatelessWidget {
  final CourseModule module;

  const MetricSpaceBasicsScreen({super.key, required this.module});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(module.title, style: AppTheme.headingSmall),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppTheme.textPrimary),
      ),
      backgroundColor: AppTheme.primaryDark,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('What is a Metric Space?', style: AppTheme.headingMedium),
            const SizedBox(height: 12),
            Text(
              'A metric space is a set equipped with a notion of distance. This distance function (metric) must satisfy positivity, symmetry, and the triangle inequality.',
              style: AppTheme.bodyLarge,
            ),
            const SizedBox(height: 24),

            Text('1. Visualizing "Metric Balls"', style: AppTheme.headingSmall),
            const SizedBox(height: 8),
            Text(
              'The shape of a "circle" depends on how you measure distance. In the Taxicab metric, a circle is a diamond. In the Chebyshev metric, it is a square!',
              style: AppTheme.bodyMedium,
            ),
            const SizedBox(height: 16),

            const MetricBallVisualizer(),

            const SizedBox(height: 24),
            _buildConceptCard(
              'Euclidean Metric (L2)',
              'Standard distance. Balls are circles.',
              Icons.radio_button_unchecked,
            ),
            _buildConceptCard(
              'Taxicab Metric (L1)',
              'Grid movement. Balls are diamonds.',
              Icons.grid_4x4,
            ),
            _buildConceptCard(
              'Chebyshev Metric (L∞)',
              'Maximum coordinate diff. Balls are squares.',
              Icons.crop_square,
            ),

            const SizedBox(height: 32),
            Text('2. Open Sets & Topology', style: AppTheme.headingSmall),
            const SizedBox(height: 8),
            Text(
              'An "Open Set" is one where every point has some wiggle room. You can draw a tiny ball around any point in the set and stay completely inside. This concept lets us define continuity without needing specific numbers.',
              style: AppTheme.bodyMedium,
            ),

            const SizedBox(height: 32),
            Text(
              '3. Convergence depends on the Metric!',
              style: AppTheme.headingSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'A sequence might converge in one metric but fail to converge in another. Below, observe \$x_n = 1/n\$. In the Euclidean metric, it approaches 0. In the Discrete metric, the distance is always 1, so it never converges!',
              style: AppTheme.bodyMedium,
            ),
            const SizedBox(height: 16),

            const SizedBox(height: 300, child: SequenceConvergenceVisualizer()),

            const SizedBox(height: 32),
            Text('4. Completeness', style: AppTheme.headingSmall),
            const SizedBox(height: 8),
            Text(
              'A space is "Complete" if every sequence that tries to converge (Cauchy) actually finds a limit within the space. The Real numbers are complete; the Rationals are not (they have "holes" where irrationals should be).',
              style: AppTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConceptCard(String title, String description, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: AppTheme.textSecondary.withValues(alpha: 0.1),
        ),
      ),
      child: Row(
        children: [
          Icon(icon, color: module.themeColor, size: 28),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTheme.headingSmall.copyWith(fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(description, style: AppTheme.bodyMedium),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
