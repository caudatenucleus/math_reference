// Erasure Lab Screen
// Remove mathematicians from history and see technology disappear

import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/data/historical_timeline.dart';

class ErasureLabScreen extends StatefulWidget {
  const ErasureLabScreen({super.key});

  @override
  State<ErasureLabScreen> createState() => _ErasureLabScreenState();
}

class _ErasureLabScreenState extends State<ErasureLabScreen>
    with TickerProviderStateMixin {
  final Set<String> _erasedNodes = {};
  late AnimationController _blackoutController;
  late AnimationController _pulseController;

  @override
  void initState() {
    super.initState();
    _blackoutController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _blackoutController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  void _toggleErasure(String nodeId) {
    setState(() {
      if (_erasedNodes.contains(nodeId)) {
        _erasedNodes.remove(nodeId);
        // Also restore all dependents
        final dependents = _getDependentNodes(nodeId);
        _erasedNodes.removeAll(dependents.map((n) => n.id));
      } else {
        _erasedNodes.add(nodeId);
        // Also erase all dependents
        final dependents = _getDependentNodes(nodeId);
        _erasedNodes.addAll(dependents.map((n) => n.id));
        _blackoutController.forward(from: 0);
      }
    });
  }

  List<MathNode> _getDependentNodes(String nodeId) {
    return HistoricalTimeline.nodes.where((n) {
      final chain = HistoricalTimeline.getPrerequisiteChain(n.id);
      return chain.any((prereq) => prereq.id == nodeId);
    }).toList();
  }

  List<String> _getErasedTechnologies() {
    final technologies = <String>[];
    for (final id in _erasedNodes) {
      final node = HistoricalTimeline.getNode(id);
      if (node != null) {
        technologies.addAll(node.modernApplications);
      }
    }
    return technologies.toSet().toList();
  }

  @override
  Widget build(BuildContext context) {
    final erasedTechs = _getErasedTechnologies();
    final blackoutLevel = _erasedNodes.length / HistoricalTimeline.nodes.length;

    return Scaffold(
      body: Stack(
        children: [
          // Background with blackout effect
          AnimatedBuilder(
            animation: _blackoutController,
            builder: (context, child) {
              return Container(
                color: Color.lerp(
                  AppTheme.cardDark,
                  Colors.black,
                  blackoutLevel * 0.7,
                ),
              );
            },
          ),

          // Main content
          SafeArea(
            child: Column(
              children: [
                // Header
                _buildHeader(erasedTechs.length),

                // Warning banner if anything is erased
                if (_erasedNodes.isNotEmpty) _buildWarningBanner(erasedTechs),

                // Timeline grid
                Expanded(child: _buildTimelineGrid()),

                // Impact panel
                if (_erasedNodes.isNotEmpty) _buildImpactPanel(),
              ],
            ),
          ),

          // Floating sparks/particles for erased items
          if (_erasedNodes.isNotEmpty) _buildErasureParticles(),
        ],
      ),
    );
  }

  Widget _buildHeader(int erasedCount) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.cardDark.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.arrow_back,
                color: AppTheme.textPrimary,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '⚠️ Erasure Lab',
                  style: AppTheme.headingSmall.copyWith(
                    color: Colors.red.shade300,
                  ),
                ),
                Text(
                  'Remove discoveries. See the world go dark.',
                  style: AppTheme.bodyMedium.copyWith(fontSize: 11),
                ),
              ],
            ),
          ),
          if (_erasedNodes.isNotEmpty)
            GestureDetector(
              onTap: () => setState(() => _erasedNodes.clear()),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.green),
                ),
                child: const Text(
                  'Restore All',
                  style: TextStyle(color: Colors.green, fontSize: 12),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildWarningBanner(List<String> erasedTechs) {
    return AnimatedBuilder(
      animation: _pulseController,
      builder: (context, child) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.red.withValues(
              alpha: 0.1 + _pulseController.value * 0.1,
            ),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.red.withValues(alpha: 0.5)),
          ),
          child: Row(
            children: [
              Icon(Icons.warning_amber, color: Colors.red.shade300, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_erasedNodes.length} discoveries erased',
                      style: TextStyle(
                        color: Colors.red.shade300,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '${erasedTechs.length} technologies lost',
                      style: TextStyle(
                        color: Colors.red.shade200,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTimelineGrid() {
    final nodes = HistoricalTimeline.chronological;

    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: nodes.length,
      itemBuilder: (context, i) => _buildNodeCard(nodes[i]),
    );
  }

  Widget _buildNodeCard(MathNode node) {
    final isErased = _erasedNodes.contains(node.id);
    final isDisabled =
        _erasedNodes.any((id) {
          final chain = HistoricalTimeline.getPrerequisiteChain(node.id);
          return chain.any((n) => n.id == id);
        }) &&
        !isErased;

    return GestureDetector(
      onTap: () => _toggleErasure(node.id),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          color: isErased
              ? Colors.red.withValues(alpha: 0.2)
              : isDisabled
              ? AppTheme.cardDark.withValues(alpha: 0.3)
              : AppTheme.cardDark.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isErased
                ? Colors.red
                : isDisabled
                ? Colors.grey.withValues(alpha: 0.3)
                : AppTheme.accentCyan.withValues(alpha: 0.3),
            width: isErased ? 2 : 1,
          ),
        ),
        child: Stack(
          children: [
            // Content
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isErased
                              ? Colors.red.withValues(alpha: 0.3)
                              : AppTheme.accentCyan.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          node.yearDisplay,
                          style: TextStyle(
                            color: isErased ? Colors.red : AppTheme.accentCyan,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        isErased ? Icons.close : Icons.check_circle_outline,
                        color: isErased ? Colors.red : Colors.green,
                        size: 18,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    node.mathematician.split(' ').last,
                    style: AppTheme.headingSmall.copyWith(
                      fontSize: 14,
                      color: isErased
                          ? Colors.red.shade200
                          : AppTheme.textPrimary,
                      decoration: isErased ? TextDecoration.lineThrough : null,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    node.discovery,
                    style: AppTheme.bodyMedium.copyWith(
                      fontSize: 10,
                      color: isErased ? Colors.grey : AppTheme.textSecondary,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),

            // Erased overlay
            if (isErased)
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Center(
                    child: Icon(
                      Icons.block,
                      color: Colors.red.withValues(alpha: 0.3),
                      size: 60,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildImpactPanel() {
    final impacts = <String>[];
    for (final id in _erasedNodes) {
      final node = HistoricalTimeline.getNode(id);
      if (node != null) {
        impacts.add(node.erasureImpact);
      }
    }

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.red.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.dangerous, color: Colors.red.shade300, size: 20),
              const SizedBox(width: 8),
              Text(
                'WORLD IMPACT',
                style: TextStyle(
                  color: Colors.red.shade300,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: impacts.length,
              itemBuilder: (context, i) {
                return Container(
                  width: 200,
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    impacts[i],
                    style: const TextStyle(fontSize: 11),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErasureParticles() {
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _pulseController,
        builder: (context, child) {
          return CustomPaint(
            painter: _ErasureParticlePainter(
              erasedCount: _erasedNodes.length,
              time: _pulseController.value,
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _ErasureParticlePainter extends CustomPainter {
  final int erasedCount;
  final double time;

  _ErasureParticlePainter({required this.erasedCount, required this.time});

  @override
  void paint(Canvas canvas, Size size) {
    final random = math.Random(42);
    final numParticles = erasedCount * 10;

    for (int i = 0; i < numParticles; i++) {
      final x = random.nextDouble() * size.width;
      final baseY = random.nextDouble() * size.height;
      final y = baseY - (time * 50 + i * 10) % size.height;
      final alpha = (1 - (time * 2) % 1) * 0.5;

      canvas.drawCircle(
        Offset(x, y),
        2,
        Paint()..color = Colors.red.withValues(alpha: alpha.clamp(0.0, 0.5)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _ErasureParticlePainter old) => true;
}
