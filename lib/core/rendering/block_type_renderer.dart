import 'package:flutter/material.dart';
import '../content/content_models.dart';
import '../labels/label.dart';
import 'label_aware_text.dart';

/// Renders content blocks based on their type with appropriate styling
class BlockTypeRenderer extends StatelessWidget {
  final ContentBlock block;
  final Function(String labelId)? onLabelTap;
  final bool showLabels;

  const BlockTypeRenderer({
    super.key,
    required this.block,
    this.onLabelTap,
    this.showLabels = true,
  });

  @override
  Widget build(BuildContext context) {
    switch (block.type) {
      case BlockType.introduction:
        return _IntroductionBlock(block: block, onLabelTap: onLabelTap);
      case BlockType.explanation:
        return _ExplanationBlock(block: block, onLabelTap: onLabelTap);
      case BlockType.definition:
        return _DefinitionBlock(
          block: block,
          onLabelTap: onLabelTap,
          showLabels: showLabels,
        );
      case BlockType.axiom:
        return _AxiomBlock(
          block: block,
          onLabelTap: onLabelTap,
          showLabels: showLabels,
        );
      case BlockType.theorem:
      case BlockType.proposition:
      case BlockType.corollary:
      case BlockType.lemma:
        return _TheoremLikeBlock(
          block: block,
          onLabelTap: onLabelTap,
          showLabels: showLabels,
        );
      case BlockType.proof:
        return _ProofBlock(block: block, onLabelTap: onLabelTap);
      case BlockType.example:
        return _ExampleBlock(
          block: block,
          onLabelTap: onLabelTap,
          showLabels: showLabels,
        );
      case BlockType.formula:
        return _FormulaBlock(
          block: block,
          onLabelTap: onLabelTap,
          showLabels: showLabels,
        );
      case BlockType.insight:
      case BlockType.intuition:
        return _InsightBlock(
          block: block,
          onLabelTap: onLabelTap,
          showLabels: showLabels,
        );
      case BlockType.visualization:
        return _VisualizationPlaceholder(
          block: block,
          onLabelTap: onLabelTap,
          showLabels: showLabels,
        );
      case BlockType.note:
        return _NoteBlock(block: block, onLabelTap: onLabelTap);
    }
  }
}

/// Base block widget with common styling
class _BaseBlock extends StatelessWidget {
  final ContentBlock block;
  final Color accentColor;
  final IconData icon;
  final Function(String)? onLabelTap;
  final bool showLabels;

  const _BaseBlock({
    required this.block,
    required this.accentColor,
    required this.icon,
    this.onLabelTap,
    this.showLabels = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: accentColor, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.05),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: accentColor, size: 18),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        block.type.displayName,
                        style: TextStyle(
                          color: accentColor.withValues(alpha: 0.7),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                      if (block.title != null)
                        Text(
                          block.title!,
                          style: TextStyle(
                            color: accentColor,
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                    ],
                  ),
                ),
                if (showLabels && block.labels.isNotEmpty)
                  _LabelIndicator(
                    labels: block.allLabels,
                    accentColor: accentColor,
                    onTap: onLabelTap,
                  ),
              ],
            ),
          ),
          // Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: LabelAwareText(
              content: block.content,
              linkColor: accentColor,
              onLabelTap: onLabelTap,
            ),
          ),
          // Researcher info if present
          if (block.researcher != null)
            _ResearcherBadge(researcher: block.researcher!),
        ],
      ),
    );
  }
}

// Specific block type implementations

class _IntroductionBlock extends StatelessWidget {
  final ContentBlock block;
  final Function(String)? onLabelTap;
  const _IntroductionBlock({required this.block, this.onLabelTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF4FC3F7).withValues(alpha: 0.1),
            const Color(0xFF4FC3F7).withValues(alpha: 0.02),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: LabelAwareText(
        content: block.content,
        baseStyle: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          height: 1.7,
        ),
        onLabelTap: onLabelTap,
      ),
    );
  }
}

