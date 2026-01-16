import 'package:flutter/material.dart';
import '../../../../core/theme/app_theme.dart';
import 'bloch_sphere_visualizer.dart';

class QuantumMechanicsScreen extends StatelessWidget {
  const QuantumMechanicsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Introduction
        Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Quantum States', style: AppTheme.headingMedium),
              const SizedBox(height: 8),
              Text(
                'A qubit is a two-level quantum system. Unlike a classical bit (0 or 1), a qubit can be in a superposition of both states.',
                style: AppTheme.bodyMedium,
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.cardDark,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppTheme.accentCyan.withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.blur_on,
                      color: AppTheme.accentCyan,
                      size: 32,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'The Bloch Sphere is a geometric representation of the pure state space of a two-level quantum mechanical system.',
                        style: AppTheme.bodyMedium.copyWith(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // Visualizer
        const Expanded(child: BlochSphereVisualizer()),
      ],
    );
  }
}
