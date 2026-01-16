import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import '../../core/theme/app_theme.dart';
import '../../core/data/formulas_data.dart';
import '../../core/models/formula.dart';
import '../../widgets/animated_background.dart';
import '../../widgets/interactive_equation.dart';
import '../../widgets/interactive_graph.dart';
import '../node_editor/node_editor_screen.dart';

/// Comprehensive Formula Explorer with interactive visualizations
class FormulaExplorerScreen extends StatefulWidget {
  const FormulaExplorerScreen({super.key});

  @override
  State<FormulaExplorerScreen> createState() => _FormulaExplorerScreenState();
}

class _FormulaExplorerScreenState extends State<FormulaExplorerScreen> {
  String _searchQuery = '';
  String? _selectedCategory;
  final ScrollController _scrollController = ScrollController();

  List<Formula> get _filteredFormulas {
    List<Formula> all = [];
    for (final category in FormulasData.categories) {
      for (final formula in category.formulas) {
        all.add(formula);
      }
    }

    if (_selectedCategory != null) {
      all = all.where((f) => f.category == _selectedCategory).toList();
    }

    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      all = all
          .where(
            (f) =>
                f.description.toLowerCase().contains(query) ||
                f.latex.toLowerCase().contains(query) ||
                f.category.toLowerCase().contains(query),
          )
          .toList();
    }

