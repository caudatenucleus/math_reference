import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import '../../core/theme/app_theme.dart';
import '../../core/data/formulas_data.dart';
import '../../core/models/formula.dart';
import '../../widgets/animated_background.dart';

/// Formula matching quiz game
class FormulaMatcherScreen extends StatefulWidget {
  const FormulaMatcherScreen({super.key});

  @override
  State<FormulaMatcherScreen> createState() => _FormulaMatcherScreenState();
}

class _FormulaMatcherScreenState extends State<FormulaMatcherScreen>
    with TickerProviderStateMixin {
  late List<Formula> _allFormulas;
  late Formula _currentQuestion;
  late List<String> _options;
  int _score = 0;
  int _total = 0;
  int _streak = 0;
  bool _answered = false;
  String? _selectedAnswer;
  late AnimationController _shakeController;
  late AnimationController _celebrateController;
  late Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();
    _allFormulas = FormulasData.getAllFormulas()
        .where((f) => f.latex.isNotEmpty)
        .toList();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _celebrateController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _shakeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.elasticIn),
    );
    _generateQuestion();
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _celebrateController.dispose();
    super.dispose();
  }

  void _generateQuestion() {
    final random = math.Random();
    _currentQuestion = _allFormulas[random.nextInt(_allFormulas.length)];

    // Generate wrong answers
    final wrongAnswers = <String>[];
    while (wrongAnswers.length < 3) {
      final wrongFormula = _allFormulas[random.nextInt(_allFormulas.length)];
      if (wrongFormula.description != _currentQuestion.description &&
          !wrongAnswers.contains(wrongFormula.description)) {
        wrongAnswers.add(wrongFormula.description);
      }
    }

    _options = [...wrongAnswers, _currentQuestion.description]..shuffle();
    _answered = false;
    _selectedAnswer = null;
  }

  void _checkAnswer(String answer) {
    if (_answered) return;

    setState(() {
      _answered = true;
      _selectedAnswer = answer;
      _total++;

      if (answer == _currentQuestion.description) {
        _score++;
        _streak++;
        _celebrateController.forward(from: 0);
      } else {
        _streak = 0;
        _shakeController.forward(from: 0);
      }
    });

    // Auto advance after delay
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _generateQuestion();
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isCorrect = _selectedAnswer == _currentQuestion.description;

    return Scaffold(
      body: AnimatedBackground(
        category: 'games',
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
                        'Formula Quiz',
                        style: AppTheme.headingMedium,
                      ),
                    ),
                  ],
                ),
              ),

              // Score display
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                decoration: AppTheme.glassCard(
                  borderColor: AppTheme.accentYellow,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _ScoreItem(
                      label: 'Score',
                      value: '$_score/$_total',
                      color: AppTheme.accentGreen,
                    ),
                    Container(
                      width: 1,
                      height: 30,
                      color: AppTheme.textSecondary.withValues(alpha: 0.3),
                    ),
                    _ScoreItem(
                      label: 'Streak',
                      value: '🔥 $_streak',
                      color: AppTheme.accentOrange,
                    ),
                    Container(
                      width: 1,
                      height: 30,
                      color: AppTheme.textSecondary.withValues(alpha: 0.3),
                    ),
                    _ScoreItem(
                      label: 'Accuracy',
                      value: _total > 0
                          ? '${(_score * 100 / _total).round()}%'
                          : '-',
                      color: AppTheme.accentCyan,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Question
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      Text(
                        'What is this integral?',
                        style: AppTheme.headingSmall,
                      ),
                      const SizedBox(height: 24),

                      // Formula display
                      AnimatedBuilder(
                        animation: _shakeAnimation,
                        builder: (context, child) {
                          final shake = _answered && !isCorrect
                              ? math.sin(_shakeAnimation.value * math.pi * 4) *
                                    10
                              : 0.0;
                          return Transform.translate(
                            offset: Offset(shake, 0),
                            child: child,
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: _answered
                                ? (isCorrect
                                      ? AppTheme.accentGreen.withValues(alpha: 0.1)
                                      : AppTheme.accentPink.withValues(alpha: 0.1))
                                : AppTheme.cardDark.withValues(alpha: 0.6),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: _answered
                                  ? (isCorrect
                                        ? AppTheme.accentGreen
                                        : AppTheme.accentPink)
                                  : AppTheme.accentYellow.withValues(alpha: 0.3),
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Math.tex(
                                _currentQuestion.latex,
                                textStyle: const TextStyle(
                                  fontSize: 22,
                                  color: AppTheme.textPrimary,
                                ),
                                mathStyle: MathStyle.display,
                              ),
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Options
                      Expanded(
                        child: ListView.builder(
                          itemCount: _options.length,
                          itemBuilder: (context, index) {
                            final option = _options[index];
                            final isSelected = _selectedAnswer == option;
                            final isCorrectOption =
                                option == _currentQuestion.description;

                            Color bgColor = AppTheme.cardDark.withValues(alpha: 0.5);
                            Color borderColor = AppTheme.textSecondary
                                .withValues(alpha: 0.3);

                            if (_answered) {
                              if (isCorrectOption) {
                                bgColor = AppTheme.accentGreen.withValues(alpha: 0.2);
                                borderColor = AppTheme.accentGreen;
                              } else if (isSelected && !isCorrectOption) {
                                bgColor = AppTheme.accentPink.withValues(alpha: 0.2);
                                borderColor = AppTheme.accentPink;
                              }
                            }

                            return GestureDetector(
                              onTap: () => _checkAnswer(option),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 300),
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: bgColor,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: borderColor,
                                    width: 2,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: borderColor.withValues(alpha: 0.3),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Center(
                                        child: Text(
                                          String.fromCharCode(
                                            65 + index,
                                          ), // A, B, C, D
                                          style: AppTheme.headingSmall.copyWith(
                                            color: _answered && isCorrectOption
                                                ? AppTheme.accentGreen
                                                : AppTheme.textPrimary,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        option,
                                        style: AppTheme.bodyLarge.copyWith(
                                          color: _answered && isCorrectOption
                                              ? AppTheme.accentGreen
                                              : AppTheme.textPrimary,
                                        ),
                                      ),
                                    ),
                                    if (_answered && isCorrectOption)
                                      const Icon(
                                        Icons.check_circle,
                                        color: AppTheme.accentGreen,
                                      ),
                                    if (_answered &&
                                        isSelected &&
                                        !isCorrectOption)
                                      const Icon(
                                        Icons.cancel,
                                        color: AppTheme.accentPink,
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScoreItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _ScoreItem({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: AppTheme.bodyMedium.copyWith(fontSize: 11)),
        const SizedBox(height: 4),
        Text(
          value,
          style: AppTheme.headingSmall.copyWith(color: color, fontSize: 18),
        ),
      ],
    );
  }
}
