import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/animated_background.dart';

/// Step-by-step integration by parts visualizer
class IntegrationByPartsScreen extends StatefulWidget {
  const IntegrationByPartsScreen({super.key});

  @override
  State<IntegrationByPartsScreen> createState() =>
      _IntegrationByPartsScreenState();
}

class _IntegrationByPartsScreenState extends State<IntegrationByPartsScreen> {
  int _currentStep = 0;
  int _exampleIndex = 0;

  final List<_ByPartsExample> _examples = [
    _ByPartsExample(
      title: '∫ x·eˣ dx',
      integral: r'\int x \cdot e^x \, dx',
      steps: [
        _Step(
          title: 'Identify u and dv',
          latex: r'u = x, \quad dv = e^x \, dx',
          explanation: 'Using LIATE: Algebraic before Exponential',
        ),
        _Step(
          title: 'Find du and v',
          latex: r'du = dx, \quad v = e^x',
          explanation: 'Differentiate u, integrate dv',
        ),
        _Step(
          title: 'Apply formula',
          latex: r'\int u \, dv = uv - \int v \, du',
          explanation: 'Integration by parts formula',
        ),
        _Step(
          title: 'Substitute',
          latex: r'= x \cdot e^x - \int e^x \, dx',
          explanation: 'Plug in our values',
        ),
        _Step(
          title: 'Solve remaining integral',
          latex: r'= x \cdot e^x - e^x + C',
          explanation: '∫eˣ dx = eˣ',
        ),
        _Step(
          title: 'Factor result',
          latex: r'= e^x(x - 1) + C',
          explanation: 'Final simplified answer',
        ),
      ],
    ),
    _ByPartsExample(
      title: '∫ ln(x) dx',
      integral: r'\int \ln(x) \, dx',
      steps: [
        _Step(
          title: 'Identify u and dv',
          latex: r'u = \ln(x), \quad dv = dx',
          explanation: 'Log is chosen as u (LIATE rule)',
        ),
        _Step(
          title: 'Find du and v',
          latex: r'du = \frac{1}{x} \, dx, \quad v = x',
          explanation: 'Differentiate ln(x), integrate 1',
        ),
        _Step(
          title: 'Apply formula',
          latex: r'= x \ln(x) - \int x \cdot \frac{1}{x} \, dx',
          explanation: 'uv - ∫v du',
        ),
        _Step(
          title: 'Simplify',
          latex: r'= x \ln(x) - \int 1 \, dx',
          explanation: 'x · (1/x) = 1',
        ),
        _Step(
          title: 'Final answer',
          latex: r'= x \ln(x) - x + C',
          explanation: '∫1 dx = x',
        ),
      ],
    ),
    _ByPartsExample(
      title: '∫ x·sin(x) dx',
      integral: r'\int x \cdot \sin(x) \, dx',
      steps: [
        _Step(
          title: 'Identify u and dv',
          latex: r'u = x, \quad dv = \sin(x) \, dx',
          explanation: 'Algebraic before Trig (LIATE)',
        ),
        _Step(
          title: 'Find du and v',
          latex: r'du = dx, \quad v = -\cos(x)',
          explanation: '∫sin(x) dx = -cos(x)',
        ),
        _Step(
          title: 'Apply formula',
          latex: r'= -x\cos(x) - \int -\cos(x) \, dx',
          explanation: 'uv - ∫v du',
        ),
        _Step(
          title: 'Simplify',
          latex: r'= -x\cos(x) + \int \cos(x) \, dx',
          explanation: 'Double negative becomes positive',
        ),
        _Step(
          title: 'Final answer',
          latex: r'= -x\cos(x) + \sin(x) + C',
          explanation: '∫cos(x) dx = sin(x)',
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
                          Text(
                            'Integration by Parts',
                            style: AppTheme.headingMedium,
                          ),
                          Text(
                            '∫u dv = uv - ∫v du',
                            style: AppTheme.mathFont.copyWith(
                              color: AppTheme.accentPink,
                              fontSize: 14,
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
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.accentPink.withValues(alpha: 0.2)
                              : AppTheme.cardDark.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected
                                ? AppTheme.accentPink
                                : AppTheme.textSecondary.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            _examples[index].title,
                            style: AppTheme.mathFont.copyWith(
                              color: isSelected
                                  ? AppTheme.accentPink
                                  : AppTheme.textSecondary,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),

              // Original integral
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(16),
                decoration: AppTheme.glassCard(
                  borderColor: AppTheme.accentPink,
                ),
                child: Column(
                  children: [
                    Text('Problem', style: AppTheme.bodyMedium),
                    const SizedBox(height: 8),
                    Math.tex(
                      example.integral,
                      textStyle: const TextStyle(
                        fontSize: 24,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Progress indicator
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

              const SizedBox(height: 24),

              // Current step
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(24),
                  decoration: AppTheme.glassCard(
                    borderColor: AppTheme.accentGreen,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Step ${_currentStep + 1}: ${step.title}',
                          style: AppTheme.headingSmall.copyWith(
                            color: AppTheme.accentGreen,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Math.tex(
                          step.latex,
                          textStyle: const TextStyle(
                            fontSize: 22,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 24),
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
              ),

              const SizedBox(height: 16),

              // Navigation buttons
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
                            border: Border.all(
                              color: AppTheme.textSecondary.withValues(alpha: 0.3),
                            ),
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
                                      AppTheme.accentPink,
                                      AppTheme.accentPurple,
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

class _ByPartsExample {
  final String title;
  final String integral;
  final List<_Step> steps;

  const _ByPartsExample({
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
