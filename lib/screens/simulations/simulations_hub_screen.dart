import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/animated_background.dart';
import '../../widgets/parameter_slider.dart';

class MathSimulation {
  final String id;
  final String name;
  final String equation;
  final String description;

  const MathSimulation({
    required this.id,
    required this.name,
    required this.equation,
    required this.description,
  });
}

class MathSimCategory {
  final String name;
  final String icon;
  final Color color;
  final List<MathSimulation> simulations;

  const MathSimCategory({
    required this.name,
    required this.icon,
    required this.color,
    required this.simulations,
  });
}

/// Real-World Physics Simulations Hub - 17 interactive simulations
class SimulationsHubScreen extends StatefulWidget {
  const SimulationsHubScreen({super.key});

  @override
  State<SimulationsHubScreen> createState() => _SimulationsHubScreenState();
}

class _SimulationsHubScreenState extends State<SimulationsHubScreen> {
  int _selectedCategory = 0;

  final List<MathSimCategory> _categories = [
    MathSimCategory(
      name: 'Mechanics',
      icon: '⚙️',
      color: AppTheme.accentPink,
      simulations: [
        MathSimulation(
          id: 'pendulum',
          name: 'Pendulum',
          equation: 'θ\'\' = -(g/L)sin(θ)',
          description:
              'Simple harmonic motion for small angles. Period T = 2π√(L/g).',
        ),
        MathSimulation(
          id: 'spring',
          name: 'Spring-Mass',
          equation: 'x\'\' = -(k/m)x',
          description:
              'Hooke\'s law oscillation. Natural frequency ω = √(k/m).',
        ),
        MathSimulation(
          id: 'projectile',
          name: 'Projectile',
          equation: 'y = v₀t - ½gt²',
          description:
              'Parabolic trajectory under gravity. Range = v₀²sin(2θ)/g.',
        ),
        MathSimulation(
          id: 'bouncing',
          name: 'Bouncing Ball',
          equation: 'v\' = -e·v (at bounce)',
          description:
              'Energy loss on impact. Coefficient of restitution e < 1.',
        ),
        MathSimulation(
          id: 'car',
          name: 'Car Motion',
          equation: 'v = ∫a dt, s = ∫v dt',
          description:
              'Position, velocity, acceleration linked by integration.',
        ),
      ],
    ),
    MathSimCategory(
      name: 'Waves',
      icon: '🌊',
      color: AppTheme.accentCyan,
      simulations: [
        MathSimulation(
          id: 'standing',
          name: 'Standing Wave',
          equation: 'y = A·sin(kx)·cos(ωt)',
          description:
              'Nodes and antinodes. Product of spatial and temporal oscillations.',
        ),
        MathSimulation(
          id: 'doppler',
          name: 'Doppler Effect',
          equation: 'f\' = f(v±v_r)/(v∓v_s)',
          description:
              'Frequency shift when source/observer move. Classic train whistle!',
        ),
        MathSimulation(
          id: 'interference',
          name: 'Interference',
          equation: 'I = 4I₀cos²(Δφ/2)',
          description:
              'Two-source interference. Constructive/destructive patterns.',
        ),
        MathSimulation(
          id: 'sound',
          name: 'Sound Wave',
          equation: 'p = p₀sin(kx - ωt)',
          description:
              'Pressure waves. Compression and rarefaction visualization.',
        ),
      ],
    ),
    MathSimCategory(
      name: 'Fields',
      icon: '⚡',
      color: AppTheme.accentPurple,
      simulations: [
        MathSimulation(
          id: 'fluid',
          name: 'Fluid Flow',
          equation: '∇·v = 0 (incompressible)',
          description:
              'Velocity field visualization. Streamlines show flow direction.',
        ),
        MathSimulation(
          id: 'tank',
          name: 'Tank Draining',
          equation: 'v = √(2gh) (Torricelli)',
          description:
              'Fluid exits at velocity dependent on height. Rate decreases over time.',
        ),
        MathSimulation(
          id: 'electric',
          name: 'Electric Field',
          equation: 'E = kq/r²',
          description: 'Field lines from point charges. Inverse square law.',
        ),
        MathSimulation(
          id: 'orbit',
          name: 'Gravity Well',
          equation: 'F = GMm/r²',
          description:
              'Orbital mechanics. Elliptical paths around central mass.',
        ),
      ],
    ),
    MathSimCategory(
      name: 'Thermal',
      icon: '🔥',
      color: AppTheme.accentOrange,
      simulations: [
        MathSimulation(
          id: 'heat',
          name: 'Heat Diffusion',
          equation: '∂u/∂t = α∂²u/∂x²',
          description:
              'Heat spreads from hot to cold. Wave equation in space and time.',
        ),
        MathSimulation(
          id: 'decay',
          name: 'Radioactive Decay',
          equation: 'N = N₀e^(-λt)',
          description: 'Exponential decay. Half-life t₁/₂ = ln(2)/λ.',
        ),
        MathSimulation(
          id: 'population',
          name: 'Population Growth',
          equation: 'dP/dt = rP(1-P/K)',
          description:
              'Logistic model. S-curve approaches carrying capacity K.',
        ),
        MathSimulation(
          id: 'interest',
          name: 'Compound Interest',
          equation: 'A = P(1+r/n)^(nt)',
          description: 'Money growth. Approaches Pe^(rt) as n→∞.',
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final category = _categories[_selectedCategory];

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
                            'Physics Simulations',
                            style: AppTheme.headingSmall,
                          ),
                          Text(
                            '17 Real-World Scenarios',
                            style: AppTheme.bodyMedium.copyWith(fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Category tabs
              SizedBox(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _categories.length,
                  itemBuilder: (ctx, i) {
                    final cat = _categories[i];
                    final selected = i == _selectedCategory;
                    return GestureDetector(
                      onTap: () => setState(() => _selectedCategory = i),
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? cat.color.withValues(alpha: 0.2)
                              : AppTheme.cardDark.withValues(alpha: 0.5),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selected ? cat.color : Colors.transparent,
                            width: 1.5,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text(
                              cat.icon,
                              style: const TextStyle(fontSize: 18),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              cat.name,
                              style: TextStyle(
                                color: selected
                                    ? cat.color
                                    : AppTheme.textSecondary,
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

              const SizedBox(height: 16),

              // Simulations grid
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 1.1,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: category.simulations.length,
                  itemBuilder: (ctx, i) {
                    final sim = category.simulations[i];
                    return _SimulationCard(
                      simulation: sim,
                      color: category.color,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SimulationDetailScreen(
                            simulation: sim,
                            color: category.color,
                          ),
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
    );
  }
}

class _SimulationCard extends StatelessWidget {
  final MathSimulation simulation;
  final Color color;
  final VoidCallback onTap;

  const _SimulationCard({
    required this.simulation,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: AppTheme.glassCard(borderColor: color),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              simulation.name,
              style: AppTheme.headingSmall.copyWith(fontSize: 15, color: color),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                simulation.equation,
                style: AppTheme.mathFont.copyWith(fontSize: 10, color: color),
              ),
            ),
            const Spacer(),
            Text(
              simulation.description,
              style: AppTheme.bodyMedium.copyWith(fontSize: 10),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                const Spacer(),
                Icon(Icons.play_circle_fill, color: color, size: 28),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Individual MathSimulation Screen with graph + animation
class SimulationDetailScreen extends StatefulWidget {
  final MathSimulation simulation;
  final Color color;

  const SimulationDetailScreen({
    super.key,
    required this.simulation,
    required this.color,
  });

  @override
  State<SimulationDetailScreen> createState() => _SimulationDetailScreenState();
}

class _SimulationDetailScreenState extends State<SimulationDetailScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  double _time = 0;
  bool _running = true;

  // Parameters (customizable)
  double _param1 = 1.0;
  double _param2 = 0.5;
  final double _param3 = 2.0;

  final List<Offset> _graphPoints = [];
  static const int _maxPoints = 200;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 60))
          ..addListener(_tick)
          ..repeat();
  }

  void _tick() {
    if (!_running) return;
    setState(() {
      _time += 0.016; // ~60fps
      _updateGraph();
    });
  }

  void _updateGraph() {
    final y = _getSimValue(_time);
    _graphPoints.add(Offset(_time, y));
    if (_graphPoints.length > _maxPoints) {
      _graphPoints.removeAt(0);
    }
  }

  double _getSimValue(double t) {
    switch (widget.simulation.id) {
      case 'pendulum':
        // θ(t) = θ₀ cos(ωt) where ω = √(g/L)
        final omega = math.sqrt(9.8 / _param1); // L = param1
        return _param2 *
            math.cos(omega * t) *
            math.exp(-0.02 * t); // slight damping
      case 'spring':
        final omega = math.sqrt(_param1 / _param2); // k/m
        return _param3 * math.cos(omega * t);
      case 'projectile':
        final v0 = _param1 * 5;
        final angle = _param2 * 0.8;
        final tFlight = 2 * v0 * math.sin(angle) / 9.8;
        final tMod = t % (tFlight + 0.5);
        return (v0 * math.sin(angle) * tMod - 0.5 * 9.8 * tMod * tMod).clamp(
          0,
          100,
        );
      case 'bouncing':
        final period = 2.0 / _param1;
        final bounce = (t / period).floor();
        final tLocal = t % period;
        final e = math.pow(0.8, bounce).toDouble(); // Restitution
        return e *
            (1 - math.pow((tLocal - period / 2) / (period / 2), 2).toDouble()) *
            2;
      case 'car':
        final a = _param1;
        return 0.5 * a * t * t; // s = ½at²
      case 'standing':
        final k = _param1;
        final omega = _param2 * 5;
        return math.sin(k * 3) * math.cos(omega * t);
      case 'doppler':
        final vSource = _param1 * 10;
        final fOriginal = _param2 * 2;
        final pos = (t * vSource) % 10 - 5;
        return fOriginal *
            (340 / (340 - vSource * math.cos(math.atan2(1, pos))));
      case 'interference':
        final d = _param1;
        final lambda = _param2;
        final path1 = t;
        final path2 = math.sqrt(t * t + d * d);
        final phase = (path1 - path2) / lambda;
        return math.pow(math.cos(math.pi * phase), 2).toDouble();
      case 'sound':
        return _param1 * math.sin(_param2 * 10 * t);
      case 'fluid':
        return math.sin(t * _param1) * math.cos(t * _param2);
      case 'tank':
        final h0 = _param1 * 3;
        final h = h0 * math.pow(math.max(0, 1 - t * 0.1), 2);
        return h;
      case 'electric':
        final q = _param1;
        final r = (_param2 + math.sin(t * 0.5)).clamp(0.1, 10);
        return q / (r * r);
      case 'orbit':
        final r = _param1 * (1 + 0.3 * math.cos(t * _param2));
        return r;
      case 'heat':
        return math.exp(-_param1 * t) * math.cos(_param2 * t);
      case 'decay':
        final lambda = _param1 * 0.5;
        return math.exp(-lambda * t);
      case 'population':
        final r = _param1;
        final K = _param2 * 10;
        final p0 = 1.0;
        return K / (1 + (K / p0 - 1) * math.exp(-r * t));
      case 'interest':
        final r = _param1 * 0.1;
        final n = _param2 * 4;
        return math.pow(1 + r / n, n * t).toDouble();
      default:
        return math.sin(t);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
                          Text(
                            widget.simulation.name,
                            style: AppTheme.headingSmall.copyWith(
                              color: widget.color,
                            ),
                          ),
                          Text(
                            widget.simulation.equation,
                            style: AppTheme.mathFont.copyWith(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(
                        _running ? Icons.pause : Icons.play_arrow,
                        color: widget.color,
                      ),
                      onPressed: () => setState(() => _running = !_running),
                    ),
                    IconButton(
                      icon: Icon(Icons.refresh, color: AppTheme.textSecondary),
                      onPressed: () => setState(() {
                        _time = 0;
                        _graphPoints.clear();
                      }),
                    ),
                  ],
                ),
              ),

              // Animation area
              Expanded(
                flex: 2,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: AppTheme.glassCard(borderColor: widget.color),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: CustomPaint(
                      painter: _SimulationAnimationPainter(
                        simId: widget.simulation.id,
                        time: _time,
                        param1: _param1,
                        param2: _param2,
                        param3: _param3,
                        color: widget.color,
                      ),
                      size: Size.infinite,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Graph
              Expanded(
                flex: 2,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: AppTheme.glassCard(
                    borderColor: AppTheme.accentGreen,
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: CustomPaint(
                      painter: _GraphPainter(
                        points: _graphPoints,
                        color: widget.color,
                      ),
                      size: Size.infinite,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Controls
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                height: 130,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      ParameterSlider(
                        label: _getParamLabel(1),
                        value: _param1,
                        min: 0.1,
                        max: 3,
                        accentColor: widget.color,
                        onChanged: (v) => setState(() => _param1 = v),
                      ),
                      const SizedBox(height: 6),
                      ParameterSlider(
                        label: _getParamLabel(2),
                        value: _param2,
                        min: 0.1,
                        max: 3,
                        accentColor: widget.color,
                        onChanged: (v) => setState(() => _param2 = v),
                      ),
                    ],
                  ),
                ),
              ),

              // Description
              Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: widget.color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: widget.color, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        widget.simulation.description,
                        style: AppTheme.bodyMedium.copyWith(fontSize: 11),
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

  String _getParamLabel(int n) {
    switch (widget.simulation.id) {
      case 'pendulum':
        return n == 1 ? 'Length (L)' : 'Initial Angle (θ₀)';
      case 'spring':
        return n == 1 ? 'Spring Constant (k)' : 'Mass (m)';
      case 'projectile':
        return n == 1 ? 'Initial Velocity' : 'Launch Angle';
      case 'bouncing':
        return n == 1 ? 'Bounce Rate' : 'Height';
      case 'decay':
        return n == 1 ? 'Decay Rate (λ)' : 'Initial Amount';
      case 'population':
        return n == 1 ? 'Growth Rate (r)' : 'Carrying Capacity (K)';
      case 'interest':
        return n == 1 ? 'Interest Rate (r)' : 'Compound Frequency (n)';
      default:
        return 'Parameter $n';
    }
  }
}

// Animation Painter
class _SimulationAnimationPainter extends CustomPainter {
  final String simId;
  final double time, param1, param2, param3;
  final Color color;

  _SimulationAnimationPainter({
    required this.simId,
    required this.time,
    required this.param1,
    required this.param2,
    required this.param3,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;

    switch (simId) {
      case 'pendulum':
        _paintPendulum(canvas, size, cx, cy);
        break;
      case 'spring':
        _paintSpring(canvas, size, cx, cy);
        break;
      case 'projectile':
        _paintProjectile(canvas, size);
        break;
      case 'bouncing':
        _paintBouncing(canvas, size, cx);
        break;
      case 'orbit':
        _paintOrbit(canvas, size, cx, cy);
        break;
      case 'standing':
        _paintStandingWave(canvas, size);
        break;
      case 'decay':
        _paintDecay(canvas, size);
        break;
      case 'electric':
        _paintElectricField(canvas, size, cx, cy);
        break;
      case 'fluid':
        _paintFluidFlow(canvas, size);
        break;
      case 'tank':
        _paintTankDraining(canvas, size);
        break;
      case 'heat':
        _paintHeatDiffusion(canvas, size);
        break;
      case 'population':
        _paintPopulationGrowth(canvas, size);
        break;
      case 'interest':
        _paintCompoundInterest(canvas, size);
        break;
      case 'interference':
        _paintInterference(canvas, size);
        break;
      case 'traveling':
        _paintTravelingWave(canvas, size);
        break;
      case 'shm':
        _paintSHM(canvas, size, cx, cy);
        break;
      case 'car':
        _paintCar(canvas, size);
        break;
      default:
        _paintDefault(canvas, size, cx, cy);
    }
  }

  void _paintPendulum(Canvas canvas, Size size, double cx, double cy) {
    final L = size.height * 0.4;
    final omega = math.sqrt(9.8 / param1);
    final theta = param2 * math.cos(omega * time) * math.exp(-0.02 * time);

    final pivotY = size.height * 0.15;
    final bobX = cx + L * math.sin(theta);
    final bobY = pivotY + L * math.cos(theta);

    // Rod
    canvas.drawLine(
      Offset(cx, pivotY),
      Offset(bobX, bobY),
      Paint()
        ..color = AppTheme.textSecondary
        ..strokeWidth = 3,
    );

    // Bob
    canvas.drawCircle(Offset(bobX, bobY), 20, Paint()..color = color);
    canvas.drawCircle(
      Offset(bobX, bobY),
      20,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Pivot
    canvas.drawCircle(
      Offset(cx, pivotY),
      6,
      Paint()..color = AppTheme.textSecondary,
    );
  }

  void _paintSpring(Canvas canvas, Size size, double cx, double cy) {
    final omega = math.sqrt(param1 / param2);
    final x = param3 * 30 * math.cos(omega * time);

    final anchorX = size.width * 0.2;
    final massX = cx + x;

    // Spring coils
    final path = Path()..moveTo(anchorX, cy);
    final coils = 10;
    final segmentWidth = (massX - anchorX - 30) / (coils * 2);
    for (int i = 0; i < coils; i++) {
      final startX = anchorX + i * 2 * segmentWidth;
      path.lineTo(startX + segmentWidth, cy - 15);
      path.lineTo(startX + 2 * segmentWidth, cy + 15);
    }
    path.lineTo(massX - 15, cy);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Mass
    canvas.drawRect(
      Rect.fromCenter(center: Offset(massX, cy), width: 30, height: 30),
      Paint()..color = color,
    );

    // Wall
    canvas.drawLine(
      Offset(anchorX, cy - 50),
      Offset(anchorX, cy + 50),
      Paint()
        ..color = AppTheme.textSecondary
        ..strokeWidth = 4,
    );
  }

  void _paintProjectile(Canvas canvas, Size size) {
    final v0 = param1 * 50;
    final angle = param2 * 0.8;
    final tFlight = 2 * v0 * math.sin(angle) / 9.8 / 30;
    final tMod = (time * 0.3) % (tFlight + 0.1);

    final x = v0 * math.cos(angle) * tMod;
    final y = v0 * math.sin(angle) * tMod - 0.5 * 9.8 * 30 * tMod * tMod;

    final baseY = size.height * 0.85;
    final px = size.width * 0.1 + x;
    final py = baseY - y.clamp(0, size.height);

    // Ground
    canvas.drawLine(
      Offset(0, baseY),
      Offset(size.width, baseY),
      Paint()
        ..color = AppTheme.textSecondary
        ..strokeWidth = 2,
    );

    // Trajectory path
    final path = Path()..moveTo(size.width * 0.1, baseY);
    for (double t = 0; t <= tFlight; t += 0.01) {
      final tx = v0 * math.cos(angle) * t;
      final ty = v0 * math.sin(angle) * t - 0.5 * 9.8 * 30 * t * t;
      path.lineTo(size.width * 0.1 + tx, baseY - ty.clamp(0, 1000));
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Ball
    canvas.drawCircle(Offset(px, py), 12, Paint()..color = color);
  }

  void _paintBouncing(Canvas canvas, Size size, double cx) {
    final period = 2.0 / param1;
    final bounce = (time / period).floor();
    final tLocal = time % period;
    final e = math.pow(0.8, bounce);
    final h =
        e *
        (1 - math.pow((tLocal - period / 2) / (period / 2), 2)) *
        size.height *
        0.5;

    // Ground
    final groundY = size.height * 0.85;
    canvas.drawLine(
      Offset(0, groundY),
      Offset(size.width, groundY),
      Paint()
        ..color = AppTheme.textSecondary
        ..strokeWidth = 2,
    );

    // Ball
    canvas.drawCircle(Offset(cx, groundY - h - 15), 15, Paint()..color = color);

    // Shadow
    final shadowSize = 15 * (1 - h / (size.height * 0.5)).clamp(0.3, 1.0);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(cx, groundY),
        width: shadowSize * 2,
        height: shadowSize * 0.5,
      ),
      Paint()..color = Colors.black.withValues(alpha: 0.3),
    );
  }

  void _paintOrbit(Canvas canvas, Size size, double cx, double cy) {
    final a = size.width * 0.3;
    final e = 0.3;

    // Orbit path
    final orbitPath = Path();
    for (double theta = 0; theta <= 2 * math.pi; theta += 0.05) {
      final r = a * (1 - e * e) / (1 + e * math.cos(theta));
      final x = cx + r * math.cos(theta);
      final y = cy + r * math.sin(theta) * 0.6; // Perspective
      if (theta == 0) {
        orbitPath.moveTo(x, y);
      } else {
        orbitPath.lineTo(x, y);
      }
    }
    orbitPath.close();
    canvas.drawPath(
      orbitPath,
      Paint()
        ..color = color.withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );

    // Sun
    canvas.drawCircle(
      Offset(cx, cy),
      20,
      Paint()..color = AppTheme.accentYellow,
    );

    // Planet
    final theta = time * param2;
    final r = a * (1 - e * e) / (1 + e * math.cos(theta));
    final px = cx + r * math.cos(theta);
    final py = cy + r * math.sin(theta) * 0.6;
    canvas.drawCircle(Offset(px, py), 10, Paint()..color = color);
  }

  void _paintStandingWave(Canvas canvas, Size size) {
    final k = param1 * 2;
    final omega = param2 * 5;
    final A = size.height * 0.25;
    final cy = size.height / 2;

    final path = Path()..moveTo(0, cy);
    for (double x = 0; x <= size.width; x += 2) {
      final xNorm = x / size.width * 4 * math.pi;
      final y = A * math.sin(k * xNorm) * math.cos(omega * time);
      path.lineTo(x, cy - y);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    // Center line
    canvas.drawLine(
      Offset(0, cy),
      Offset(size.width, cy),
      Paint()
        ..color = AppTheme.textSecondary.withValues(alpha: 0.3)
        ..strokeWidth = 1,
    );
  }

  void _paintDecay(Canvas canvas, Size size) {
    final numParticles = (100 * math.exp(-param1 * 0.5 * time)).round().clamp(
      0,
      100,
    );
    final random = math.Random(42);

    for (int i = 0; i < numParticles; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      canvas.drawCircle(Offset(x, y), 4, Paint()..color = color);
    }
  }

  // Electric Field - Field lines from point charge
  void _paintElectricField(Canvas canvas, Size size, double cx, double cy) {
    final q = param1; // Charge magnitude
    final numLines = 12;

    // Draw field lines radiating from charge
    for (int i = 0; i < numLines; i++) {
      final angle = (i / numLines) * 2 * math.pi;
      final path = Path();
      path.moveTo(cx, cy);

      // Draw field line with decreasing intensity (E = kq/r²)
      for (double r = 20; r < size.width * 0.45; r += 5) {
        final x = cx + r * math.cos(angle);
        final y = cy + r * math.sin(angle);
        path.lineTo(x, y);
      }

      // Animate: pulse outward
      final intensity = (1 - (time * 0.5 % 1)).clamp(0.3, 1.0);
      canvas.drawPath(
        path,
        Paint()
          ..color = color.withValues(alpha: intensity * 0.6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );

      // Arrow head at r = animated distance
      final arrowR = 30 + (time * 20 % (size.width * 0.3));
      final arrowX = cx + arrowR * math.cos(angle);
      final arrowY = cy + arrowR * math.sin(angle);
      _drawArrowHead(canvas, arrowX, arrowY, angle, color);
    }

    // Central charge with glow
    canvas.drawCircle(
      Offset(cx, cy),
      25,
      Paint()..color = q > 0 ? Colors.red : Colors.blue,
    );
    canvas.drawCircle(
      Offset(cx, cy),
      30 + 5 * math.sin(time * 3),
      Paint()
        ..color = (q > 0 ? Colors.red : Colors.blue).withValues(alpha: 0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    // Label
    final tp = TextPainter(
      text: TextSpan(
        text: q > 1.5 ? '+' : (q < 0.5 ? '−' : ''),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(cx - tp.width / 2, cy - tp.height / 2));
  }

  void _drawArrowHead(
    Canvas canvas,
    double x,
    double y,
    double angle,
    Color c,
  ) {
    final size = 8.0;
    final path = Path();
    path.moveTo(x, y);
    path.lineTo(
      x - size * math.cos(angle - 0.4),
      y - size * math.sin(angle - 0.4),
    );
    path.moveTo(x, y);
    path.lineTo(
      x - size * math.cos(angle + 0.4),
      y - size * math.sin(angle + 0.4),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = c
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );
  }

  // Fluid Flow - Streamlines
  void _paintFluidFlow(Canvas canvas, Size size) {
    final velocity = param1 * 30;
    final numLines = 8;

    for (int i = 0; i < numLines; i++) {
      final y = (i + 1) * size.height / (numLines + 1);
      final path = Path()..moveTo(0, y);

      for (double x = 0; x < size.width; x += 10) {
        // Add some turbulence
        final dy = 10 * math.sin((x + time * velocity) / 30);
        path.lineTo(x, y + dy);
      }

      canvas.drawPath(
        path,
        Paint()
          ..color = color.withValues(alpha: 0.6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );

      // Animated particles along stream
      final particleX = (time * velocity) % size.width;
      final particleY = y + 10 * math.sin((particleX + time * velocity) / 30);
      canvas.drawCircle(
        Offset(particleX, particleY),
        5,
        Paint()..color = color,
      );
    }
  }

  // Tank Draining - Torricelli's Law
  void _paintTankDraining(Canvas canvas, Size size) {
    final tankW = size.width * 0.5;
    final tankH = size.height * 0.7;
    final tankX = (size.width - tankW) / 2;
    final tankY = size.height * 0.15;

    // Water level drops: h(t) = h0 - kt (simplified)
    final h0 = tankH * 0.9;
    final waterH = (h0 - time * param1 * 20).clamp(0.0, h0);
    final waterY = tankY + tankH - waterH;

    // Tank outline
    canvas.drawRect(
      Rect.fromLTWH(tankX, tankY, tankW, tankH),
      Paint()
        ..color = AppTheme.textSecondary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );

    // Water
    canvas.drawRect(
      Rect.fromLTWH(tankX, waterY, tankW, waterH),
      Paint()..color = Colors.blue.withValues(alpha: 0.5),
    );

    // Drain hole and stream
    final holeX = tankX + tankW;
    final holeY = tankY + tankH - 10;
    if (waterH > 5) {
      // Exit velocity v = sqrt(2gh)
      final v = math.sqrt(2 * 9.8 * waterH / 10);
      final streamPath = Path()..moveTo(holeX, holeY);
      for (double t = 0; t < 1; t += 0.02) {
        final sx = holeX + v * t * 50;
        final sy = holeY + 0.5 * 9.8 * t * t * 50;
        if (sy > size.height) {
          break;
        }
        streamPath.lineTo(sx, sy);
      }
      canvas.drawPath(
        streamPath,
        Paint()
          ..color = Colors.blue.withValues(alpha: 0.7)
          ..strokeWidth = 4
          ..style = PaintingStyle.stroke,
      );
    }
  }

  // Heat Diffusion - Color gradient bar
  void _paintHeatDiffusion(Canvas canvas, Size size) {
    final barH = 40.0;
    final cy = size.height / 2;
    final alpha = param1 * 0.1; // Diffusivity

    // Initial: hot on left, cold on right. Diffuses over time.
    for (double x = 0; x < size.width; x += 4) {
      final xNorm = x / size.width;
      // Error function approximation for diffusion
      final temp =
          0.5 * (1 - _erf((xNorm - 0.5) / math.sqrt(4 * alpha * (time + 0.1))));
      final c = Color.lerp(Colors.blue, Colors.red, temp)!;
      canvas.drawRect(
        Rect.fromLTWH(x, cy - barH / 2, 5, barH),
        Paint()..color = c,
      );
    }

    // Labels
    _drawTextAt(canvas, 'Hot', Offset(20, cy - barH), Colors.red);
    _drawTextAt(
      canvas,
      'Cold',
      Offset(size.width - 50, cy - barH),
      Colors.blue,
    );
  }

  double _erf(double x) {
    // Approximation of error function
    final a = 0.147;
    final x2 = x * x;
    final sign = x < 0 ? -1.0 : 1.0;
    return sign *
        math.sqrt(1 - math.exp(-x2 * (4 / math.pi + a * x2) / (1 + a * x2)));
  }

  void _drawTextAt(Canvas canvas, String text, Offset pos, Color c) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: c, fontSize: 12),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, pos);
  }

  // Population Growth - Logistic S-curve
  void _paintPopulationGrowth(Canvas canvas, Size size) {
    final r = param1; // Growth rate
    final K = param2 * 50; // Carrying capacity
    final p0 = 5.0;

    // Draw S-curve
    final path = Path();
    for (double t = 0; t < size.width; t += 2) {
      final tNorm = t / 50;
      final P = K / (1 + ((K - p0) / p0) * math.exp(-r * tNorm));
      final y = size.height - (P / K) * size.height * 0.8 - 20;
      if (t == 0) {
        path.moveTo(t, y);
      } else {
        path.lineTo(t, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: 0.5)
        ..strokeWidth = 2
        ..style = PaintingStyle.stroke,
    );

    // Animated population point
    final currentP = K / (1 + ((K - p0) / p0) * math.exp(-r * time * 0.3));
    final currentY = size.height - (currentP / K) * size.height * 0.8 - 20;
    final currentX = time * 15 % size.width;
    canvas.drawCircle(Offset(currentX, currentY), 8, Paint()..color = color);

    // Draw organisms
    final numOrgs = (currentP / 5).clamp(1, 30).round();
    final random = math.Random(42);
    for (int i = 0; i < numOrgs; i++) {
      final ox = random.nextDouble() * size.width;
      final oy = size.height * 0.7 + random.nextDouble() * size.height * 0.25;
      canvas.drawCircle(Offset(ox, oy), 4, Paint()..color = color);
    }
  }

  // Compound Interest - Growing stacks
  void _paintCompoundInterest(Canvas canvas, Size size) {
    final r = param1 * 0.1; // Interest rate
    final n = param2 * 4; // Compound frequency
    final P = 100.0;

    final years = (time * 0.5) % 20;
    final A = P * math.pow(1 + r / n, n * years);

    // Draw bar representing money
    final barW = 60.0;
    final maxH = size.height * 0.7;
    final barH = (A / 1000 * maxH).clamp(20.0, maxH);
    final barX = size.width / 2 - barW / 2;
    final barY = size.height - barH - 20;

    canvas.drawRect(
      Rect.fromLTWH(barX, barY, barW, barH),
      Paint()..color = Colors.green,
    );

    // Dollar signs
    final numDollars = (A / 100).clamp(1, 10).round();
    for (int i = 0; i < numDollars; i++) {
      _drawTextAt(
        canvas,
        '\$',
        Offset(barX + 20, barY + 10 + i * 20),
        Colors.white,
      );
    }

    // Amount label
    _drawTextAt(
      canvas,
      '\$${A.toStringAsFixed(0)}',
      Offset(barX, barY - 25),
      Colors.green,
    );
    _drawTextAt(
      canvas,
      'Year ${years.toStringAsFixed(1)}',
      Offset(size.width / 2 - 30, size.height - 15),
      AppTheme.textSecondary,
    );
  }

  // Wave Interference - Two source pattern
  void _paintInterference(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final separation = param1 * 50; // Source separation
    final wavelength = param2 * 20;
    final k = 2 * math.pi / wavelength;
    final omega = 3.0;

    final source1 = Offset(cx - separation / 2, size.height * 0.8);
    final source2 = Offset(cx + separation / 2, size.height * 0.8);

    // Draw sources
    canvas.drawCircle(source1, 8, Paint()..color = color);
    canvas.drawCircle(source2, 8, Paint()..color = color);

    // Draw interference pattern
    for (double y = 0; y < size.height * 0.75; y += 4) {
      for (double x = 0; x < size.width; x += 4) {
        final r1 = math.sqrt(
          math.pow(x - source1.dx, 2) + math.pow(y - source1.dy, 2),
        );
        final r2 = math.sqrt(
          math.pow(x - source2.dx, 2) + math.pow(y - source2.dy, 2),
        );

        final wave1 = math.sin(k * r1 - omega * time);
        final wave2 = math.sin(k * r2 - omega * time);
        final amplitude = ((wave1 + wave2) / 2).abs();

        canvas.drawRect(
          Rect.fromLTWH(x, y, 4, 4),
          Paint()..color = color.withValues(alpha: amplitude * 0.8),
        );
      }
    }

    // Expanding circles from sources
    for (int ring = 0; ring < 5; ring++) {
      final r = ((time * 30 + ring * wavelength) % (size.height * 0.5))
          .toDouble();
      canvas.drawCircle(
        source1,
        r,
        Paint()
          ..color = color.withValues(alpha: 0.2)
          ..style = PaintingStyle.stroke,
      );
      canvas.drawCircle(
        source2,
        r,
        Paint()
          ..color = color.withValues(alpha: 0.2)
          ..style = PaintingStyle.stroke,
      );
    }
  }

  // Traveling Wave
  void _paintTravelingWave(Canvas canvas, Size size) {
    final A = size.height * 0.25;
    final k = param1 * 0.05; // Wave number
    final omega = param2 * 3; // Angular frequency
    final cy = size.height / 2;

    final path = Path()..moveTo(0, cy);
    for (double x = 0; x < size.width; x += 2) {
      final y = A * math.sin(k * x - omega * time);
      path.lineTo(x, cy - y);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke,
    );

    // Center line
    canvas.drawLine(
      Offset(0, cy),
      Offset(size.width, cy),
      Paint()
        ..color = AppTheme.textSecondary.withValues(alpha: 0.3)
        ..strokeWidth = 1,
    );

    // Moving crest indicator
    final crestX = (omega * time / k) % size.width;
    canvas.drawCircle(Offset(crestX, cy - A), 8, Paint()..color = color);
  }

  // Simple Harmonic Motion - Mass on horizontal track
  void _paintSHM(Canvas canvas, Size size, double cx, double cy) {
    final A = size.width * 0.3; // Amplitude
    final omega = math.sqrt(param1); // Angular frequency
    final x = A * math.cos(omega * time);

    // Track
    canvas.drawLine(
      Offset(cx - A - 30, cy),
      Offset(cx + A + 30, cy),
      Paint()
        ..color = AppTheme.textSecondary
        ..strokeWidth = 2,
    );

    // Equilibrium marker
    canvas.drawLine(
      Offset(cx, cy - 20),
      Offset(cx, cy + 20),
      Paint()
        ..color = AppTheme.textSecondary.withValues(alpha: 0.5)
        ..strokeWidth = 1,
    );

    // Mass position
    final massX = cx + x;
    canvas.drawRect(
      Rect.fromCenter(center: Offset(massX, cy), width: 30, height: 30),
      Paint()..color = color,
    );

    // Displacement arrow
    if (x.abs() > 5) {
      canvas.drawLine(
        Offset(cx, cy - 35),
        Offset(massX, cy - 35),
        Paint()
          ..color = AppTheme.accentYellow
          ..strokeWidth = 2,
      );
      _drawTextAt(
        canvas,
        'x',
        Offset((cx + massX) / 2 - 5, cy - 55),
        AppTheme.accentYellow,
      );
    }
  }

  // Car - Constant acceleration
  void _paintCar(Canvas canvas, Size size) {
    final a = param1 * 10; // Acceleration
    final roadY = size.height * 0.7;

    // Road
    canvas.drawLine(
      Offset(0, roadY),
      Offset(size.width, roadY),
      Paint()
        ..color = AppTheme.textSecondary
        ..strokeWidth = 4,
    );

    // Distance markers
    for (int i = 0; i < 10; i++) {
      final mx = i * size.width / 10;
      canvas.drawLine(
        Offset(mx, roadY),
        Offset(mx, roadY + 10),
        Paint()..color = AppTheme.textSecondary,
      );
    }

    // Car position: s = ½at²
    final tMod = time % 5; // Reset every 5 seconds
    final s = 0.5 * a * tMod * tMod;
    final carX = (20 + s * 3) % (size.width + 50);

    // Car body
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(carX, roadY - 15),
          width: 50,
          height: 20,
        ),
        const Radius.circular(5),
      ),
      Paint()..color = color,
    );

    // Wheels
    canvas.drawCircle(
      Offset(carX - 15, roadY - 5),
      8,
      Paint()..color = AppTheme.cardDark,
    );
    canvas.drawCircle(
      Offset(carX + 15, roadY - 5),
      8,
      Paint()..color = AppTheme.cardDark,
    );

    // Velocity vector
    final v = a * tMod;
    if (v > 1) {
      canvas.drawLine(
        Offset(carX + 25, roadY - 15),
        Offset(carX + 25 + v * 2, roadY - 15),
        Paint()
          ..color = AppTheme.accentGreen
          ..strokeWidth = 3,
      );
    }
  }

  void _paintDefault(Canvas canvas, Size size, double cx, double cy) {
    final val = math.sin(time * param1) * math.cos(time * param2);
    final y = cy - val * size.height * 0.3;
    canvas.drawCircle(Offset(cx, y), 20, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _SimulationAnimationPainter old) => true;
}

// Graph Painter
class _GraphPainter extends CustomPainter {
  final List<Offset> points;
  final Color color;

  _GraphPainter({required this.points, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    final padding = 20.0;
    final graphW = size.width - 2 * padding;
    final graphH = size.height - 2 * padding;

    // Find bounds
    double minT = points.first.dx, maxT = points.last.dx;
    double minY = double.infinity, maxY = double.negativeInfinity;
    for (final p in points) {
      if (p.dy < minY) minY = p.dy;
      if (p.dy > maxY) maxY = p.dy;
    }
    if (minY == maxY) {
      minY -= 1;
      maxY += 1;
    }

    // Draw axes
    final axisPaint = Paint()
      ..color = AppTheme.textSecondary.withValues(alpha: 0.2)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(padding, size.height - padding),
      Offset(size.width - padding, size.height - padding),
      axisPaint,
    );
    canvas.drawLine(
      Offset(padding, padding),
      Offset(padding, size.height - padding),
      axisPaint,
    );

    // Draw curve
    final path = Path();
    bool started = false;
    for (final p in points) {
      final x = padding + (p.dx - minT) / (maxT - minT + 0.001) * graphW;
      final y =
          size.height -
          padding -
          (p.dy - minY) / (maxY - minY + 0.001) * graphH;
      if (!started) {
        path.moveTo(x, y);
        started = true;
      } else {
        path.lineTo(x, y);
      }
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Labels
    _drawText(
      canvas,
      't (time)',
      Offset(size.width - padding - 30, size.height - 12),
      10,
    );
    _drawText(canvas, 'y(t)', Offset(padding + 5, padding), 10);
  }

  void _drawText(Canvas canvas, String text, Offset pos, double size) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: AppTheme.textSecondary, fontSize: size),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, pos);
  }

  @override
  bool shouldRepaint(covariant _GraphPainter old) =>
      old.points.length != points.length;
}
