import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/models/formula.dart';
import '../../widgets/animated_background.dart';
import '../../widgets/math_formula_card.dart';
// Visualization screens
import '../trigonometry/unit_circle_screen.dart';
import '../trigonometry/trig_waves_screen.dart';
import '../trigonometry/inverse_trig_screen.dart';
import '../trigonometry/trig_identity_screen.dart';
import '../exponential/growth_decay_screen.dart';
import '../exponential/damped_oscillation_screen.dart';
import '../integration/riemann_sum_screen.dart';
import '../integration/by_parts_screen.dart';
import '../integration/substitution_screen.dart';
import '../integration/partial_fractions_screen.dart';
import '../integration/volumes_library_screen.dart';
import '../integration/area_library_screen.dart';
import '../radicals/circle_area_screen.dart';
import '../radicals/hyperbola_screen.dart';
import '../radicals/sqrt_sum_squares_screen.dart';
import '../radicals/sqrt_2au_u2_screen.dart';
import '../hyperbolic/catenary_screen.dart';
import '../hyperbolic/hyperbolic_comparison_screen.dart';
import '../games/formula_matcher_screen.dart';
import '../simulations/simulations_hub_screen.dart';

/// Screen showing all formulas in a category
class CategoryDetailScreen extends StatelessWidget {
  final FormulaCategory category;

  const CategoryDetailScreen({super.key, required this.category});

  // Map category IDs to their main visualization screens
  Widget? _getVisualizationForCategory(String categoryId) {
    switch (categoryId) {
      case 'trigonometry':
        return const UnitCircleScreen();
      case 'radicals':
        return const CircleAreaScreen();
      case 'exponential':
        return const GrowthDecayScreen();
      case 'hyperbolic':
        return const CatenaryScreen();
      case 'integration':
        return const RiemannSumScreen();
      case 'games':
        return const FormulaMatcherScreen();
      default:
        return null;
    }
  }

  // Map formula IDs to specific visualization screens
  Widget? _getVisualizationForFormula(String formulaId) {
    // Trigonometry formulas
    if (formulaId.contains('sin') ||
        formulaId.contains('cos') ||
        formulaId.contains('tan')) {
      if (formulaId.contains('inverse') ||
          formulaId.contains('arcsin') ||
          formulaId.contains('arccos') ||
          formulaId.contains('arctan')) {
        return const InverseTrigScreen();
      }
      if (formulaId.contains('identity') ||
          formulaId.contains('pythagorean') ||
          formulaId.contains('double')) {
        return const TrigIdentityScreen();
      }
      return const TrigWavesScreen();
    }

    // Radical forms
    if (formulaId.contains('sqrt_a2_u2') || formulaId.contains('a2-u2')) {
      return const CircleAreaScreen();
    }
    if (formulaId.contains('sqrt_u2_a2') || formulaId.contains('u2-a2')) {
      return const HyperbolaScreen();
    }
    if (formulaId.contains('sqrt_u2_plus_a2') || formulaId.contains('u2+a2')) {
      return const SqrtSumSquaresScreen();
    }
    if (formulaId.contains('sqrt_2au') || formulaId.contains('2au-u2')) {
      return const Sqrt2auU2Screen();
    }

    // Integration techniques
    if (formulaId.contains('parts') || formulaId.contains('by_parts')) {
      return const IntegrationByPartsScreen();
    }
    if (formulaId.contains('substitution') || formulaId.contains('u_sub')) {
      return const SubstitutionScreen();
    }
    if (formulaId.contains('partial') ||
        formulaId.contains('a_bu') ||
        formulaId.contains('rational')) {
      return const PartialFractionsScreen();
    }

    // Exponential & Logarithmic
    if (formulaId.contains('exp') ||
        formulaId.contains('ln') ||
        formulaId.contains('log')) {
      return const GrowthDecayScreen();
    }
    if (formulaId.contains('damped') || formulaId.contains('oscillat')) {
      return const DampedOscillationScreen();
    }

    // Hyperbolic
    if (formulaId.contains('sinh') ||
        formulaId.contains('cosh') ||
        formulaId.contains('tanh')) {
      return const HyperbolicComparisonScreen();
    }
    if (formulaId.contains('catenary') || formulaId.contains('chain')) {
      return const CatenaryScreen();
    }

    // Volume/Area integration
    if (formulaId.contains('volume') ||
        formulaId.contains('solid') ||
        formulaId.contains('revolution')) {
      return const VolumesLibraryScreen();
    }
    if (formulaId.contains('area') && !formulaId.contains('circle')) {
      return const AreaLibraryScreen();
    }

    // Simulations
    if (formulaId.contains('simulation') || formulaId.contains('physics')) {
      return const SimulationsHubScreen();
    }

    return null;
  }

  void _navigateToVisualization(
    BuildContext context,
    Formula formula,
    Color color,
  ) {
    // First try formula-specific visualization
    Widget? screen = _getVisualizationForFormula(formula.id);

    // Fall back to category visualization
    screen ??= _getVisualizationForCategory(category.id);

    if (screen != null) {
      Navigator.push(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) => screen!,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position:
                  Tween<Offset>(
                    begin: const Offset(1, 0),
                    end: Offset.zero,
                  ).animate(
                    CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    ),
                  ),
              child: child,
            );
          },
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Visualization for ${formula.description} coming soon!',
          ),
          backgroundColor: color,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = AppTheme.categoryColors[category.id] ?? AppTheme.accentPurple;

    return Scaffold(
      body: AnimatedBackground(
        category: category.id,
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Back button
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppTheme.cardDark.withValues(alpha: 0.5),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.arrow_back,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      // Category icon and title
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              category.icon,
                              style: const TextStyle(fontSize: 32),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  category.name,
                                  style: AppTheme.headingLarge.copyWith(
                                    color: color,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  category.description,
                                  style: AppTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Quick visualization button
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: GestureDetector(
                    onTap: () {
                      final screen = _getVisualizationForCategory(category.id);
                      if (screen != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => screen),
                        );
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [color, color.withValues(alpha: 0.7)],
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.play_circle_fill,
                            color: Colors.white,
                            size: 28,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Open Visualizer',
                                  style: AppTheme.headingSmall.copyWith(
                                    color: Colors.white,
                                    fontSize: 16,
                                  ),
                                ),
                                Text(
                                  'Interactive ${category.name} explorer',
                                  style: AppTheme.bodyMedium.copyWith(
                                    color: Colors.white70,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 20)),

              // Formula count
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    '${category.formulas.length} Formulas',
                    style: AppTheme.headingSmall,
                  ),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 16)),

              // Formula list
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final formula = category.formulas[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: MathFormulaCard(
                        latex: formula.latex,
                        title: formula.description,
                        description: formula.hint,
                        accentColor: color,
                        expanded: true,
                        onTryIt: () =>
                            _navigateToVisualization(context, formula, color),
                      ),
                    );
                  }, childCount: category.formulas.length),
                ),
              ),

              const SliverToBoxAdapter(child: SizedBox(height: 40)),
            ],
          ),
        ),
      ),
    );
  }
}
