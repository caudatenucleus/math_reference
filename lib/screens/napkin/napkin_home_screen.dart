import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import 'data/napkin_data.dart';
import 'chapter_screen.dart';

/// Main screen showing all Napkin chapters as a grid.
class NapkinHomeScreen extends StatelessWidget {
  const NapkinHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      appBar: AppBar(
        title: const Text('Napkin Book'),
        backgroundColor: AppTheme.surfaceDark,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text('An Infinitely Large Napkin', style: AppTheme.headingLarge),
            const SizedBox(height: 4),
            Text(
              'Evan Chen\'s comprehensive math guide — now interactive!',
              style: AppTheme.bodyMedium.copyWith(color: Colors.white70),
            ),
            const SizedBox(height: 24),

            // Chapter Grid
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.95,
                ),
                itemCount: napkinChapters.length,
                itemBuilder: (context, index) {
                  final chapter = napkinChapters[index];
                  return _ChapterCard(
                    chapter: chapter,
                    chapterNumber: index + 1,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChapterScreen(chapter: chapter),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChapterCard extends StatelessWidget {
  final NapkinChapter chapter;
  final int chapterNumber;
  final VoidCallback onTap;

  const _ChapterCard({
    required this.chapter,
    required this.chapterNumber,
    required this.onTap,
  });

  Color get _accentColor {
    final colors = [
      AppTheme.accentPurple,
      AppTheme.accentCyan,
      AppTheme.accentOrange,
      AppTheme.accentGreen,
      AppTheme.accentPink,
    ];
    return colors[(chapterNumber - 1) % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              _accentColor.withValues(alpha: 0.2),
              _accentColor.withValues(alpha: 0.05),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _accentColor.withValues(alpha: 0.3)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Chapter number & icon
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _accentColor.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'Ch $chapterNumber',
                      style: TextStyle(
                        color: _accentColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(chapter.icon, style: const TextStyle(fontSize: 24)),
                ],
              ),
              const Spacer(),

              // Title
              Text(
                chapter.title,
                style: AppTheme.headingSmall.copyWith(color: Colors.white),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),

              // Subtitle
              Text(
                chapter.subtitle,
                style: AppTheme.bodyMedium.copyWith(
                  color: Colors.white54,
                  fontSize: 12,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 8),

              // Section count
              Row(
                children: [
                  Icon(Icons.article_outlined, size: 14, color: Colors.white38),
                  const SizedBox(width: 4),
                  Text(
                    '${chapter.sections.length} sections',
                    style: TextStyle(color: Colors.white38, fontSize: 11),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
