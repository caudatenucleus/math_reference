import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import '../labels/label.dart';

/// Renders text content with:
/// - LaTeX math (inline $...$ and display $$...$$)
/// - Bold text (**...**)
/// - Clickable concept labels [[label:id|display text]]
/// - Italic text (*...*)
/// - Code text (`...`)
class LabelAwareText extends StatelessWidget {
  final String content;
  final TextStyle? baseStyle;
  final Color? mathColor;
  final Color? linkColor;
  final Function(String labelId)? onLabelTap;
  final double mathFontSize;

  const LabelAwareText({
    super.key,
    required this.content,
    this.baseStyle,
    this.mathColor,
    this.linkColor,
    this.onLabelTap,
    this.mathFontSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    final defaultStyle =
        baseStyle ??
        const TextStyle(color: Colors.white70, fontSize: 15, height: 1.6);

    final effectiveLinkColor = linkColor ?? const Color(0xFF4FC3F7);
    final effectiveMathColor = mathColor ?? Colors.white;

    final parts = _parseContent(content);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: parts.map((part) {
        switch (part.type) {
          case _PartType.displayMath:
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Math.tex(
                    part.text,
                    textStyle: TextStyle(
                      fontSize: mathFontSize + 2,
                      color: effectiveMathColor,
                    ),
                    mathStyle: MathStyle.display,
                  ),
                ),
              ),
            );

          case _PartType.text:
          case _PartType.inlineMath:
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: _buildRichLine(
                part.text,
                defaultStyle,
                effectiveMathColor,
                effectiveLinkColor,
              ),
            );
        }
      }).toList(),
    );
  }

  Widget _buildRichLine(
    String text,
    TextStyle baseStyle,
    Color mathColor,
    Color linkColor,
  ) {
    // Check if line has inline math
    if (text.contains(r'$')) {
      return Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: _parseInlineMath(text, baseStyle, mathColor, linkColor),
      );
    }

    // No math, parse for formatting
    return RichText(
      text: TextSpan(
        style: baseStyle,
        children: _parseFormattedText(text, baseStyle, linkColor),
      ),
    );
  }

  List<Widget> _parseInlineMath(
    String text,
    TextStyle baseStyle,
    Color mathColor,
    Color linkColor,
  ) {
    final widgets = <Widget>[];
    final regex = RegExp(r'\$([^$]+)\$');
    int lastEnd = 0;

    for (final match in regex.allMatches(text)) {
      // Text before math
      if (match.start > lastEnd) {
        final textBefore = text.substring(lastEnd, match.start);
        widgets.add(
          RichText(
            text: TextSpan(
              style: baseStyle,
              children: _parseFormattedText(textBefore, baseStyle, linkColor),
            ),
          ),
        );
      }

      // Inline math
      widgets.add(
        Baseline(
          baseline: 14,
          baselineType: TextBaseline.alphabetic,
          child: Math.tex(
            match.group(1)!,
            textStyle: TextStyle(fontSize: mathFontSize, color: mathColor),
            mathStyle: MathStyle.text,
          ),
        ),
      );

      lastEnd = match.end;
    }

    // Remaining text
    if (lastEnd < text.length) {
      final remaining = text.substring(lastEnd);
      widgets.add(
        RichText(
          text: TextSpan(
            style: baseStyle,
            children: _parseFormattedText(remaining, baseStyle, linkColor),
          ),
        ),
      );
    }

    return widgets;
  }

  List<TextSpan> _parseFormattedText(
    String text,
    TextStyle baseStyle,
    Color linkColor,
  ) {
    final spans = <TextSpan>[];

    // Combined regex for all formatting
    // Matches: [[label:id|text]], **bold**, *italic*, `code`
    final regex = RegExp(
      r'\[\[label:([^\]|]+)\|([^\]]+)\]\]|' // [[label:id|text]]
      r'\*\*(.+?)\*\*|' // **bold**
      r'\*([^*]+)\*|' // *italic*
      r'`([^`]+)`', // `code`
    );

    int lastEnd = 0;

    for (final match in regex.allMatches(text)) {
      // Plain text before match
      if (match.start > lastEnd) {
        spans.add(TextSpan(text: text.substring(lastEnd, match.start)));
      }

      if (match.group(1) != null && match.group(2) != null) {
        // [[label:id|display]] - Clickable label
        final labelId = match.group(1)!;
        final displayText = match.group(2)!;
        spans.add(
          TextSpan(
            text: displayText,
            style: TextStyle(
              color: linkColor,
              decoration: TextDecoration.underline,
              decorationColor: linkColor.withValues(alpha: 0.5),
            ),
            recognizer: TapGestureRecognizer()
              ..onTap = () => onLabelTap?.call(labelId),
          ),
        );
      } else if (match.group(3) != null) {
        // **bold**
        spans.add(
          TextSpan(
            text: match.group(3),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        );
      } else if (match.group(4) != null) {
        // *italic*
        spans.add(
          TextSpan(
            text: match.group(4),
            style: const TextStyle(fontStyle: FontStyle.italic),
          ),
        );
      } else if (match.group(5) != null) {
        // `code`
        spans.add(
          TextSpan(
            text: match.group(5),
            style: TextStyle(
              fontFamily: 'monospace',
              backgroundColor: Colors.white.withValues(alpha: 0.1),
              color: const Color(0xFFFFB74D),
            ),
          ),
        );
      }

      lastEnd = match.end;
    }

    // Remaining text
    if (lastEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastEnd)));
    }

    // If no matches, return the whole text
    if (spans.isEmpty) {
      return [TextSpan(text: text)];
    }

    return spans;
  }

  List<_ContentPart> _parseContent(String content) {
    final parts = <_ContentPart>[];
    final lines = content.split('\n');

    bool inDisplayMath = false;
    StringBuffer displayMathBuffer = StringBuffer();

    for (final line in lines) {
      final trimmed = line.trim();

      if (trimmed.startsWith(r'$$')) {
        if (inDisplayMath) {
          // End of display math
          parts.add(
            _ContentPart(
              displayMathBuffer.toString().trim(),
              _PartType.displayMath,
            ),
          );
          displayMathBuffer.clear();
          inDisplayMath = false;
        } else {
          // Start of display math
          inDisplayMath = true;
          if (trimmed.length > 2) {
            displayMathBuffer.writeln(trimmed.substring(2));
          }
        }
      } else if (inDisplayMath) {
        displayMathBuffer.writeln(trimmed);
      } else if (trimmed.isNotEmpty) {
        // Check if line has inline math
        final type = trimmed.contains(r'$')
            ? _PartType.inlineMath
            : _PartType.text;
        parts.add(_ContentPart(trimmed, type));
      }
    }

    return parts;
  }
}

