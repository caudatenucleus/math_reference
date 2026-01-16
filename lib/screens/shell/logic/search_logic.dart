import 'package:flutter/material.dart';
import 'package:math_reference/core/content/content_models.dart';
import 'package:math_reference/core/content/content_registry.dart';
import 'package:math_reference/core/labels/label.dart';

class FilterState {
  final Set<BlockType> selectedTypes;
  final Set<String> selectedCategories; // "Researchers", "Time Periods", etc.
  final Set<Label> activeLabels;

  const FilterState({
    this.selectedTypes = const {},
    this.selectedCategories = const {},
    this.activeLabels = const {},
  });

  bool get isEmpty =>
      selectedTypes.isEmpty &&
      selectedCategories.isEmpty &&
      activeLabels.isEmpty;

  bool get isNotEmpty => !isEmpty;

  FilterState copyWith({
    Set<BlockType>? selectedTypes,
    Set<String>? selectedCategories,
    Set<Label>? activeLabels,
  }) {
    return FilterState(
      selectedTypes: selectedTypes ?? this.selectedTypes,
      selectedCategories: selectedCategories ?? this.selectedCategories,
      activeLabels: activeLabels ?? this.activeLabels,
    );
  }
}

class SearchLogic extends ChangeNotifier {
  final _contentRegistry = ContentRegistry();

  String _query = '';
  FilterState _filterState = const FilterState();

  String get query => _query;
  FilterState get filterState => _filterState;

  void setQuery(String q) {
    _query = q;
    notifyListeners();
  }

  void setFilterState(FilterState state) {
    _filterState = state;
    notifyListeners();
  }

  void clearFilters() {
    _filterState = const FilterState();
    notifyListeners();
  }

  /// Get subjects filtered by search query
  List<Subject> get filteredSubjects {
    if (_query.isEmpty) {
      if (_filterState.isEmpty) return _contentRegistry.subjects;
      return []; // Don't show specific list if filtering by specific attributes
    }
    return _contentRegistry.search(_query).subjects;
  }

  /// Get sections matching search query
  List<Section> get filteredSections {
    if (_query.isEmpty) return [];
    if (_filterState.isNotEmpty) return [];

    return _contentRegistry.search(_query).sections;
  }

  /// Get blocks matching search query and filter
  List<ContentBlock> get filteredBlocks {
    List<ContentBlock> candidates;

    // 1. Get initial candidates
    if (_query.isEmpty) {
      if (_filterState.isEmpty) return [];

      candidates = [];
      for (final s in _contentRegistry.subjects) {
        for (final sec in s.sections) {
          candidates.addAll(sec.blocks);
          candidates.addAll(sec.definitions);
          candidates.addAll(sec.theorems);
        }
      }
    } else {
      candidates = _contentRegistry.search(_query).blocks;
    }

    // 2. Apply Filters
    return candidates.where((block) {
      // Type Filter
      if (_filterState.selectedTypes.isNotEmpty) {
        if (!_filterState.selectedTypes.contains(block.type)) return false;
      }

      // Label Filters
      if (_filterState.activeLabels.isNotEmpty) {
        final blockLabelIds = block.labels.map((l) => l.id).toSet();
        final activeIds = _filterState.activeLabels.map((l) => l.id).toSet();
        if (blockLabelIds.intersection(activeIds).isEmpty) return false;
      }

      return true;
    }).toList();
  }
}
