import 'package:flutter/material.dart';
import 'dart:math';
import '../../../../core/theme/app_theme.dart';

class S3Visualizer extends StatefulWidget {
  const S3Visualizer({super.key});

  @override
  State<S3Visualizer> createState() => _S3VisualizerState();
}

class _S3VisualizerState extends State<S3Visualizer> {
  // Current permutation state [top, right, left]
  // Initial: [1, 2, 3]
  List<int> _currentPermutation = [1, 2, 3];

  // To track pending operation for display
  String _lastOperationName = "Identity (e)";
  String _permutationCycle = "(1)(2)(3)";

  void _applyPermutation(
    String name,
    List<int> Function(List<int>) transform,
    String cycle,
  ) {
    setState(() {
      _currentPermutation = transform(_currentPermutation);
      _lastOperationName = name;
      _permutationCycle = cycle;
    });
  }

  // Permutation Logic
  // Using simple list swaps to track vertex positions
  void _rotate() {
    // 1->2, 2->3, 3->1 (Clockwise)
    // [A, B, C] -> [C, A, B]
    _applyPermutation("Rotate (r)", (p) => [p[2], p[0], p[1]], "(1 2 3)");
  }

  void _rotate2() {
    // 1->3, 3->2, 2->1 (Counter-Clockwise)
    // [A, B, C] -> [B, C, A]
    _applyPermutation("Rotate² (r²)", (p) => [p[1], p[2], p[0]], "(1 3 2)");
  }

  void _flipVertical() {
    // Fix top (1), swap bottom (2,3)
    // [A, B, C] -> [A, C, B]
    _applyPermutation("Flip (f)", (p) => [p[0], p[2], p[1]], "(2 3)");
  }

  void _flipRotate() {
    // f * r
    // r first: [C, A, B]
    // f then: [C, B, A] (Fixing new top C, swapping A and B)
    // Combined: Swap 1 and 2, fix 3? Let's trace S3 generators carefully.
    // Let's just implement the specific permutation maps directly for clarity.
    // S3 elements acting on positions 1(top), 2(right), 3(left):

    // fr: Reflection across axis through 2
    // Swap 1 and 3. Fix 2.
    // [A, B, C] -> [C, B, A]
    _applyPermutation("Flip • r (fr)", (p) => [p[2], p[1], p[0]], "(1 3)");
  }

  void _flipRotate2() {
    // fr^2: Reflection across axis through 3
    // Swap 1 and 2. Fix 3.
    // [A, B, C] -> [B, A, C]
    _applyPermutation("Flip • r² (fr²)", (p) => [p[1], p[0], p[2]], "(1 2)");
  }

  void _reset() {
    _applyPermutation("Identity (e)", (p) => [1, 2, 3], "(1)(2)(3)");
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.accentOrange.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          // Header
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
                        "Symmetric Group S₃",
                        style: AppTheme.headingSmall.copyWith(fontSize: 18),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Standard Permutations of a Triangle",
                        style: AppTheme.bodyMedium.copyWith(
                          fontSize: 12,
                          color: AppTheme.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.surfaceDark,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppTheme.textSecondary.withValues(alpha: 0.2),
                    ),
                  ),
                  child: Text(
                    _lastOperationName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.accentOrange,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Visualization Area - Fixed height for scroll compatibility
          Center(
            child: SizedBox(
              height: 250,
              width: 250,
              child: CustomPaint(
                painter: _TrianglePainter(
                  permutation: _currentPermutation,
                  accentColor: AppTheme.accentOrange,
                ),
              ),
            ),
          ),

          // Current Permutation Display
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Text(
              "Cycle Notation: $_permutationCycle",
              style: AppTheme.bodyMedium.copyWith(
                color: Colors.white70,
                fontFamily: 'monospace',
              ),
            ),
          ),

          // Controls
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppTheme.surfaceDark.withValues(alpha: 0.5),
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(16),
              ),
            ),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                _buildActionButton("e", _reset, isPrimary: true),
                _buildActionButton("r", _rotate),
                _buildActionButton("r²", _rotate2),
                _buildActionButton("f", _flipVertical),
                _buildActionButton("fr", _flipRotate),
                _buildActionButton("fr²", _flipRotate2),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    String label,
    VoidCallback onTap, {
    bool isPrimary = false,
  }) {
    return Material(
      color: isPrimary
          ? AppTheme.accentOrange.withValues(alpha: 0.2)
          : AppTheme.surfaceDark,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isPrimary
                  ? AppTheme.accentOrange
                  : AppTheme.textSecondary.withValues(alpha: 0.3),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isPrimary ? AppTheme.accentOrange : AppTheme.textPrimary,
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}

class _TrianglePainter extends CustomPainter {
  final List<int> permutation;
  final Color accentColor;

  _TrianglePainter({required this.permutation, required this.accentColor});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.4;

    // Vertices of equilateral triangle
    // 1: Top ( -90 deg)
    // 2: Right Bottom ( -90 + 120 = 30 deg)
    // 3: Left Bottom ( -90 + 240 = 150 deg)

    final points = [
      _getPoint(center, radius, -pi / 2),
      _getPoint(center, radius, -pi / 2 + 2 * pi / 3),
      _getPoint(center, radius, -pi / 2 + 4 * pi / 3),
    ];

    final paint = Paint()
      ..color = accentColor.withValues(alpha: 0.1)
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = accentColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    final path = Path()
      ..moveTo(points[0].dx, points[0].dy)
      ..lineTo(points[1].dx, points[1].dy)
      ..lineTo(points[2].dx, points[2].dy)
      ..close();

    canvas.drawPath(path, paint);
    canvas.drawPath(path, borderPaint);

    // Draw Labels based on permutation
    // permutation[0] is content of Top Vertex
    // permutation[1] is content of Right Vertex
    // permutation[2] is content of Left Vertex

    _drawVertexLabel(canvas, '${permutation[0]}', points[0], Colors.redAccent);
    _drawVertexLabel(
      canvas,
      '${permutation[1]}',
      points[1],
      Colors.greenAccent,
    );
    _drawVertexLabel(canvas, '${permutation[2]}', points[2], Colors.blueAccent);
  }

  Offset _getPoint(Offset center, double radius, double angle) {
    return Offset(
      center.dx + radius * cos(angle),
      center.dy + radius * sin(angle),
    );
  }

  void _drawVertexLabel(
    Canvas canvas,
    String text,
    Offset center,
    Color color,
  ) {
    final bgPaint = Paint()..color = AppTheme.cardDark;
    canvas.drawCircle(center, 18, bgPaint);

    final ringPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, 18, ringPaint);

    final textSpan = TextSpan(
      text: text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
    final textPainter = TextPainter(
      text: textSpan,
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      center - Offset(textPainter.width / 2, textPainter.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _TrianglePainter oldDelegate) {
    // If permutation changed, repaint
    for (int i = 0; i < 3; i++) {
      if (oldDelegate.permutation[i] != permutation[i]) return true;
    }
    return false;
  }
}