enum _PartType { text, inlineMath, displayMath }

class _ContentPart {
  final String text;
  final _PartType type;

  _ContentPart(this.text, this.type);
}

/// Widget that renders a content block with appropriate styling
class ContentBlockRenderer extends StatelessWidget {
  final String content;
  final String? title;
  final IconData? icon;
  final Color accentColor;
  final List<Label> labels;
  final Function(String labelId)? onLabelTap;
  final bool showLabels;

  const ContentBlockRenderer({
    super.key,
    required this.content,
    this.title,
    this.icon,
    required this.accentColor,
    this.labels = const [],
    this.onLabelTap,
    this.showLabels = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border(left: BorderSide(color: accentColor, width: 4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null || icon != null) ...[
            Row(
              children: [
                if (icon != null) ...[
                  Icon(icon, color: accentColor, size: 18),
                  const SizedBox(width: 8),
                ],
                if (title != null)
                  Expanded(
                    child: Text(
                      title!,
                      style: TextStyle(
                        color: accentColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                if (showLabels && labels.isNotEmpty)
                  _ExpandableLabels(labels: labels, onLabelTap: onLabelTap),
              ],
            ),
            const SizedBox(height: 12),
          ],
          LabelAwareText(
            content: content,
            linkColor: accentColor,
            onLabelTap: onLabelTap,
          ),
        ],
      ),
    );
  }
}

/// Expandable labels chip display
class _ExpandableLabels extends StatefulWidget {
  final List<Label> labels;
  final Function(String labelId)? onLabelTap;

  const _ExpandableLabels({required this.labels, this.onLabelTap});

  @override
  State<_ExpandableLabels> createState() => _ExpandableLabelsState();
}

class _ExpandableLabelsState extends State<_ExpandableLabels> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    if (widget.labels.isEmpty) return const SizedBox.shrink();

    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _expanded ? Icons.expand_less : Icons.label_outline,
              size: 16,
              color: Colors.white54,
            ),
            if (_expanded)
              ...widget.labels
                  .take(5)
                  .map(
                    (label) => Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: _LabelChip(
                        label: label,
                        onTap: () => widget.onLabelTap?.call(label.id),
                      ),
                    ),
                  )
            else
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  '${widget.labels.length}',
                  style: const TextStyle(color: Colors.white54, fontSize: 12),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Small label chip for display
class _LabelChip extends StatelessWidget {
  final Label label;
  final VoidCallback? onTap;

  const _LabelChip({required this.label, this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: label.color.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: label.color.withValues(alpha: 0.5)),
        ),
        child: Text(
          label.name,
          style: TextStyle(
            color: label.color,
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
