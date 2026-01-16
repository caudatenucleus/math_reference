import 'package:flutter/material.dart';

class PerformanceMetrics {
  final double fps;
  final int evaluationTimeMs;
  final int primitiveCount; // Vertices or Instances
  final int memoryMB; // Substituted for generic "Memory" metric or object count

  const PerformanceMetrics({
    required this.fps,
    required this.evaluationTimeMs,
    required this.primitiveCount,
    required this.memoryMB,
  });
}

class PerformanceOverlayWidget extends StatelessWidget {
  final PerformanceMetrics metrics;

  const PerformanceOverlayWidget({super.key, required this.metrics});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 10,
      right: 10,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.white24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildRow(
              'FPS',
              metrics.fps.toStringAsFixed(1),
              Colors.greenAccent,
            ),
            const SizedBox(height: 4),
            _buildRow(
              'Eval',
              '${metrics.evaluationTimeMs}ms',
              Colors.orangeAccent,
            ),
            const SizedBox(height: 4),
            _buildRow(
              'Prims',
              _formatCount(metrics.primitiveCount),
              Colors.blueAccent,
            ),
            const SizedBox(height: 4),
            _buildRow('Mem', '~${metrics.memoryMB}MB', Colors.purpleAccent),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 40,
          child: Text(
            label,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              fontFamily: 'monospace',
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(color: color, fontSize: 12, fontFamily: 'monospace'),
        ),
      ],
    );
  }

  String _formatCount(int count) {
    if (count >= 1000000) return '${(count / 1000000).toStringAsFixed(1)}M';
    if (count >= 1000) return '${(count / 1000).toStringAsFixed(1)}K';
    return count.toString();
  }
}
