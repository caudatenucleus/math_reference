import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/models/learning/course_module.dart';

import 'napkin_reader_screen.dart';
import 'content/napkin_chapter_1.dart';
import 'modules/phase2_metrics/metric_space_basics_screen.dart';
import 'modules/phase3_linear/linear_algebra_basics_screen.dart';
import 'modules/phase4_rings/ring_theory_basics_screen.dart';
import 'modules/phase5_topology/topology_basics_screen.dart';
import 'modules/part7_quantum/quantum_mechanics_screen.dart';

/// Skeleton for viewing a specific topic/module
class TopicViewer extends StatelessWidget {
  final CourseModule module;

  const TopicViewer({super.key, required this.module});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      // AppBar is handled by the Reader for Phase 1, but generic here just in case?
      // actually NapkinReaderScreen provides its own Scaffold/Safearea/Header, so we should just return it directly if matched.
      // But wait, TopicViewer adds an AppBar in the original code.
      // Let's delegate full screen control to the child widgets for flexibility.
      body: _buildContent(context),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (module.id == 'chapter_1_part_1') {
      return const NapkinReaderScreen(content: napkinChapter1Part1);
    } else if (module.id == 'chapter_1_part_2') {
      return const NapkinReaderScreen(content: napkinChapter1Part2);
    } else if (module.id == 'chapter_1_part_3') {
      return const NapkinReaderScreen(content: napkinChapter1Part3);
    } else if (module.id == 'phase_1') {
      // Fallback
      return const NapkinReaderScreen(content: napkinChapter1Content);
    } else if (module.id == 'phase_2') {
      return MetricSpaceBasicsScreen(module: module);
    } else if (module.id == 'phase_3') {
      return LinearAlgebraBasicsScreen(module: module);
    } else if (module.id == 'phase_4') {
      return RingTheoryBasicsScreen(module: module);
    } else if (module.id == 'phase_5') {
      return TopologyBasicsScreen(module: module);
    } else if (module.id == 'phase_7') {
      return const QuantumMechanicsScreen();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(module.title, style: AppTheme.headingSmall),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: AppTheme.textPrimary),
      ),
      backgroundColor: AppTheme.primaryDark,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.construction, size: 64, color: module.themeColor),
            const SizedBox(height: 16),
            Text(
              'Content for ${module.title} coming soon.',
              style: AppTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
