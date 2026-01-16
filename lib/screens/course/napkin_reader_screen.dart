import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import 'modules/phase1_groups/cayley_graph_visualizer.dart';
import 'modules/phase4_rings/ring_visualizer.dart';
import 'modules/phase1_groups/s3_visualizer.dart';
import 'modules/phase1_groups/bijection_visualizer.dart';
import 'modules/phase1_groups/isomorphism_visualizer.dart';
import 'modules/phase1_groups/subgroup_visualizer.dart';
import 'modules/phase1_groups/coset_visualizer.dart';
import 'modules/phase1_groups/group_presentation_visualizer.dart';
import 'modules/phase1_groups/small_group_explorer.dart';
import 'widgets/quiz_widget.dart';

class NapkinReaderScreen extends StatelessWidget {
  final String content;

  const NapkinReaderScreen({super.key, required this.content});

  @override
  Widget build(BuildContext context) {
    // Parse the content string into a list of widgets
    final widgets = _parseContent(context, content);

    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      body: SafeArea(
        child: Column(
          children: [
            // Custom App Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.surfaceDark,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text("Napkin Reader", style: AppTheme.headingSmall),
                ],
              ),
            ),

            // Content List
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                children: widgets,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _parseContent(BuildContext context, String rawContent) {
    final List<Widget> widgets = [];
    final lines = rawContent.split('\n');

    bool inCodeBlock = false;
    String codeBuffer = "";

    for (String line in lines) {
      String trimmed = line.trim();

      if (trimmed.isEmpty) continue;

      // Handle Visualizer Injection
      if (trimmed.startsWith('<!-- VISUALIZER:')) {
        final key = trimmed
            .replaceAll('<!-- VISUALIZER:', '')
            .replaceAll('-->', '')
            .trim();
        widgets.add(_buildVisualizer(key));
        continue;
      }

      // Handle Quiz Injection
      if (trimmed.startsWith('<!-- QUIZ:')) {
        final key = trimmed
            .replaceAll('<!-- QUIZ:', '')
            .replaceAll('-->', '')
            .trim();
        widgets.add(_buildQuiz(key));
        continue;
      }

      // Handle Code Blocks
      if (trimmed.startsWith('<pre><code>')) {
        inCodeBlock = true;
        codeBuffer = '${trimmed.replaceAll('<pre><code>', '')}\n';
        // If single line code block
        if (trimmed.endsWith('</code></pre>')) {
          codeBuffer = trimmed
              .replaceAll('<pre><code>', '')
              .replaceAll('</code></pre>', '');
          widgets.add(_buildCodeBlock(codeBuffer));
          inCodeBlock = false;
          codeBuffer = "";
        }
        continue;
      }

      if (inCodeBlock) {
        if (trimmed.endsWith('</code></pre>')) {
          codeBuffer += trimmed.replaceAll('</code></pre>', '');
          widgets.add(_buildCodeBlock(codeBuffer));
          inCodeBlock = false;
          codeBuffer = "";
        } else {
          codeBuffer += "$line\n";
        }
        continue;
      }

      // Handle Headers
      if (trimmed.startsWith('<h2>')) {
        final text = _stripTags(trimmed);
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 32, bottom: 16),
            child: Text(text, style: AppTheme.headingMedium),
          ),
        );
      }
      // Handle Section Headers
      else if (trimmed.startsWith('<p><strong>§')) {
        final text = _stripTags(trimmed);
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 24, bottom: 12),
            child: Text(
              text,
              style: AppTheme.headingSmall.copyWith(color: AppTheme.accentCyan),
            ),
          ),
        );
      }
      // Handle Definitions/Theorems (Concepts)
      else if (trimmed.contains('<strong>Definition') ||
          trimmed.contains('<strong>Theorem') ||
          trimmed.contains('<strong>Fact') ||
          trimmed.contains('<strong>Proposition') ||
          trimmed.contains('<strong>Lemma')) {
        // Bold the label, regular the rest
        // Simple parsing: split by </td>
        final parts = trimmed.split('</strong>');
        if (parts.length > 1) {
          final label = _stripTags(parts[0]);
          final body = _stripTags(parts.sublist(1).join(''));

          widgets.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: RichText(
                text: TextSpan(
                  style: AppTheme.bodyMedium,
                  children: [
                    TextSpan(
                      text: "$label ",
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppTheme.accentOrange,
                      ),
                    ),
                    TextSpan(text: body),
                  ],
                ),
              ),
            ),
          );
        } else {
          widgets.add(
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(_stripTags(trimmed), style: AppTheme.bodyMedium),
            ),
          );
        }
      }
      // Handle Example Headers (Simple Heuristic)
      else if (trimmed.contains('Example') && trimmed.contains('strong')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 4),
            child: Text(
              _stripTags(trimmed),
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontSize: 16,
              ),
            ),
          ),
        );
      }
      // Handle Lists
      else if (trimmed.startsWith('<li>')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(left: 16, bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "• ",
                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 16),
                ),
                Expanded(
                  child: Text(
                    _stripTags(trimmed),
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }
      // Standard Paragraphs
      else if (trimmed.startsWith('<p>')) {
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              _stripTags(trimmed),
              style: AppTheme.bodyMedium.copyWith(
                height: 1.5,
                color: Colors.white70,
              ),
            ),
          ),
        );
      }
    }
    return widgets;
  }

  String _stripTags(String html) {
    return html.replaceAll(RegExp(r'<[^>]*>'), '').trim();
  }

  Widget _buildCodeBlock(String code) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white10),
      ),
      child: Text(
        code.trim(),
        style: const TextStyle(
          fontFamily: 'monospace',
          fontSize: 13,
          color: AppTheme.textSecondary,
        ),
      ),
    );
  }

  Widget _buildVisualizer(String key) {
    switch (key) {
      case 'CAYLEY_GRAPH_Z':
      case 'CAYLEY_Z4':
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: SizedBox(height: 600, child: CayleyGraphVisualizer()),
        );
      case 'S3_TRIANGLE':
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: SizedBox(height: 500, child: S3Visualizer()),
        );
      case 'RING_ZN':
      case 'RING_Z5':
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: SizedBox(height: 600, child: RingVisualizer()),
        );
      case 'BIJECTION_Z7':
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: SizedBox(height: 650, child: BijectionVisualizer()),
        );
      case 'SUBGROUP_Z12':
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: SizedBox(height: 450, child: SubgroupVisualizer()),
        );
      case 'COSET_VISUALIZER':
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: SizedBox(height: 500, child: CosetVisualizer()),
        );
      case 'SMALL_GROUP_EXPLORER':
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: SizedBox(height: 500, child: SmallGroupExplorer()),
        );
      case 'ISOMORPHISM_Z6_Z7':
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: SizedBox(height: 550, child: IsomorphismVisualizer()),
        );
      case 'GROUP_PRESENTATION_D4':
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: SizedBox(
            height: 500,
            child: GroupPresentationVisualizer(preset: "D4"),
          ),
        );
      case 'GROUP_PRESENTATION_Q8':
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: SizedBox(
            height: 500,
            child: GroupPresentationVisualizer(preset: "Q8"),
          ),
        );
      case 'GROUP_PRESENTATION_S3':
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: SizedBox(
            height: 500,
            child: GroupPresentationVisualizer(preset: "S3"),
          ),
        );
      case 'GROUP_PRESENTATION_Z6':
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: SizedBox(
            height: 400,
            child: GroupPresentationVisualizer(preset: "Z6"),
          ),
        );
      case 'GROUP_PRESENTATION_V4':
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: SizedBox(
            height: 400,
            child: GroupPresentationVisualizer(preset: "V4"),
          ),
        );
      case 'GROUP_PRESENTATION_Z8':
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: SizedBox(
            height: 400,
            child: GroupPresentationVisualizer(preset: "Z8"),
          ),
        );
      case 'GROUP_PRESENTATION_D5':
        return const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: SizedBox(
            height: 550,
            child: GroupPresentationVisualizer(preset: "D5"),
          ),
        );
      default:
        return Container(
          padding: const EdgeInsets.all(16),
          color: Colors.red.withAlpha(50),
          child: Text(
            "Unknown Visualizer: $key",
            style: const TextStyle(color: Colors.red),
          ),
        );
    }
  }

  // Added _buildQuiz method
  Widget _buildQuiz(String key) {
    switch (key) {
      case 'LAGRANGE_QUIZ':
        return const QuizWidget(
          question:
              "If a group G has order 20, which of the following CANNOT be the order of a subgroup H?",
          options: ["1", "2", "4", "5", "6", "10", "20"],
          correctIndex: 4, // "6"
          explanation:
              "By Lagrange's Theorem, |H| must divide |G|. Since 6 does not divide 20, no subgroup of order 6 can exist.",
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
