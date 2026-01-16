import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/animated_background.dart';
import '../../widgets/interactive_graph.dart';
import '../../widgets/parameter_slider.dart';

/// Advanced graphing calculator supporting multiple manipulatable objects
class FunctionGrapherScreen extends StatefulWidget {
  const FunctionGrapherScreen({super.key});

  @override
  State<FunctionGrapherScreen> createState() => _FunctionGrapherScreenState();
}

class _FunctionGrapherScreenState extends State<FunctionGrapherScreen> {
  // State for multiple objects
  final List<_GraphLayer> _layers = [];
  String? _selectedLayerId;

  // Available function types
  final Map<String, _FunctionType> _functionTypes = {
    'x²': _FunctionType('Quadratic', 'ax² + b', (x, a, b) => a * x * x + b),
    'x³': _FunctionType('Cubic', 'ax³ + b', (x, a, b) => a * x * x * x + b),
    'sin': _FunctionType(
      'Sine',
      'a·sin(x) + b',
      (x, a, b) => a * math.sin(x) + b,
    ),
    'cos': _FunctionType(
      'Cosine',
      'a·cos(x) + b',
      (x, a, b) => a * math.cos(x) + b,
    ),
    'eˣ': _FunctionType(
      'Exponential',
      'a·eˣ + b',
      (x, a, b) => a * math.exp(x) + b,
    ),
    'ln': _FunctionType(
      'Logarithm',
      'a·ln(x) + b',
      (x, a, b) => x > 0 ? a * math.log(x) + b : double.nan,
    ),
    'line': _FunctionType('Line', 'ax + b', (x, a, b) => a * x + b),
  };

  @override
  void initState() {
    super.initState();
    // specific initial state
    _addLayer('x²', color: AppTheme.accentPink);
    _addLayer('line', color: AppTheme.accentCyan, a: 1, b: 0);
  }

  void _addLayer(String type, {Color? color, double a = 1.0, double b = 0.0}) {
    final id =
        DateTime.now().millisecondsSinceEpoch.toString() +
        math.Random().nextInt(100).toString();
    setState(() {
      _layers.add(
        _GraphLayer(
          id: id,
          type: type,
          color: color ?? AppTheme.accentPurple,
          paramA: a,
          paramB: b,
        ),
      );
      _selectedLayerId = id;
    });
  }

  void _removeLayer(String id) {
    setState(() {
      _layers.removeWhere((l) => l.id == id);
      if (_selectedLayerId == id) {
        _selectedLayerId = _layers.isNotEmpty ? _layers.last.id : null;
      }
    });
  }

