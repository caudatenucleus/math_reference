import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import '../../core/theme/app_theme.dart';
import '../../core/data/formulas_data.dart';
import '../../core/models/formula.dart';
import '../../widgets/animated_background.dart';
import '../../widgets/interactive_equation.dart';

/// Screen showing ALL formulas from the app in one scrollable list
class AllFormulasScreen extends StatefulWidget {
  const AllFormulasScreen({super.key});

  @override
  State<AllFormulasScreen> createState() => _AllFormulasScreenState();
}

class _AllFormulasScreenState extends State<AllFormulasScreen> {
  String _searchQuery = '';
  String? _selectedCategory;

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
                            '${formulas.length} formulas',
                            style: AppTheme.bodyMedium.copyWith(fontSize: 11),
                          ),
                        ],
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

              // Category filter chips
              SizedBox(
                height: 40,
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

              // Formula list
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
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: formulas.length,
                        itemBuilder: (context, index) {
                          final formula = formulas[index];
                          return _FormulaListItem(
                            formula: formula,
                            index: index,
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.accentCyan.withValues(alpha: 0.2)
              : AppTheme.cardDark.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppTheme.accentCyan
                : AppTheme.textSecondary.withValues(alpha: 0.2),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? AppTheme.accentCyan : AppTheme.textSecondary,
            fontSize: 12,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}

class _FormulaListItem extends StatefulWidget {
  final Formula formula;
  final int index;

  const _FormulaListItem({required this.formula, required this.index});

  @override
  State<_FormulaListItem> createState() => _FormulaListItemState();
}

class _FormulaListItemState extends State<_FormulaListItem> {
  bool _expanded = false;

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
    return GestureDetector(
      onTap: () => setState(() => _expanded = !_expanded),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppTheme.cardDark.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _expanded
                ? _categoryColor
                : AppTheme.textSecondary.withValues(alpha: 0.1),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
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
                Icon(
                  _expanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: AppTheme.textSecondary,
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Description
            Text(
              widget.formula.description,
              style: AppTheme.bodyMedium.copyWith(fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 8),

            // LaTeX formula
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Math.tex(
                widget.formula.latex,
                textStyle: TextStyle(
                  fontSize: _expanded ? 18 : 14,
                  color: AppTheme.textPrimary,
                ),
              ),
            ),

            // Expanded content
            if (_expanded) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: _categoryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (widget.formula.hint != null) ...[
                      Row(
                        children: [
                          Icon(
                            Icons.lightbulb,
                            color: _categoryColor,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Hint:',
                            style: TextStyle(
                              color: _categoryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.formula.hint!,
                        style: AppTheme.bodyMedium.copyWith(fontSize: 12),
                      ),
                      const SizedBox(height: 12),
                    ],
                    Text(
                      'Tap highlighted symbols below to learn more:',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildInteractiveSymbols(),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInteractiveSymbols() {
    // Extract symbols from the formula
    final symbolsFound = <String>[];
    final latex = widget.formula.latex;

    if (latex.contains('sin')) symbolsFound.add('sin');
    if (latex.contains('cos')) symbolsFound.add('cos');
    if (latex.contains('tan')) symbolsFound.add('tan');
    if (latex.contains('ln')) symbolsFound.add('ln');
    if (latex.contains('\\int')) symbolsFound.add('∫');
    if (latex.contains('sqrt')) symbolsFound.add('√');
    if (latex.contains('^')) symbolsFound.add('e');
    if (latex.contains('sinh')) symbolsFound.add('sinh');
    if (latex.contains('cosh')) symbolsFound.add('cosh');

    if (symbolsFound.isEmpty) {
      return Text(
        'No interactive symbols',
        style: TextStyle(color: AppTheme.textSecondary, fontSize: 11),
      );
    }

    return Wrap(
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
            builder: (context) =>
                SymbolExplanationSheet(symbol: symbol, color: _categoryColor),
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: _categoryColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: _categoryColor.withValues(alpha: 0.5)),
            ),
            child: Text(
              sym,
              style: TextStyle(
                color: _categoryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
