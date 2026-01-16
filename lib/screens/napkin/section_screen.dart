import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/labels/labels.dart';
import '../../core/visualizers/enhanced_visualizer_wrapper.dart';
import 'data/napkin_data.dart';
import 'visualizers/visualizer_registry.dart';
import 'visualizers/visualizer_wrapper.dart';
import '../../core/widgets/latex_content.dart';
import '../../screens/shell/state/shell_state.dart';

/// Screen showing section content with LaTeX and embedded visualizers.
class SectionScreen extends StatefulWidget {
  final NapkinChapter chapter;
  final NapkinSection section;
  final String? targetBlockId;

  const SectionScreen({
    super.key,
    required this.chapter,
    required this.section,
    this.targetBlockId,
  });

  @override
  State<SectionScreen> createState() => _SectionScreenState();
}

class _SectionScreenState extends State<SectionScreen> {
  final Map<int, GlobalKey> _keys = {};

  @override
  void initState() {
    super.initState();
    if (widget.targetBlockId != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToTarget();
      });
    }
  }

  @override
  void didUpdateWidget(SectionScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.targetBlockId != null &&
        widget.targetBlockId != oldWidget.targetBlockId) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToTarget();
      });
    } else if (widget.targetBlockId != null) {
      // Even if ID is same, if the user navigated here, they probably want to scroll
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToTarget();
      });
    }
  }

  void _scrollToTarget() {
    final targetId = widget.targetBlockId;
    if (targetId == null) {
      return;
    }

    if (widget.section.blocks != null) {
      int index = -1;
      // Try to find match by raw ID or composite ID (as used in Registry)
      for (int i = 0; i < widget.section.blocks!.length; i++) {
        final block = widget.section.blocks![i];
        final compositeId = '${widget.section.id}_${block.id}_$i';

        if (block.id == targetId || compositeId == targetId) {
          index = i;
          break;
        }
      }

      if (index != -1) {
        final key = _keys[index];
        if (key?.currentContext != null) {
          Scrollable.ensureVisible(
            key!.currentContext!,
            duration: const Duration(milliseconds: 500),
            curve: Curves.easeInOut,
            alignment: 0.2,
          );
        }
      }
    }
  }

  bool _onScroll(ScrollNotification notification) {
    if (notification is! UserScrollNotification &&
        notification is! ScrollUpdateNotification) {
      return false;
    }

    // Simple debounce/throttle could be added here if performance suffers,
    // but calculating simple offsets for ~50 items is cheap.

    // Find the first visible block
    // We check which key's RenderObject is within the viewport.
    // Since it's a SingleChildScrollView, we can check relative offsets?
    // Actually, Scrollable.ensureVisible is easy, but "Am I visible?" is harder.
    // We can use the context of `_keys` to get RenderBox.

    // Optimization: Check if current selection is still visible?
    // Brute force check:
    String? firstVisibleId;
    int firstVisibleIndex = -1;

    // Iterate keys in order
    final sortedIndices = _keys.keys.toList()..sort();

    for (final index in sortedIndices) {
      final key = _keys[index];
      final context = key?.currentContext;
      if (context != null) {
        final RenderBox box = context.findRenderObject() as RenderBox;
        final position = box.localToGlobal(Offset.zero);

        // We need to know the viewport top.
        // A rough approximation is: is the top of the box > 0 (or close to top bar)?
        // Or rather, we want the "Topmost visible item".
        // So the first item whose bottom is > top_padding.

        // Let's assume top app bar height ~80?
        // We can just check relative to the scroll view if we had its context,
        // but global position works if we assume top of screen.
        // Let's settle for: First item whose top is > 100? No.
        // Identifying the "active" item usually means the one taking up screen space.
        // Let's say: The item closest to y=100.

        if (position.dy > 0 && position.dy < 400) {
          // Found an item near the top
          if (widget.section.blocks != null &&
              index < widget.section.blocks!.length) {
            firstVisibleId = widget.section.blocks![index].id;
            firstVisibleIndex = index;
            break;
          }
        }
      }
    }

    if (firstVisibleId != null) {
      // Use composite ID.
      // ContentAdapter always appends "_$index", so we must too.
      final compositeId =
          '${widget.section.id}_${firstVisibleId}_$firstVisibleIndex';
      if (ShellState().selectedSidebarNodeId != compositeId) {
        ShellState().selectSidebarNode(compositeId);
      }
    }

    return false;
  }

  Color get _accentColor {
    final colors = [
      AppTheme.accentPurple,
      AppTheme.accentCyan,
      AppTheme.accentOrange,
      AppTheme.accentGreen,
      AppTheme.accentPink,
    ];
    final index = napkinChapters.indexOf(widget.chapter);
    return colors[index % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      appBar: AppBar(
        toolbarHeight: 28,
        title: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: () =>
                    Navigator.popUntil(context, (route) => route.isFirst),
                child: const Text(
                  'Home',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.0),
                child: Text(
                  '>',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                ),
              ),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Text(
                  widget.chapter.title,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 11,
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.0),
                child: Text(
                  '>',
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                ),
              ),
              Text(
                widget.section.title,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ),
        backgroundColor: AppTheme.surface,
      ),
      body: NotificationListener<ScrollNotification>(
        onNotification: _onScroll,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Section Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _accentColor.withValues(alpha: 0.2),
                      _accentColor.withValues(alpha: 0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.menu_book, color: _accentColor, size: 32),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.chapter.title,
                                style: TextStyle(
                                  color: _accentColor,
                                  fontSize: 12,
                                ),
                              ),
                              Text(
                                widget.section.title,
                                style: AppTheme.headingSmall,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    LabelRow(
                      labels: [
                        Label(
                          id: 'subject_${widget.chapter.id}',
                          name: widget.chapter.title,
                          category: LabelCategory.subject,
                          color: const Color(0xFFAB47BC),
                        ),
                        Label(
                          id: 'section_${widget.section.id}',
                          name: widget.section.title,
                          category: LabelCategory.section,
                          color: const Color(0xFF4FC3F7),
                        ),
                      ],
                      collapsedCount: 3,
                      chipHeight: 22,
                      fontSize: 10,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // (Pending view of build method)n format
              if (widget.section.hasBlocks && widget.section.blocks != null)
                ...List.generate(widget.section.blocks!.length, (index) {
                  return _buildBlock(index, widget.section.blocks![index]);
                })
              else ...[
                // LEGACY: Separate content and visualizers
                LatexContent(content: widget.section.content),

                const SizedBox(height: 32),

                Text('Interactive Visualizers', style: AppTheme.headingSmall),
                const SizedBox(height: 8),
                Text(
                  'Explore these concepts hands-on!',
                  style: AppTheme.bodyMedium.copyWith(color: Colors.white54),
                ),
                const SizedBox(height: 16),

                ...widget.section.visualizerIds.map((id) {
                  final visualizer = VisualizerRegistry.get(id);
                  if (visualizer == null) {
                    return _PlaceholderVisualizerCard(
                      id: id,
                      accentColor: _accentColor,
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: _VisualizerCard(
                      id: id,
                      visualizer: visualizer,
                      accentColor: _accentColor,
                    ),
                  );
                }),
              ],

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBlock(int index, ContentBlock block) {
    final key = _keys.putIfAbsent(index, () => uniqueGlobalKey());

    Widget content;
    switch (block.type) {
      case BlockType.definition:
        content = _DefinitionBlock(
          title: block.title ?? 'Definition',
          content: block.content,
          accentColor: _accentColor,
        );
        break;
      case BlockType.theorem:
        content = _TheoremBlock(
          title: block.title ?? 'Theorem',
          content: block.content,
          accentColor: _accentColor,
        );
        break;
      case BlockType.example:
        content = _ExampleBlock(
          content: block.content,
          accentColor: _accentColor,
        );
        break;
      case BlockType.visualizer:
        content = _VisualizerBlock(
          visualizerId: block.visualizerId!,
          explanation: block.content,
          accentColor: _accentColor,
        );
        break;
      case BlockType.note:
        content = _NoteBlock(content: block.content);
        break;
      default:
        content = Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: LatexContent(content: block.content),
        );
    }

    return KeyedSubtree(key: key, child: content);
  }

  // Wrapper to ensure fresh key creation
  GlobalKey uniqueGlobalKey() => GlobalKey();
}

class _VisualizerCard extends StatelessWidget {
  final String id;
  final VisualizerInfo visualizer;
  final Color accentColor;

  const _VisualizerCard({
    required this.id,
    required this.visualizer,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return VisualizerWrapper(
      title: visualizer.title,
      subtitle: visualizer.subtitle,
      icon: visualizer.icon,
      accentColor: accentColor,
      builder: (controller) => visualizer.builder(context),
      onReset: null, // Individual visualizers can implement reset if needed
    );
  }
}

class _PlaceholderVisualizerCard extends StatelessWidget {
  final String id;
  final Color accentColor;

  const _PlaceholderVisualizerCard({
    required this.id,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Column(
        children: [
          Icon(Icons.construction, color: Colors.white38, size: 40),
          const SizedBox(height: 12),
          Text(
            'Coming Soon',
            style: AppTheme.bodyLarge.copyWith(color: Colors.white54),
          ),
          Text(
            id.replaceAll('_', ' ').toUpperCase(),
            style: AppTheme.bodyMedium.copyWith(
              color: Colors.white38,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

/// Styled Definition block with blue accent.
class _DefinitionBlock extends StatelessWidget {
  final String title;
  final String content;
  final Color accentColor;

  const _DefinitionBlock({
    required this.title,
    required this.content,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.accentCyan.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: AppTheme.accentCyan, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.book, color: AppTheme.accentCyan, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: AppTheme.headingSmall.copyWith(
                    color: AppTheme.accentCyan,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LabelRow(
            labels: [
              Label(
                id: 'type_definition',
                name: 'Definition',
                category: LabelCategory.objectType,
                color: AppTheme.accentCyan,
              ),
              if (title != 'Definition')
                Label(
                  id: 'name_${title.toLowerCase().replaceAll(' ', '_')}',
                  name: title,
                  category: LabelCategory.properNoun,
                  color: const Color(0xFFF06292),
                ),
            ],
            chipHeight: 18,
            fontSize: 9,
          ),
          const SizedBox(height: 10),
          LatexContent(content: content),
        ],
      ),
    );
  }
}

/// Styled Theorem block with purple accent.
class _TheoremBlock extends StatelessWidget {
  final String title;
  final String content;
  final Color accentColor;

  const _TheoremBlock({
    required this.title,
    required this.content,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.accentPurple.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border(
          left: BorderSide(color: AppTheme.accentPurple, width: 4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.lightbulb, color: AppTheme.accentPurple, size: 18),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: AppTheme.headingSmall.copyWith(
                    color: AppTheme.accentPurple,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LabelRow(
            labels: [
              Label(
                id: 'type_theorem',
                name: 'Theorem',
                category: LabelCategory.objectType,
                color: AppTheme.accentPurple,
              ),
              if (title != 'Theorem')
                Label(
                  id: 'name_${title.toLowerCase().replaceAll(' ', '_')}',
                  name: title,
                  category: LabelCategory.properNoun,
                  color: const Color(0xFFF06292),
                ),
            ],
            chipHeight: 18,
            fontSize: 9,
          ),
          const SizedBox(height: 10),
          LatexContent(content: content),
        ],
      ),
    );
  }
}

/// Styled Example block with green accent.
class _ExampleBlock extends StatelessWidget {
  final String content;
  final Color accentColor;

  const _ExampleBlock({required this.content, required this.accentColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.accentGreen.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: AppTheme.accentGreen, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.edit, color: AppTheme.accentGreen, size: 18),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Example',
                  style: AppTheme.headingSmall.copyWith(
                    color: AppTheme.accentGreen,
                    fontSize: 16,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LabelRow(
            labels: [
              Label(
                id: 'type_example',
                name: 'Example',
                category: LabelCategory.objectType,
                color: AppTheme.accentGreen,
              ),
            ],
            chipHeight: 18,
            fontSize: 9,
          ),
          const SizedBox(height: 10),
          LatexContent(content: content),
        ],
      ),
    );
  }
}

/// Visualizer block with explanation above the interactive widget.
class _VisualizerBlock extends StatelessWidget {
  final String visualizerId;
  final String explanation;
  final Color accentColor;

  const _VisualizerBlock({
    required this.visualizerId,
    required this.explanation,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final visualizer = VisualizerRegistry.get(visualizerId);

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Explanation header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.accentOrange.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              border: Border(
                left: BorderSide(color: AppTheme.accentOrange, width: 4),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.touch_app,
                      color: AppTheme.accentOrange,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Interactive Exploration',
                      style: AppTheme.headingSmall.copyWith(
                        color: AppTheme.accentOrange,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                LabelRow(
                  labels: [
                    Label(
                      id: 'type_visualization',
                      name: 'Visualization',
                      category: LabelCategory.objectType,
                      color: const Color(0xFFEF5350),
                    ),
                    if (visualizer != null)
                      Label(
                        id: 'viz_$visualizerId',
                        name: visualizer.title,
                        category: LabelCategory.properNoun,
                        color: const Color(0xFFF06292),
                      ),
                  ],
                  chipHeight: 18,
                  fontSize: 9,
                ),
                const SizedBox(height: 8),
                LatexContent(content: explanation),
              ],
            ),
          ),
          // Visualizer widget with enhanced controls
          if (visualizer != null)
            EnhancedVisualizerWrapper(
              title: visualizer.title,
              subtitle: visualizer.subtitle,
              icon: visualizer.icon,
              accentColor: accentColor,
              enablePan: true,
              enableZoom: true,
              builder: (_) => visualizer.builder(context),
            )
          else
            _PlaceholderVisualizerCard(
              id: visualizerId,
              accentColor: accentColor,
            ),
        ],
      ),
    );
  }
}

/// Note block with subtle styling.
class _NoteBlock extends StatelessWidget {
  final String content;

  const _NoteBlock({required this.content});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: Colors.white38, size: 16),
          const SizedBox(width: 8),
          Expanded(child: LatexContent(content: content)),
        ],
      ),
    );
  }
}
