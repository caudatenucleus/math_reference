import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/animated_background.dart';
import '../../widgets/parameter_slider.dart';

/// Interactive visualization of ALL 6 trig functions on the unit circle
/// Based on the notes diagram showing sin, cos, tan, cot, sec, csc
class SixTrigFunctionsScreen extends StatefulWidget {
  const SixTrigFunctionsScreen({super.key});

  @override
  State<SixTrigFunctionsScreen> createState() => _SixTrigFunctionsScreenState();
}

class _SixTrigFunctionsScreenState extends State<SixTrigFunctionsScreen>
    with SingleTickerProviderStateMixin {
  double _angle = math.pi / 4; // 45 degrees
  bool _animate = false;
  late AnimationController _animController;
  bool _showAll = false;

  // Toggle visibility of each function
  final Map<String, bool> _visible = {
    'sin': true,
    'cos': true,
    'tan': true,
    'cot': false,
    'sec': false,
    'csc': false,
  };

  @override
  void initState() {
    super.initState();
    _animController =
        AnimationController(vsync: this, duration: const Duration(seconds: 6))
          ..addListener(() {
            if (_animate) {
              setState(() => _angle = _animController.value * 2 * math.pi);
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
      _animate = !_animate;
      if (_animate) {
        _animController.repeat();
      } else {
        _animController.stop();
      }
    });
  }

  void _toggleFunction(String name) {
    setState(() => _visible[name] = !_visible[name]!);
  }

  void _toggleAll() {
    setState(() {
      _showAll = !_showAll;
      _visible.updateAll((key, value) => _showAll);
    });
  }

  @override
  Widget build(BuildContext context) {
    final degrees = (_angle * 180 / math.pi).round() % 360;
    final sinVal = math.sin(_angle);
    final cosVal = math.cos(_angle);
    final tanVal = sinVal / cosVal;
    final cotVal = cosVal / sinVal;
    final secVal = 1 / cosVal;
    final cscVal = 1 / sinVal;

    return Scaffold(
      body: AnimatedBackground(
        category: 'trigonometry',
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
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
                          Icons.arrow_back,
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
                          Text(
                            'All 6 Trig Functions',
                            style: AppTheme.headingSmall,
                          ),
                          Text(
                            'sin, cos, tan, cot, sec, csc on one circle',
                            style: AppTheme.bodyMedium.copyWith(fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _toggleAnimation,
                      icon: Icon(
                        _animate ? Icons.pause : Icons.play_arrow,
                        color: AppTheme.accentCyan,
                      ),
                    ),
                    IconButton(
                      onPressed: _toggleAll,
                      icon: Icon(
                        _showAll ? Icons.visibility : Icons.visibility_outlined,
                        color: AppTheme.accentYellow,
                      ),
                    ),
                  ],
                ),
              ),

              // Function toggles
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    _FunctionChip(
                      name: 'sin',
                      color: AppTheme.accentCyan,
                      visible: _visible['sin']!,
                      onTap: () => _toggleFunction('sin'),
                    ),
                    _FunctionChip(
                      name: 'cos',
                      color: AppTheme.accentGreen,
                      visible: _visible['cos']!,
                      onTap: () => _toggleFunction('cos'),
                    ),
                    _FunctionChip(
                      name: 'tan',
                      color: AppTheme.accentPink,
                      visible: _visible['tan']!,
                      onTap: () => _toggleFunction('tan'),
                    ),
                    _FunctionChip(
                      name: 'cot',
                      color: AppTheme.accentOrange,
                      visible: _visible['cot']!,
                      onTap: () => _toggleFunction('cot'),
                    ),
                    _FunctionChip(
                      name: 'sec',
                      color: AppTheme.accentPurple,
                      visible: _visible['sec']!,
                      onTap: () => _toggleFunction('sec'),
                    ),
                    _FunctionChip(
                      name: 'csc',
                      color: AppTheme.accentYellow,
                      visible: _visible['csc']!,
                      onTap: () => _toggleFunction('csc'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Interactive unit circle with all 6 functions
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: AppTheme.glassCard(
                    borderColor: AppTheme.accentCyan,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: CustomPaint(
                      painter: _SixTrigPainter(
                        angle: _angle,
                        showSin: _visible['sin']!,
                        showCos: _visible['cos']!,
                        showTan: _visible['tan']!,
                        showCot: _visible['cot']!,
                        showSec: _visible['sec']!,
                        showCsc: _visible['csc']!,
                      ),
                      size: Size.infinite,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Values display
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 12),
                padding: const EdgeInsets.all(12),
                decoration: AppTheme.glassCard(
                  borderColor: AppTheme.accentPurple,
                ),
                child: Column(
                  children: [
                    Text(
                      'θ = $degrees°',
                      style: AppTheme.mathFont.copyWith(fontSize: 18),
                    ),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          if (_visible['sin']!)
                            _ValueBox('sin', sinVal, AppTheme.accentCyan),
                          if (_visible['cos']!)
                            _ValueBox('cos', cosVal, AppTheme.accentGreen),
                          if (_visible['tan']!)
                            _ValueBox('tan', tanVal, AppTheme.accentPink),
                          if (_visible['cot']!)
                            _ValueBox('cot', cotVal, AppTheme.accentOrange),
                          if (_visible['sec']!)
                            _ValueBox('sec', secVal, AppTheme.accentPurple),
                          if (_visible['csc']!)
                            _ValueBox('csc', cscVal, AppTheme.accentYellow),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    // Explanation
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.accentYellow.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _getExplanation(degrees),
                        style: AppTheme.bodyMedium.copyWith(fontSize: 11),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Angle slider
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: ParameterSlider(
                  label: 'Angle θ',
                  value: _angle,
                  min: 0,
                  max: 2 * math.pi,
                  accentColor: AppTheme.accentCyan,
                  onChanged: (v) => setState(() => _angle = v),
                ),
              ),

              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  String _getExplanation(int degrees) {
    if (degrees == 0) return 'At 0°: sin=0, cos=1, tan=0';
    if (degrees == 90) return 'At 90°: tan & sec are UNDEFINED (divide by 0)';
    if (degrees == 180) return 'At 180°: sin=0, cos=-1, tan=0';
    if (degrees == 270) return 'At 270°: cot & csc are UNDEFINED';
    if (degrees == 45) return 'At 45°: sin=cos=√2/2, tan=cot=1';
    if (degrees < 90) return 'Quadrant I: All functions are POSITIVE';
    if (degrees < 180) return 'Quadrant II: Only sin & csc are positive';
    if (degrees < 270) return 'Quadrant III: Only tan & cot are positive';
    return 'Quadrant IV: Only cos & sec are positive';
  }
}

class _FunctionChip extends StatelessWidget {
  final String name;
  final Color color;
  final bool visible;
  final VoidCallback onTap;

  const _FunctionChip({
    required this.name,
    required this.color,
    required this.visible,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: visible
              ? color.withValues(alpha: 0.2)
              : AppTheme.cardDark.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: visible ? color : AppTheme.textSecondary.withValues(alpha: 0.3),
          ),
        ),
        child: Text(
          name,
          style: TextStyle(
            color: visible ? color : AppTheme.textSecondary,
            fontSize: 12,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

class _ValueBox extends StatelessWidget {
  final String name;
  final double value;
  final Color color;

  const _ValueBox(this.name, this.value, this.color);

  @override
  Widget build(BuildContext context) {
    final display = value.abs() > 100 ? '∞' : value.toStringAsFixed(2);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            name,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(display, style: AppTheme.mathFont.copyWith(fontSize: 14)),
        ],
      ),
    );
  }
}

class _SixTrigPainter extends CustomPainter {
  final double angle;
  final bool showSin, showCos, showTan, showCot, showSec, showCsc;

  _SixTrigPainter({
    required this.angle,
    required this.showSin,
    required this.showCos,
    required this.showTan,
    required this.showCot,
    required this.showSec,
    required this.showCsc,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius =
        (size.width < size.height ? size.width : size.height) / 2 - 40;

    // Grid lines
    final gridP = Paint()
      ..color = AppTheme.textSecondary.withValues(alpha: 0.1)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(0, center.dy), Offset(size.width, center.dy), gridP);
    canvas.drawLine(
      Offset(center.dx, 0),
      Offset(center.dx, size.height),
      gridP,
    );

    // Unit circle
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = AppTheme.textSecondary.withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Tangent line at x = 1 (vertical)
    if (showTan || showSec) {
      canvas.drawLine(
        Offset(center.dx + radius, center.dy - radius * 1.5),
        Offset(center.dx + radius, center.dy + radius * 1.5),
        Paint()
          ..color = AppTheme.textSecondary.withValues(alpha: 0.2)
          ..strokeWidth = 1,
      );
    }

    // Cotangent line at y = 1 (horizontal)
    if (showCot || showCsc) {
      canvas.drawLine(
        Offset(center.dx - radius * 1.5, center.dy - radius),
        Offset(center.dx + radius * 1.5, center.dy - radius),
        Paint()
          ..color = AppTheme.textSecondary.withValues(alpha: 0.2)
          ..strokeWidth = 1,
      );
    }

    // Point on circle
    final px = center.dx + radius * math.cos(angle);
    final py = center.dy - radius * math.sin(angle);

    // Radius line (always show)
    canvas.drawLine(
      center,
      Offset(px, py),
      Paint()
        ..color = AppTheme.textPrimary
        ..strokeWidth = 2,
    );

    // cos (horizontal projection)
    if (showCos) {
      canvas.drawLine(
        center,
        Offset(px, center.dy),
        Paint()
          ..color = AppTheme.accentGreen
          ..strokeWidth = 3,
      );
      _drawLabel(
        canvas,
        'cos',
        Offset((center.dx + px) / 2, center.dy + 12),
        AppTheme.accentGreen,
      );
    }

    // sin (vertical projection)
    if (showSin) {
      canvas.drawLine(
        Offset(px, center.dy),
        Offset(px, py),
        Paint()
          ..color = AppTheme.accentCyan
          ..strokeWidth = 3,
      );
      _drawLabel(
        canvas,
        'sin',
        Offset(px + 8, (center.dy + py) / 2),
        AppTheme.accentCyan,
      );
    }

    // tan (vertical line at x=1, from x-axis to radius extension)
    if (showTan && math.cos(angle).abs() > 0.01) {
      final tanVal = math.tan(angle);
      if (tanVal.abs() < 5) {
        final tanY = center.dy - radius * tanVal;
        canvas.drawLine(
          Offset(center.dx + radius, center.dy),
          Offset(center.dx + radius, tanY),
          Paint()
            ..color = AppTheme.accentPink
            ..strokeWidth = 3,
        );
        _drawLabel(
          canvas,
          'tan',
          Offset(center.dx + radius + 5, (center.dy + tanY) / 2),
          AppTheme.accentPink,
        );
      }
    }

    // sec (horizontal from origin to x=1 tangent line intersection)
    if (showSec && math.cos(angle).abs() > 0.01) {
      final secVal = 1 / math.cos(angle);
      if (secVal.abs() < 5) {
        canvas.drawLine(
          center,
          Offset(center.dx + radius * secVal, center.dy),
          Paint()
            ..color = AppTheme.accentPurple
            ..strokeWidth = 3,
        );
        _drawLabel(
          canvas,
          'sec',
          Offset((center.dx + center.dx + radius * secVal) / 2, center.dy + 12),
          AppTheme.accentPurple,
        );
      }
    }

    // cot (horizontal from y-axis to y=1 line)
    if (showCot && math.sin(angle).abs() > 0.01) {
      final cotVal = 1 / math.tan(angle);
      if (cotVal.abs() < 5) {
        final cotX = center.dx + radius * cotVal;
        canvas.drawLine(
          Offset(center.dx, center.dy - radius),
          Offset(cotX, center.dy - radius),
          Paint()
            ..color = AppTheme.accentOrange
            ..strokeWidth = 3,
        );
        _drawLabel(
          canvas,
          'cot',
          Offset((center.dx + cotX) / 2, center.dy - radius - 12),
          AppTheme.accentOrange,
        );
      }
    }

    // csc (vertical from origin to y=1 intersection)
    if (showCsc && math.sin(angle).abs() > 0.01) {
      final cscVal = 1 / math.sin(angle);
      if (cscVal.abs() < 5) {
        canvas.drawLine(
          center,
          Offset(center.dx, center.dy - radius * cscVal),
          Paint()
            ..color = AppTheme.accentYellow
            ..strokeWidth = 3,
        );
        _drawLabel(
          canvas,
          'csc',
          Offset(center.dx - 20, (center.dy + center.dy - radius * cscVal) / 2),
          AppTheme.accentYellow,
        );
      }
    }

    // Point
    canvas.drawCircle(Offset(px, py), 8, Paint()..color = AppTheme.textPrimary);
  }

  void _drawLabel(Canvas canvas, String text, Offset pos, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    tp.layout();
    tp.paint(canvas, pos);
  }

  @override
  bool shouldRepaint(covariant _SixTrigPainter old) =>
      old.angle != angle ||
      old.showSin != showSin ||
      old.showCos != showCos ||
      old.showTan != showTan ||
      old.showCot != showCot ||
      old.showSec != showSec ||
      old.showCsc != showCsc;
}
