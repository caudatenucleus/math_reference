import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:markdown/markdown.dart' as md;
import 'package:math_reference/core/theme/app_theme.dart';
import 'package:math_reference/screens/library/library_controller.dart';
import 'package:math_reference/screens/napkin/data/napkin_data.dart';
import 'package:math_reference/screens/visualizations/visualization_registry.dart';
import 'package:math_reference/screens/library/library_search_results.dart';
import 'package:math_reference/screens/library/widgets/library_pills.dart';
import 'package:provider/provider.dart';

class LibraryContentArea extends StatelessWidget {
  const LibraryContentArea({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<LibraryController>();
    final hasActiveSearchOrFilters =
        controller.searchQuery.isNotEmpty ||
        controller.activeTypeFilters.isNotEmpty ||
        controller.activeSubjectFilters.isNotEmpty;

    // 1. If search is active or in Labels mode (discovery mode), show results
    // This allows the grid to appear when auto-filtering on switch,
    // and the footer handles returning to the section.
    if (hasActiveSearchOrFilters ||
        controller.viewMode == LibraryViewMode.labels) {
      return const LibrarySearchResultsList();
    }

    // 2. If a section is selected (Reader Mode)
    if (controller.selectedSection != null) {
      return _SectionDetailView(section: controller.selectedSection!);
    }

    // 3. Empty State (JetBrains style blank area)
    return Container(
      color: const Color(0xFF1E1F22),
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.auto_stories, size: 48, color: Color(0xFF3C3F41)),
            SizedBox(height: 16),
            Text(
              "Select a section to view content",
              style: TextStyle(color: Colors.white30, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionDetailView extends StatelessWidget {
  final NapkinSection section;
  const _SectionDetailView({required this.section});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Toolbar
        Container(
          height: 36,
          color: const Color(0xFF2B2D31),
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                InkWell(
                  onTap: () => context.read<LibraryController>().closeSection(),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.arrow_back, size: 14, color: Colors.white54),
                      SizedBox(width: 4),
                      Text(
                        "Back",
                        style: TextStyle(color: Colors.white54, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                _SectionTitle(title: section.title),
                const SizedBox(width: 12),
                // Chapter Pill in header
                LabelPill(
                  label: context
                      .read<LibraryController>()
                      .getLabelsFor(
                        section,
                        section.blocks?.first ?? const ContentBlock.theory(''),
                      )
                      .first,
                  color: LibraryController.getSubjectColor(
                    context
                        .read<LibraryController>()
                        .getLabelsFor(
                          section,
                          section.blocks?.first ??
                              const ContentBlock.theory(''),
                        )
                        .first,
                  ),
                ),
                const SizedBox(width: 16),
              ],
            ),
          ),
        ),
        Divider(height: 1, color: Colors.white.withValues(alpha: 0.1)),

        // Reader
        Expanded(
          child: Container(
            color: const Color(0xFF1E1F22), // Editor BG
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: section.blocks?.length ?? 1,
              itemBuilder: (context, index) {
                if (section.blocks == null) {
                  return Text(
                    section.content,
                    style: const TextStyle(
                      color: Color(0xFFA9B7C6),
                      fontFamily: 'JetBrains Mono',
                      fontSize: 13,
                    ),
                  );
                }
                return _BlockWidget(block: section.blocks![index]);
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 300),
      child: Text(
        title,
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _BlockWidget extends StatelessWidget {
  final ContentBlock block;
  const _BlockWidget({required this.block});

  @override
  Widget build(BuildContext context) {
    final String label = block.label;
    final bool isVisualizer = block.type == BlockType.visualizer;

    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Standardized Block Header (Label)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _buildBlockIcon(block.type),
                    const SizedBox(width: 8),
                    Text(
                      label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      block.type.name.toUpperCase(),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.2),
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                // Multi-Label Pills
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: context
                      .read<LibraryController>()
                      .getLabelsFor(
                        context.read<LibraryController>().selectedSection!,
                        block,
                      )
                      .map((l) => LabelPill(label: l, color: getPillColor(l)))
                      .toList(),
                ),
              ],
            ),
          ),

          if (isVisualizer) ...[
            // Render the Actual Interactive Widget
            VisualizationRegistry().getVisualizer(block.visualizerId ?? ""),

            // Caption / Explanation
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: Color(0xFF2B2D31),
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(8),
                  bottomRight: Radius.circular(8),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: AppTheme.accentGreen,
                    size: 16,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      block.content,
                      style: const TextStyle(
                        color: AppTheme.accentGreen,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ] else ...[
            LayoutBuilder(
              builder: (context, constraints) {
                return _MarkdownMathText(
                  content: block.content,
                  type: block.type,
                  maxWidth: constraints.maxWidth,
                );
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBlockIcon(BlockType type) {
    IconData icon;
    Color color;

    switch (type) {
      case BlockType.visualizer:
        icon = Icons.auto_graph;
        color = AppTheme.accentPurple;
      case BlockType.definition:
        icon = Icons.description_outlined;
        color = AppTheme.accentCyan;
      case BlockType.theorem:
        icon = Icons.verified_outlined;
        color = AppTheme.accentGreen;
      case BlockType.example:
        icon = Icons.lightbulb_outline;
        color = AppTheme.accentYellow;
      case BlockType.note:
        icon = Icons.info_outline;
        color = Colors.grey;
      case BlockType.theory:
        icon = Icons.article_outlined;
        color = Colors.white54;
    }

    return Icon(icon, size: 16, color: color.withValues(alpha: 0.8));
  }
}

class _MarkdownMathText extends StatelessWidget {
  final String content;
  final BlockType type;
  final double maxWidth;

  const _MarkdownMathText({
    required this.content,
    required this.type,
    required this.maxWidth,
  });

  @override
  Widget build(BuildContext context) {
    // Basic Markdown styling
    final baseStyle = TextStyle(
      color: type == BlockType.note ? Colors.grey[400] : Colors.white70,
      fontSize: 14,
      height: 1.5,
    );

    return MarkdownBody(
      data: _processContent(content),
      selectable: true,
      styleSheet: MarkdownStyleSheet(
        p: baseStyle,
        strong: baseStyle.copyWith(
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        em: baseStyle.copyWith(fontStyle: FontStyle.italic),
        h1: const TextStyle(
          fontSize: 20,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
        h2: const TextStyle(
          fontSize: 18,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
        h3: const TextStyle(
          fontSize: 16,
          color: Colors.white,
          fontWeight: FontWeight.bold,
        ),
        blockquote: const TextStyle(
          color: Colors.grey,
          fontStyle: FontStyle.italic,
        ),
        blockquoteDecoration: const BoxDecoration(
          border: Border(left: BorderSide(color: Colors.grey, width: 2)),
        ),
        code: const TextStyle(
          fontFamily: 'JetBrains Mono',
          backgroundColor: Color(0xFF2B2D31),
        ),
        codeblockDecoration: BoxDecoration(
          color: const Color(0xFF2B2D31),
          borderRadius: BorderRadius.circular(4),
        ),
      ),
      builders: {
        'code': _CodeElementBuilder(),
        'latex': _LatexElementBuilder(
          maxWidth: maxWidth,
        ), // For inline math if we use it
      },
      extensionSet: md.ExtensionSet(
        [
          const md.FencedCodeBlockSyntax(),
          // We do NOT use block syntax for $$ here, because we preprocess it!
          // But we can leave it if we want to support both.
          // Let's rely on preprocessing for stability.
        ],
        [
          md.EmojiSyntax(),
          _LatexInlineSyntax(), // Keep inline syntax for $...$
        ],
      ),
    );
  }

  // Pre-process content: Convert $$...$$ to ```latex ... ```
  String _processContent(String raw) {
    // 1. Replace block math $$...$$ with fenced code blocks
    // Note: We use a specific language tag 'latex' to identify it later.
    // The regex captures content between $$ and $$
    final processed = raw.replaceAllMapped(
      RegExp(r'\$\$([\s\S]*?)\$\$', multiLine: true),
      (match) {
        final content = match.group(1) ?? "";
        return '\n```latex\n$content\n```\n';
      },
    );
    return processed;
  }
}

// --- Builders ---

class _CodeElementBuilder extends MarkdownElementBuilder {
  @override
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    // If we find a code block
    if (element.tag == 'code') {
      // Check for language class
      // flutter_markdown doesn't easily expose the language class in the element text
      // directly if it's inside a 'pre'.
      // But typically: <pre><code class="language-latex">...</code></pre>

      // However, MarkdownBody passes the CODE element here.
      // We need to check if the text contents should be treated as math.
      // Preprocessing made it ```latex ... ```.

      // Actually, flutter_markdown's 'code' builder sometimes receives the content.
      // Detecting language here is tricky without the parent 'pre' context or attributes.
      // BUT, let's look at the attributes.

      final language = element.attributes['class']; // e.g. "language-latex"
      if (language == 'language-latex') {
        return _renderMath(element.textContent, preferredStyle);
      }
    }
    return null; // Fallback to default code rendering
  }

  Widget _renderMath(String content, TextStyle? style) {
    try {
      return Container(
        width: double.infinity, // Block width
        padding: const EdgeInsets.all(8),
        color: Colors.transparent,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Math.tex(
            content.trim(),
            textStyle: style?.copyWith(fontSize: 16),
            mathStyle: MathStyle.display,
            onErrorFallback: (err) => Text(
              "Error: \$$content\$",
              style: style?.copyWith(color: Colors.red),
            ),
          ),
        ),
      );
    } catch (e) {
      return Text("Math Error", style: style);
    }
  }
}

// Inline Syntax for $...$
class _LatexInlineSyntax extends md.InlineSyntax {
  _LatexInlineSyntax() : super(r'\$((?:\\.|[^$])*)\$');

  @override
  bool onMatch(md.InlineParser parser, Match match) {
    final raw = match.group(1);
    if (raw == null) return false;

    // Tag it as 'latex' so our builder picks it up
    final element = md.Element.text('latex', raw);
    parser.addNode(element);
    return true;
  }
}

class _LatexElementBuilder extends MarkdownElementBuilder {
  final double maxWidth;
  _LatexElementBuilder({required this.maxWidth});

  @override
  Widget? visitElementAfter(md.Element element, TextStyle? preferredStyle) {
    final text = element.textContent;
    try {
      // Inline math needs to be constrained to avoid overflowing the paragraph
      return Container(
        constraints: BoxConstraints(maxWidth: maxWidth > 0 ? maxWidth : 300),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Math.tex(
            text,
            textStyle: preferredStyle,
            mathStyle: MathStyle.text, // Inline
            onErrorFallback: (err) => Text(
              '\$$text\$',
              style: preferredStyle?.copyWith(color: Colors.red),
            ),
          ),
        ),
      );
    } catch (e) {
      return Text('\$$text\$', style: preferredStyle);
    }
  }
}
