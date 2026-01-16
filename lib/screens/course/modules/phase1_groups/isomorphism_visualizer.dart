import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';

class IsomorphismVisualizer extends StatefulWidget {
  const IsomorphismVisualizer({super.key});

  @override
  State<IsomorphismVisualizer> createState() => _IsomorphismVisualizerState();
}

class _IsomorphismVisualizerState extends State<IsomorphismVisualizer> {
  // Domain: Z/6Z (Additive)
  final List<int> domain = [0, 1, 2, 3, 4, 5];

  // Codomain: (Z/7Z)x (Multiplicative)
  // We will generate these dynamically or map them.

  bool _showMapping = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accentPurple.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Isomorphism Map",
                        style: AppTheme.headingSmall.copyWith(fontSize: 18),
                      ),
                      const SizedBox(height: 4),
                      RichText(
                        text: TextSpan(
                          style: AppTheme.bodyMedium.copyWith(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                          ),
                          children: [
                            const TextSpan(text: "Map "),
                            TextSpan(
                              text: "\u03C6: Z/6Z \u2192 (Z/7Z)\u00D7",
                              style: TextStyle(
                                color: AppTheme.accentPurple,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const TextSpan(text: " via "),
                            TextSpan(
                              text: "a \u21A6 3\u1D43 (mod 7)",
                              style: const TextStyle(
                                fontFamily: 'monospace',
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: _showMapping,
                  onChanged: (val) => setState(() => _showMapping = val),
                  activeThumbColor: AppTheme.accentPurple,
                ),
              ],
            ),
          ),

          // Fixed height for scroll compatibility
          SizedBox(
            height: 350,
            child: Row(
              children: [
                // Domain Column (Z/6Z)
                Expanded(
                  child: _buildGroupColumn("Z/6Z (+)", domain, isDomain: true),
                ),

                // Connections
                Expanded(
                  flex: 2,
                  child: CustomPaint(
                    size: Size.infinite,
                    painter: _IsoPainter(
                      showMapping: _showMapping,
                      color: AppTheme.accentPurple,
                    ),
                  ),
                ),

                // Codomain Column ((Z/7Z)x)
                Expanded(
                  child: _buildGroupColumn("(Z/7Z)\u00D7 (\u00B7)", [
                    1,
                    2,
                    3,
                    4,
                    5,
                    6,
                  ], isDomain: false),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              _showMapping
                  ? "Every element maps uniquely.\nOperation is preserved: \u03C6(a+b) = \u03C6(a) \u00B7 \u03C6(b)"
                  : "Toggle switch to reveal the isomorphism.",
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.textSecondary,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupColumn(
    String title,
    List<int> items, {
    required bool isDomain,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white70,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        ...items.map(
          (e) => Container(
            margin: const EdgeInsets.symmetric(vertical: 8),
            height: 36,
            width: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isDomain ? AppTheme.surfaceDark : AppTheme.surfaceDark,
              borderRadius: BorderRadius.circular(8), // Square-ish for groups
              border: Border.all(
                color: isDomain
                    ? AppTheme.accentPurple.withValues(alpha: 0.5)
                    : Colors.white24,
              ),
            ),
            child: Text(
              "$e",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _IsoPainter extends CustomPainter {
  final bool showMapping;
  final Color color;

  _IsoPainter({required this.showMapping, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (!showMapping) return;

    final paint = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Hardcoded logic for 6 items 0..5 on left, 1..6 on right
    // Domain: 0, 1, 2, 3, 4, 5
    // Codomain: 1, 2, 3, 4, 5, 6
    // Map: 3^a mod 7
    // 0 -> 1
    // 1 -> 3
    // 2 -> 2
    // 3 -> 6
    // 4 -> 4
    // 5 -> 5

    final map = {0: 1, 1: 3, 2: 2, 3: 6, 4: 4, 5: 5};

    // Positions - adjusted for header at top
    final n = 6;
    final itemHeight = 36.0 + 16.0; // item height + margin
    // Center the items vertically, accounting for group title text
    final startY = (size.height - n * itemHeight) / 2 + 36.0 / 2 + 24.0;

    map.forEach((domainVal, codomainVal) {
      // Domain index is just domainVal (0..5)
      final y1 = startY + domainVal * itemHeight;

      // Codomain index: list is [1, 2, 3, 4, 5, 6], so index is codomainVal - 1
      final y2 = startY + (codomainVal - 1) * itemHeight;

      final p1 = Offset(0, y1);
      final p2 = Offset(size.width, y2);

      final path = Path();
      path.moveTo(p1.dx, p1.dy);
      path.cubicTo(size.width * 0.5, p1.dy, size.width * 0.5, y2, p2.dx, p2.dy);

      canvas.drawPath(path, paint);

      // Optional: Draw dots at endpoints
      canvas.drawCircle(p1, 3, Paint()..color = color);
      canvas.drawCircle(p2, 3, Paint()..color = color);
    });
  }

  @override
  bool shouldRepaint(covariant _IsoPainter oldDelegate) {
    return oldDelegate.showMapping != showMapping;
  }
}