class _ExplanationBlock extends StatelessWidget {
  final ContentBlock block;
  final Function(String)? onLabelTap;
  const _ExplanationBlock({required this.block, this.onLabelTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: LabelAwareText(content: block.content, onLabelTap: onLabelTap),
    );
  }
}

class _DefinitionBlock extends StatelessWidget {
  final ContentBlock block;
  final Function(String)? onLabelTap;
  final bool showLabels;

  const _DefinitionBlock({
    required this.block,
    this.onLabelTap,
    this.showLabels = true,
  });

  @override
  Widget build(BuildContext context) {
    return _BaseBlock(
      block: block,
      accentColor: const Color(0xFF29B6F6),
      icon: Icons.book,
      onLabelTap: onLabelTap,
      showLabels: showLabels,
    );
  }
}

class _AxiomBlock extends StatelessWidget {
  final ContentBlock block;
  final Function(String)? onLabelTap;
  final bool showLabels;

  const _AxiomBlock({
    required this.block,
    this.onLabelTap,
    this.showLabels = true,
  });

  @override
  Widget build(BuildContext context) {
    return _BaseBlock(
      block: block,
      accentColor: const Color(0xFF26C6DA),
      icon: Icons.foundation,
      onLabelTap: onLabelTap,
      showLabels: showLabels,
    );
  }
}

class _TheoremLikeBlock extends StatelessWidget {
  final ContentBlock block;
  final Function(String)? onLabelTap;
  final bool showLabels;

  const _TheoremLikeBlock({
    required this.block,
    this.onLabelTap,
    this.showLabels = true,
  });

  @override
  Widget build(BuildContext context) {
    return _BaseBlock(
      block: block,
      accentColor: const Color(0xFFAB47BC),
      icon: block.type.icon,
      onLabelTap: onLabelTap,
      showLabels: showLabels,
    );
  }
}

class _ProofBlock extends StatelessWidget {
  final ContentBlock block;
  final Function(String)? onLabelTap;
  const _ProofBlock({required this.block, this.onLabelTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF66BB6A).withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF66BB6A).withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.verified, color: const Color(0xFF66BB6A), size: 16),
              const SizedBox(width: 6),
              Text(
                'Proof',
                style: TextStyle(
                  color: const Color(0xFF66BB6A),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LabelAwareText(
            content: block.content,
            baseStyle: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
              fontStyle: FontStyle.italic,
              height: 1.6,
            ),
            onLabelTap: onLabelTap,
          ),
          Align(
            alignment: Alignment.centerRight,
            child: Text(
              '∎',
              style: TextStyle(color: const Color(0xFF66BB6A), fontSize: 20),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExampleBlock extends StatelessWidget {
  final ContentBlock block;
  final Function(String)? onLabelTap;
  final bool showLabels;

  const _ExampleBlock({
    required this.block,
    this.onLabelTap,
    this.showLabels = true,
  });

  @override
  Widget build(BuildContext context) {
    return _BaseBlock(
      block: block,
      accentColor: const Color(0xFF8BC34A),
      icon: Icons.edit,
      onLabelTap: onLabelTap,
      showLabels: showLabels,
    );
  }
}

class _FormulaBlock extends StatelessWidget {
  final ContentBlock block;
  final Function(String)? onLabelTap;
  final bool showLabels;

  const _FormulaBlock({
    required this.block,
    this.onLabelTap,
    this.showLabels = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFA726).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border(
          left: BorderSide(color: const Color(0xFFFFA726), width: 4),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.functions, color: const Color(0xFFFFA726), size: 18),
              const SizedBox(width: 8),
              if (block.title != null)
                Expanded(
                  child: Text(
                    block.title!,
                    style: const TextStyle(
                      color: Color(0xFFFFA726),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          LabelAwareText(
            content: block.content,
            mathColor: const Color(0xFFFFA726),
            onLabelTap: onLabelTap,
          ),
        ],
      ),
    );
  }
}

class _InsightBlock extends StatelessWidget {
  final ContentBlock block;
  final Function(String)? onLabelTap;
  final bool showLabels;

  const _InsightBlock({
    required this.block,
    this.onLabelTap,
    this.showLabels = true,
  });

  @override
  Widget build(BuildContext context) {
    final isIntuition = block.type == BlockType.intuition;
    final color = isIntuition
        ? const Color(0xFFFF7043)
        : const Color(0xFFFFCA28);

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withValues(alpha: 0.15),
            color.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isIntuition ? Icons.emoji_objects : Icons.psychology,
                color: color,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                isIntuition ? 'Intuition' : 'Insight',
                style: TextStyle(color: color, fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 12),
          LabelAwareText(content: block.content, onLabelTap: onLabelTap),
        ],
      ),
    );
  }
}

