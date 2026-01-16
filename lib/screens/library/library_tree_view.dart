import 'package:flutter/material.dart';
import 'package:math_reference/core/theme/app_theme.dart';
import 'package:math_reference/screens/library/library_controller.dart';
import 'package:math_reference/screens/napkin/data/napkin_data.dart';
import 'package:provider/provider.dart';

class LibraryTreeSidebar extends StatelessWidget {
  const LibraryTreeSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    // JetBrains Project View Style
    return Container(
      color: const Color(0xFF2B2D31), // Main BG
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 4),
        itemCount: napkinChapters.length,
        itemBuilder: (context, index) {
          return _ChapterNode(chapter: napkinChapters[index]);
        },
      ),
    );
  }
}

class _ChapterNode extends StatelessWidget {
  final NapkinChapter chapter;
  const _ChapterNode({required this.chapter});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<LibraryController>();
    final isExpanded = controller.isChapterExpanded(chapter.id);
    final subjectColor = LibraryController.getSubjectColor(chapter.title);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Chapter Row (Folder)
        InkWell(
          onTap: () => controller.toggleChapter(chapter.id),
          hoverColor: const Color(0xFF35373B),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
            child: Row(
              children: [
                Icon(
                  isExpanded ? Icons.arrow_drop_down : Icons.arrow_right,
                  size: 20,
                  color: const Color(0xFFBBBBBB),
                ),
                const SizedBox(width: 4),
                Icon(
                  Icons.folder,
                  size: 16,
                  color: subjectColor.withValues(alpha: 0.8),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    chapter.title,
                    style: const TextStyle(
                      color: Color(0xFFBBBBBB),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),

        // Children (Sections)
        if (isExpanded)
          Padding(
            padding: const EdgeInsets.only(
              left: 18,
            ), // Align under the folder icon
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 1,
                    color: subjectColor.withValues(alpha: 0.3),
                  ),
                ),
                Column(
                  children: chapter.sections.asMap().entries.map((entry) {
                    return _SectionNode(
                      section: entry.value,
                      subjectColor: subjectColor,
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _SectionNode extends StatelessWidget {
  final NapkinSection section;
  final Color subjectColor;

  const _SectionNode({required this.section, required this.subjectColor});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<LibraryController>();
    final isSelected = controller.selectedSection?.id == section.id;
    final isExpanded = controller.isSectionExpanded(section.id);
    final hasBlocks =
        section.blocks?.any(
          (b) => b.title != null || b.type == BlockType.visualizer,
        ) ??
        false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () {
            controller.selectSection(section);
            if (hasBlocks) controller.toggleSection(section.id);
          },
          child: Container(
            color: isSelected ? const Color(0xFF2D2F35) : Colors.transparent,
            padding: const EdgeInsets.symmetric(vertical: 3.0, horizontal: 8.0),
            child: Row(
              children: [
                // Only show arrow if there are significant nested blocks
                if (hasBlocks)
                  Icon(
                    isExpanded ? Icons.arrow_drop_down : Icons.arrow_right,
                    size: 16,
                    color: const Color(0xFFBBBBBB),
                  )
                else
                  const SizedBox(width: 16),
                const SizedBox(width: 4),
                const Icon(
                  Icons.article_outlined,
                  size: 14,
                  color: Color(0xFFBBBBBB),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    section.title,
                    style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : const Color(0xFFBBBBBB),
                      fontSize: 13,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
        if (isExpanded && hasBlocks)
          Padding(
            padding: const EdgeInsets.only(left: 24),
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(width: 1, color: Colors.white10),
                ),
                Column(
                  children: section.blocks!
                      .where(
                        (b) =>
                            b.title != null || b.type == BlockType.visualizer,
                      )
                      .map(
                        (block) => _BlockNode(
                          block: block,
                          section: section,
                          subjectColor: subjectColor,
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _BlockNode extends StatelessWidget {
  final ContentBlock block;
  final NapkinSection section;
  final Color subjectColor;

  const _BlockNode({
    required this.block,
    required this.section,
    required this.subjectColor,
  });

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<LibraryController>();
    final isSelectedBlock = controller.selectedBlock?.id == block.id;
    final isSectionSelected = controller.selectedSection?.id == section.id;
    final isHighlighted = isSelectedBlock && isSectionSelected;

    final String label = block.label;

    IconData iconData = Icons.notes;
    Color iconColor = const Color(0xFFBBBBBB);

    if (block.type == BlockType.visualizer) {
      iconData = Icons.auto_graph;
      iconColor = AppTheme.accentPurple.withValues(alpha: 0.7);
    } else if (block.type == BlockType.definition) {
      iconData = Icons.description_outlined;
      iconColor = AppTheme.accentCyan.withValues(alpha: 0.7);
    } else if (block.type == BlockType.theorem) {
      iconData = Icons.verified_outlined;
      iconColor = AppTheme.accentGreen.withValues(alpha: 0.7);
    }

    return InkWell(
      onTap: () => controller.selectSection(section, blockToHighlight: block),
      child: Container(
        color: isHighlighted ? const Color(0xFF2D2F35) : Colors.transparent,
        padding: const EdgeInsets.symmetric(vertical: 2.0, horizontal: 8.0),
        child: Row(
          children: [
            Icon(iconData, size: 13, color: iconColor),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  color: isHighlighted ? Colors.white : const Color(0xFF888888),
                  fontSize: 12,
                  fontStyle: block.title == null
                      ? FontStyle.italic
                      : FontStyle.normal,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
