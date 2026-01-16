import 'package:flutter/material.dart';
import '../../core/data/lessons_data.dart';
import '../../core/models/lesson.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/animated_background.dart';
import 'lesson_viewer_screen.dart';

/// Main Learn Hub - THE PRIMARY learning experience
class LearnHubScreen extends StatelessWidget {
  const LearnHubScreen({super.key});

  void _openLesson(BuildContext context, Lesson lesson) {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            LessonViewerScreen(lesson: lesson),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
                .animate(
                  CurvedAnimation(
                    parent: animation,
                    curve: Curves.easeOutCubic,
                  ),
                ),
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppTheme.cardDark.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.arrow_back,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('📚 Learn', style: AppTheme.headingLarge),
                            Text(
                              'Guided lessons with interactive examples',
                              style: AppTheme.bodyMedium.copyWith(fontSize: 12),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Learning Paths
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('🎯 Learning Paths', style: AppTheme.headingSmall),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: SizedBox(
                  height: 140,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    itemCount: LessonsData.learningPaths.length,
                    itemBuilder: (context, index) {
                      final path = LessonsData.learningPaths[index];
                      return _LearningPathCard(
                        path: path,
                        onTap: () {
                          final firstLesson = LessonsData.allLessons.firstWhere(
                            (l) => l.id == path.lessonIds.first,
                          );
                          _openLesson(context, firstLesson);
                        },
                      );
                    },
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 24)),

              // All Lessons by Category
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text('📖 All Lessons', style: AppTheme.headingSmall),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 12)),

              // Trigonometry Section
              _buildLessonSection(
                context,
                '📐 Trigonometry',
                LessonsData.allLessons
                    .where(
                      (l) => ['unit_circle', 'trig_identities'].contains(l.id),
                    )
                    .toList(),
              ),

              // Calculus Section
              _buildLessonSection(
                context,
                '∫ Calculus',
                LessonsData.allLessons
                    .where(
                      (l) => [
                        'derivatives',
                        'integration',
                        'sqrt_a2_u2',
                      ].contains(l.id),
                    )
                    .toList(),
              ),

              // Advanced Section
              _buildLessonSection(
                context,
                '🔬 Advanced',
                LessonsData.allLessons
                    .where((l) => ['exponential', 'hyperbolic'].contains(l.id))
                    .toList(),
              ),

              // Reference Section
              _buildLessonSection(
                context,
                '📋 Reference',
                LessonsData.allLessons
                    .where((l) => ['geometry', 'algebra'].contains(l.id))
                    .toList(),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 100)),
            ],
          ),
        ),
      ),
    );
  }

  SliverToBoxAdapter _buildLessonSection(
    BuildContext context,
    String title,
    List<Lesson> lessons,
  ) {
    if (lessons.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: AppTheme.bodyMedium.copyWith(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            ...lessons.map(
              (lesson) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _LessonCard(
                  lesson: lesson,
                  onTap: () => _openLesson(context, lesson),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LearningPathCard extends StatelessWidget {
  final LearningPath path;
  final VoidCallback onTap;

  const _LearningPathCard({required this.path, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 200,
        margin: const EdgeInsets.only(right: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [path.color, path.color.withValues(alpha: 0.7)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(path.icon, color: Colors.white, size: 28),
            const Spacer(),
            Text(
              path.title,
              style: AppTheme.headingSmall.copyWith(
                color: Colors.white,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              path.description,
              style: AppTheme.bodyMedium.copyWith(
                color: Colors.white70,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${path.lessonIds.length} lessons',
                    style: const TextStyle(color: Colors.white, fontSize: 10),
                  ),
                ),
                const Spacer(),
                const Icon(
                  Icons.play_circle_fill,
                  color: Colors.white,
                  size: 24,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LessonCard extends StatelessWidget {
  final Lesson lesson;
  final VoidCallback onTap;

  const _LessonCard({required this.lesson, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: AppTheme.glassCard(borderColor: lesson.color),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: lesson.color.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(lesson.icon, color: lesson.color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson.title,
                    style: AppTheme.headingSmall.copyWith(fontSize: 14),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    lesson.subtitle,
                    style: AppTheme.bodyMedium.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '${lesson.estimatedMinutes}',
                  style: AppTheme.mathFont.copyWith(
                    color: lesson.color,
                    fontSize: 16,
                  ),
                ),
                Text('min', style: AppTheme.bodyMedium.copyWith(fontSize: 9)),
              ],
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: lesson.color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.play_arrow, color: lesson.color, size: 18),
            ),
          ],
        ),
      ),
    );
  }
}
