import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/theme/app_theme.dart';

/// Definition of a math symbol with explanation and interactive demo
class MathSymbol {
  final String symbol;
  final String name;
  final String meaning;
  final String example;
  final String? latex;
  final Widget Function(BuildContext)? interactiveDemo;

  const MathSymbol({
    required this.symbol,
    required this.name,
    required this.meaning,
    required this.example,
    this.latex,
    this.interactiveDemo,
  });
}

/// Database of all math symbols with explanations
class MathSymbolsData {
  static const Map<String, MathSymbol> symbols = {
    // Greek letters
    'θ': MathSymbol(
      symbol: 'θ',
      name: 'Theta',
      meaning:
          'Represents an ANGLE, usually measured in radians or degrees. Think of it as how much you\'ve rotated.',
      example: 'In sin(θ), theta is the angle input to the sine function.',
    ),
    'π': MathSymbol(
      symbol: 'π',
      name: 'Pi',
      meaning:
          'The ratio of a circle\'s circumference to its diameter. Approximately 3.14159...',
      example:
          'A full circle has 2π radians (360°). A half circle is π radians (180°).',
    ),
    'Σ': MathSymbol(
      symbol: 'Σ',
      name: 'Sigma (Summation)',
      meaning:
          'Add up a series of terms. The number below is where to start, the number above is where to end.',
      example: 'Σᵢ₌₁⁵ i = 1+2+3+4+5 = 15',
    ),
    'ε': MathSymbol(
      symbol: 'ε',
      name: 'Epsilon',
      meaning:
          'A very small positive number, used in limits to represent "as small as you want".',
      example: 'In ε-δ definition: for any ε > 0, we can make |f(x) - L| < ε',
    ),
    'δ': MathSymbol(
      symbol: 'δ',
      name: 'Delta',
      meaning:
          'A small change or distance. In limits, it\'s how close x needs to be to a.',
      example: 'If |x - a| < δ, then x is within δ distance of a.',
    ),
    'Δ': MathSymbol(
      symbol: 'Δ',
      name: 'Delta (Change)',
      meaning: 'Represents CHANGE in a quantity. Δx means "change in x".',
      example: 'Δy/Δx is the slope between two points (rise over run).',
    ),
    'α': MathSymbol(
      symbol: 'α',
      name: 'Alpha',
      meaning: 'Often used for angles, constants, or coefficients.',
      example: 'In quadratic formula, α might be a root of the equation.',
    ),
    'β': MathSymbol(
      symbol: 'β',
      name: 'Beta',
      meaning: 'Another common variable for angles or constants.',
      example: 'In sin(α + β), beta is the second angle in the sum.',
    ),

    // Calculus symbols
    '∫': MathSymbol(
      symbol: '∫',
      name: 'Integral',
      meaning:
          'Find the AREA under a curve, or the ANTIDERIVATIVE of a function.',
      example: '∫x² dx = x³/3 + C (the antiderivative of x²)',
    ),
    '∂': MathSymbol(
      symbol: '∂',
      name: 'Partial Derivative',
      meaning:
          'Derivative with respect to ONE variable, treating others as constants.',
      example: '∂/∂x(x²y) = 2xy (y is treated as constant)',
    ),
    'd': MathSymbol(
      symbol: 'd/dx',
      name: 'Derivative',
      meaning: 'The RATE OF CHANGE or SLOPE of a function at any point.',
      example: 'd/dx[x²] = 2x means the slope of x² at point x is 2x.',
    ),
    '∞': MathSymbol(
      symbol: '∞',
      name: 'Infinity',
      meaning:
          'Larger than any finite number. Not a number, but a concept of endlessness.',
      example: 'lim(x→∞) 1/x = 0 means 1/x approaches 0 as x grows forever.',
    ),
    'lim': MathSymbol(
      symbol: 'lim',
      name: 'Limit',
      meaning: 'What value does f(x) APPROACH as x gets closer to some value?',
      example: 'lim(x→2) x² = 4 means x² approaches 4 as x approaches 2.',
    ),

    // Trig functions
    'sin': MathSymbol(
      symbol: 'sin',
      name: 'Sine',
      meaning:
          'Opposite / Hypotenuse in a right triangle. Or: y-coordinate on unit circle.',
      example: 'sin(90°) = 1 (at the top of the unit circle)',
    ),
    'cos': MathSymbol(
      symbol: 'cos',
      name: 'Cosine',
      meaning:
          'Adjacent / Hypotenuse in a right triangle. Or: x-coordinate on unit circle.',
      example: 'cos(0°) = 1 (at the right of the unit circle)',
    ),
    'tan': MathSymbol(
      symbol: 'tan',
      name: 'Tangent',
      meaning: 'Opposite / Adjacent = sin/cos. The SLOPE of the radius line.',
      example: 'tan(45°) = 1 because sin(45°) = cos(45°)',
    ),
    'cot': MathSymbol(
      symbol: 'cot',
      name: 'Cotangent',
      meaning: '1/tan = cos/sin. Reciprocal of tangent.',
      example: 'cot(45°) = 1/tan(45°) = 1',
    ),
    'sec': MathSymbol(
      symbol: 'sec',
      name: 'Secant',
      meaning: '1/cos. Length from origin to tangent line at x=1.',
      example: 'sec(60°) = 1/cos(60°) = 1/0.5 = 2',
    ),
    'csc': MathSymbol(
      symbol: 'csc',
      name: 'Cosecant',
      meaning: '1/sin. Length from origin to tangent line at y=1.',
      example: 'csc(30°) = 1/sin(30°) = 1/0.5 = 2',
    ),

    // Hyperbolic
    'sinh': MathSymbol(
      symbol: 'sinh',
      name: 'Hyperbolic Sine',
      meaning: '(eˣ - e⁻ˣ)/2. Like sine but for hyperbolas instead of circles.',
      example: 'sinh(0) = 0, and it grows exponentially for large x.',
    ),
    'cosh': MathSymbol(
      symbol: 'cosh',
      name: 'Hyperbolic Cosine',
      meaning: '(eˣ + e⁻ˣ)/2. The shape of a hanging chain (catenary)!',
      example: 'cosh(0) = 1, and cosh(x) ≥ 1 for all x.',
    ),

    // Algebra symbols
    '√': MathSymbol(
      symbol: '√',
      name: 'Square Root',
      meaning: 'What number times itself gives this value?',
      example: '√9 = 3 because 3 × 3 = 9',
    ),
    '±': MathSymbol(
      symbol: '±',
      name: 'Plus or Minus',
      meaning: 'Two possible values: one positive, one negative.',
      example: 'x² = 4 → x = ±2 means x = 2 or x = -2',
    ),
    'e': MathSymbol(
      symbol: 'e',
      name: 'Euler\'s Number',
      meaning:
          'The natural base, approximately 2.71828. The only function equal to its own derivative!',
      example: 'd/dx[eˣ] = eˣ (unique property of e)',
    ),
    'ln': MathSymbol(
      symbol: 'ln',
      name: 'Natural Logarithm',
      meaning: 'Log base e. "What power of e gives this number?"',
      example: 'ln(e) = 1, ln(e²) = 2, ln(1) = 0',
    ),
    'log': MathSymbol(
      symbol: 'log',
      name: 'Logarithm',
      meaning:
          '"What power of the base gives this number?" Inverse of exponents.',
      example: 'log₁₀(100) = 2 because 10² = 100',
    ),

    // Operators
    '!': MathSymbol(
      symbol: 'n!',
      name: 'Factorial',
      meaning: 'Multiply all positive integers up to n.',
      example: '5! = 5×4×3×2×1 = 120',
    ),
    '|x|': MathSymbol(
      symbol: '|x|',
      name: 'Absolute Value',
      meaning: 'Distance from zero. Always positive or zero.',
      example: '|-5| = 5, |3| = 3, |0| = 0',
    ),

    // Constants
    'C': MathSymbol(
      symbol: '+ C',
      name: 'Constant of Integration',
      meaning:
          'An unknown constant added because integration loses information about vertical shifts.',
      example: '∫2x dx = x² + C (C could be any number)',
    ),
  };

