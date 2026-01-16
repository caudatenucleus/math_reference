// Historical Timeline Screen
// Navigate through 15,000 years of mathematical discovery

import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/data/historical_timeline.dart';
import '../../widgets/animated_background.dart';

class TimelineScreen extends StatefulWidget {
  const TimelineScreen({super.key});

  @override
  State<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends State<TimelineScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  int _selectedEraIndex = 0;
  MathNode? _selectedNode;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _animController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final eras = HistoricalTimeline.eras;
    final currentEra = eras[_selectedEraIndex];
    final eraNodes = HistoricalTimeline.byEra(currentEra);

    return Scaffold(
      body: AnimatedBackground(
        category: 'history',
        child: SafeArea(
          child: Column(
            children: [
              // Header
              _buildHeader(),

              // Era selector
              _buildEraSelector(eras),

              const SizedBox(height: 12),

              // Timeline viewport
              Expanded(
                child: _selectedNode == null
                    ? _buildTimelineView(eraNodes)
                    : _buildNodeDetail(_selectedNode!),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              if (_selectedNode != null) {
                setState(() => _selectedNode = null);
              } else {
                Navigator.pop(context);
              }
            },
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.cardDark.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                _selectedNode != null ? Icons.close : Icons.arrow_back,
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
                  '15,000 Years of Discovery',
                  style: AppTheme.headingSmall.copyWith(fontSize: 18),
                ),
                Text(
                  _selectedNode?.discovery ?? 'The Mathematical Timeline',
                  style: AppTheme.bodyMedium.copyWith(fontSize: 11),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          // Animated glow effect
          AnimatedBuilder(
            animation: _animController,
            builder: (context, child) {
              return Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      AppTheme.accentCyan.withValues(
                        alpha:
                            0.5 + 0.3 * math.sin(_animController.value * 6.28),
                      ),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  color: AppTheme.accentCyan,
                  size: 20,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildEraSelector(List<String> eras) {
    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        itemCount: eras.length,
        itemBuilder: (context, i) {
          final isSelected = i == _selectedEraIndex;
          final colors = [
            AppTheme.accentOrange, // Ancient
            AppTheme.accentCyan, // Calculus
            AppTheme.accentPurple, // Modern
            AppTheme.accentGreen, // Future
          ];
          return GestureDetector(
            onTap: () => setState(() {
              _selectedEraIndex = i;
              _selectedNode = null;
            }),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected
                    ? colors[i].withValues(alpha: 0.3)
                    : AppTheme.cardDark.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? colors[i] : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Center(
                child: Text(
                  eras[i],
                  style: TextStyle(
                    color: isSelected ? colors[i] : AppTheme.textSecondary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimelineView(List<MathNode> nodes) {
    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: nodes.length,
      itemBuilder: (context, i) => _buildTimelineCard(nodes[i], i),
    );
  }

  Widget _buildTimelineCard(MathNode node, int index) {
    final colors = [
      AppTheme.accentOrange,
      AppTheme.accentCyan,
      AppTheme.accentPurple,
      AppTheme.accentGreen,
    ];
    final color = colors[_selectedEraIndex];

    return GestureDetector(
      onTap: () => setState(() => _selectedNode = node),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Timeline line and dot
            SizedBox(
              width: 40,
              child: Column(
                children: [
                  Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: color,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: color.withValues(alpha: 0.5),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Center(
                      child: Text(
                        '${index + 1}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  Container(
                    width: 2,
                    height: 80,
                    color: color.withValues(alpha: 0.3),
                  ),
                ],
              ),
            ),

            // Card content
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: AppTheme.glassCard(borderColor: color),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            node.yearDisplay,
                            style: TextStyle(
                              color: color,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Icon(Icons.arrow_forward_ios, color: color, size: 14),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      node.discovery,
                      style: AppTheme.headingSmall.copyWith(fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      node.mathematician,
                      style: AppTheme.bodyMedium.copyWith(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                      ),
                    ),
                    if (node.differentialEquation != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppTheme.cardDark,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          node.differentialEquation!,
                          style: AppTheme.mathFont.copyWith(
                            color: color,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNodeDetail(MathNode node) {
    final colors = [
      AppTheme.accentOrange,
      AppTheme.accentCyan,
      AppTheme.accentPurple,
      AppTheme.accentGreen,
    ];
    final color = colors[_selectedEraIndex];
    final prerequisites = HistoricalTimeline.getPrerequisiteChain(node.id);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Year and Mathematician
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppTheme.glassCard(borderColor: color),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        node.yearDisplay,
                        style: TextStyle(
                          color: color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      node.era,
                      style: AppTheme.bodyMedium.copyWith(
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  node.mathematician,
                  style: AppTheme.headingSmall.copyWith(fontSize: 20),
                ),
                if (node.differentialEquation != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.cardDark,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      node.differentialEquation!,
                      style: AppTheme.mathFont.copyWith(
                        color: color,
                        fontSize: 20,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Description
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppTheme.glassCard(borderColor: AppTheme.accentYellow),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.lightbulb,
                      color: AppTheme.accentYellow,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'The Discovery',
                      style: TextStyle(
                        color: AppTheme.accentYellow,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(node.description, style: AppTheme.bodyMedium),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Erasure Impact
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppTheme.glassCard(borderColor: Colors.red),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.warning_amber,
                      color: Colors.red,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'If Erased...',
                      style: TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(node.erasureImpact, style: AppTheme.bodyMedium),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Modern Applications
          Container(
            padding: const EdgeInsets.all(16),
            decoration: AppTheme.glassCard(borderColor: AppTheme.accentGreen),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.devices,
                      color: AppTheme.accentGreen,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Modern Applications',
                      style: TextStyle(
                        color: AppTheme.accentGreen,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: node.modernApplications.map((app) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.accentGreen.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        app,
                        style: const TextStyle(
                          color: AppTheme.accentGreen,
                          fontSize: 12,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          if (prerequisites.isNotEmpty) ...[
            const SizedBox(height: 16),

            // Prerequisites
            Container(
              padding: const EdgeInsets.all(16),
              decoration: AppTheme.glassCard(
                borderColor: AppTheme.accentPurple,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.account_tree,
                        color: AppTheme.accentPurple,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Built Upon',
                        style: TextStyle(
                          color: AppTheme.accentPurple,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...prerequisites.map(
                    (prereq) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: GestureDetector(
                        onTap: () => setState(() => _selectedNode = prereq),
                        child: Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: AppTheme.accentPurple,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                '${prereq.yearDisplay}: ${prereq.discovery}',
                                style: AppTheme.bodyMedium.copyWith(
                                  color: AppTheme.accentPurple,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_ios,
                              color: AppTheme.accentPurple,
                              size: 12,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],

          const SizedBox(height: 32),
        ],
      ),
    );
  }
}
