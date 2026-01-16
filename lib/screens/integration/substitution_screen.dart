import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/animated_background.dart';

/// Step-by-step u-substitution visualizer
class SubstitutionScreen extends StatefulWidget {
  const SubstitutionScreen({super.key});

  @override
  State<SubstitutionScreen> createState() => _SubstitutionScreenState();
}

class _SubstitutionScreenState extends State<SubstitutionScreen> {
  int _currentStep = 0;
  int _exampleIndex = 0;

  final List<_SubstitutionExample> _examples = [
    _SubstitutionExample(
      title: '∫ 2x·cos(x²) dx',
      integral: r'\int 2x \cos(x^2) \, dx',
      steps: [
        _Step(
          title: 'Identify the inner function',
          latex: r'u = x^2',
          explanation: 'Look for a function and its derivative',
        ),
        _Step(
          title: 'Find du',
          latex: r'\frac{du}{dx} = 2x \implies du = 2x \, dx',
          explanation: 'Differentiate u with respect to x',
        ),
        _Step(
          title: 'Substitute',
          latex: r'\int \cos(u) \, du',
          explanation: 'Replace x² with u and 2x dx with du',
        ),
        _Step(
          title: 'Integrate',
          latex: r'= \sin(u) + C',
          explanation: '∫cos(u) du = sin(u)',
        ),
        _Step(
          title: 'Back-substitute',
          latex: r'= \sin(x^2) + C',
          explanation: 'Replace u back with x²',
        ),
      ],
    ),
    _SubstitutionExample(
      title: '∫ eˢⁱⁿˣ·cos(x) dx',
      integral: r'\int e^{\sin x} \cos(x) \, dx',
      steps: [
        _Step(
          title: 'Identify inner function',
          latex: r'u = \sin(x)',
          explanation: 'sin(x) is inside the exponential',
        ),
        _Step(
          title: 'Find du',
          latex: r'du = \cos(x) \, dx',
          explanation: 'Derivative of sin(x) is cos(x)',
        ),
        _Step(
          title: 'Substitute',
          latex: r'\int e^u \, du',
          explanation: 'Perfect substitution!',
        ),
        _Step(
          title: 'Integrate',
          latex: r'= e^u + C',
          explanation: '∫eᵘ du = eᵘ',
        ),
        _Step(
          title: 'Back-substitute',
          latex: r'= e^{\sin x} + C',
          explanation: 'Replace u with sin(x)',
        ),
      ],
    ),
    _SubstitutionExample(
      title: '∫ x/(x²+1) dx',
      integral: r'\int \frac{x}{x^2+1} \, dx',
      steps: [
        _Step(
          title: 'Identify inner function',
          latex: r'u = x^2 + 1',
          explanation: 'The denominator looks promising',
        ),
        _Step(
          title: 'Find du',
          latex: r'du = 2x \, dx \implies x \, dx = \frac{1}{2} du',
          explanation: 'Solve for x dx',
        ),
        _Step(
          title: 'Substitute',
          latex:
              r'\int \frac{1}{u} \cdot \frac{1}{2} \, du = \frac{1}{2} \int \frac{1}{u} \, du',
          explanation: 'Factor out the constant',
        ),
        _Step(
          title: 'Integrate',
          latex: r'= \frac{1}{2} \ln|u| + C',
          explanation: '∫(1/u) du = ln|u|',
        ),
        _Step(
          title: 'Back-substitute',
          latex: r'= \frac{1}{2} \ln(x^2+1) + C',
          explanation: 'x²+1 is always positive',
        ),
      ],
    ),
    _SubstitutionExample(
      title: '∫ √(1-x²) dx (Trig sub)',
      integral: r'\int \sqrt{1-x^2} \, dx',
      steps: [
        _Step(
          title: 'Trig substitution',
          latex: r'x = \sin(\theta), \quad dx = \cos(\theta) \, d\theta',
          explanation: 'For √(a²-x²), use x = a·sin(θ)',
        ),
        _Step(
          title: 'Simplify radical',
          latex: r'\sqrt{1-\sin^2\theta} = \sqrt{\cos^2\theta} = \cos\theta',
          explanation: 'Pythagorean identity: 1-sin²θ = cos²θ',
        ),
        _Step(
          title: 'Substitute everything',
          latex:
              r'\int \cos\theta \cdot \cos\theta \, d\theta = \int \cos^2\theta \, d\theta',
          explanation: 'Now it\'s a standard trig integral',
        ),
        _Step(
          title: 'Use half-angle',
          latex:
              r'= \int \frac{1+\cos(2\theta)}{2} \, d\theta = \frac{\theta}{2} + \frac{\sin(2\theta)}{4}',
          explanation: 'cos²θ = (1+cos2θ)/2',
        ),
        _Step(
          title: 'Back-substitute',
          latex: r'= \frac{\sin^{-1}(x)}{2} + \frac{x\sqrt{1-x^2}}{2} + C',
          explanation: 'θ = arcsin(x), sin2θ = 2sinθcosθ',
        ),
      ],
    ),
  ];

