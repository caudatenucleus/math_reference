import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import '../../core/models/lesson.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/animated_background.dart';
import '../../widgets/parameter_slider.dart';

/// Screen for viewing and progressing through a lesson with EMBEDDED visualizations
class LessonViewerScreen extends StatefulWidget {
  final Lesson lesson;

  const LessonViewerScreen({super.key, required this.lesson});

  @override
  State<LessonViewerScreen> createState() => _LessonViewerScreenState();
}

class _LessonViewerScreenState extends State<LessonViewerScreen>
    with TickerProviderStateMixin {
  int _currentStep = 0;
  int? _selectedAnswer;
  bool _showExplanation = false;

  // Interactive state for embedded visualizations
  double _interactiveParam1 = 1.0;
  double _interactiveParam2 = 0.5;
  double _angle = math.pi / 4;
  late AnimationController _animController;
  bool _isAnimating = false;

  LessonStep get _step => widget.lesson.steps[_currentStep];
  bool get _isFirstStep => _currentStep == 0;
  bool get _isLastStep => _currentStep == widget.lesson.steps.length - 1;

  @override
  void initState() {
    super.initState();
    _animController =
        AnimationController(vsync: this, duration: const Duration(seconds: 4))
          ..addListener(() {
            if (_isAnimating) {
              setState(() {
                _angle = _animController.value * 2 * math.pi;
              });
            }
          });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  void _toggleAnimation() {
    setState(() {
      _isAnimating = !_isAnimating;
      if (_isAnimating) {
        _animController.repeat();
      } else {
        _animController.stop();
      }
    });
  }

  void _nextStep() {
    if (!_isLastStep) {
      setState(() {
        _currentStep++;
        _selectedAnswer = null;
        _showExplanation = false;
      });
    }
  }

  void _prevStep() {
    if (!_isFirstStep) {
      setState(() {
        _currentStep--;
        _selectedAnswer = null;
        _showExplanation = false;
      });
    }
  }

  void _selectAnswer(int index) {
    if (_selectedAnswer != null) {
      return;
    }
    setState(() {
      _selectedAnswer = index;
      _showExplanation = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBackground(
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              _buildProgressBar(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: _buildStepContent(),
                ),
              ),
              _buildNavigation(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.cardDark.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.close,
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
                Text(widget.lesson.title, style: AppTheme.headingSmall),
                Text(
                  'Step ${_currentStep + 1} of ${widget.lesson.steps.length}',
                  style: AppTheme.bodyMedium.copyWith(fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: List.generate(widget.lesson.steps.length, (index) {
          final isComplete = index < _currentStep;
          final isCurrent = index == _currentStep;
          return Expanded(
            child: Container(
              height: 4,
              margin: const EdgeInsets.symmetric(horizontal: 1),
              decoration: BoxDecoration(
                color: isComplete
                    ? widget.lesson.color
                    : isCurrent
                    ? widget.lesson.color.withValues(alpha: 0.5)
                    : AppTheme.textSecondary.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildStepContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 12),
        _buildStepTypeChip(),
        const SizedBox(height: 12),
        Text(
          _step.title,
          style: AppTheme.headingSmall.copyWith(color: widget.lesson.color),
        ),
        const SizedBox(height: 16),

        // Main content card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: AppTheme.glassCard(borderColor: widget.lesson.color),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _step.content,
                style: AppTheme.bodyMedium.copyWith(fontSize: 15, height: 1.5),
              ),
              if (_step.latex != null) ...[
                const SizedBox(height: 16),
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: widget.lesson.color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Math.tex(
                      _step.latex!,
                      textStyle: const TextStyle(
                        fontSize: 20,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),

        // EMBEDDED INTERACTIVE VISUALIZATION
        if (_step.type == LessonStepType.visualization &&
            _step.interactiveWidget != null) ...[
          const SizedBox(height: 16),
          _buildEmbeddedVisualization(_step.interactiveWidget!),
        ],

        // Challenge question
        if (_step.challenge != null) ...[
          const SizedBox(height: 16),
          _buildChallenge(_step.challenge!),
        ],

        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildStepTypeChip() {
    IconData icon;
    String label;
    Color color;

    switch (_step.type) {
      case LessonStepType.explanation:
        icon = Icons.menu_book;
        label = 'Learn';
        color = AppTheme.accentCyan;
      case LessonStepType.insight:
        icon = Icons.lightbulb;
        label = 'Key Insight';
        color = AppTheme.accentYellow;
      case LessonStepType.visualization:
        icon = Icons.touch_app;
        label = 'Try It!';
        color = AppTheme.accentPurple;
      case LessonStepType.challenge:
        icon = Icons.quiz;
        label = 'Quiz';
        color = AppTheme.accentOrange;
      case LessonStepType.realWorld:
        icon = Icons.public;
        label = 'Real World';
        color = AppTheme.accentGreen;
    }

    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withValues(alpha: 0.5)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  color: color,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// Build EMBEDDED interactive visualizations based on widget type
  Widget _buildEmbeddedVisualization(String widgetType) {
    switch (widgetType) {
      case 'unit_circle':
        return _buildUnitCircleVisualization();
      case 'derivative':
        return _buildDerivativeVisualization();
      case 'riemann_sums':
        return _buildRiemannSumsVisualization();
      case 'right_triangle':
        return _buildRightTriangleVisualization();
      case 'sine_wave':
        return _buildSineWaveVisualization();
      case 'exponential':
        return _buildExponentialVisualization();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildUnitCircleVisualization() {
    final sinVal = math.sin(_angle);
    final cosVal = math.cos(_angle);
    final degrees = (_angle * 180 / math.pi).round();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.glassCard(borderColor: AppTheme.accentCyan),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '🔵 Interactive Unit Circle',
                style: AppTheme.headingSmall.copyWith(fontSize: 14),
              ),
              IconButton(
                onPressed: _toggleAnimation,
                icon: Icon(
                  _isAnimating ? Icons.pause : Icons.play_arrow,
                  color: AppTheme.accentCyan,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 200,
            child: CustomPaint(
              painter: _UnitCirclePainter(angle: _angle),
              size: const Size(200, 200),
            ),
          ),
          const SizedBox(height: 12),
          // Value display
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.cardDark,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: _ValueDisplay(
                    label: 'θ',
                    value: '$degrees°',
                    color: AppTheme.textPrimary,
                  ),
                ),
                Expanded(
                  child: _ValueDisplay(
                    label: 'cos(θ)',
                    value: cosVal.toStringAsFixed(3),
                    color: AppTheme.accentCyan,
                  ),
                ),
                Expanded(
                  child: _ValueDisplay(
                    label: 'sin(θ)',
                    value: sinVal.toStringAsFixed(3),
                    color: AppTheme.accentPink,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          // Slider to control angle
          ParameterSlider(
            label: 'Drag to change angle θ',
            value: _angle,
            min: 0,
            max: 2 * math.pi,
            accentColor: AppTheme.accentCyan,
            onChanged: (v) => setState(() => _angle = v),
          ),
          const SizedBox(height: 8),
          // Real-time explanation
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.accentYellow.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.lightbulb,
                  color: AppTheme.accentYellow,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _getUnitCircleExplanation(degrees),
                    style: AppTheme.bodyMedium.copyWith(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _getUnitCircleExplanation(int degrees) {
    if (degrees == 0 || degrees == 360) {
      return 'At 0°: cos=1 (rightmost point), sin=0';
    }
    if (degrees == 90) {
      return 'At 90°: cos=0, sin=1 (top of circle)';
    }
    if (degrees == 180) {
      return 'At 180°: cos=-1 (leftmost), sin=0';
    }
    if (degrees == 270) {
      return 'At 270°: cos=0, sin=-1 (bottom)';
    }
    if (degrees == 45) {
      return 'At 45°: sin=cos=√2/2 ≈ 0.707 (equal!)';
    }
    if (degrees < 90) {
      return 'Quadrant I: Both sin and cos are positive';
    }
    if (degrees < 180) {
      return 'Quadrant II: sin positive, cos negative';
    }
    if (degrees < 270) {
      return 'Quadrant III: Both sin and cos are negative';
    }
    return 'Quadrant IV: sin negative, cos positive';
  }

  Widget _buildDerivativeVisualization() {
    final x = _interactiveParam1;
    final y = x * x; // f(x) = x²
    final slope = 2 * x; // f'(x) = 2x

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.glassCard(borderColor: AppTheme.accentGreen),
      child: Column(
        children: [
          Text(
            '📈 Derivative = Slope at a Point',
            style: AppTheme.headingSmall.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 180,
            child: CustomPaint(
              painter: _DerivativePainter(x: x),
              size: const Size(double.infinity, 180),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.cardDark,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: _ValueDisplay(
                    label: 'x',
                    value: x.toStringAsFixed(2),
                    color: AppTheme.textPrimary,
                  ),
                ),
                Expanded(
                  child: _ValueDisplay(
                    label: 'f(x)=x²',
                    value: y.toStringAsFixed(2),
                    color: AppTheme.accentPink,
                  ),
                ),
                Expanded(
                  child: _ValueDisplay(
                    label: "f'(x)=2x",
                    value: slope.toStringAsFixed(2),
                    color: AppTheme.accentGreen,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ParameterSlider(
            label: 'Move point along curve',
            value: _interactiveParam1,
            min: -2,
            max: 2,
            accentColor: AppTheme.accentGreen,
            onChanged: (v) => setState(() => _interactiveParam1 = v),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.accentYellow.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.lightbulb,
                  color: AppTheme.accentYellow,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    slope.abs() < 0.1
                        ? 'Slope ≈ 0: The curve is flat here (minimum!)'
                        : slope > 0
                        ? 'Positive slope: Function is increasing'
                        : 'Negative slope: Function is decreasing',
                    style: AppTheme.bodyMedium.copyWith(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRiemannSumsVisualization() {
    final n = (_interactiveParam1 * 10).round().clamp(2, 20);
    final width = 2.0 / n;
    double sum = 0;
    for (int i = 0; i < n; i++) {
      final x = i * width;
      sum += x * x * width;
    }
    const exactArea = 8.0 / 3; // ∫x² from 0 to 2

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.glassCard(borderColor: AppTheme.accentPink),
      child: Column(
        children: [
          Text(
            '📊 Riemann Sums → Integral',
            style: AppTheme.headingSmall.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 150,
            child: CustomPaint(
              painter: _RiemannPainter(n: n),
              size: const Size(double.infinity, 150),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.cardDark,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: _ValueDisplay(
                    label: 'Rectangles',
                    value: '$n',
                    color: AppTheme.accentPink,
                  ),
                ),
                Expanded(
                  child: _ValueDisplay(
                    label: 'Approx',
                    value: sum.toStringAsFixed(3),
                    color: AppTheme.accentCyan,
                  ),
                ),
                Expanded(
                  child: _ValueDisplay(
                    label: 'Exact',
                    value: exactArea.toStringAsFixed(3),
                    color: AppTheme.accentGreen,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ParameterSlider(
            label: 'Number of rectangles',
            value: _interactiveParam1,
            min: 0.2,
            max: 2,
            accentColor: AppTheme.accentPink,
            onChanged: (v) => setState(() => _interactiveParam1 = v),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.accentYellow.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.lightbulb,
                  color: AppTheme.accentYellow,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    n < 5
                        ? 'Few rectangles = rough approximation'
                        : n < 10
                        ? 'Getting better! More rectangles = more accurate'
                        : 'Almost perfect! As n→∞, sum→exact integral',
                    style: AppTheme.bodyMedium.copyWith(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRightTriangleVisualization() {
    final a = _interactiveParam1;
    final u = _interactiveParam2 * a;
    final sqrtVal = math.sqrt((a * a - u * u).abs());

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.glassCard(borderColor: AppTheme.accentPurple),
      child: Column(
        children: [
          Text(
            '📐 √(a² - u²) = Height on Semicircle',
            style: AppTheme.headingSmall.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 150,
            child: CustomPaint(
              painter: _SemicirclePainter(a: a, u: u),
              size: const Size(double.infinity, 150),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.cardDark,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: _ValueDisplay(
                    label: 'a',
                    value: a.toStringAsFixed(2),
                    color: AppTheme.accentCyan,
                  ),
                ),
                Expanded(
                  child: _ValueDisplay(
                    label: 'u',
                    value: u.toStringAsFixed(2),
                    color: AppTheme.accentPink,
                  ),
                ),
                Expanded(
                  child: _ValueDisplay(
                    label: '√(a²-u²)',
                    value: sqrtVal.toStringAsFixed(2),
                    color: AppTheme.accentPurple,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          ParameterSlider(
            label: 'Adjust u (0 to a)',
            value: _interactiveParam2,
            min: 0,
            max: 1,
            accentColor: AppTheme.accentPink,
            onChanged: (v) => setState(() => _interactiveParam2 = v),
          ),
        ],
      ),
    );
  }

  Widget _buildSineWaveVisualization() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.glassCard(borderColor: AppTheme.accentPink),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '🌊 Sine Wave',
                style: AppTheme.headingSmall.copyWith(fontSize: 14),
              ),
              IconButton(
                onPressed: _toggleAnimation,
                icon: Icon(
                  _isAnimating ? Icons.pause : Icons.play_arrow,
                  color: AppTheme.accentPink,
                ),
              ),
            ],
          ),
          SizedBox(
            height: 120,
            child: CustomPaint(
              painter: _SineWavePainter(
                phase: _angle,
                amplitude: _interactiveParam1,
              ),
              size: const Size(double.infinity, 120),
            ),
          ),
          const SizedBox(height: 12),
          ParameterSlider(
            label: 'Amplitude',
            value: _interactiveParam1,
            min: 0.2,
            max: 2,
            accentColor: AppTheme.accentPink,
            onChanged: (v) => setState(() => _interactiveParam1 = v),
          ),
        ],
      ),
    );
  }

  Widget _buildExponentialVisualization() {
    final k = _interactiveParam1;
    final t = _interactiveParam2 * 4;
    final y = math.exp(k * t);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.glassCard(borderColor: AppTheme.accentGreen),
      child: Column(
        children: [
          Text(
            '📈 Exponential: y = e^(kt)',
            style: AppTheme.headingSmall.copyWith(fontSize: 14),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 140,
            child: CustomPaint(
              painter: _ExponentialPainter(k: k),
              size: const Size(double.infinity, 140),
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.cardDark,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: _ValueDisplay(
                    label: 'k',
                    value: k.toStringAsFixed(2),
                    color: k > 0 ? AppTheme.accentGreen : AppTheme.accentPink,
                  ),
                ),
                Expanded(
                  child: _ValueDisplay(
                    label: 't',
                    value: t.toStringAsFixed(1),
                    color: AppTheme.textPrimary,
                  ),
                ),
                Expanded(
                  child: _ValueDisplay(
                    label: 'e^(kt)',
                    value: y.toStringAsFixed(2),
                    color: AppTheme.accentCyan,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          ParameterSlider(
            label: 'Growth rate k',
            value: _interactiveParam1,
            min: -1,
            max: 1,
            accentColor: k > 0 ? AppTheme.accentGreen : AppTheme.accentPink,
            onChanged: (v) => setState(() => _interactiveParam1 = v),
          ),
          ParameterSlider(
            label: 'Time t',
            value: _interactiveParam2,
            min: 0,
            max: 1,
            accentColor: AppTheme.accentCyan,
            onChanged: (v) => setState(() => _interactiveParam2 = v),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppTheme.accentYellow.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.lightbulb,
                  color: AppTheme.accentYellow,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    k > 0
                        ? 'k > 0: Growth (population, compound interest)'
                        : k < 0
                        ? 'k < 0: Decay (radioactive, cooling)'
                        : 'k = 0: No change',
                    style: AppTheme.bodyMedium.copyWith(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChallenge(ChallengeQuestion challenge) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.glassCard(borderColor: AppTheme.accentOrange),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.quiz, color: AppTheme.accentOrange, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  challenge.question,
                  style: AppTheme.headingSmall.copyWith(fontSize: 14),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...List.generate(challenge.options.length, (index) {
            final isSelected = _selectedAnswer == index;
            final isCorrect = index == challenge.correctIndex;
            final showResult = _selectedAnswer != null;

            Color bgColor = AppTheme.cardDark;
            Color borderColor = AppTheme.textSecondary.withValues(alpha: 0.3);

            if (showResult) {
              if (isCorrect) {
                bgColor = AppTheme.accentGreen.withValues(alpha: 0.2);
                borderColor = AppTheme.accentGreen;
              } else if (isSelected) {
                bgColor = AppTheme.accentPink.withValues(alpha: 0.2);
                borderColor = AppTheme.accentPink;
              }
            }

            return GestureDetector(
              onTap: () => _selectAnswer(index),
              child: Container(
                margin: const EdgeInsets.only(bottom: 6),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: borderColor.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: showResult && isCorrect
                            ? const Icon(
                                Icons.check,
                                size: 16,
                                color: AppTheme.accentGreen,
                              )
                            : showResult && isSelected && !isCorrect
                            ? const Icon(
                                Icons.close,
                                size: 16,
                                color: AppTheme.accentPink,
                              )
                            : Text(
                                String.fromCharCode(65 + index),
                                style: TextStyle(
                                  color: borderColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        challenge.options[index],
                        style: AppTheme.bodyMedium.copyWith(fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
          if (_showExplanation) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.accentYellow.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.lightbulb,
                    color: AppTheme.accentYellow,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      challenge.explanation,
                      style: AppTheme.bodyMedium.copyWith(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildNavigation() {
    return Container(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          if (!_isFirstStep)
            Expanded(
              child: GestureDetector(
                onTap: _prevStep,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: AppTheme.cardDark,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.arrow_back,
                        color: AppTheme.textPrimary,
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Text('Back', style: AppTheme.bodyMedium),
                    ],
                  ),
                ),
              ),
            )
          else
            const Spacer(),
          const SizedBox(width: 10),
          Expanded(
            flex: 2,
            child: GestureDetector(
              onTap: _isLastStep ? () => Navigator.pop(context) : _nextStep,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      widget.lesson.color,
                      widget.lesson.color.withValues(alpha: 0.7),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _isLastStep ? 'Complete' : 'Continue',
                      style: AppTheme.bodyMedium.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      _isLastStep ? Icons.check : Icons.arrow_forward,
                      color: Colors.white,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ValueDisplay extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _ValueDisplay({
    required this.label,
    required this.value,
    required this.color,
  });
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: AppTheme.mathFont.copyWith(color: color, fontSize: 11),
          ),
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(value, style: AppTheme.mathFont.copyWith(fontSize: 16)),
        ),
      ],
    );
  }
}

// Custom painters for embedded visualizations
class _UnitCirclePainter extends CustomPainter {
  final double angle;
  _UnitCirclePainter({required this.angle});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 20;

    // Grid
    final gridPaint = Paint()
      ..color = AppTheme.textSecondary.withValues(alpha: 0.1)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(0, center.dy),
      Offset(size.width, center.dy),
      gridPaint,
    );
    canvas.drawLine(
      Offset(center.dx, 0),
      Offset(center.dx, size.height),
      gridPaint,
    );

    // Circle
    final circlePaint = Paint()
      ..color = AppTheme.textSecondary.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(center, radius, circlePaint);

    // Point on circle
    final px = center.dx + radius * math.cos(angle);
    final py = center.dy - radius * math.sin(angle);

    // Cos (horizontal) line
    canvas.drawLine(
      center,
      Offset(px, center.dy),
      Paint()
        ..color = AppTheme.accentCyan
        ..strokeWidth = 3,
    );
    // Sin (vertical) line
    canvas.drawLine(
      Offset(px, center.dy),
      Offset(px, py),
      Paint()
        ..color = AppTheme.accentPink
        ..strokeWidth = 3,
    );
    // Radius line
    canvas.drawLine(
      center,
      Offset(px, py),
      Paint()
        ..color = AppTheme.textPrimary
        ..strokeWidth = 2,
    );
    // Point
    canvas.drawCircle(Offset(px, py), 8, Paint()..color = AppTheme.textPrimary);
  }

  @override
  bool shouldRepaint(covariant _UnitCirclePainter old) => old.angle != angle;
}

class _DerivativePainter extends CustomPainter {
  final double x;
  _DerivativePainter({required this.x});

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height * 0.8;
    final scale = size.width / 5;
    final offsetX = size.width / 2;

    // Grid
    canvas.drawLine(
      Offset(0, centerY),
      Offset(size.width, centerY),
      Paint()
        ..color = AppTheme.textSecondary.withValues(alpha: 0.2)
        ..strokeWidth = 1,
    );

    // Parabola
    final path = Path();
    for (double t = -2.5; t <= 2.5; t += 0.1) {
      final px = offsetX + t * scale;
      final py = centerY - t * t * scale * 0.3;
      if (t == -2.5) {
        path.moveTo(px, py);
      } else {
        path.lineTo(px, py);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppTheme.accentPink
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );

    // Point
    final px = offsetX + x * scale;
    final py = centerY - x * x * scale * 0.3;
    canvas.drawCircle(Offset(px, py), 8, Paint()..color = AppTheme.textPrimary);

    // Tangent line
    final slope = 2 * x;
    final tangentPaint = Paint()
      ..color = AppTheme.accentGreen
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(px - 50, py + slope * 50 * 0.3),
      Offset(px + 50, py - slope * 50 * 0.3),
      tangentPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _DerivativePainter old) => old.x != x;
}

class _RiemannPainter extends CustomPainter {
  final int n;
  _RiemannPainter({required this.n});

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / 2.5;
    final scaleY = size.height / 5;
    final offsetY = size.height - 10;

    // Axis
    canvas.drawLine(
      Offset(10, offsetY),
      Offset(size.width - 10, offsetY),
      Paint()..color = AppTheme.textSecondary.withValues(alpha: 0.3),
    );

    // Rectangles
    final width = 2.0 / n;
    for (int i = 0; i < n; i++) {
      final x = i * width;
      final height = x * x;
      final rect = Rect.fromLTWH(
        10 + x * scaleX,
        offsetY - height * scaleY,
        width * scaleX - 1,
        height * scaleY,
      );
      canvas.drawRect(
        rect,
        Paint()..color = AppTheme.accentPink.withValues(alpha: 0.3),
      );
      canvas.drawRect(
        rect,
        Paint()
          ..color = AppTheme.accentPink
          ..style = PaintingStyle.stroke,
      );
    }

    // Curve
    final path = Path();
    for (double t = 0; t <= 2; t += 0.05) {
      final px = 10 + t * scaleX;
      final py = offsetY - t * t * scaleY;
      if (t == 0) {
        path.moveTo(px, py);
      } else {
        path.lineTo(px, py);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppTheme.accentCyan
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _RiemannPainter old) => old.n != n;
}

class _SemicirclePainter extends CustomPainter {
  final double a, u;
  _SemicirclePainter({required this.a, required this.u});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height - 20);
    final radius = size.width / 3;

    // Semicircle
    final arcPath = Path()
      ..addArc(
        Rect.fromCircle(center: center, radius: radius),
        math.pi,
        math.pi,
      );
    canvas.drawPath(
      arcPath,
      Paint()
        ..color = AppTheme.accentPurple
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );

    // Point
    final clampedU = u.clamp(-a, a);
    final sqrtVal = math.sqrt((a * a - clampedU * clampedU).abs());
    final px = center.dx + (clampedU / a) * radius;
    final py = center.dy - (sqrtVal / a) * radius;

    canvas.drawLine(
      Offset(px, center.dy),
      Offset(px, py),
      Paint()
        ..color = AppTheme.accentGreen
        ..strokeWidth = 3,
    );
    canvas.drawCircle(Offset(px, py), 8, Paint()..color = AppTheme.textPrimary);
  }

  @override
  bool shouldRepaint(covariant _SemicirclePainter old) =>
      old.a != a || old.u != u;
}

class _SineWavePainter extends CustomPainter {
  final double phase, amplitude;
  _SineWavePainter({required this.phase, required this.amplitude});

  @override
  void paint(Canvas canvas, Size size) {
    final centerY = size.height / 2;
    final path = Path();
    for (double x = 0; x <= size.width; x += 2) {
      final y = centerY - amplitude * 40 * math.sin(x * 0.05 + phase);
      if (x == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = AppTheme.accentPink
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
    canvas.drawLine(
      Offset(0, centerY),
      Offset(size.width, centerY),
      Paint()..color = AppTheme.textSecondary.withValues(alpha: 0.2),
    );
  }

  @override
  bool shouldRepaint(covariant _SineWavePainter old) =>
      old.phase != phase || old.amplitude != amplitude;
}

class _ExponentialPainter extends CustomPainter {
  final double k;
  _ExponentialPainter({required this.k});

  @override
  void paint(Canvas canvas, Size size) {
    final scaleX = size.width / 4;
    final scaleY = size.height / 8;
    final offsetY = size.height - 10;

    canvas.drawLine(
      Offset(10, offsetY),
      Offset(size.width - 10, offsetY),
      Paint()..color = AppTheme.textSecondary.withValues(alpha: 0.2),
    );
    canvas.drawLine(
      Offset(10, 10),
      Offset(10, offsetY),
      Paint()..color = AppTheme.textSecondary.withValues(alpha: 0.2),
    );

    final path = Path();
    for (double t = 0; t <= 4; t += 0.1) {
      final y = math.exp(k * t);
      if (y > 10) {
        break;
      }
      final px = 10 + t * scaleX;
      final py = offsetY - y * scaleY;
      if (t == 0) {
        path.moveTo(px, py);
      } else {
        path.lineTo(px, py.clamp(0, offsetY));
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = (k > 0 ? AppTheme.accentGreen : AppTheme.accentPink)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant _ExponentialPainter old) => old.k != k;
}
