import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/animated_background.dart';
import '../../widgets/parameter_slider.dart';

/// Comprehensive 3D Volume Library - 30+ solids with integration explanations
class VolumesLibraryScreen extends StatefulWidget {
  const VolumesLibraryScreen({super.key});

  @override
  State<VolumesLibraryScreen> createState() => _VolumesLibraryScreenState();
}

class _VolumesLibraryScreenState extends State<VolumesLibraryScreen>
    with TickerProviderStateMixin {
  int _categoryIndex = 0;
  int _solidIndex = 0;
  double _rotationAngle = 0;
  double _param1 = 1.0;
  double _param2 = 1.0;
  late AnimationController _rotController;

  final List<_VolumeCategory> _categories = [
    // Category 1: Basic Revolution (Disk Method)
    _VolumeCategory(
      name: 'Disk Method',
      icon: '🔴',
      color: AppTheme.accentPink,
      solids: [
        _VolumeSolid(
          name: 'Sphere',
          formula: 'V = (4/3)πr³',
          integralSetup: '∫[-r,r] π(r² - x²) dx',
          explanation:
              'Rotate a semicircle y = √(r²-x²) around x-axis. Each disk has radius √(r²-x²).',
          f: (x, r, _) => math.sqrt((r * r - x * x).clamp(0, 100)),
          bounds: (r, _) => [-r, r],
          volume: (r, _) => (4 / 3) * math.pi * r * r * r,
          realWorld: 'Balls, planets, bubbles, marbles',
        ),
        _VolumeSolid(
          name: 'Cone',
          formula: 'V = (1/3)πr²h',
          integralSetup: '∫[0,h] π(rx/h)² dx',
          explanation:
              'Rotate y = (r/h)x around x-axis. Disk radius grows linearly from 0 to r.',
          f: (x, r, h) => (r / h) * x.clamp(0, h),
          bounds: (r, h) => [0, h],
          volume: (r, h) => (1 / 3) * math.pi * r * r * h,
          realWorld: 'Ice cream cones, funnels, party hats',
        ),
        _VolumeSolid(
          name: 'Paraboloid',
          formula: 'V = (1/2)πr²h',
          integralSetup: '∫[0,h] π(r√(x/h))² dx',
          explanation:
              'Rotate y = r√(x/h) around x-axis. Creates satellite dish shape.',
          f: (x, r, h) => r * math.sqrt((x / h).clamp(0, 10)),
          bounds: (_, h) => [0, h],
          volume: (r, h) => 0.5 * math.pi * r * r * h,
          realWorld: 'Satellite dishes, headlight reflectors, bowl',
        ),
        _VolumeSolid(
          name: 'Cylinder',
          formula: 'V = πr²h',
          integralSetup: '∫[0,h] πr² dx',
          explanation:
              'Rotate y = r (constant) around x-axis. Every disk has same radius r.',
          f: (x, r, h) => r,
          bounds: (_, h) => [0, h],
          volume: (r, h) => math.pi * r * r * h,
          realWorld: 'Cans, pipes, drums, pillars',
        ),
        _VolumeSolid(
          name: 'Ellipsoid',
          formula: 'V = (4/3)πabc',
          integralSetup: '∫[-a,a] π·(b²)(1-x²/a²) dx',
          explanation:
              'Rotate ellipse around x-axis. Like a stretched/squashed sphere.',
          f: (x, a, b) => b * math.sqrt((1 - (x * x) / (a * a)).clamp(0, 1)),
          bounds: (a, _) => [-a, a],
          volume: (a, b) => (4 / 3) * math.pi * a * b * b,
          realWorld: 'Rugby ball, watermelon, eggs',
        ),
        _VolumeSolid(
          name: 'Gabriel\'s Horn',
          formula: 'V = π (finite!)',
          integralSetup: '∫[1,∞] π(1/x)² dx = π',
          explanation:
              'Rotate y = 1/x for x≥1. Infinite length but FINITE volume! Mathematical paradox.',
          f: (x, _, p2) => x > 0.1 ? 1 / x : 10,
          bounds: (_, p2) => [1, 6],
          volume: (_, p2) => math.pi, // Truncated
          realWorld: 'Mathematical curiosity - "paint paradox"',
        ),
        _VolumeSolid(
          name: 'Hyperboloid',
          formula: 'V = πh(a² + ab + b²)/3',
          integralSetup: '∫[0,h] π(a + (b-a)x/h)² dx',
          explanation: 'Rotate a hyperbola. Creates cooling tower shape.',
          f: (x, a, h) => a * math.sqrt(1 + (x * x) / (h * h)),
          bounds: (_, h) => [-h, h],
          volume: (a, h) => math.pi * a * a * h * 2.5,
          realWorld: 'Cooling towers, hourglass, waist',
        ),
      ],
    ),

    // Category 2: Washer Method
    _VolumeCategory(
      name: 'Washer Method',
      icon: '⭕',
      color: AppTheme.accentOrange,
      solids: [
        _VolumeSolid(
          name: 'Torus (Donut)',
          formula: 'V = 2π²Rr²',
          integralSetup: '∫ π[(R+r·sinθ)² - (R-r·sinθ)²] dθ',
          explanation:
              'Rotate a circle of radius r around axis at distance R. Outer - Inner radii.',
          f: (x, R, r) => math.sqrt((r * r - x * x).clamp(0, 100)),
          bounds: (_, r) => [-r, r],
          volume: (R, r) => 2 * math.pi * math.pi * R * r * r,
          realWorld: 'Donuts, bagels, inner tubes, O-rings',
        ),
        _VolumeSolid(
          name: 'Hollow Cylinder',
          formula: 'V = πh(R² - r²)',
          integralSetup: '∫[0,h] π(R² - r²) dx',
          explanation:
              'Cylinder with a hole. Washer at each height has outer R and inner r.',
          f: (x, R, _) => R,
          bounds: (_, h) => [0, h],
          volume: (R, r) => math.pi * (R * R - r * r) * 2,
          realWorld: 'Pipes, rings, washers (hardware)',
        ),
        _VolumeSolid(
          name: 'Bowl',
          formula: 'V = (2/3)πR³ - πr²h',
          integralSetup: '∫ π(R² - r²) where r = inner',
          explanation:
              'Hemisphere with inner paraboloid removed. Creates usable bowl shape.',
          f: (x, R, _) => math.sqrt((R * R - x * x).clamp(0, 100)),
          bounds: (R, _) => [0, R],
          volume: (R, _) => (2 / 3) * math.pi * R * R * R * 0.6,
          realWorld: 'Bowls, cups, helmets, domes',
        ),
        _VolumeSolid(
          name: 'Vase',
          formula: 'V = ∫ π(R² - r²) dx',
          integralSetup: 'π∫[0,h] [(f(x))² - (g(x))²] dx',
          explanation:
              'Custom profile rotated. Outer curve minus inner gives vase wall thickness.',
          f: (x, a, h) => a * (1 + 0.3 * math.sin(x * 3 / h)),
          bounds: (_, h) => [0, h],
          volume: (a, h) => math.pi * a * a * h * 0.8,
          realWorld: 'Vases, wine glasses, chalices',
        ),
        _VolumeSolid(
          name: 'Stadium Roof',
          formula: 'V = ∫ π(R² - r²) dx',
          integralSetup: 'Dome with central opening',
          explanation: 'Like a dome but with a skylight hole in the center.',
          f: (x, R, _) => R * math.cos(x * math.pi / (2 * R)),
          bounds: (R, _) => [0, R],
          volume: (R, _) => math.pi * R * R * R * 0.4,
          realWorld: 'Stadium roofs, observatory domes',
        ),
      ],
    ),

    // Category 3: Shell Method
    _VolumeCategory(
      name: 'Shell Method',
      icon: '🔵',
      color: AppTheme.accentCyan,
      solids: [
        _VolumeSolid(
          name: 'Sphere (Shell)',
          formula: 'V = (4/3)πr³',
          integralSetup: '∫[0,r] 2πx · 2√(r²-x²) dx',
          explanation:
              'Stack cylindrical shells from center outward. Each shell has radius x and height 2√(r²-x²).',
          f: (x, r, _) => 2 * math.sqrt((r * r - x * x).clamp(0, 100)),
          bounds: (r, _) => [0, r],
          volume: (r, _) => (4 / 3) * math.pi * r * r * r,
          realWorld: 'Alternative way to compute sphere volume',
        ),
        _VolumeSolid(
          name: 'Cone (Shell)',
          formula: 'V = (1/3)πr²h',
          integralSetup: '∫[0,r] 2πx · h(1-x/r) dx',
          explanation:
              'Shells from center. Height of each shell decreases linearly: h(1-x/r).',
          f: (x, r, h) => h * (1 - x / r).clamp(0, 10),
          bounds: (r, _) => [0, r],
          volume: (r, h) => (1 / 3) * math.pi * r * r * h,
          realWorld: 'Better for certain rotations around y-axis',
        ),
        _VolumeSolid(
          name: 'Paraboloid (Shell)',
          formula: 'V = (1/2)πr²h',
          integralSetup: '∫[0,r] 2πx · h(1-(x/r)²) dx',
          explanation:
              'Shell height follows parabola: h(1-(x/r)²). Smooth bowl shape.',
          f: (x, r, h) => h * (1 - (x / r) * (x / r)).clamp(0, 10),
          bounds: (r, _) => [0, r],
          volume: (r, h) => 0.5 * math.pi * r * r * h,
          realWorld: 'Parabolic dishes computed via shells',
        ),
        _VolumeSolid(
          name: 'Wine Glass',
          formula: 'V = 2π∫ x·f(x) dx',
          integralSetup: 'Shell height varies to create glass profile',
          explanation:
              'Artistic profile rotated. Shells create the characteristic curved shape.',
          f: (x, a, h) => a * (1 + 2 * math.pow(x / h, 3)),
          bounds: (_, h) => [0, h],
          volume: (a, h) => math.pi * a * h * h * 0.5,
          realWorld: 'Glassware, decorative vessels',
        ),
        _VolumeSolid(
          name: 'Bell Shape',
          formula: 'V = 2π∫ x·e^(-x²) dx',
          integralSetup: '∫[0,∞] 2πx · e^(-x²/2σ²) dx',
          explanation:
              'Gaussian curve rotated. Creates bell/dome with smooth falloff.',
          f: (x, a, _) => a * math.exp(-x * x / 2),
          bounds: (_, p2) => [0, 3],
          volume: (a, _) => math.pi * a * 2,
          realWorld: 'Bell curves, probability visualizations',
        ),
      ],
    ),

    // Category 4: Cross-Section Method
    _VolumeCategory(
      name: 'Cross-Sections',
      icon: '🟨',
      color: AppTheme.accentYellow,
      solids: [
        _VolumeSolid(
          name: 'Pyramid',
          formula: 'V = (1/3)b²h',
          integralSetup: '∫[0,h] (b·x/h)² dx',
          explanation:
              'Square cross-sections shrinking from base b to point. Area = (bx/h)² at height x.',
          f: (x, b, h) => b * x / h,
          bounds: (_, h) => [0, h],
          volume: (b, h) => (1 / 3) * b * b * h,
          realWorld: 'Egyptian pyramids, tents, rooftops',
        ),
        _VolumeSolid(
          name: 'Tetrahedron',
          formula: 'V = (1/12)√2·a³',
          integralSetup: '∫ (equilateral triangle area) dx',
          explanation:
              'Equilateral triangle cross-sections. Each slice is a triangle.',
          f: (x, a, _) => a * (1 - x / a),
          bounds: (a, _) => [0, a],
          volume: (a, _) => (1 / 12) * 1.414 * a * a * a,
          realWorld: 'D4 dice, molecular structures',
        ),
        _VolumeSolid(
          name: 'Wedge',
          formula: 'V = (1/2)lwh',
          integralSetup: '∫[0,l] (w·h·x/l)/2 dx',
          explanation: 'Right triangle cross-sections. Like a door stop.',
          f: (x, l, h) => h * x / l,
          bounds: (l, _) => [0, l],
          volume: (l, h) => 0.5 * l * h * l / 2,
          realWorld: 'Door stops, ramps, cheese wedges',
        ),
        _VolumeSolid(
          name: 'Semicircle Dome',
          formula: 'V = (2/3)r³',
          integralSetup: '∫[0,r] (1/2)π(r²-x²) dx',
          explanation:
              'Semicircular cross-sections perpendicular to base diameter.',
          f: (x, r, _) => math.sqrt((r * r - x * x).clamp(0, 100)),
          bounds: (r, _) => [-r, r],
          volume: (r, _) => (2 / 3) * r * r * r,
          realWorld: 'Igloos, quonset huts, bread loaves',
        ),
        _VolumeSolid(
          name: 'Prism',
          formula: 'V = A·h',
          integralSetup: '∫[0,h] A dx = A·h',
          explanation:
              'Constant cross-section A at every height. Simplest case!',
          f: (x, a, _) => a,
          bounds: (_, h) => [0, h],
          volume: (a, h) => a * a * h,
          realWorld: 'Buildings, boxes, beams',
        ),
      ],
    ),

    // Category 5: Real-World Objects
    _VolumeCategory(
      name: 'Real World',
      icon: '🌍',
      color: AppTheme.accentGreen,
      solids: [
        _VolumeSolid(
          name: 'Water Tank',
          formula: 'V = πr²h + (2/3)πr³',
          integralSetup: 'Cylinder + Hemisphere',
          explanation:
              'Capsule shape: cylindrical body with hemispherical ends. Common for pressure vessels.',
          f: (x, r, h) {
            if (x < r) {
              return math.sqrt((r * r - (x - r) * (x - r)).clamp(0, 100));
            }
            if (x > h + r) {
              return math.sqrt(
                (r * r - (x - h - r) * (x - h - r)).clamp(0, 100),
              );
            }
            return r;
          },
          bounds: (r, h) => [0, h + 2 * r],
          volume: (r, h) => math.pi * r * r * h + (4 / 3) * math.pi * r * r * r,
          realWorld: 'Propane tanks, water heaters, submarines',
        ),
        _VolumeSolid(
          name: 'Rocket Nose',
          formula: 'V = (1/2)πr²L',
          integralSetup: '∫[0,L] π(r·x/L)² dx',
          explanation:
              'Ogive curve for aerodynamics. Minimizes drag through air.',
          f: (x, r, L) => r * math.pow(x / L, 0.7),
          bounds: (_, L) => [0, L],
          volume: (r, L) => 0.4 * math.pi * r * r * L,
          realWorld: 'Rockets, bullets, aircraft noses',
        ),
        _VolumeSolid(
          name: 'Bottle',
          formula: 'V = ∫ πr² dx',
          integralSetup: 'Piecewise: body + neck',
          explanation:
              'Wide body tapers to narrow neck. Multiple sections integrated separately.',
          f: (x, r, h) {
            final normalized = x / h;
            if (normalized < 0.6) {
              return r;
            }
            if (normalized < 0.8) {
              return r * (1 - (normalized - 0.6) * 2);
            }
            return r * 0.3;
          },
          bounds: (_, h) => [0, h],
          volume: (r, h) => math.pi * r * r * h * 0.7,
          realWorld: 'Bottles, flasks, decanters',
        ),
        _VolumeSolid(
          name: 'Hourglass',
          formula: 'V = 2×cone volume',
          integralSetup: '2∫[0,h/2] π(rx/(h/2))² dx',
          explanation:
              'Two cones joined at their tips. Sand flows through the narrow waist.',
          f: (x, r, h) {
            final mid = h / 2;
            if (x < mid) {
              return r * x / mid;
            }
            return r * (h - x) / mid;
          },
          bounds: (_, h) => [0, h],
          volume: (r, h) => (2 / 3) * math.pi * r * r * (h / 2),
          realWorld: 'Hourglass, sand timers, corsets',
        ),
        _VolumeSolid(
          name: 'Light Bulb',
          formula: 'V ≈ (2/3)πr³ + πr²h',
          integralSetup: 'Sphere + tapered cylinder',
          explanation:
              'Round bulb portion plus narrow screw base. Two distinct regions.',
          f: (x, r, h) {
            if (x < r) {
              return math.sqrt((r * r - (r - x) * (r - x)).clamp(0, 100));
            }
            return r * 0.3 * (1 - (x - r) / h);
          },
          bounds: (r, h) => [0, r + h],
          volume: (r, h) =>
              (2 / 3) * math.pi * r * r * r + math.pi * r * r * 0.1 * h,
          realWorld: 'Light bulbs, flasks, ornaments',
        ),
        _VolumeSolid(
          name: 'Church Dome',
          formula: 'V = (π/6)d²h',
          integralSetup: '∫ π(parabolic profile)² dx',
          explanation:
              'Parabolic dome for architectural stability. Distributes weight efficiently.',
          f: (x, r, h) => r * math.sqrt((1 - x / h).clamp(0, 1)),
          bounds: (_, h) => [0, h],
          volume: (r, h) => (math.pi / 2) * r * r * h,
          realWorld: 'Church domes, capitol buildings, observatories',
        ),
        _VolumeSolid(
          name: 'Egg',
          formula: 'V ≈ (2/3)πab²',
          integralSetup: '∫ π(ellipse profile)² dx',
          explanation:
              'Asymmetric ellipsoid - one end more pointed than the other.',
          f: (x, a, b) {
            final t = (x / a - 0.5) * 2;
            final asym = 1 - 0.2 * t; // Asymmetry
            return b * asym * math.sqrt((1 - t * t).clamp(0, 1));
          },
          bounds: (a, _) => [0, a],
          volume: (a, b) => (2 / 3) * math.pi * a * b * b,
          realWorld: 'Eggs, avocados, lemons',
        ),
        _VolumeSolid(
          name: 'Beehive',
          formula: 'V = ∫ π(catenary profile)² dx',
          integralSetup: 'Rotated catenary curve',
          explanation:
              'Natural curve formed by hanging chain. Optimal for strength.',
          f: (x, a, h) {
            final u = (x - h / 2) / a;
            final coshU = (math.exp(u) + math.exp(-u)) / 2;
            return a * (coshU - 0.5);
          },
          bounds: (_, h) => [0, h],
          volume: (a, h) => math.pi * a * a * h * 0.7,
          realWorld: 'Beehives, traditional ovens, kilns',
        ),
      ],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _rotController =
        AnimationController(vsync: this, duration: const Duration(seconds: 8))
          ..addListener(() {
            setState(() => _rotationAngle = _rotController.value * 2 * math.pi);
          });
    _rotController.repeat();
  }

  @override
  void dispose() {
    _rotController.dispose();
    super.dispose();
  }

  _VolumeSolid get _currentSolid =>
      _categories[_categoryIndex].solids[_solidIndex];

  @override
  Widget build(BuildContext context) {
    final category = _categories[_categoryIndex];
    final solid = _currentSolid;
    final bounds = solid.bounds(_param1, _param2);
    final volume = solid.volume(_param1, _param2);

    return Scaffold(
      body: AnimatedBackground(
        category: 'integration',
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
                          Text('Volume Library', style: AppTheme.headingSmall),
                          Text(
                            '30+ Solids via Integration',
                            style: AppTheme.bodyMedium.copyWith(fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        _rotController.isAnimating
                            ? Icons.pause
                            : Icons.play_arrow,
                        color: AppTheme.accentCyan,
                      ),
                      onPressed: () {
                        setState(() {
                          if (_rotController.isAnimating) {
                            _rotController.stop();
                          } else {
                            _rotController.repeat();
                          }
                        });
                      },
                    ),
                  ],
                ),
              ),

              // Category tabs
              SizedBox(
                height: 44,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: _categories.length,
                  itemBuilder: (ctx, i) {
                    final cat = _categories[i];
                    final selected = i == _categoryIndex;
                    return GestureDetector(
                      onTap: () => setState(() {
                        _categoryIndex = i;
                        _solidIndex = 0;
                      }),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? cat.color.withValues(alpha: 0.2)
                              : AppTheme.cardDark.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: selected ? cat.color : Colors.transparent,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              cat.icon,
                              style: const TextStyle(fontSize: 16),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              cat.name,
                              style: TextStyle(
                                color: selected
                                    ? cat.color
                                    : AppTheme.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 8),

              // Solid selector
              SizedBox(
                height: 36,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: category.solids.length,
                  itemBuilder: (ctx, i) {
                    final s = category.solids[i];
                    final selected = i == _solidIndex;
                    return GestureDetector(
                      onTap: () => setState(() => _solidIndex = i),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? category.color.withValues(alpha: 0.15)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: selected
                                ? category.color
                                : AppTheme.textSecondary.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          s.name,
                          style: TextStyle(
                            color: selected
                                ? category.color
                                : AppTheme.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 12),

              // 3D Visualization
              Expanded(
                flex: 3,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: AppTheme.glassCard(borderColor: category.color),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: CustomPaint(
                      painter: _Solid3DPainter(
                        f: solid.f,
                        param1: _param1,
                        param2: _param2,
                        bounds: bounds,
                        rotationAngle: _rotationAngle,
                        color: category.color,
                      ),
                      size: Size.infinite,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Info Card
              Expanded(
                flex: 2,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    children: [
                      // Formula & Integral
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: AppTheme.glassCard(
                          borderColor: AppTheme.accentYellow,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppTheme.accentYellow.withValues(
                                      alpha: 0.2,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    solid.formula,
                                    style: AppTheme.mathFont.copyWith(
                                      fontSize: 14,
                                      color: AppTheme.accentYellow,
                                    ),
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  'V ≈ ${volume.toStringAsFixed(2)}',
                                  style: AppTheme.mathFont.copyWith(
                                    color: AppTheme.accentGreen,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Setup: ${solid.integralSetup}',
                              style: AppTheme.mathFont.copyWith(
                                fontSize: 12,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              solid.explanation,
                              style: AppTheme.bodyMedium.copyWith(fontSize: 11),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(
                                  Icons.lightbulb_outline,
                                  size: 14,
                                  color: AppTheme.accentOrange,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    solid.realWorld,
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: AppTheme.accentOrange,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 12),

                      // Parameters
                      ParameterSlider(
                        label: 'Parameter 1 (r/a)',
                        value: _param1,
                        min: 0.5,
                        max: 3,
                        accentColor: category.color,
                        onChanged: (v) => setState(() => _param1 = v),
                      ),
                      const SizedBox(height: 8),
                      ParameterSlider(
                        label: 'Parameter 2 (h/b)',
                        value: _param2,
                        min: 0.5,
                        max: 4,
                        accentColor: category.color,
                        onChanged: (v) => setState(() => _param2 = v),
                      ),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Data Classes
class _VolumeCategory {
  final String name, icon;
  final Color color;
  final List<_VolumeSolid> solids;
  const _VolumeCategory({
    required this.name,
    required this.icon,
    required this.color,
    required this.solids,
  });
}

class _VolumeSolid {
  final String name, formula, integralSetup, explanation, realWorld;
  final double Function(double x, double p1, double p2) f;
  final List<double> Function(double p1, double p2) bounds;
  final double Function(double p1, double p2) volume;
  const _VolumeSolid({
    required this.name,
    required this.formula,
    required this.integralSetup,
    required this.explanation,
    required this.realWorld,
    required this.f,
    required this.bounds,
    required this.volume,
  });
}

// 3D Painter
class _Solid3DPainter extends CustomPainter {
  final double Function(double, double, double) f;
  final double param1, param2, rotationAngle;
  final List<double> bounds;
  final Color color;

  _Solid3DPainter({
    required this.f,
    required this.param1,
    required this.param2,
    required this.bounds,
    required this.rotationAngle,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * 0.55;
    final scaleX = size.width / 10;
    final scaleY = size.height / 6;

    // Draw axis
    final axisPaint = Paint()
      ..color = AppTheme.textSecondary.withValues(alpha: 0.2)
      ..strokeWidth = 1;
    canvas.drawLine(Offset(20, cy), Offset(size.width - 20, cy), axisPaint);
    canvas.drawLine(Offset(cx, 20), Offset(cx, size.height - 20), axisPaint);

    final a = bounds[0];
    final b = bounds[1];
    final dx = (b - a) / 30;
    final perspective = 0.3 + 0.3 * math.cos(rotationAngle);

    // Draw slices (disks)
    for (double x = a; x <= b; x += dx) {
      final r = f(x, param1, param2);
      if (!r.isFinite || r < 0) continue;

      final px = cx + x * scaleX * 0.6;
      final radiusY = r * scaleY;
      final radiusX = radiusY * perspective;

      // Disk fill
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(px, cy - radiusY * 0.3),
          width: dx * scaleX * 0.8,
          height: radiusX * 2,
        ),
        Paint()..color = color.withValues(alpha: 0.15),
      );
      // Disk stroke
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(px, cy - radiusY * 0.3),
          width: dx * scaleX * 0.8,
          height: radiusX * 2,
        ),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1,
      );
    }

    // Draw profile curve
    final path = Path();
    bool started = false;
    for (double x = a; x <= b; x += 0.05) {
      final r = f(x, param1, param2);
      if (!r.isFinite || r < 0) continue;
      final px = cx + x * scaleX * 0.6;
      final py = cy - r * scaleY;
      if (!started) {
        path.moveTo(px, py);
        started = true;
      } else {
        path.lineTo(px, py);
      }
    }
    // Mirror for bottom
    for (double x = b; x >= a; x -= 0.05) {
      final r = f(x, param1, param2);
      if (!r.isFinite || r < 0) continue;
      final px = cx + x * scaleX * 0.6;
      final py = cy + r * scaleY * 0.5;
      path.lineTo(px, py);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color.withValues(alpha: 0.3));
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(covariant _Solid3DPainter old) =>
      old.rotationAngle != rotationAngle ||
      old.param1 != param1 ||
      old.param2 != param2;
}
