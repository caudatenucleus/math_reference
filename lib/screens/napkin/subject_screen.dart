import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/content/content_models.dart';
import '../shell/state/shell_state.dart';
import 'section_screen.dart';
import 'data/napkin_data.dart';
import '../../core/labels/labels.dart';

class SubjectScreen extends StatelessWidget {
  final Subject subject;

  const SubjectScreen({super.key, required this.subject});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.background, // Base background
      child: CustomScrollView(
        slivers: [
          // Header Region
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: subject.accentColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: subject.accentColor.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Icon(
                          subject.icon ?? Icons.folder,
                          color: subject.accentColor,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              subject.name,
                              style: const TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w300,
                                color: AppTheme.textPrimary,
                                letterSpacing: -0.5,
                              ),
                            ),
                            if (subject.description.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                subject.description,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppTheme.textSecondary,
                                  height: 1.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                subject.description,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: AppTheme.textSecondary,
                                  height: 1.5,
                                ),
                              ),
                            ],
                            const SizedBox(height: 16),
                            LabelRow(labels: subject.allLabels),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 48),
                  const Text(
                    "CONCEPTS & SECTIONS",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.textSecondary,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),

          // Grid of JetBrains-style Cards
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 0),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 300,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.1, // Taller cards to accommodate labels
              ),
              delegate: SliverChildBuilderDelegate((context, index) {
                final section = subject.sections[index];
                return _JetBrainsCard(
                  section: section,
                  accentColor: subject.accentColor,
                  onTap: () => _openSection(section),
                );
              }, childCount: subject.sections.length),
            ),
          ),

          const SliverPadding(padding: EdgeInsets.only(bottom: 64)),
        ],
      ),
    );
  }

  void _openSection(Section section) {
    // final registry = ContentRegistry(); // Unused
    final chapter = napkinChapters.firstWhere(
      (c) => c.id == subject.id,
      orElse: () => napkinChapters.first,
    );
    final napkinSection = chapter.sections.firstWhere(
      (s) => s.id == section.id,
      orElse: () => chapter.sections.first,
    );

    ShellState().openTab(
      ContentTab(
        id: section.id,
        title: section.title,
        content: SectionScreen(chapter: chapter, section: napkinSection),
        icon: Icons.article_outlined,
      ),
    );
  }
}

class _JetBrainsCard extends StatefulWidget {
  final Section section;
  final Color accentColor;
  final VoidCallback onTap;

  const _JetBrainsCard({
    required this.section,
    required this.accentColor,
    required this.onTap,
  });

  @override
  State<_JetBrainsCard> createState() => _JetBrainsCardState();
}

class _JetBrainsCardState extends State<_JetBrainsCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _isHovered
                ? const Color(0xFF2B2D30).withValues(alpha: 0.8) // Hover state
                : const Color(
                    0xFF2B2D30,
                  ), // Default card background (JetBrains Panel)
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              // Highlight border on hover, else subtle border
              color: _isHovered
                  ? widget.accentColor.withValues(alpha: 0.5)
                  : Colors.white.withValues(alpha: 0.08),
              width: 1,
            ),
            boxShadow: _isHovered
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : [],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Icon(
                    Icons.article_outlined,
                    color: _isHovered
                        ? widget.accentColor
                        : AppTheme.textSecondary,
                    size: 20,
                  ),
                  if (_isHovered)
                    Icon(
                      Icons.arrow_forward,
                      color: widget.accentColor,
                      size: 16,
                    ),
                ],
              ),
              const Spacer(),
              Text(
                widget.section.title,
                style: const TextStyle(
                  color: AppTheme.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.2,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text(
                "${widget.section.blocks.length} Concepts", // Example metadata
                style: TextStyle(
                  color: AppTheme.textSecondary.withValues(alpha: 0.7),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 12),
              LabelRow(labels: widget.section.allLabels, collapsedCount: 2),
            ],
          ),
        ),
      ),
    );
  }
}
