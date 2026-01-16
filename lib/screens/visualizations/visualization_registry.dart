import 'package:flutter/material.dart';

import 'package:math_reference/screens/napkin/visualizers/visualizer_registry.dart'
    as napkin;
import 'package:math_reference/screens/visualizations/algebra/cayley_table.dart';
import 'package:math_reference/screens/visualizations/algebra/group_axioms.dart';
import 'package:math_reference/screens/visualizations/lorenz_attractor_screen.dart';
import 'package:math_reference/screens/visualizations/shader_demo_screen.dart';

typedef VisualizerFactory = Widget Function();

class VisualizationRegistry {
  static final VisualizationRegistry _instance =
      VisualizationRegistry._internal();
  factory VisualizationRegistry() => _instance;

  VisualizationRegistry._internal() {
    _registerDefaults();
  }

  final Map<String, VisualizerFactory> _factories = {};

  void register(String id, VisualizerFactory factory) {
    _factories[id] = factory;
  }

  Widget getVisualizer(String id) {
    // 1. Check local/screens registry first
    final factory = _factories[id];
    if (factory != null) {
      return factory();
    }

    // 2. Check massive Napkin registry as fallback
    final napkinInfo = napkin.VisualizerRegistry.get(id);
    if (napkinInfo != null) {
      // Create a builder context-less wrapper if possible,
      // or use a Builder widget to provide context.
      return Builder(builder: (context) => napkinInfo.builder(context));
    }

    // Fallback for missing visualizers
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        children: [
          const Icon(Icons.construction, color: Colors.amber, size: 32),
          const SizedBox(height: 8),
          Text(
            "Visualization '$id' not yet implemented",
            style: const TextStyle(color: Colors.white70),
          ),
        ],
      ),
    );
  }

  void _registerDefaults() {
    // Algebra
    register('group_cayley_table', () => const CayleyTableVisualizer());
    register('group_axioms_checker', () => const GroupAxiomsVisualizer());

    // Dynamics & Shaders
    register('lorenz_attractor', () => const LorenzAttractorScreen());
    register('shader_demo', () => const ShaderDemoScreen());

    // Geometry / Blender Nodes (Future)
    // register('matrix_transform', () => MatrixTransformVisualizer());
  }
}
