import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import '../core/theme/app_theme.dart';

/// Beautiful card for displaying a mathematical formula
class MathFormulaCard extends StatelessWidget {
  final String latex;
  final String title;
  final String? description;
  final String? hint;
  final VoidCallback? onTap;
  final VoidCallback? onTryIt;
  final Color? accentColor;
  final bool expanded;

  const MathFormulaCard({
    super.key,
    required this.latex,
    required this.title,
    this.description,
    this.hint,
    this.onTap,
    this.onTryIt,
    this.accentColor,
    this.expanded = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        decoration: AppTheme.glassCard(borderColor: accentColor),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title
            Text(
              title,
              style: AppTheme.headingSmall.copyWith(
                color: accentColor ?? AppTheme.textPrimary,
              ),
            ),
            const SizedBox(height: 16),

            // LaTeX formula
            Center(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Math.tex(
                  latex,
                  textStyle: const TextStyle(
                    fontSize: 20,
                    color: AppTheme.textPrimary,
                  ),
                  mathStyle: MathStyle.display,
                ),
              ),
            ),

            // Description
            if (description != null) ...[
              const SizedBox(height: 16),
              Text(description!, style: AppTheme.bodyMedium),
            ],

            // Hint (expandable)
            if (hint != null && expanded) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (accentColor ?? AppTheme.accentPurple).withValues(alpha: 
                    0.1,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: (accentColor ?? AppTheme.accentPurple).withValues(alpha: 
                      0.3,
                    ),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lightbulb_outline,
                      size: 18,
                      color: accentColor ?? AppTheme.accentYellow,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        hint!,
                        style: AppTheme.bodyMedium.copyWith(
                          color: AppTheme.textPrimary,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            // Try It button
            if (onTryIt != null) ...[
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onTryIt,
                  icon: Icon(
                    Icons.play_arrow_rounded,
                    color: accentColor ?? AppTheme.accentCyan,
                  ),
                  label: Text(
                    'Visualize',
                    style: TextStyle(
                      color: accentColor ?? AppTheme.accentCyan,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
