import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/models/learning/course_module.dart';
import '../../content/napkin_chapter_4.dart';
import 'ring_visualizer.dart';

class RingTheoryBasicsScreen extends StatelessWidget {
  final CourseModule module;

  const RingTheoryBasicsScreen({super.key, required this.module});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rings & Fields'),
        backgroundColor: AppTheme.surfaceDark,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Rings and Fields', style: AppTheme.headingMedium),
            const SizedBox(height: 12),

            // Render Markdown Content
            MarkdownBody(
              data: napkinChapter4Content,
              selectable: true,
              styleSheet: MarkdownStyleSheet(
                h1: AppTheme.headingLarge,
                h2: AppTheme.headingMedium.copyWith(
                  color: AppTheme.accentOrange,
                ),
                p: AppTheme.bodyLarge.copyWith(height: 1.6),
                listBullet: TextStyle(color: AppTheme.accentOrange),
                blockSpacing: 16,
              ),
            ),

            const SizedBox(height: 32),

            const RingVisualizer(),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }
}
