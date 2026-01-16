import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import '../theme/app_theme.dart';

/// Renders markdown-like content with LaTeX support.
class LatexContent extends StatelessWidget {
  final String content;
  final TextStyle? style;

  const LatexContent({super.key, required this.content, this.style});

  @override
  Widget build(BuildContext context) {
    final parts = _parseContent(content);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: parts.map((part) {
        if (part.isDisplayMath) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Math.tex(
                  part.text,
                  textStyle: const TextStyle(fontSize: 18, color: Colors.white),
                  mathStyle: MathStyle.display,
                ),
              ),
            ),
          );
        } else if (part.isInlineMath) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Wrap(children: _parseInlineMath(part.text)),
          );
        } else if (part.isHeader) {
          return Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 8),
            child: Text(
              part.text,
              style: AppTheme.headingSmall.copyWith(
                color: AppTheme.accentOrange,
              ),
            ),
          );
        } else {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: _buildRichText(part.text),
          );
        }
      }).toList(),
    );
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
              isDisplayMath: true,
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
      } else if (trimmed.startsWith('**') && trimmed.endsWith('**')) {
        // Header-like bold
        parts.add(
          _ContentPart(
            trimmed.substring(2, trimmed.length - 2),
            isHeader: true,
          ),
        );
      } else if (trimmed.contains(r'$')) {
        // Line with inline math
        parts.add(_ContentPart(trimmed, isInlineMath: true));
      } else if (trimmed.isNotEmpty) {
        parts.add(_ContentPart(trimmed));
      }
    }

    return parts;
  }

  List<Widget> _parseInlineMath(String text) {
    final widgets = <Widget>[];
    final regex = RegExp(r'\$([^$]+)\$');
    int lastEnd = 0;

    for (final match in regex.allMatches(text)) {
      // Text before math - parse for bold formatting
      if (match.start > lastEnd) {
        final textBefore = text.substring(lastEnd, match.start);
        widgets.add(_buildInlineRichText(textBefore));
      }

      // Math with proper baseline alignment
      widgets.add(
        Baseline(
          baseline: 14,
          baselineType: TextBaseline.alphabetic,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Math.tex(
              match.group(1)!,
              textStyle:
                  style?.copyWith(fontSize: 16) ??
                  const TextStyle(fontSize: 16, color: Colors.white),
              mathStyle: MathStyle.text,
            ),
          ),
        ),
      );

      lastEnd = match.end;
    }

    // Remaining text - parse for bold formatting
    if (lastEnd < text.length) {
      widgets.add(_buildInlineRichText(text.substring(lastEnd)));
    }

    return widgets;
  }

  /// Build inline text with **bold** support
  Widget _buildInlineRichText(String text) {
    final boldRegex = RegExp(r'\*\*(.+?)\*\*');
    final matches = boldRegex.allMatches(text).toList();

    if (matches.isEmpty) {
      return Text(
        text,
        style:
            style?.copyWith(height: 1.6) ??
            AppTheme.bodyLarge.copyWith(height: 1.6, color: Colors.white70),
      );
    }

    final spans = <TextSpan>[];
    int lastEnd = 0;

    for (final match in matches) {
      if (match.start > lastEnd) {
        spans.add(TextSpan(text: text.substring(lastEnd, match.start)));
      }
      spans.add(
        TextSpan(
          text: match.group(1),
          style: (style ?? const TextStyle(color: Colors.white)).copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      );
      lastEnd = match.end;
    }

    if (lastEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastEnd)));
    }

    return RichText(
      text: TextSpan(
        style:
            style?.copyWith(height: 1.6) ??
            AppTheme.bodyLarge.copyWith(height: 1.6, color: Colors.white70),
        children: spans,
      ),
    );
  }

  Widget _buildRichText(String text) {
    // Handle **bold** and basic formatting
    // Use \*\*(.+?)\*\* to match non-greedy (handles multiple bold in one line)
    final boldRegex = RegExp(r'\*\*(.+?)\*\*');
    final matches = boldRegex.allMatches(text).toList();

    if (matches.isEmpty) {
      return Text(
        text,
        style:
            style?.copyWith(height: 1.6) ??
            AppTheme.bodyLarge.copyWith(height: 1.6, color: Colors.white70),
      );
    }

    final spans = <TextSpan>[];
    int lastEnd = 0;

    for (final match in matches) {
      if (match.start > lastEnd) {
        spans.add(TextSpan(text: text.substring(lastEnd, match.start)));
      }
      spans.add(
        TextSpan(
          text: match.group(1),
          style: (style ?? const TextStyle(color: Colors.white)).copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
      );
      lastEnd = match.end;
    }

    if (lastEnd < text.length) {
      spans.add(TextSpan(text: text.substring(lastEnd)));
    }

    return RichText(
      text: TextSpan(
        style:
            style?.copyWith(height: 1.6) ??
            AppTheme.bodyLarge.copyWith(height: 1.6, color: Colors.white70),
        children: spans,
      ),
    );
  }
}

class _ContentPart {
  final String text;
  final bool isDisplayMath;
  final bool isInlineMath;
  final bool isHeader;

  _ContentPart(
    this.text, {
    this.isDisplayMath = false,
    this.isInlineMath = false,
    this.isHeader = false,
  });
}