  static MathSymbol? getSymbol(String key) {
    // Direct match
    if (symbols.containsKey(key)) return symbols[key];

    // Partial match for multi-char symbols
    for (final entry in symbols.entries) {
      if (key.contains(entry.key)) return entry.value;
    }
    return null;
  }
}

/// Widget that shows a clickable math equation with symbol explanations
class InteractiveEquation extends StatelessWidget {
  final String equation;
  final List<EquationPart> parts;
  final Color accentColor;

  const InteractiveEquation({
    super.key,
    required this.equation,
    required this.parts,
    this.accentColor = AppTheme.accentCyan,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: parts.map((part) {
        if (part.isClickable) {
          return _ClickableSymbol(
            text: part.text,
            symbolKey: part.symbolKey!,
            color: accentColor,
          );
        }
        return Text(part.text, style: AppTheme.mathFont.copyWith(fontSize: 18));
      }).toList(),
    );
  }
}

class EquationPart {
  final String text;
  final String? symbolKey;
  final bool isClickable;

  const EquationPart(this.text, {this.symbolKey, this.isClickable = false});

  const EquationPart.symbol(this.text, this.symbolKey) : isClickable = true;
  const EquationPart.plain(this.text) : symbolKey = null, isClickable = false;
}

class _ClickableSymbol extends StatelessWidget {
  final String text;
  final String symbolKey;
  final Color color;

