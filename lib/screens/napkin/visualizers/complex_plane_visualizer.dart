import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';

/// Visualizer for the complex plane and complex number operations.
class ComplexPlaneVisualizer extends StatefulWidget {
  const ComplexPlaneVisualizer({super.key});

  @override
  State<ComplexPlaneVisualizer> createState() => _ComplexPlaneVisualizerState();
}

class _ComplexPlaneVisualizerState extends State<ComplexPlaneVisualizer>
    with SingleTickerProviderStateMixin {
  // Two complex numbers for operations
  double _realZ1 = 2.0;
  double _imagZ1 = 1.0;
  double _realZ2 = 1.0;
  double _imagZ2 = 2.0;

  // Animation for Euler's formula
  late AnimationController _controller;
  late Animation<double> _thetaAnimation;

  // View mode
  int _mode = 0; // 0: Basic, 1: Polar, 2: Multiply, 3: Euler

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );
    _thetaAnimation = Tween<double>(
      begin: 0,
      end: 2 * math.pi,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.linear));
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: [
        // Mode selector
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(
                  value: 0,
                  label: Text('Basic', style: TextStyle(fontSize: 11)),
                ),
                ButtonSegment(
                  value: 1,
                  label: Text('Polar', style: TextStyle(fontSize: 11)),
                ),
                ButtonSegment(
                  value: 2,
                  label: Text('Multiply', style: TextStyle(fontSize: 11)),
                ),
                ButtonSegment(
                  value: 3,
                  label: Text('Euler', style: TextStyle(fontSize: 11)),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: (set) => setState(() => _mode = set.first),
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
            ),
          ),
        ),

        // Complex plane
        SizedBox(
          height: 280,
          child: AnimatedBuilder(
            animation: _thetaAnimation,
            builder: (context, _) {
              return CustomPaint(
                painter: _ComplexPlanePainter(
                  z1: Complex(_realZ1, _imagZ1),
                  z2: Complex(_realZ2, _imagZ2),
                  mode: _mode,
                  eulerTheta: _thetaAnimation.value,
                  accentColor: theme.colorScheme.primary,
                  secondaryColor: theme.colorScheme.secondary,
                  textColor: theme.colorScheme.onSurface,
                ),
                child: const SizedBox.expand(),
              );
            },
          ),
        ),

        // Controls
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              if (_mode != 3) ...[
                // Z1 controls
                _buildComplexControl(
                  'z₁',
                  _realZ1,
                  _imagZ1,
                  (r) => setState(() => _realZ1 = r),
                  (i) => setState(() => _imagZ1 = i),
                  theme.colorScheme.primary,
                ),
                const SizedBox(height: 8),
                if (_mode == 2) ...[
                  _buildComplexControl(
                    'z₂',
                    _realZ2,
                    _imagZ2,
                    (r) => setState(() => _realZ2 = r),
                    (i) => setState(() => _imagZ2 = i),
                    theme.colorScheme.secondary,
                  ),
                  const SizedBox(height: 12),
                  _buildProductInfo(theme),
                ],
              ],

              if (_mode == 1) _buildPolarInfo(theme),

              if (_mode == 3) _buildEulerInfo(theme),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildComplexControl(
    String label,
    double real,
    double imag,
    ValueChanged<double> onRealChanged,
    ValueChanged<double> onImagChanged,
    Color color,
  ) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            children: [
              Row(
                children: [
                  const Text('Re: '),
                  Expanded(
                    child: Slider(
                      value: real,
                      min: -3,
                      max: 3,
                      onChanged: onRealChanged,
                    ),
                  ),
                  SizedBox(width: 40, child: Text(real.toStringAsFixed(1))),
                ],
              ),
              Row(
                children: [
                  const Text('Im: '),
                  Expanded(
                    child: Slider(
                      value: imag,
                      min: -3,
                      max: 3,
                      onChanged: onImagChanged,
                    ),
                  ),
                  SizedBox(width: 40, child: Text(imag.toStringAsFixed(1))),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPolarInfo(ThemeData theme) {
    final r = math.sqrt(_realZ1 * _realZ1 + _imagZ1 * _imagZ1);
    final theta = math.atan2(_imagZ1, _realZ1);
    final thetaDeg = theta * 180 / math.pi;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Math.tex(
            r'\text{Polar Form: } z = r e^{i\theta}',
            textStyle: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Text('r = |z| = ${r.toStringAsFixed(2)}'),
          Text('\theta = arg(z) = ${thetaDeg.toStringAsFixed(1)}°'),
          const SizedBox(height: 12),
          Math.tex(
            'z = ${r.toStringAsFixed(2)} \\cdot e^{i \\cdot ${theta.toStringAsFixed(2)}}',
            textStyle: const TextStyle(fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildProductInfo(ThemeData theme) {
    final z1 = Complex(_realZ1, _imagZ1);
    final z2 = Complex(_realZ2, _imagZ2);
    final product = z1 * z2;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Math.tex(
            'z_1 \\cdot z_2 = ${product.toString().replaceAll(' ', '')}',
            textStyle: theme.textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '|z₁| = ${z1.modulus.toStringAsFixed(2)}, arg(z₁) = ${(z1.argument * 180 / math.pi).toStringAsFixed(1)}°',
              style: const TextStyle(fontSize: 11),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '|z₂| = ${z2.modulus.toStringAsFixed(2)}, arg(z₂) = ${(z2.argument * 180 / math.pi).toStringAsFixed(1)}°',
              style: const TextStyle(fontSize: 11),
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '|z₁z₂| = ${product.modulus.toStringAsFixed(2)}, arg(z₁z₂) = ${(product.argument * 180 / math.pi).toStringAsFixed(1)}°',
              style: const TextStyle(fontSize: 11),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Multiply: add angles, multiply magnitudes',
            style: TextStyle(
              color: theme.colorScheme.primary,
              fontStyle: FontStyle.italic,
              fontSize: 10,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildEulerInfo(ThemeData theme) {
    final theta = _thetaAnimation.value;
    final x = math.cos(theta);
    final y = math.sin(theta);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text("Euler's Formula", style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          Math.tex(
            r'e^{i\theta} = \cos(\theta) + i\cdot\sin(\theta)',
            textStyle: const TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 12),
          Text('\theta = ${(theta * 180 / math.pi).toStringAsFixed(0)}°'),
          const SizedBox(height: 4),
          Math.tex(
            'e^{i\\theta} = ${x.toStringAsFixed(2)} + ${y.toStringAsFixed(2)}i',
            textStyle: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            '|e^{iθ}| = 1 always (unit circle)',
            style: TextStyle(
              color: theme.colorScheme.primary,
              fontStyle: FontStyle.italic,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}

class _ComplexPlanePainter extends CustomPainter {
  final Complex z1;
  final Complex z2;
  final int mode;
  final double eulerTheta;
  final Color accentColor;
  final Color secondaryColor;
  final Color textColor;

  _ComplexPlanePainter({
    required this.z1,
    required this.z2,
    required this.mode,
    required this.eulerTheta,
    required this.accentColor,
    required this.secondaryColor,
    required this.textColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = math.min(size.width, size.height) / 8;

    // Draw grid
    _drawGrid(canvas, size, center, scale);

    // Draw axes
    _drawAxes(canvas, size, center);

    // Draw based on mode
    switch (mode) {
      case 0: // Basic
        _drawComplexNumber(canvas, center, scale, z1, accentColor, 'z');
        break;
      case 1: // Polar
        _drawPolarForm(canvas, center, scale, z1, accentColor);
        break;
      case 2: // Multiply
        _drawComplexNumber(canvas, center, scale, z1, accentColor, 'z₁');
        _drawComplexNumber(canvas, center, scale, z2, secondaryColor, 'z₂');
        _drawComplexNumber(
          canvas,
          center,
          scale,
          z1 * z2,
          Colors.green,
          'z₁z₂',
        );
        break;
      case 3: // Euler
        _drawEulerFormula(canvas, center, scale);
        break;
    }
  }

  void _drawGrid(Canvas canvas, Size size, Offset center, double scale) {
    final paint = Paint()
      ..color = textColor.withValues(alpha: 0.1)
      ..strokeWidth = 1;

    // Vertical lines
    for (double x = -4; x <= 4; x++) {
      final xPos = center.dx + x * scale;
      canvas.drawLine(Offset(xPos, 0), Offset(xPos, size.height), paint);
    }

    // Horizontal lines
    for (double y = -4; y <= 4; y++) {
      final yPos = center.dy + y * scale;
      canvas.drawLine(Offset(0, yPos), Offset(size.width, yPos), paint);
    }
  }

  void _drawAxes(Canvas canvas, Size size, Offset center) {
    final axisPaint = Paint()
      ..color = textColor.withValues(alpha: 0.5)
      ..strokeWidth = 2;

    // Real axis
    canvas.drawLine(
      Offset(0, center.dy),
      Offset(size.width, center.dy),
      axisPaint,
    );

    // Imaginary axis
    canvas.drawLine(
      Offset(center.dx, 0),
      Offset(center.dx, size.height),
      axisPaint,
    );

    // Labels
    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    textPainter.text = TextSpan(
      text: 'Re',
      style: TextStyle(color: textColor, fontSize: 12),
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(size.width - 25, center.dy + 5));

    textPainter.text = TextSpan(
      text: 'Im',
      style: TextStyle(color: textColor, fontSize: 12),
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(center.dx + 5, 10));
  }

  void _drawComplexNumber(
    Canvas canvas,
    Offset center,
    double scale,
    Complex z,
    Color color,
    String label,
  ) {
    final point = Offset(
      center.dx + z.real * scale,
      center.dy - z.imag * scale,
    );

    // Arrow from origin to point
    final arrowPaint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    canvas.drawLine(center, point, arrowPaint);

    // Arrowhead
    _drawArrowhead(canvas, center, point, color);

    // Point
    canvas.drawCircle(point, 6, Paint()..color = color);

    // Label
    final textPainter = TextPainter(
      text: TextSpan(
        text: '$label = ${z.toString()}',
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, point + const Offset(10, -20));
  }

  void _drawPolarForm(
    Canvas canvas,
    Offset center,
    double scale,
    Complex z,
    Color color,
  ) {
    final point = Offset(
      center.dx + z.real * scale,
      center.dy - z.imag * scale,
    );
    final r = z.modulus;
    final theta = z.argument;

    // Draw arc for angle
    final arcPaint = Paint()
      ..color = color.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(center.dx, center.dy)
      ..lineTo(center.dx + scale * 0.5, center.dy)
      ..arcToPoint(
        Offset(
          center.dx + scale * 0.5 * math.cos(theta),
          center.dy - scale * 0.5 * math.sin(theta),
        ),
        radius: Radius.circular(scale * 0.5),
        clockwise: theta < 0,
      )
      ..close();

    canvas.drawPath(path, arcPaint);

    // Arrow from origin to point
    final arrowPaint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    canvas.drawLine(center, point, arrowPaint);
    _drawArrowhead(canvas, center, point, color);

    // Point
    canvas.drawCircle(point, 6, Paint()..color = color);

    // Label r
    final midPoint = Offset(
      center.dx + z.real * scale / 2,
      center.dy - z.imag * scale / 2,
    );
    final textPainter = TextPainter(
      text: TextSpan(
        text: 'r = ${r.toStringAsFixed(2)}',
        style: TextStyle(color: color, fontSize: 12),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, midPoint + const Offset(5, 5));
  }

  void _drawEulerFormula(Canvas canvas, Offset center, double scale) {
    // Unit circle
    final circlePaint = Paint()
      ..color = accentColor.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawCircle(center, scale, circlePaint);

    // Point on circle
    final x = math.cos(eulerTheta);
    final y = math.sin(eulerTheta);
    final point = Offset(center.dx + x * scale, center.dy - y * scale);

    // Arrow from origin
    final arrowPaint = Paint()
      ..color = accentColor
      ..strokeWidth = 3;

    canvas.drawLine(center, point, arrowPaint);
    _drawArrowhead(canvas, center, point, accentColor);

    // Components
    final componentPaint = Paint()
      ..color = secondaryColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    // cos(θ) component
    canvas.drawLine(
      center,
      Offset(center.dx + x * scale, center.dy),
      componentPaint..color = Colors.blue,
    );

    // sin(θ) component
    canvas.drawLine(
      Offset(center.dx + x * scale, center.dy),
      point,
      componentPaint..color = Colors.red,
    );

    // Dashed lines to axes
    final dashedPaint = Paint()
      ..color = textColor.withValues(alpha: 0.3)
      ..strokeWidth = 1;

    canvas.drawLine(point, Offset(point.dx, center.dy), dashedPaint);
    canvas.drawLine(point, Offset(center.dx, point.dy), dashedPaint);

    // Point
    canvas.drawCircle(point, 8, Paint()..color = accentColor);

    // Labels
    final textPainter = TextPainter(textDirection: TextDirection.ltr);

    textPainter.text = TextSpan(
      text: 'cos(θ)',
      style: const TextStyle(color: Colors.blue, fontSize: 10),
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(center.dx + x * scale / 2 - 15, center.dy + 5),
    );

    textPainter.text = TextSpan(
      text: 'sin(θ)',
      style: const TextStyle(color: Colors.red, fontSize: 10),
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(center.dx + x * scale + 5, center.dy - y * scale / 2),
    );
  }

  void _drawArrowhead(Canvas canvas, Offset from, Offset to, Color color) {
    final angle = math.atan2(to.dy - from.dy, to.dx - from.dx);
    const arrowSize = 12.0;

    final path = Path()
      ..moveTo(to.dx, to.dy)
      ..lineTo(
        to.dx - arrowSize * math.cos(angle - 0.4),
        to.dy - arrowSize * math.sin(angle - 0.4),
      )
      ..lineTo(
        to.dx - arrowSize * math.cos(angle + 0.4),
        to.dy - arrowSize * math.sin(angle + 0.4),
      )
      ..close();

    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _ComplexPlanePainter oldDelegate) {
    return z1 != oldDelegate.z1 ||
        z2 != oldDelegate.z2 ||
        mode != oldDelegate.mode ||
        eulerTheta != oldDelegate.eulerTheta;
  }
}

/// Simple complex number class
class Complex {
  final double real;
  final double imag;

  const Complex(this.real, this.imag);

  double get modulus => math.sqrt(real * real + imag * imag);
  double get argument => math.atan2(imag, real);

  Complex operator *(Complex other) {
    return Complex(
      real * other.real - imag * other.imag,
      real * other.imag + imag * other.real,
    );
  }

  Complex operator +(Complex other) {
    return Complex(real + other.real, imag + other.imag);
  }

  @override
  String toString() {
    final sign = imag >= 0 ? '+' : '-';
    return '${real.toStringAsFixed(1)} $sign ${imag.abs().toStringAsFixed(1)}i';
  }
}