    return all;
  }

  @override
  Widget build(BuildContext context) {
    final formulas = _filteredFormulas;
    final screenWidth = MediaQuery.of(context).size.width;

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
                          Text('All Formulas', style: AppTheme.headingSmall),
                          Text(
                            '${formulas.length} interactive formulas',
                            style: AppTheme.bodyMedium.copyWith(fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    // Symbol Explorer button
                    GestureDetector(
                      onTap: () => _showSymbolExplorer(context),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.accentCyan.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppTheme.accentCyan),
                        ),
                        child: const Icon(
                          Icons.help_outline,
                          color: AppTheme.accentCyan,
                          size: 20,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Search bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: AppTheme.cardDark.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.textSecondary.withValues(alpha: 0.2),
                    ),
                  ),
                  child: TextField(
                    onChanged: (v) => setState(() => _searchQuery = v),
                    style: const TextStyle(color: AppTheme.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Search formulas...',
                      hintStyle: TextStyle(
                        color: AppTheme.textSecondary.withValues(alpha: 0.5),
                      ),
                      border: InputBorder.none,
                      icon: const Icon(
                        Icons.search,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // Category filter chips - scrollable
              SizedBox(
                height: 36,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: [
                    _FilterChip(
                      label: 'All',
                      isSelected: _selectedCategory == null,
                      onTap: () => setState(() => _selectedCategory = null),
                    ),
                    ...FormulasData.categories.map(
                      (cat) => _FilterChip(
                        label: cat.name,
                        isSelected: _selectedCategory == cat.id,
                        onTap: () => setState(() => _selectedCategory = cat.id),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Formula list with visualizations
              Expanded(
                child: formulas.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.search_off,
                              color: AppTheme.textSecondary,
                              size: 48,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No formulas found',
                              style: AppTheme.bodyMedium,
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: formulas.length,
                        itemBuilder: (context, index) {
                          return _InteractiveFormulaCard(
                            formula: formulas[index],
                            screenWidth: screenWidth,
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

  void _showSymbolExplorer(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardDark,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          children: [
            // Handle
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.textSecondary.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Symbol Explorer',
                style: AppTheme.headingSmall.copyWith(
                  color: AppTheme.accentCyan,
                ),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: MathSymbolsData.symbols.entries.map((entry) {
                    return GestureDetector(
                      onTap: () {
                        HapticFeedback.lightImpact();
                        SystemSound.play(SystemSoundType.click);
                        Navigator.pop(context);
                        showModalBottomSheet(
                          context: context,
                          backgroundColor: Colors.transparent,
                          isScrollControlled: true,
                          builder: (ctx) => SymbolExplanationSheet(
                            symbol: entry.value,
                            color: AppTheme.accentCyan,
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.accentCyan.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppTheme.accentCyan.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              entry.key,
                              style: AppTheme.mathFont.copyWith(
                                fontSize: 24,
                                color: AppTheme.accentCyan,
                              ),
                            ),
                            Text(
                              entry.value.name,
                              style: TextStyle(
                                fontSize: 10,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.accentPink.withValues(alpha: 0.2)
              : AppTheme.cardDark.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected
                ? AppTheme.accentPink
                : AppTheme.textSecondary.withValues(alpha: 0.2),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppTheme.accentPink : AppTheme.textSecondary,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

/// Interactive formula card with embedded visualization
class _InteractiveFormulaCard extends StatefulWidget {
  final Formula formula;
  final double screenWidth;

  const _InteractiveFormulaCard({
    required this.formula,
    required this.screenWidth,
  });

  @override
  State<_InteractiveFormulaCard> createState() =>
      _InteractiveFormulaCardState();
}

class _InteractiveFormulaCardState extends State<_InteractiveFormulaCard> {
  bool _showVisualization = false; // Collapsed/Expanded card state
  bool _showLogicMap = false; // Toggle for "Relationship Graph"
  int _resetCounter = 0;
  int _currentStepIndex = 3; // Default to final result

  Color get _categoryColor {
    switch (widget.formula.category) {
      case 'trigonometry':
        return AppTheme.accentCyan;
      case 'radicals':
        return AppTheme.accentPurple;
      case 'exponential':
        return AppTheme.accentGreen;
      case 'hyperbolic':
        return AppTheme.accentOrange;
      case 'integration':
        return AppTheme.accentPink;
      default:
        return AppTheme.accentYellow;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppTheme.cardDark.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: _showVisualization
              ? _categoryColor
              : AppTheme.textSecondary.withValues(alpha: 0.1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              SystemSound.play(SystemSoundType.click);
              setState(() => _showVisualization = !_showVisualization);
            },
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category badge
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _categoryColor.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          widget.formula.category.toUpperCase(),
                          style: TextStyle(
                            color: _categoryColor,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _showVisualization
                              ? _categoryColor
                              : AppTheme.textSecondary.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _showVisualization
                                  ? Icons.visibility
                                  : Icons.play_arrow,
                              color: _showVisualization
                                  ? Colors.white
                                  : AppTheme.textSecondary,
                              size: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _showVisualization ? 'Hide' : 'Visualize',
                              style: TextStyle(
                                color: _showVisualization
                                    ? Colors.white
                                    : AppTheme.textSecondary,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Description
                  Text(
                    widget.formula.description,
                    style: AppTheme.bodyMedium.copyWith(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // LaTeX formula - scrollable
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Math.tex(
                      widget.formula.latex,
                      textStyle: const TextStyle(
                        fontSize: 16,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),

                  // Hint
                  if (widget.formula.hint != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(
                          Icons.lightbulb_outline,
                          color: _categoryColor,
                          size: 14,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            widget.formula.hint!,
                            style: TextStyle(
                              color: _categoryColor,
                              fontSize: 11,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Interactive visualization
          if (_showVisualization) ...[
            Container(
              decoration: BoxDecoration(
                color: _categoryColor.withValues(alpha: 0.05),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Column(
                children: [
                  // Pinchable/Pannable visualization
                  _buildVisualization(),

                  // Sliders
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: _params.entries.map((entry) {
                        final key = entry.key;
                        final val = entry.value;
                        final range = _ranges[key] ?? [0.0, 1.0];
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: _buildSlider(
                            key,
                            val,
                            range[0],
                            range[1],
                            (v) => setState(() => _params[key] = v),
                          ),
                        );
                      }).toList(),
                    ),
                  ),

                  // Clickable symbols
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    child: _buildClickableSymbols(),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Map<String, double> _params = {};
  Map<String, List<double>> _ranges = {};

  @override
  void initState() {
    super.initState();
    _initParams();
  }

  void _initParams() {
    _params = FormulaLogic.getInitParams(widget.formula.id);
    _ranges = FormulaLogic.getRanges(widget.formula.id);
  }

  Widget _buildSlider(
    String label,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged,
  ) {
    return Row(
      children: [
        SizedBox(
          width: 80,
          child: Text(
            label,
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 11),
          ),
        ),
        Expanded(
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 8),
            ),
            child: Slider(
              value: value.clamp(min, max),
              min: min,
              max: max,
              activeColor: _categoryColor,
              inactiveColor: _categoryColor.withValues(alpha: 0.2),
              onChanged: onChanged,
            ),
          ),
        ),
        Text(
          value.toStringAsFixed(2),
          style: AppTheme.mathFont.copyWith(fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildVisualization() {
    final steps = FormulaLogic.getBreakdown(widget.formula.id, _params);
    if (_currentStepIndex >= steps.length) {
      _currentStepIndex = steps.length - 1;
    }
    final currentStep = steps[_currentStepIndex];
    final explanations = FormulaLogic.getVariableExplanations(
      widget.formula.id,
    );

    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _categoryColor.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Navigation Tabs (Graph Steps)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.all(8),
            child: Row(
              children: steps.asMap().entries.map((entry) {
                final idx = entry.key;
                final step = entry.value;
                final isSelected = idx == _currentStepIndex && !_showLogicMap;
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(step.label),
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.black : Colors.white,
                      fontSize: 11,
                    ),
                    selected: isSelected,
                    onSelected: (v) => setState(() {
                      _showLogicMap = false;
                      _currentStepIndex = idx;
                    }),
                    selectedColor: _categoryColor,
                    backgroundColor: Colors.black26,
                    checkmarkColor: Colors.black,
                  ),
                );
              }).toList(),
            ),
          ),

          Divider(height: 1, color: Colors.white10),

          // 2. Toolbar (Logic Toggle + Tools)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                // Logic Flow Toggle
                TextButton.icon(
                  icon: Icon(
                    _showLogicMap ? Icons.hub : Icons.show_chart,
                    size: 16,
                    color: _categoryColor,
                  ),
                  label: Text(
                    _showLogicMap ? "Show Graph" : "Show Logic Flow",
                    style: TextStyle(color: _categoryColor, fontSize: 12),
                  ),
                  onPressed: () =>
                      setState(() => _showLogicMap = !_showLogicMap),
                ),
                if (_showLogicMap)
                  Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: OutlinedButton.icon(
                      icon: const Icon(Icons.edit_road, size: 14),
                      label: const Text(
                        "Node Editor",
                        style: TextStyle(fontSize: 11),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.accentCyan,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const NodeEditorScreen(),
                        ),
                      ),
                    ),
                  ),
                const Spacer(),
                IconButton(
                  icon: const Icon(
                    Icons.refresh,
                    size: 18,
                    color: Colors.white54,
                  ),
                  onPressed: () => setState(() => _resetCounter++),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.fullscreen,
                    size: 18,
                    color: Colors.white54,
                  ),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (ctx) => FullScreenFormulaScreen(
                          formula: widget.formula,
                          initialParams: _params,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          // 3. Main Visualization Area
          SizedBox(
            height: 250,
            child: _showLogicMap
                ? _buildLogicFlow(steps)
                : ClipRRect(
                    borderRadius: BorderRadius.circular(0),
                    child: InteractiveGraph(
                      key: ValueKey('$_resetCounter-$_currentStepIndex'),
                      objects: [
                        GraphFunction(
                          function: currentStep.function,
                          color: _categoryColor,
                          strokeWidth: 3,
                        ),
                        GraphLine(
                          start: const Offset(-100, 0),
                          end: const Offset(100, 0),
                          color: Colors.white10,
                        ),
                        GraphLine(
                          start: const Offset(0, -100),
                          end: const Offset(0, 100),
                          color: Colors.white10,
                        ),
                      ],
                      settings: GraphSettings(
                        gridColor: _categoryColor,
                        axisColor: Colors.white30,
                      ),
                    ),
                  ),
          ),

          // 4. Context Info & Variables
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.black12,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Current Step Description
                if (!_showLogicMap) ...[
                  Text(
                    "Visualizing: ${currentStep.description}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontFamily: 'monospace',
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                ],

                const Text(
                  "Variables:",
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                ...explanations.entries.map(
                  (e) => Padding(
                    padding: const EdgeInsets.only(bottom: 2),
                    child: Text(
                      "${e.key}: ${e.value}",
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogicFlow(List<FormulaStep> steps) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: steps.asMap().entries.map((e) {
          final isLast = e.key == steps.length - 1;
          return Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.black26,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: e.key == _currentStepIndex
                        ? _categoryColor
                        : Colors.white12,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      e.value.label,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      e.value.description,
                      style: TextStyle(
                        color: _categoryColor,
                        fontSize: 11,
                        fontFamily: 'monospace',
                      ),
                    ),
                  ],
                ),
              ),
              if (!isLast)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Icon(Icons.arrow_right_alt, color: Colors.white24),
                ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildClickableSymbols() {
    final symbolsFound = <String>[];
    final latex = widget.formula.latex;

    if (latex.contains('sin')) symbolsFound.add('sin');
    if (latex.contains('cos')) symbolsFound.add('cos');
    if (latex.contains('tan')) symbolsFound.add('tan');
    if (latex.contains('ln')) symbolsFound.add('ln');
    if (latex.contains('\\int')) symbolsFound.add('∫');
    if (latex.contains('sqrt')) symbolsFound.add('√');
    if (latex.contains('sinh')) symbolsFound.add('sinh');
    if (latex.contains('cosh')) symbolsFound.add('cosh');
    if (latex.contains('e^')) symbolsFound.add('e');
    if (symbolsFound.isEmpty) symbolsFound.add('∫'); // Default

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Tap symbols to learn:',
          style: TextStyle(color: AppTheme.textSecondary, fontSize: 11),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: symbolsFound.map((sym) {
            final symbol = MathSymbolsData.getSymbol(sym);
            if (symbol == null) return const SizedBox.shrink();

            return GestureDetector(
              onTap: () => showModalBottomSheet(
                context: context,
                backgroundColor: Colors.transparent,
                isScrollControlled: true,
                builder: (ctx) => SymbolExplanationSheet(
                  symbol: symbol,
                  color: _categoryColor,
                ),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: _categoryColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _categoryColor.withValues(alpha: 0.5),
                  ),
                ),
                child: Text(
                  sym,
                  style: TextStyle(
                    color: _categoryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class FormulaLogic {
  static double getParam(
    Map<String, double> params,
    String partialKey, [
    double def = 0.0,
  ]) {
    for (final k in params.keys) {
      if (k.contains(partialKey)) return params[k]!;
    }
    return def;
  }

  static Map<String, double> getInitParams(String id) {
    if (id.contains('sin_sq') || id.contains('int_sin')) {
      return {'Frequency (a)': 1.0, 'Constant (C)': 0.0};
    } else if (id.contains('cos_sq') || id.contains('int_cos')) {
      return {'Frequency (a)': 1.0, 'Constant (C)': 0.0};
    } else if (id.contains('sin') || id.contains('cos')) {
      return {'Frequency (a)': 1.0, 'Phase (u)': 0.0, 'Constant (C)': 0.0};
    }
    return {'a': 1.0, 'b': 0.0};
  }

  static Map<String, List<double>> getRanges(String id) {
    if (id.contains('sin_sq') || id.contains('int_sin')) {
      return {
        'Frequency (a)': [0.5, 3.0],
        'Constant (C)': [-2.0, 2.0],
      };
    } else if (id.contains('cos_sq') || id.contains('int_cos')) {
      return {
        'Frequency (a)': [0.5, 3.0],
        'Constant (C)': [-2.0, 2.0],
      };
    } else if (id.contains('sin') || id.contains('cos')) {
      return {
        'Frequency (a)': [0.5, 5.0],
        'Phase (u)': [0.0, 6.28],
        'Constant (C)': [-2.0, 2.0],
      };
    }
    return {
      'a': [0.1, 5.0],
      'b': [-3.14, 3.14],
    };
  }

  static double evaluate(String id, double x, Map<String, double> params) {
    final a = getParam(params, '(a)', 1.0);
    final u = getParam(params, '(u)', 0.0);
    final c = getParam(params, '(C)', 0.0);

    if (id.contains('sin_sq')) {
      return (x / 2) - (math.sin(2 * a * x) / (4 * a)) + c;
    }
    if (id.contains('cos_sq')) {
      return (x / 2) + (math.sin(2 * a * x) / (4 * a)) + c;
    }

    if (id.contains('sin')) {
      return a * math.sin(x + u) + c;
    }
    if (id.contains('cos')) {
      return a * math.cos(x + u) + c;
    }
    if (id.contains('exp')) {
      return math.exp(a * x) * 0.5 + c;
    }
    if (id.contains('ln')) {
      return (a * x + 1 > 0) ? math.log(a * x + 1) + c : 0;
    }

    return a * math.sin(x + u);
  }

  static double evaluateIntegrand(
    String id,
    double x,
    Map<String, double> params,
  ) {
    final a = getParam(params, '(a)', 1.0);

    if (id.contains('sin_sq')) {
      return math.pow(math.sin(a * x), 2).toDouble();
    }
    if (id.contains('cos_sq')) {
      return math.pow(math.cos(a * x), 2).toDouble();
    }
    if (id.contains('exp')) {
      return math.exp(a * x);
    }

    return double.nan;
  }

  static String getDynamicLabel(String id, Map<String, double> params) {
    final a = getParam(params, '(a)', 1.0);
    final c = getParam(params, '(C)', 0.0);

    if (id.contains('sin_sq')) {
      return '∫ sin²(${a.toStringAsFixed(1)}x) dx';
    }
    if (id.contains('cos_sq')) {
      return '∫ cos²(${a.toStringAsFixed(1)}x) dx';
    }
    if (id.contains('sin')) {
      return '${a.toStringAsFixed(1)} sin(x) + $c';
    }

    return 'f(x)';
  }

  static Map<String, String> getVariableExplanations(String id) {
    if (id.contains('sin_sq') || id.contains('int_sin')) {
      return {
        'x': 'The input variable (e.g. time or angle).',
        'Frequency (a)':
            'Controls how many waves fit in a unit distance. Higher value = faster oscillation.',
        'Constant (C)':
            'The specific vertical shift of the integral result. Defaults to 0.',
        'u': 'The scaled input (u = ax).',
        'y': 'The squared sine value (always positive).',
      };
    }
    // Default generic
    return {
      'x': 'The generic input variable.',
      'a': 'A scaling factor.',
      'u': 'A phase shift or inner linear term.',
      'C': 'Constant of integration.',
    };
  }

  static List<FormulaStep> getBreakdown(String id, Map<String, double> params) {
    final a = getParam(params, '(a)', 1.0);
    final u = getParam(params, '(u)', 0.0);
    final c = getParam(params, '(C)', 0.0);

    // Helper to format
    String fmt(double v) => v.toStringAsFixed(1);

    if (id.contains('sin_sq')) {
      return [
        FormulaStep('1. Inner Input', 'u = ${fmt(a)}x', (x) => a * x),
        FormulaStep('2. Trigonometry', 'v = sin(u)', (x) => math.sin(a * x)),
        FormulaStep(
          '3. Square (Integrand)',
          'y = sin²(u)',
          (x) => math.pow(math.sin(a * x), 2).toDouble(),
        ),
        FormulaStep(
          '4. Result (Integral)',
          '∫ sin²(u) du',
          (x) => evaluate(id, x, params),
        ),
      ];
    }
    if (id.contains('cos_sq')) {
      return [
        FormulaStep('1. Inner Input', 'u = ${fmt(a)}x', (x) => a * x),
        FormulaStep('2. Trigonometry', 'v = cos(u)', (x) => math.cos(a * x)),
        FormulaStep(
          '3. Square (Integrand)',
          'y = cos²(u)',
          (x) => math.pow(math.cos(a * x), 2).toDouble(),
        ),
        FormulaStep(
          '4. Result (Integral)',
          '∫ cos²(u) du',
          (x) => evaluate(id, x, params),
        ),
      ];
    }
    if (id.contains('sin')) {
      return [
        FormulaStep('1. Input w/ Phase', 'u = x + ${fmt(u)}', (x) => x + u),
        FormulaStep('2. Sine Function', 'y = sin(u)', (x) => math.sin(x + u)),
        FormulaStep(
          '3. Scaled & Shifted',
          'y = ${fmt(a)}sin(u) + $c',
          (x) => a * math.sin(x + u) + c,
        ),
      ];
    }
    // Default fallback
    return [
      FormulaStep(
        'Formula Visualization',
        'f(x)',
        (x) => evaluate(id, x, params),
      ),
    ];
  }
}

class FormulaStep {
  final String label;
  final String description;
  final double Function(double) function;

  FormulaStep(this.label, this.description, this.function);
}

class FullScreenFormulaScreen extends StatefulWidget {
  final Formula formula;
  final Map<String, double> initialParams;

  const FullScreenFormulaScreen({
    super.key,
    required this.formula,
    required this.initialParams,
  });

  @override
  State<FullScreenFormulaScreen> createState() =>
      _FullScreenFormulaScreenState();
}

class _FullScreenFormulaScreenState extends State<FullScreenFormulaScreen> {
  late Map<String, double> _params;
  late Map<String, List<double>> _ranges;
  int _resetCounter = 0;
  bool _showControls = true;

  @override
  void initState() {
    super.initState();
    _params = Map.from(widget.initialParams);
    _ranges = FormulaLogic.getRanges(widget.formula.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Immersive
      body: Stack(
        children: [
          InteractiveGraph(
            key: ValueKey(_resetCounter),
            objects: [
              GraphFunction(
                function: (x) =>
                    FormulaLogic.evaluate(widget.formula.id, x, _params),
                color: AppTheme.accentCyan,
                strokeWidth: 3,
              ),
              GraphFunction(
                function: (x) => FormulaLogic.evaluateIntegrand(
                  widget.formula.id,
                  x,
                  _params,
                ),
                color: AppTheme.accentCyan.withValues(alpha: 0.4),
                strokeWidth: 2,
                isDashed: true,
              ),
            ],
            settings: const GraphSettings(
              gridColor: Colors.white24,
              axisColor: Colors.white,
            ),
          ),

          // Controls Overlay
          if (_showControls)
            Positioned(
              left: 16,
              right: 16,
              bottom: 32,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.cardDark.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      FormulaLogic.getDynamicLabel(widget.formula.id, _params),
                      style: const TextStyle(
                        color: Colors.white,
                        fontFamily: 'monospace',
                      ),
                    ),
                    const SizedBox(height: 12),
                    ..._params.entries.map((e) {
                      final range = _ranges[e.key] ?? [0.0, 1.0];
                      return Row(
                        children: [
                          Text(
                            e.key,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 10,
                            ),
                          ),
                          Expanded(
                            child: Slider(
                              value: e.value,
                              min: range[0],
                              max: range[1],
                              onChanged: (v) =>
                                  setState(() => _params[e.key] = v),
                            ),
                          ),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ),

          // Top Toolbar
          Positioned(
            top: 40,
            right: 16,
            child: Row(
              children: [
                _iconBtn(Icons.refresh, () => setState(() => _resetCounter++)),
                const SizedBox(width: 8),
                _iconBtn(
                  _showControls ? Icons.visibility_off : Icons.visibility,
                  () => setState(() => _showControls = !_showControls),
                ),
                const SizedBox(width: 8),
                _iconBtn(Icons.fullscreen_exit, () => Navigator.pop(context)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconBtn(IconData icon, VoidCallback onTap) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(8),
      ),
      child: IconButton(
        icon: Icon(icon, color: Colors.white),
        onPressed: onTap,
      ),
    );
  }
}