  const _ClickableSymbol({
    required this.text,
    required this.symbolKey,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showSymbolExplanation(context),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 2),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Text(
          text,
          style: AppTheme.mathFont.copyWith(
            fontSize: 18,
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  void _showSymbolExplanation(BuildContext context) {
    HapticFeedback.lightImpact();
    SystemSound.play(SystemSoundType.click);
    final symbol = MathSymbolsData.getSymbol(symbolKey);
    if (symbol == null) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) =>
          SymbolExplanationSheet(symbol: symbol, color: color),
    );
  }
}

/// Bottom sheet that explains a symbol with interactive demo
class SymbolExplanationSheet extends StatefulWidget {
  final MathSymbol symbol;
  final Color color;

  const SymbolExplanationSheet({
    super.key,
    required this.symbol,
    required this.color,
  });

  @override
  State<SymbolExplanationSheet> createState() => _SymbolExplanationSheetState();
}

class _SymbolExplanationSheetState extends State<SymbolExplanationSheet> {
  double _interactiveValue = 0.5;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: widget.color.withValues(alpha: 0.5)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.textSecondary.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),

            // Symbol header
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    widget.color.withValues(alpha: 0.3),
                    widget.color.withValues(alpha: 0.1),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  widget.symbol.symbol,
                  style: AppTheme.mathFont.copyWith(
                    fontSize: 36,
                    color: widget.color,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            Text(
              widget.symbol.name,
              style: AppTheme.headingMedium.copyWith(color: widget.color),
            ),
            const SizedBox(height: 16),

            // Meaning
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: widget.color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Icon(Icons.lightbulb, color: widget.color, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'What it means:',
                        style: TextStyle(
                          color: widget.color,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(widget.symbol.meaning, style: AppTheme.bodyMedium),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Example
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.accentYellow.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.edit,
                        color: AppTheme.accentYellow,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        'Example:',
                        style: TextStyle(
                          color: AppTheme.accentYellow,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.symbol.example,
                    style: AppTheme.mathFont.copyWith(fontSize: 14),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Interactive demo based on symbol type
            _buildInteractiveDemo(),

            const SizedBox(height: 16),

            // Close button
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 32,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [widget.color, widget.color.withValues(alpha: 0.7)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Got it!',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInteractiveDemo() {
    final sym = widget.symbol.symbol.toLowerCase();

    if (sym == 'sin' || sym == 'cos' || sym == 'tan') {
      return _TrigInteractiveDemo(
        function: sym,
        value: _interactiveValue,
        onChanged: (v) => setState(() => _interactiveValue = v),
        color: widget.color,
      );
    }

    if (sym == '√' || sym.contains('sqrt')) {
      return _SqrtInteractiveDemo(
        value: _interactiveValue * 10,
        onChanged: (v) => setState(() => _interactiveValue = v / 10),
        color: widget.color,
      );
    }

    if (sym == 'e' || sym == 'ln') {
      return _ExpInteractiveDemo(
        value: _interactiveValue * 4 - 2,
        onChanged: (v) => setState(() => _interactiveValue = (v + 2) / 4),
        color: widget.color,
      );
    }

    if (sym == '∫') {
      return _IntegralInteractiveDemo(color: widget.color);
    }

    if (sym == 'θ' || sym == 'π') {
      return _AngleInteractiveDemo(
        value: _interactiveValue,
        onChanged: (v) => setState(() => _interactiveValue = v),
        color: widget.color,
      );
    }

    // Default: no interactive demo
    return const SizedBox.shrink();
  }
}

// Interactive demos for different symbol types

class _TrigInteractiveDemo extends StatelessWidget {
  final String function;
  final double value;
  final ValueChanged<double> onChanged;
  final Color color;

  const _TrigInteractiveDemo({
    required this.function,
    required this.value,
    required this.onChanged,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final angle = value * 2 * math.pi;
    final degrees = (angle * 180 / math.pi).round();
    double result;
    if (function == 'sin') {
      result = math.sin(angle);
    } else if (function == 'cos') {
      result = math.cos(angle);
    } else {
      result = math.tan(angle);
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.accentGreen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.touch_app,
                color: AppTheme.accentGreen,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'Try it!',
                style: TextStyle(
                  color: AppTheme.accentGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Slider(
                  value: value,
                  min: 0,
                  max: 1,
                  activeColor: color,
                  onChanged: onChanged,
                ),
              ),
            ],
          ),
          Text(
            '$function($degrees°) = ${result.toStringAsFixed(3)}',
            style: AppTheme.mathFont.copyWith(fontSize: 20, color: color),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 100,
            child: CustomPaint(
              painter: _MiniUnitCirclePainter(
                angle: angle,
                function: function,
                color: color,
              ),
              size: const Size(100, 100),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniUnitCirclePainter extends CustomPainter {
  final double angle;
  final String function;
  final Color color;

  _MiniUnitCirclePainter({
    required this.angle,
    required this.function,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 10;

    // Circle
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppTheme.textSecondary.withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke,
    );

    // Axes
    canvas.drawLine(
      Offset(center.dx - radius, center.dy),
      Offset(center.dx + radius, center.dy),
      Paint()..color = AppTheme.textSecondary.withValues(alpha: 0.2),
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - radius),
      Offset(center.dx, center.dy + radius),
      Paint()..color = AppTheme.textSecondary.withValues(alpha: 0.2),
    );

    // Point
    final px = center.dx + radius * math.cos(angle);
    final py = center.dy - radius * math.sin(angle);

    // Radius line
    canvas.drawLine(
      center,
      Offset(px, py),
      Paint()
        ..color = AppTheme.textPrimary
        ..strokeWidth = 2,
    );

    // Highlight based on function
    if (function == 'sin') {
      canvas.drawLine(
        Offset(px, center.dy),
        Offset(px, py),
        Paint()
          ..color = color
          ..strokeWidth = 3,
      );
    } else if (function == 'cos') {
      canvas.drawLine(
        center,
        Offset(px, center.dy),
        Paint()
          ..color = color
          ..strokeWidth = 3,
      );
    }

    canvas.drawCircle(Offset(px, py), 5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _MiniUnitCirclePainter old) =>
      old.angle != angle;
}

class _SqrtInteractiveDemo extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;
  final Color color;

  const _SqrtInteractiveDemo({
    required this.value,
    required this.onChanged,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final result = math.sqrt(value);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.accentGreen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.touch_app,
                color: AppTheme.accentGreen,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'Try it!',
                style: TextStyle(
                  color: AppTheme.accentGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Slider(
            value: value,
            min: 0,
            max: 10,
            activeColor: color,
            onChanged: onChanged,
          ),
          Text(
            '√${value.toStringAsFixed(1)} = ${result.toStringAsFixed(3)}',
            style: AppTheme.mathFont.copyWith(fontSize: 20, color: color),
          ),
          const SizedBox(height: 8),
          Text(
            'Check: ${result.toStringAsFixed(3)}² = ${(result * result).toStringAsFixed(1)}',
            style: AppTheme.bodyMedium.copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _ExpInteractiveDemo extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;
  final Color color;

  const _ExpInteractiveDemo({
    required this.value,
    required this.onChanged,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final expResult = math.exp(value);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.accentGreen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.touch_app,
                color: AppTheme.accentGreen,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'Try it!',
                style: TextStyle(
                  color: AppTheme.accentGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Slider(
            value: value,
            min: -2,
            max: 2,
            activeColor: color,
            onChanged: onChanged,
          ),
          Text(
            'e^${value.toStringAsFixed(1)} = ${expResult.toStringAsFixed(3)}',
            style: AppTheme.mathFont.copyWith(fontSize: 18, color: color),
          ),
          const SizedBox(height: 4),
          if (expResult > 0)
            Text(
              'ln(${expResult.toStringAsFixed(2)}) = ${value.toStringAsFixed(1)}',
              style: AppTheme.mathFont.copyWith(fontSize: 14),
            ),
        ],
      ),
    );
  }
}

class _IntegralInteractiveDemo extends StatelessWidget {
  final Color color;

  const _IntegralInteractiveDemo({required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.accentGreen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.auto_graph, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                'Visual idea:',
                style: TextStyle(color: color, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 80,
            child: CustomPaint(
              painter: _IntegralAreaPainter(color: color),
              size: const Size(200, 80),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'The integral = shaded area under the curve',
            style: AppTheme.bodyMedium.copyWith(fontSize: 12),
          ),
        ],
      ),
    );
  }
}

class _IntegralAreaPainter extends CustomPainter {
  final Color color;

  _IntegralAreaPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final baseline = size.height * 0.8;

    // Draw filled area
    final path = Path()..moveTo(20, baseline);
    for (double x = 20; x <= size.width - 20; x += 2) {
      final y =
          baseline - 40 * math.sin((x - 20) / (size.width - 40) * math.pi);
      path.lineTo(x, y);
    }
    path.lineTo(size.width - 20, baseline);
    path.close();
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.3));

    // Draw curve
    final curvePath = Path()..moveTo(20, baseline);
    for (double x = 20; x <= size.width - 20; x += 2) {
      final y =
          baseline - 40 * math.sin((x - 20) / (size.width - 40) * math.pi);
      curvePath.lineTo(x, y);
    }
    canvas.drawPath(
      curvePath,
      Paint()
        ..color = color
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );

    // Axis
    canvas.drawLine(
      Offset(10, baseline),
      Offset(size.width - 10, baseline),
      Paint()..color = AppTheme.textSecondary.withValues(alpha: 0.3),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _AngleInteractiveDemo extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;
  final Color color;

  const _AngleInteractiveDemo({
    required this.value,
    required this.onChanged,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final radians = value * 2 * math.pi;
    final degrees = (radians * 180 / math.pi).round();
    final piMultiple = (value * 2).toStringAsFixed(2);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.accentGreen.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(
                Icons.touch_app,
                color: AppTheme.accentGreen,
                size: 20,
              ),
              const SizedBox(width: 8),
              const Text(
                'Try it!',
                style: TextStyle(
                  color: AppTheme.accentGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Slider(
            value: value,
            min: 0,
            max: 1,
            activeColor: color,
            onChanged: onChanged,
          ),
          Text(
            'θ = $degrees° = $piMultipleπ radians',
            style: AppTheme.mathFont.copyWith(fontSize: 16, color: color),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 80,
            width: 80,
            child: CustomPaint(
              painter: _AngleArcPainter(angle: radians, color: color),
            ),
          ),
        ],
      ),
    );
  }
}

class _AngleArcPainter extends CustomPainter {
  final double angle;
  final Color color;

  _AngleArcPainter({required this.angle, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2 - 5;

    // Circle
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppTheme.textSecondary.withValues(alpha: 0.2)
        ..style = PaintingStyle.stroke,
    );

    // Arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius * 0.4),
      0,
      -angle,
      true,
      Paint()..color = color.withValues(alpha: 0.3),
    );

    // Radius line
    final px = center.dx + radius * math.cos(angle);
    final py = center.dy - radius * math.sin(angle);
    canvas.drawLine(
      center,
      Offset(px, py),
      Paint()
        ..color = color
        ..strokeWidth = 2,
    );

    // Base line
    canvas.drawLine(
      center,
      Offset(center.dx + radius, center.dy),
      Paint()
        ..color = AppTheme.textSecondary
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant _AngleArcPainter old) => old.angle != angle;
}