  void _nextStep() {
    if (_currentStep < _examples[_exampleIndex].steps.length - 1) {
      setState(() => _currentStep++);
    }
  }

  void _prevStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  void _changeExample(int index) {
    setState(() {
      _exampleIndex = index;
      _currentStep = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final example = _examples[_exampleIndex];
    final step = example.steps[_currentStep];

    return Scaffold(
      body: AnimatedBackground(
        category: 'integration',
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
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('U-Substitution', style: AppTheme.headingMedium),
                          Text(
                            '∫f(g(x))·g\'(x) dx = ∫f(u) du',
                            style: AppTheme.mathFont.copyWith(
                              color: AppTheme.accentCyan,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Example selector
              SizedBox(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _examples.length,
                  itemBuilder: (context, index) {
                    final isSelected = index == _exampleIndex;
                    return GestureDetector(
                      onTap: () => _changeExample(index),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.accentCyan.withValues(alpha: 0.2)
                              : AppTheme.cardDark.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.accentCyan
                                : AppTheme.textSecondary.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            'Ex ${index + 1}',
                            style: AppTheme.bodyMedium.copyWith(
                              color: isSelected
                                  ? AppTheme.accentCyan
                                  : AppTheme.textSecondary,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 16),

              // Original integral
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: AppTheme.glassCard(
                  borderColor: AppTheme.accentCyan,
                ),
                child: Column(
                  children: [
                    Text('Problem', style: AppTheme.bodyMedium),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Math.tex(
                        example.integral,
                        textStyle: const TextStyle(
                          fontSize: 22,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Progress
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: List.generate(example.steps.length, (index) {
                    final isComplete = index <= _currentStep;
                    return Expanded(
                      child: Container(
                        height: 4,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          color: isComplete
                              ? AppTheme.accentGreen
                              : AppTheme.textSecondary.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    );
                  }),
                ),
              ),

              const SizedBox(height: 16),

              // Current step
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(20),
                  decoration: AppTheme.glassCard(
                    borderColor: AppTheme.accentGreen,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Step ${_currentStep + 1}: ${step.title}',
                        style: AppTheme.headingSmall.copyWith(
                          color: AppTheme.accentGreen,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Math.tex(
                          step.latex,
                          textStyle: const TextStyle(
                            fontSize: 20,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppTheme.accentYellow.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.lightbulb,
                              color: AppTheme.accentYellow,
                              size: 18,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                step.explanation,
                                style: AppTheme.bodyMedium,
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Navigation
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: _prevStep,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            color: _currentStep > 0
                                ? AppTheme.cardDark
                                : AppTheme.cardDark.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.arrow_back,
                                color: _currentStep > 0
                                    ? AppTheme.textPrimary
                                    : AppTheme.textSecondary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Previous',
                                style: AppTheme.bodyMedium.copyWith(
                                  color: _currentStep > 0
                                      ? AppTheme.textPrimary
                                      : AppTheme.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: GestureDetector(
                        onTap: _nextStep,
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            gradient: _currentStep < example.steps.length - 1
                                ? const LinearGradient(
                                    colors: [
                                      AppTheme.accentCyan,
                                      AppTheme.accentGreen,
                                    ],
                                  )
                                : null,
                            color: _currentStep < example.steps.length - 1
                                ? null
                                : AppTheme.cardDark.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                'Next',
                                style: AppTheme.bodyMedium.copyWith(
                                  color: _currentStep < example.steps.length - 1
                                      ? Colors.white
                                      : AppTheme.textSecondary,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                Icons.arrow_forward,
                                color: _currentStep < example.steps.length - 1
                                    ? Colors.white
                                    : AppTheme.textSecondary,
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
          ),
        ),
      ),
    );
  }
}

class _SubstitutionExample {
  final String title;
  final String integral;
  final List<_Step> steps;

  const _SubstitutionExample({
    required this.title,
    required this.integral,
    required this.steps,
  });
}

class _Step {
  final String title;
  final String latex;
  final String explanation;

  const _Step({
    required this.title,
    required this.latex,
    required this.explanation,
  });
}
