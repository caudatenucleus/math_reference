import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/animated_background.dart';

/// Interactive trigonometric identity explorer
class TrigIdentityScreen extends StatefulWidget {
  const TrigIdentityScreen({super.key});

  @override
  State<TrigIdentityScreen> createState() => _TrigIdentityScreenState();
}

class _TrigIdentityScreenState extends State<TrigIdentityScreen> {
  double _theta = math.pi / 4;
  int _categoryIndex = 0;

  final List<_IdentityCategory> _categories = [
    _IdentityCategory(
      name: 'Pythagorean',
      identities: [
        _Identity(
          latex: r'\sin^2\theta + \cos^2\theta = 1',
          leftValue: (t) =>
              math.sin(t) * math.sin(t) + math.cos(t) * math.cos(t),
          rightValue: (t) => 1.0,
          description: 'The fundamental identity',
        ),
        _Identity(
          latex: r'1 + \tan^2\theta = \sec^2\theta',
          leftValue: (t) => 1 + math.tan(t) * math.tan(t),
          rightValue: (t) => 1 / (math.cos(t) * math.cos(t)),
          description: 'Divide first identity by cos²θ',
        ),
        _Identity(
          latex: r'1 + \cot^2\theta = \csc^2\theta',
          leftValue: (t) => 1 + 1 / (math.tan(t) * math.tan(t)),
          rightValue: (t) => 1 / (math.sin(t) * math.sin(t)),
          description: 'Divide first identity by sin²θ',
        ),
      ],
    ),
    _IdentityCategory(
      name: 'Double Angle',
      identities: [
        _Identity(
          latex: r'\sin(2\theta) = 2\sin\theta\cos\theta',
          leftValue: (t) => math.sin(2 * t),
          rightValue: (t) => 2 * math.sin(t) * math.cos(t),
          description: 'Sine double angle formula',
        ),
        _Identity(
          latex: r'\cos(2\theta) = \cos^2\theta - \sin^2\theta',
          leftValue: (t) => math.cos(2 * t),
          rightValue: (t) =>
              math.cos(t) * math.cos(t) - math.sin(t) * math.sin(t),
          description: 'Cosine double angle formula',
        ),
        _Identity(
          latex: r'\cos(2\theta) = 2\cos^2\theta - 1',
          leftValue: (t) => math.cos(2 * t),
          rightValue: (t) => 2 * math.cos(t) * math.cos(t) - 1,
          description: 'Alternative form (useful for integration)',
        ),
        _Identity(
          latex: r'\cos(2\theta) = 1 - 2\sin^2\theta',
          leftValue: (t) => math.cos(2 * t),
          rightValue: (t) => 1 - 2 * math.sin(t) * math.sin(t),
          description: 'Another alternative form',
        ),
      ],
    ),
    _IdentityCategory(
      name: 'Half Angle',
      identities: [
        _Identity(
          latex: r'\sin^2\theta = \frac{1 - \cos(2\theta)}{2}',
          leftValue: (t) => math.sin(t) * math.sin(t),
          rightValue: (t) => (1 - math.cos(2 * t)) / 2,
          description: 'Power reduction for sin²',
        ),
        _Identity(
          latex: r'\cos^2\theta = \frac{1 + \cos(2\theta)}{2}',
          leftValue: (t) => math.cos(t) * math.cos(t),
          rightValue: (t) => (1 + math.cos(2 * t)) / 2,
          description: 'Power reduction for cos²',
        ),
      ],
    ),
    _IdentityCategory(
      name: 'Sum/Difference',
      identities: [
        _Identity(
          latex:
              r'\sin(\alpha + \beta) = \sin\alpha\cos\beta + \cos\alpha\sin\beta',
          leftValue: (t) => math.sin(t + math.pi / 6),
          rightValue: (t) =>
              math.sin(t) * math.cos(math.pi / 6) +
              math.cos(t) * math.sin(math.pi / 6),
          description: 'Using α=θ, β=π/6',
        ),
        _Identity(
          latex:
              r'\cos(\alpha + \beta) = \cos\alpha\cos\beta - \sin\alpha\sin\beta',
          leftValue: (t) => math.cos(t + math.pi / 6),
          rightValue: (t) =>
              math.cos(t) * math.cos(math.pi / 6) -
              math.sin(t) * math.sin(math.pi / 6),
          description: 'Using α=θ, β=π/6',
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final category = _categories[_categoryIndex];
    final degrees = _theta * 180 / math.pi;

    return Scaffold(
      body: AnimatedBackground(
        category: 'trigonometry',
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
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
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        'Trig Identities',
                        style: AppTheme.headingMedium,
                      ),
                    ),
                  ],
                ),
              ),

              // Category selector
              SizedBox(
                height: 45,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    final isSelected = index == _categoryIndex;
                    return GestureDetector(
                      onTap: () => setState(() => _categoryIndex = index),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.accentPurple.withValues(alpha: 0.2)
                              : AppTheme.cardDark.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.accentPurple
                                : AppTheme.textSecondary.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            _categories[index].name,
                            style: AppTheme.bodyMedium.copyWith(
                              color: isSelected
                                  ? AppTheme.accentPurple
                                  : AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),

              // Theta value
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: AppTheme.glassCard(
                  borderColor: AppTheme.accentPurple,
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'θ = ',
                          style: AppTheme.mathFont.copyWith(fontSize: 18),
                        ),
                        Text(
                          '${degrees.toStringAsFixed(0)}°',
                          style: AppTheme.mathFont.copyWith(
                            color: AppTheme.accentYellow,
                            fontSize: 24,
                          ),
                        ),
                        Text(
                          ' = ${(_theta / math.pi).toStringAsFixed(2)}π',
                          style: AppTheme.mathFont.copyWith(
                            color: AppTheme.textSecondary,
                            fontSize: 16,
                          ),
                        ),
                      ],
                    ),
                    Slider(
                      value: _theta,
                      min: 0.01,
                      max: 2 * math.pi - 0.01,
                      activeColor: AppTheme.accentPurple,
                      onChanged: (v) => setState(() => _theta = v),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _ValueChip(
                          label: 'sinθ',
                          value: math.sin(_theta).toStringAsFixed(3),
                          color: AppTheme.accentPink,
                        ),
                        _ValueChip(
                          label: 'cosθ',
                          value: math.cos(_theta).toStringAsFixed(3),
                          color: AppTheme.accentGreen,
                        ),
                        _ValueChip(
                          label: 'tanθ',
                          value: math.tan(_theta).toStringAsFixed(3),
                          color: AppTheme.accentOrange,
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Identities list
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: category.identities.length,
                  itemBuilder: (context, index) {
                    final identity = category.identities[index];
                    final leftVal = identity.leftValue(_theta);
                    final rightVal = identity.rightValue(_theta);
                    final isEqual = (leftVal - rightVal).abs() < 0.0001;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.all(16),
                      decoration: AppTheme.glassCard(
                        borderColor: isEqual
                            ? AppTheme.accentGreen
                            : AppTheme.accentPink,
                      ),
                      child: Column(
                        children: [
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Math.tex(
                              identity.latex,
                              textStyle: const TextStyle(
                                fontSize: 18,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                leftVal.isFinite
                                    ? leftVal.toStringAsFixed(4)
                                    : '∞',
                                style: AppTheme.mathFont.copyWith(
                                  color: AppTheme.accentCyan,
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                child: Icon(
                                  isEqual ? Icons.check_circle : Icons.error,
                                  color: isEqual
                                      ? AppTheme.accentGreen
                                      : AppTheme.accentPink,
                                  size: 20,
                                ),
                              ),
                              Text(
                                rightVal.isFinite
                                    ? rightVal.toStringAsFixed(4)
                                    : '∞',
                                style: AppTheme.mathFont.copyWith(
                                  color: AppTheme.accentCyan,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            identity.description,
                            style: AppTheme.bodyMedium.copyWith(fontSize: 11),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ValueChip extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ValueChip({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: AppTheme.mathFont.copyWith(color: color, fontSize: 12),
        ),
        Text(value, style: AppTheme.mathFont.copyWith(fontSize: 14)),
      ],
    );
  }
}

class _IdentityCategory {
  final String name;
  final List<_Identity> identities;

  const _IdentityCategory({required this.name, required this.identities});
}

class _Identity {
  final String latex;
  final double Function(double) leftValue;
  final double Function(double) rightValue;
  final String description;

  const _Identity({
    required this.latex,
    required this.leftValue,
    required this.rightValue,
    required this.description,
  });
}
