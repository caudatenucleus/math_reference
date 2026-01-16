import 'package:flutter/material.dart';

// Trigonometry screens
import '../../screens/trigonometry/unit_circle_screen.dart';
import '../../screens/trigonometry/trig_functions_screen.dart';
import '../../screens/trigonometry/six_trig_functions_screen.dart';
import '../../screens/trigonometry/inverse_trig_screen.dart';
import '../../screens/trigonometry/trig_identity_screen.dart';
import '../../screens/trigonometry/trig_waves_screen.dart';

// Integration screens
import '../../screens/integration/riemann_sum_screen.dart';
import '../../screens/integration/area_library_screen.dart';
import '../../screens/integration/volumes_library_screen.dart';
import '../../screens/integration/substitution_screen.dart';
import '../../screens/integration/by_parts_screen.dart';
import '../../screens/integration/partial_fractions_screen.dart';
import '../../screens/integration/function_grapher_screen.dart';
import '../../screens/integration/derivative_visualizer_screen.dart';

// Calculus screens
import '../../screens/calculus/limits_visualizer_screen.dart';
import '../../screens/calculus/series_visualizer_screen.dart';
import '../../screens/calculus/diff_eq_visualizer_screen.dart';
import '../../screens/calculus/volumes_visualizer_screen.dart';

// Exponential screens
import '../../screens/exponential/growth_decay_screen.dart';
import '../../screens/exponential/damped_oscillation_screen.dart';

// Hyperbolic screens
import '../../screens/hyperbolic/catenary_screen.dart';
import '../../screens/hyperbolic/hyperbolic_comparison_screen.dart';

// Radicals screens
import '../../screens/radicals/circle_area_screen.dart';
import '../../screens/radicals/hyperbola_screen.dart';
import '../../screens/radicals/sqrt_2au_u2_screen.dart';
import '../../screens/radicals/sqrt_sum_squares_screen.dart';

// Visualizations
import '../../screens/visualizations/lorenz_attractor_screen.dart';
import '../../screens/visualizations/shader_demo_screen.dart';

// Simulations
import '../../screens/simulations/simulations_hub_screen.dart';

// Learn
import '../../screens/learn/learn_hub_screen.dart';
import '../../screens/learn/formula_explorer_screen.dart';
import '../../screens/learn/all_formulas_screen.dart';

/// Maps subject and section IDs to their actual screen widgets
class ScreenRegistry {
  static Widget? getScreenForSubject(BuildContext context, String subjectId) {
    switch (subjectId) {
      case 'trig':
        return const UnitCircleScreen(); // Default to first section
      case 'integration':
        return const RiemannSumScreen();
      case 'calculus':
        return const LimitsVisualizerScreen();
      case 'exponential':
        return const GrowthDecayScreen();
      case 'hyperbolic':
        return const CatenaryScreen();
      case 'radicals':
        return const CircleAreaScreen();
      case 'visualizations':
        return const LorenzAttractorScreen();
      case 'simulations':
        return const SimulationsHubScreen();
      case 'learn':
        return const LearnHubScreen();
      default:
        return null; // Napkin chapters handled separately
    }
  }

  static Widget? getScreenForSection(BuildContext context, String sectionId) {
    switch (sectionId) {
      // Trigonometry
      case 'unit_circle':
        return const UnitCircleScreen();
      case 'trig_functions':
        return const TrigFunctionsScreen();
      case 'six_trig_functions':
        return const SixTrigFunctionsScreen();
      case 'inverse_trig':
        return const InverseTrigScreen();
      case 'trig_identities':
        return const TrigIdentityScreen();
      case 'trig_waves':
        return const TrigWavesScreen();

      // Integration
      case 'riemann_sum':
        return const RiemannSumScreen();
      case 'area_library':
        return const AreaLibraryScreen();
      case 'volumes_library':
        return const VolumesLibraryScreen();
      case 'substitution':
        return const SubstitutionScreen();
      case 'by_parts':
        return const IntegrationByPartsScreen();
      case 'partial_fractions':
        return const PartialFractionsScreen();
      case 'function_grapher':
        return const FunctionGrapherScreen();
      case 'derivative_visualizer':
        return const DerivativeVisualizerScreen();

      // Calculus
      case 'limits_visualizer':
        return const LimitsVisualizerScreen();
      case 'series_visualizer':
        return const SeriesVisualizerScreen();
      case 'diff_eq_visualizer':
        return const DiffEqVisualizerScreen();
      case 'volumes_visualizer':
        return const VolumesVisualizerScreen();

      // Exponential
      case 'growth_decay':
        return const GrowthDecayScreen();
      case 'damped_oscillation':
        return const DampedOscillationScreen();

      // Hyperbolic
      case 'catenary':
        return const CatenaryScreen();
      case 'hyperbolic_comparison':
        return const HyperbolicComparisonScreen();

      // Radicals
      case 'circle_area':
        return const CircleAreaScreen();
      case 'hyperbola':
        return const HyperbolaScreen();
      case 'sqrt_2au_u2':
        return const Sqrt2auU2Screen();
      case 'sqrt_sum_squares':
        return const SqrtSumSquaresScreen();

      // Visualizations
      case 'lorenz_attractor':
        return const LorenzAttractorScreen();
      case 'shader_demo':
        return const ShaderDemoScreen();

      // Simulations
      case 'simulations_hub':
        return const SimulationsHubScreen();

      // Learn
      case 'learn_hub':
        return const LearnHubScreen();
      case 'formula_explorer':
        return const FormulaExplorerScreen();
      case 'all_formulas':
        return const AllFormulasScreen();
      case 'lesson_viewer':
        return null; // Requires lesson parameter, handled separately

      default:
        return null;
    }
  }
}
