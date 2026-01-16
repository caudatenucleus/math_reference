import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Animated mesh gradient background for the app
class AnimatedBackground extends StatefulWidget {
  final Widget child;
  final String? category;

  const AnimatedBackground({super.key, required this.child, this.category});

  @override
  State<AnimatedBackground> createState() => _AnimatedBackgroundState();
}

class _AnimatedBackgroundState extends State<AnimatedBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 10),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Base gradient
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0D0D1A), Color(0xFF1A1A2E), Color(0xFF16213E)],
            ),
          ),
        ),
        // Animated floating elements
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return CustomPaint(
              painter: _FloatingSymbolsPainter(
                progress: _controller.value,
                category: widget.category,
              ),
              size: Size.infinite,
            );
          },
        ),
        // Content
        widget.child,
      ],
    );
  }
}

class _FloatingSymbolsPainter extends CustomPainter {
  final double progress;
  final String? category;

  _FloatingSymbolsPainter({required this.progress, this.category});

  @override
  void paint(Canvas canvas, Size size) {
    final symbols = ['∫', '∑', 'π', '∞', '√', 'Δ', 'θ', 'λ'];
    final random = math.Random(42); // Fixed seed for consistent positions

    for (int i = 0; i < 12; i++) {
      final symbol = symbols[i % symbols.length];
      final baseX = random.nextDouble() * size.width;
      final baseY = random.nextDouble() * size.height;

      // Animate position
      final phase = (progress + i * 0.1) % 1.0;
      final x = baseX + math.sin(phase * 2 * math.pi) * 20;
      final y = baseY + math.cos(phase * 2 * math.pi) * 15;

      // Animate opacity
      final opacity = 0.03 + 0.02 * math.sin(phase * 2 * math.pi);

      final textPainter = TextPainter(
        text: TextSpan(
          text: symbol,
          style: TextStyle(
            fontSize: 24 + random.nextDouble() * 24,
            color: Colors.white.withValues(alpha: opacity),
            fontWeight: FontWeight.w300,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(canvas, Offset(x, y));
    }
  }

  @override
  bool shouldRepaint(covariant _FloatingSymbolsPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}