class _VisualizationPlaceholder extends StatelessWidget {
  final ContentBlock block;
  final Function(String)? onLabelTap;
  final bool showLabels;

  const _VisualizationPlaceholder({
    required this.block,
    this.onLabelTap,
    this.showLabels = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFEF5350).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFEF5350).withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.insights, color: Color(0xFFEF5350), size: 18),
              const SizedBox(width: 8),
              const Text(
                'Interactive Visualization',
                style: TextStyle(
                  color: Color(0xFFEF5350),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (block.visualizerId != null)
                Text(
                  block.visualizerId!,
                  style: TextStyle(color: Colors.white38, fontSize: 11),
                ),
            ],
          ),
          const SizedBox(height: 12),
          LabelAwareText(
            content: block.content,
            linkColor: const Color(0xFFEF5350),
            onLabelTap: onLabelTap,
          ),
          const SizedBox(height: 12),
          // Placeholder for actual visualizer
          Container(
            height: 200,
            decoration: BoxDecoration(
              color: const Color(0xFF1A1A2E),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white12),
            ),
            child: const Center(
              child: Text(
                'Visualizer loads here',
                style: TextStyle(color: Colors.white38),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoteBlock extends StatelessWidget {
  final ContentBlock block;
  final Function(String)? onLabelTap;
  const _NoteBlock({required this.block, this.onLabelTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline, color: Colors.white38, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: LabelAwareText(
              content: block.content,
              baseStyle: const TextStyle(
                color: Colors.white54,
                fontSize: 13,
                fontStyle: FontStyle.italic,
              ),
              onLabelTap: onLabelTap,
            ),
          ),
        ],
      ),
    );
  }
}

// Helper widgets

class _LabelIndicator extends StatelessWidget {
  final List<Label> labels;
  final Color accentColor;
  final Function(String)? onTap;

  const _LabelIndicator({
    required this.labels,
    required this.accentColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: labels.map((l) => l.name).join(', '),
      child: GestureDetector(
        onTap: () {
          if (onTap != null && labels.isNotEmpty) {
            onTap!(labels.first.id);
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.label_outline, size: 12, color: accentColor),
              const SizedBox(width: 2),
              Text(
                '${labels.length}',
                style: TextStyle(color: accentColor, fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResearcherBadge extends StatelessWidget {
  final ResearcherInfo researcher;

  const _ResearcherBadge({required this.researcher});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFBA68C8).withValues(alpha: 0.1),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(12)),
      ),
      child: Row(
        children: [
          const Icon(Icons.person, color: Color(0xFFBA68C8), size: 16),
          const SizedBox(width: 8),
          Text(
            researcher.name,
            style: const TextStyle(
              color: Color(0xFFBA68C8),
              fontWeight: FontWeight.w500,
            ),
          ),
          if (researcher.lifeSpan.isNotEmpty) ...[
            const SizedBox(width: 6),
            Text(
              researcher.lifeSpan,
              style: TextStyle(
                color: const Color(0xFFBA68C8).withValues(alpha: 0.7),
                fontSize: 12,
              ),
            ),
          ],
          const Spacer(),
          if (researcher.awards.isNotEmpty)
            Icon(Icons.emoji_events, color: const Color(0xFFFFD700), size: 16),
        ],
      ),
    );
  }
}