  String _buildEquationString(_GraphLayer layer) {
    final a = layer.paramA.toStringAsFixed(2);
    final b = layer.paramB;
    final bStr = b >= 0
        ? ' + ${b.toStringAsFixed(2)}'
        : ' - ${b.abs().toStringAsFixed(2)}';

    switch (layer.type) {
      case 'x²':
        return 'y = ${a}x²$bStr';
      case 'x³':
        return 'y = ${a}x³$bStr';
      case 'sin':
        return 'y = $a·sin(x)$bStr';
      case 'cos':
        return 'y = $a·cos(x)$bStr';
      case 'eˣ':
        return 'y = $a·eˣ$bStr';
      case 'ln':
        return 'y = $a·ln(x)$bStr';
      case 'line':
        return 'y = ${a}x$bStr';
      case '√x':
        return 'y = $a·√x$bStr';
      case '1/x':
        return 'y = $a/x$bStr';
      case 'tan':
        return 'y = $a·tan(x)$bStr';
      default:
        final typeDef = _functionTypes[layer.type];
        if (typeDef == null) return 'y = f(x)';
        return 'y = ${typeDef.latex.replaceAll('a', a).replaceAll('b', b.toStringAsFixed(2))}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final selectedLayer = _layers
        .where((l) => l.id == _selectedLayerId)
        .firstOrNull;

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
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Graph Editor', style: AppTheme.headingMedium),
                        Text(
                          '${_layers.length} Active Objects',
                          style: TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(
                        Icons.add_circle,
                        color: AppTheme.accentGreen,
                      ),
                      onPressed: _showAddMenu,
                    ),
                  ],
                ),
              ),

              // LIVE EQUATION DISPLAY PANEL
              if (_layers.isNotEmpty)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppTheme.cardDark.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.accentYellow.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.functions,
                            size: 14,
                            color: AppTheme.accentYellow,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Live Equations',
                            style: TextStyle(
                              fontSize: 10,
                              color: AppTheme.accentYellow,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ..._layers.where((l) => l.visible).map((layer) {
                        final equation = _buildEquationString(layer);
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  color: layer.color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  equation,
                                  style: AppTheme.mathFont.copyWith(
                                    fontSize: 11,
                                    color: layer.color,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),

              const SizedBox(height: 8),

              // The Graph
              Expanded(
                flex: 3,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppTheme.cardDark,
                    border: Border.all(
                      color: AppTheme.textSecondary.withValues(alpha: 0.2),
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: InteractiveGraph(
                      objects: _layers.map((layer) {
                        final type = _functionTypes[layer.type]!;
                        // Highlight selected
                        final isSelected = layer.id == _selectedLayerId;
                        return GraphFunction(
                          function: (x) =>
                              type.eval(x, layer.paramA, layer.paramB),
                          color: layer.color.withValues(
                            alpha: layer.visible ? 1.0 : 0.0,
                          ),
                          strokeWidth: isSelected ? 4.0 : 2.0,
                          visible: layer.visible,
                        );
                      }).toList(),
                      settings: const GraphSettings(
                        backgroundColor: Colors.transparent,
                        gridColor: Colors.grey,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Editor Panel
              Expanded(
                flex: 2,
                child: Container(
                  decoration: BoxDecoration(
                    color: AppTheme.cardDark,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                    boxShadow: [
                      BoxShadow(blurRadius: 10, color: Colors.black12),
                    ],
                  ),
                  child: Column(
                    children: [
                      // Layer List (Horizontal)
                      SizedBox(
                        height: 70,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          itemCount: _layers.length,
                          itemBuilder: (context, index) {
                            final layer = _layers[index];
                            final isSelected = layer.id == _selectedLayerId;
                            return GestureDetector(
                              onTap: () =>
                                  setState(() => _selectedLayerId = layer.id),
                              child: Container(
                                width: 140,
                                margin: const EdgeInsets.only(right: 8),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? layer.color.withValues(alpha: 0.2)
                                      : Colors.black12,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected
                                        ? layer.color
                                        : Colors.transparent,
                                    width: 2,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 12,
                                      height: 12,
                                      decoration: BoxDecoration(
                                        color: layer.color,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        layer.type,
                                        style: TextStyle(
                                          color: isSelected
                                              ? Colors.white
                                              : AppTheme.textSecondary,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    if (isSelected)
                                      GestureDetector(
                                        onTap: () => _removeLayer(layer.id),
                                        child: const Icon(
                                          Icons.close,
                                          size: 16,
                                          color: Colors.white70,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                      const Divider(height: 1, color: Colors.white10),

                      // Controls for selected
                      Expanded(
                        child: selectedLayer == null
                            ? const Center(
                                child: Text(
                                  'Select or add a function',
                                  style: TextStyle(color: Colors.grey),
                                ),
                              )
                            : SingleChildScrollView(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text(
                                          _functionTypes[selectedLayer.type]!
                                              .latex,
                                          style: AppTheme.mathFont.copyWith(
                                            fontSize: 18,
                                            color: selectedLayer.color,
                                          ),
                                        ),
                                        const Spacer(),
                                        // Toggle Visibility
                                        IconButton(
                                          icon: Icon(
                                            selectedLayer.visible
                                                ? Icons.visibility
                                                : Icons.visibility_off,
                                            color: AppTheme.textSecondary,
                                          ),
                                          onPressed: () => setState(
                                            () => selectedLayer.visible =
                                                !selectedLayer.visible,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    ParameterSlider(
                                      label: 'Parameter a',
                                      value: selectedLayer.paramA,
                                      min: -5,
                                      max: 5,
                                      accentColor: selectedLayer.color,
                                      onChanged: (v) => setState(
                                        () => selectedLayer.paramA = v,
                                      ),
                                    ),
                                    ParameterSlider(
                                      label: 'Parameter b',
                                      value: selectedLayer.paramB,
                                      min: -5,
                                      max: 5,
                                      accentColor: selectedLayer.color,
                                      onChanged: (v) => setState(
                                        () => selectedLayer.paramB = v,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    // Color Picker (Simple)
                                    SingleChildScrollView(
                                      scrollDirection: Axis.horizontal,
                                      child: Row(
                                        children: [
                                          for (final c in [
                                            AppTheme.accentPink,
                                            AppTheme.accentCyan,
                                            AppTheme.accentGreen,
                                            AppTheme.accentOrange,
                                            AppTheme.accentPurple,
                                            AppTheme.accentYellow,
                                          ])
                                            GestureDetector(
                                              onTap: () => setState(
                                                () => selectedLayer.color = c,
                                              ),
                                              child: Container(
                                                margin: const EdgeInsets.only(
                                                  right: 8,
                                                ),
                                                width: 24,
                                                height: 24,
                                                decoration: BoxDecoration(
                                                  color: c,
                                                  shape: BoxShape.circle,
                                                  border:
                                                      selectedLayer.color == c
                                                      ? Border.all(
                                                          color: Colors.white,
                                                          width: 2,
                                                        )
                                                      : null,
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

  void _showAddMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.cardDark,
      builder: (context) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Add Function', style: AppTheme.headingSmall),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _functionTypes.keys.map((key) {
                return GestureDetector(
                  onTap: () {
                    _addLayer(
                      key,
                      color: AppTheme.accentCyan,
                    ); // Randomize color later?
                    Navigator.pop(context);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: Text(key, style: AppTheme.mathFont),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}

class _GraphLayer {
  final String id;
  final String type;
  Color color;
  double paramA;
  double paramB;
  bool visible = true;

  _GraphLayer({
    required this.id,
    required this.type,
    required this.color,
    this.paramA = 1.0,
    this.paramB = 0.0,
  });
}

class _FunctionType {
  final String name;
  final String latex;
  final double Function(double x, double a, double b) eval;

  const _FunctionType(this.name, this.latex, this.eval);
}
