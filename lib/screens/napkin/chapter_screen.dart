import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/labels/labels.dart';
import 'data/napkin_data.dart';
import 'section_screen.dart';

/// Screen showing all sections within a chapter as cards.
class ChapterScreen extends StatelessWidget {
  final NapkinChapter chapter;

  const ChapterScreen({super.key, required this.chapter});

  Color get _accentColor {
    final colors = [
      AppTheme.accentPurple,
      AppTheme.accentCyan,
      AppTheme.accentOrange,
      AppTheme.accentGreen,
      AppTheme.accentPink,
    ];
    final index = napkinChapters.indexOf(chapter);
    return colors[index % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GestureDetector(
              onTap: () =>
                  Navigator.popUntil(context, (route) => route.isFirst),
              child: const Text(
                'Home',
                style: TextStyle(color: Color(0xFF4FC3F7), fontSize: 14),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 6),
              child: Icon(Icons.chevron_right, size: 16, color: Colors.white24),
            ),
            Flexible(
              child: Text(
                chapter.title,
                style: const TextStyle(fontSize: 14),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        backgroundColor: AppTheme.surfaceDark,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Text(chapter.icon, style: const TextStyle(fontSize: 40)),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Chapter ${napkinChapters.indexOf(chapter) + 1}',
                        style: TextStyle(color: _accentColor, fontSize: 14),
                      ),
                      Text(chapter.title, style: AppTheme.headingMedium),
                      Text(
                        chapter.subtitle,
                        style: AppTheme.bodyMedium.copyWith(
                          color: Colors.white54,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // Sections list
            Expanded(
              child: ListView.separated(
                itemCount: chapter.sections.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final section = chapter.sections[index];
                  return _SectionCard(
                    section: section,
                    accentColor: _accentColor,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              SectionScreen(chapter: chapter, section: section),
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

class _SectionCard extends StatelessWidget {
  final NapkinSection section;
  final Color accentColor;
  final VoidCallback onTap;

  const _SectionCard({
    required this.section,
    required this.accentColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: accentColor.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            // Section icon
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.functions, color: accentColor, size: 24),
            ),
            const SizedBox(width: 16),

            // Title and info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    section.title,
                    style: AppTheme.bodyLarge.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.widgets_outlined,
                        size: 14,
                        color: Colors.white38,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${section.visualizerIds.length} visualizers',
                        style: TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  // Labels row
                  LabelRow(
                    labels: _getSectionLabels(section),
                    collapsedCount: 3,
                  ),
                ],
              ),
            ),

            // Arrow
            Icon(Icons.arrow_forward_ios, color: Colors.white38, size: 16),
          ],
        ),
      ),
    );
  }

  /// Generate labels for a section based on its content
  List<Label> _getSectionLabels(NapkinSection section) {
    final labels = <Label>[];

    // Section type label
    labels.add(
      Label(
        id: 'section_${section.id}',
        name: 'Section',
        category: LabelCategory.section,
        color: const Color(0xFF4FC3F7),
      ),
    );

    // Visualization label if has visualizers
    if (section.visualizerIds.isNotEmpty) {
      labels.add(
        Label(
          id: 'type_visualization',
          name: 'Visualization',
          category: LabelCategory.objectType,
          color: const Color(0xFFEF5350),
        ),
      );
    }

    // Block type labels if has blocks
    if (section.hasBlocks && section.blocks != null) {
      final blockTypes = <BlockType>{};
      for (final block in section.blocks!) {
        blockTypes.add(block.type);
      }
      for (final type in blockTypes) {
        labels.add(
          Label(
            id: 'type_${type.name}',
            name: type.name[0].toUpperCase() + type.name.substring(1),
            category: LabelCategory.objectType,
            color: _getBlockTypeColor(type),
          ),
        );
      }
    }

    return labels;
  }

  Color _getBlockTypeColor(BlockType type) {
    switch (type) {
      case BlockType.theory:
        return const Color(0xFF29B6F6);
      case BlockType.definition:
        return const Color(0xFF29B6F6);
      case BlockType.theorem:
        return const Color(0xFFAB47BC);
      case BlockType.example:
        return const Color(0xFF8BC34A);
      case BlockType.visualizer:
        return const Color(0xFFEF5350);
      case BlockType.note:
        return const Color(0xFFFFA726);
    }
  }
}
