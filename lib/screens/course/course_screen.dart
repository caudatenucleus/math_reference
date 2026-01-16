import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/models/learning/course_module.dart';
import 'part_screen.dart';

class CourseScreen extends StatelessWidget {
  const CourseScreen({super.key});

  // Updated Data with Parts
  static const List<CourseModule> _modules = [
    // Part I: Groups
    // Part I: Groups - Split Modules
    CourseModule(
      id: 'chapter_1_part_1',
      title: 'Group Definitions & Examples',
      description:
          'The fundamental axioms, additive integers, and symmetric groups.',
      napkinChapter: 'Ch 1.1 - 1.3',
      princetonReference: 'Part IV.10',
      difficulty: ModuleDifficulty.beginner,
      themeColor: AppTheme.accentCyan,
      partId: 'I',
      partTitle: 'Groups',
      chapterIndex: 1,
      examples: [],
    ),
    CourseModule(
      id: 'chapter_1_part_2',
      title: 'Subgroups & Structure',
      description:
          'Lagrange\'s theorem, cosets, and small group classification.',
      napkinChapter: 'Ch 1.4 - 1.6',
      princetonReference: 'Part IV.10',
      difficulty: ModuleDifficulty.beginner,
      themeColor: AppTheme.accentCyan,
      partId: 'I',
      partTitle: 'Groups',
      chapterIndex: 2,
      examples: [],
    ),
    CourseModule(
      id: 'chapter_1_part_3',
      title: 'Presentations & Generators',
      description:
          'Generators and relations, Cayley graphs, and group presentations.',
      napkinChapter: 'Ch 1.7 - 1.8',
      princetonReference: 'Part IV.10',
      difficulty: ModuleDifficulty.intermediate,
      themeColor: AppTheme.accentCyan,
      partId: 'I',
      partTitle: 'Groups',
      chapterIndex: 3,
      examples: [],
    ),
    // Part II: Metric Spaces
    CourseModule(
      id: 'phase_2',
      title: 'Metric Spaces',
      description: 'Defining distance, open sets, and convergence.',
      napkinChapter: 'Chapter 2',
      princetonReference: 'Part IV.7',
      difficulty: ModuleDifficulty.beginner,
      themeColor: AppTheme.accentPurple,
      partId: 'II',
      partTitle: 'Metric Spaces',
      chapterIndex: 2, // Technically Chapter 2 in Napkin
      examples: [],
    ),
    CourseModule(
      id: 'phase_5',
      title: 'Topological Spaces',
      description:
          'Shapes, deformation, compactness, and connectedness. (Topology Basics)',
      napkinChapter: 'Chapter 5',
      princetonReference: 'Part IV.6',
      difficulty: ModuleDifficulty.advanced,
      themeColor: AppTheme.accentPink,
      partId: 'III',
      partTitle: 'Basic Topology',
      chapterIndex: 3,
      examples: [],
    ),
    // Part IV: Linear Algebra
    CourseModule(
      id: 'phase_3',
      title: 'Vector Spaces',
      description: 'Vector spaces, linear maps, and eigenvalues.',
      napkinChapter: 'Chapter 9', // Napkin starts LinAlg later
      difficulty: ModuleDifficulty.intermediate,
      themeColor: AppTheme.accentGreen,
      partId: 'IV',
      partTitle: 'Linear Algebra',
      chapterIndex: 9,
      examples: [],
    ),
    CourseModule(
      id: 'phase_4',
      title: 'Rings and Ideals',
      description: 'Polynomials, ideals, and algebraic number theory.',
      napkinChapter: 'Chapter 4',
      princetonReference: 'Part IV.1',
      difficulty: ModuleDifficulty.intermediate,
      themeColor: AppTheme.accentOrange,
      partId:
          'II', // Actually Ring theory is usually earlier, but let's stick to Napkin structure.
      // Napkin: II Basic Abstract Algebra -> Ch 3 Homomorphisms, Ch 4 Rings
      partTitle: 'Basic Abstract Algebra',
      chapterIndex: 4,
      examples: [],
    ),
    // Part VII: Quantum Algorithms
    CourseModule(
      id: 'phase_7',
      title: 'Quantum States and Measurements',
      description: 'Qubits, superposition, and the Bloch Sphere.',
      napkinChapter: 'Chapter 23',
      princetonReference: 'Part VII.23', // Approx
      difficulty: ModuleDifficulty.advanced,
      themeColor: AppTheme.accentCyan,
      partId: 'VII',
      partTitle: 'Quantum Algorithms',
      chapterIndex: 23,
      examples: [],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    // Group modules by Part
    final Map<String, List<CourseModule>> parts = {};
    for (var m in _modules) {
      if (!parts.containsKey(m.partId)) {
        parts[m.partId] = [];
      }
      parts[m.partId]!.add(m);
    }

    // Convert to sorted list custom struct if needed, or just iterate map keys
    final sortedPartIds = [
      'I',
      'II',
      'III',
      'IV',
      'V',
      'VI',
      'VII',
      'VIII',
      'IX',
    ];
    final displayParts = sortedPartIds
        .where((pid) => parts.containsKey(pid))
        .toList();

    return Scaffold(
      backgroundColor: AppTheme.primaryDark,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: const Icon(
                      Icons.arrow_back,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Napkin Project', style: AppTheme.headingLarge),
                  const SizedBox(height: 8),
                  Text(
                    'Interactive visualization of Evan Chen\'s Infinite Napkin.',
                    style: AppTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 8,
                ),
                itemCount: displayParts.length,
                itemBuilder: (context, index) {
                  final partId = displayParts[index];
                  final modules = parts[partId]!;
                  return _PartCard(
                    partId: partId,
                    partTitle: modules.first.partTitle,
                    modules: modules,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PartCard extends StatelessWidget {
  final String partId;
  final String partTitle;
  final List<CourseModule> modules;

  const _PartCard({
    required this.partId,
    required this.partTitle,
    required this.modules,
  });

  @override
  Widget build(BuildContext context) {
    final themeColor = modules.first.themeColor;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => PartScreen(
              partId: partId,
              partTitle: partTitle,
              modules: modules,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: themeColor.withValues(alpha: 0.3),
            width: 1,
          ),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [themeColor.withValues(alpha: 0.15), AppTheme.cardDark],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'PART $partId',
              style: TextStyle(
                color: themeColor,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(partTitle, style: AppTheme.headingMedium),
            const SizedBox(height: 12),
            Text(
              '${modules.length} Chapters',
              style: AppTheme.bodyMedium.copyWith(
                color: AppTheme.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
