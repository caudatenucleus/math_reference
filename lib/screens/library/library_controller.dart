import 'package:flutter/material.dart';
import 'package:math_reference/screens/napkin/data/napkin_data.dart';

enum LibraryViewMode { tree, labels }

class LibraryItem {
  final NapkinChapter chapter;
  final NapkinSection section;
  final ContentBlock? block;

  LibraryItem({required this.chapter, required this.section, this.block});

  String get subject => chapter.title;
  String get sectionTitle => section.title;
  String get type => block?.type.name.capitalize() ?? "Section";

  bool matches(String query) {
    if (query.isEmpty) return true;
    final q = query.toLowerCase();
    if (chapter.title.toLowerCase().contains(q)) return true;
    if (section.title.toLowerCase().contains(q)) return true;
    if (block?.title?.toLowerCase().contains(q) ?? false) return true;
    if (block?.content.toLowerCase().contains(q) ?? false) return true;
    return false;
  }

  /// Contextual labels for this item
  List<String> get labels => [
    chapter.title,
    section.title,
    if (block != null) block!.type.name.capitalize(),
  ];
}

extension StringExtension on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}

class LibraryController extends ChangeNotifier {
  // --- Data ---
  final List<LibraryItem> _allItems = [];
  final Map<String, int> _countsByType = {};
  final Map<String, int> _countsBySubject = {};

  // --- State ---
  LibraryViewMode _viewMode = LibraryViewMode.tree;
  String _searchQuery = "";
  final List<String> _activeTypeFilters = [];
  final List<String> _activeSubjectFilters = [];

  // Selection State
  NapkinSection? _selectedSection;
  ContentBlock? _selectedBlock; // For scrolling to specific block

  // --- Getters ---
  LibraryViewMode get viewMode => _viewMode;
  String get searchQuery => _searchQuery;
  List<String> get activeTypeFilters => List.unmodifiable(_activeTypeFilters);
  List<String> get activeSubjectFilters =>
      List.unmodifiable(_activeSubjectFilters);

  NapkinSection? get selectedSection => _selectedSection;
  ContentBlock? get selectedBlock => _selectedBlock;

  Map<String, int> get typeCounts => _countsByType;
  Map<String, int> get subjectCounts => _countsBySubject;

  List<LibraryItem> _cachedFilteredItems = [];

  List<LibraryItem> get filteredItems => _cachedFilteredItems;

  void _updateFilteredItems() {
    if (_searchQuery.isEmpty &&
        _activeTypeFilters.isEmpty &&
        _activeSubjectFilters.isEmpty) {
      if (_viewMode == LibraryViewMode.labels) {
        // In Label mode with no filters, maybe show everything?
        // Or show nothing? Let's show everything for now so the grid isn't empty.
        _cachedFilteredItems = List.from(_allItems);
      } else {
        // In Tree mode, the sidebar uses the TreeView, not this list (usually)
        // But Search uses this list.
        _cachedFilteredItems = [];
      }
    } else {
      final q = _searchQuery.toLowerCase();
      _cachedFilteredItems = _allItems.where((item) {
        // 1. Text Search
        if (q.isNotEmpty && !item.matches(q)) return false;

        // 2. Type Filter
        if (_activeTypeFilters.isNotEmpty) {
          // If types are "Section", "Definition", etc.
          if (!_activeTypeFilters.contains(item.type)) return false;
        }

        // 3. Subject Filter
        if (_activeSubjectFilters.isNotEmpty) {
          if (!_activeSubjectFilters.contains(item.subject)) return false;
        }

        return true;
      }).toList();
    }
  }

  LibraryController() {
    _indexContent();
    _initExpansion();
  }

  void _indexContent() {
    _allItems.clear();
    _countsByType.clear();
    _countsBySubject.clear(); // Initialize if not already

    for (var chapter in napkinChapters) {
      // Index Subject Counts
      // Iterate sections
      for (var section in chapter.sections) {
        _allItems.add(LibraryItem(chapter: chapter, section: section));

        // Count blocks
        if (section.blocks != null) {
          for (var block in section.blocks!) {
            final item = LibraryItem(
              chapter: chapter,
              section: section,
              block: block,
            );
            _allItems.add(item);

            final typeName = block.type.name.capitalize();
            _countsByType[typeName] = (_countsByType[typeName] ?? 0) + 1;

            final subj = chapter.title;
            _countsBySubject[subj] = (_countsBySubject[subj] ?? 0) + 1;
          }
        }
      }
    }
    _updateFilteredItems();
  }

  // Expansion State
  final Set<String> _expandedChapterIds = {};
  final Set<String> _expandedSectionIds = {};

  bool isChapterExpanded(String id) => _expandedChapterIds.contains(id);
  bool isSectionExpanded(String id) => _expandedSectionIds.contains(id);

  // --- Actions ---
  void _initExpansion() {
    // Default: Expand All
    for (var ch in napkinChapters) {
      _expandedChapterIds.add(ch.id);
    }
  }

  void setViewMode(LibraryViewMode mode) {
    _viewMode = mode;

    // Contextual Sync: If switching to Labels, auto-select based on current selection
    if (mode == LibraryViewMode.labels && _selectedSection != null) {
      // Find the chapter title for this section
      final chapter = napkinChapters.firstWhere(
        (ch) => ch.sections.any((s) => s.id == _selectedSection!.id),
        orElse: () => napkinChapters.first,
      );

      // Only additive - don't clear existing filters unless user asks
      if (!_activeSubjectFilters.contains(chapter.title)) {
        _activeSubjectFilters.add(chapter.title);
      }

      if (_selectedBlock != null) {
        final typeName = _selectedBlock!.type.name.capitalize();
        if (!_activeTypeFilters.contains(typeName)) {
          _activeTypeFilters.add(typeName);
        }
      }
    }

    _updateFilteredItems();
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _updateFilteredItems();
    if (_searchQuery.isNotEmpty) {
      _selectedSection = null;
    }
    notifyListeners();
  }

  void toggleTypeFilter(String type) {
    if (_activeTypeFilters.contains(type)) {
      _activeTypeFilters.remove(type);
    } else {
      _activeTypeFilters.add(type);
    }
    _updateFilteredItems();
    _selectedSection = null;
    notifyListeners();
  }

  void toggleSubjectFilter(String subject) {
    if (_activeSubjectFilters.contains(subject)) {
      _activeSubjectFilters.remove(subject);
    } else {
      _activeSubjectFilters.add(subject);
    }
    _updateFilteredItems();
    _selectedSection = null;
    notifyListeners();
  }

  void clearFilters() {
    _activeSubjectFilters.clear();
    _activeTypeFilters.clear();
    _searchQuery = "";
    _updateFilteredItems();
    _selectedSection = null;
    notifyListeners();
  }

  void selectSection(NapkinSection section, {ContentBlock? blockToHighlight}) {
    _selectedSection = section;
    _selectedBlock = blockToHighlight;
    // Ensure parent chapter is expanded when selected
    final parentChapter = napkinChapters.firstWhere(
      (ch) => ch.sections.any((s) => s.id == section.id),
      orElse: () => napkinChapters.first,
    );
    _expandedChapterIds.add(parentChapter.id);

    notifyListeners();
  }

  void closeSection() {
    _selectedSection = null;
    _selectedBlock = null;
    notifyListeners();
  }

  // Expansion Controls
  void toggleChapter(String id) {
    if (_expandedChapterIds.contains(id)) {
      _expandedChapterIds.remove(id);
    } else {
      _expandedChapterIds.add(id);
    }
    notifyListeners();
  }

  void toggleSection(String id) {
    if (_expandedSectionIds.contains(id)) {
      _expandedSectionIds.remove(id);
    } else {
      _expandedSectionIds.add(id);
    }
    notifyListeners();
  }

  void expandAll() {
    for (var ch in napkinChapters) {
      _expandedChapterIds.add(ch.id);
    }
    notifyListeners();
  }

  void collapseAll() {
    _expandedChapterIds.clear();
    _expandedSectionIds.clear();
    notifyListeners();
  }

  void expandCurrent() {
    if (_selectedSection != null) {
      final parentChapter = napkinChapters.firstWhere(
        (ch) => ch.sections.any((s) => s.id == _selectedSection!.id),
      );
      _expandedChapterIds.add(parentChapter.id);
    } else {
      expandAll();
    }
    notifyListeners();
  }

  void collapseCurrent() {
    if (_selectedSection != null) {
      final parentChapter = napkinChapters.firstWhere(
        (ch) => ch.sections.any((s) => s.id == _selectedSection!.id),
      );
      _expandedChapterIds.remove(parentChapter.id);
    } else {
      collapseAll();
    }
    notifyListeners();
  }

  /// Helper for Reader view to get labels for a specific block in a section
  List<String> getLabelsFor(NapkinSection section, ContentBlock block) {
    final chapter = napkinChapters.firstWhere(
      (ch) => ch.sections.any((s) => s.id == section.id),
      orElse: () => napkinChapters.first,
    );
    return [chapter.title, section.title, block.type.name.capitalize()];
  }

  // --- UI Helpers ---
  static Color getTypeColor(String type) {
    switch (type) {
      case "Definition":
        return const Color(0xFF4A6F78); // Teal
      case "Theorem":
        return const Color(0xFF6F4A78); // Purple
      case "Example":
        return const Color(0xFF5A784A); // Green
      case "Visualization":
      case "Visualizer":
        return const Color(0xFF784A4A); // Red
      case "Explanation":
      case "Note":
        return const Color(0xFF4A5578); // Blue
      default:
        return const Color(0xFF4E5155); // Grey (Border color)
    }
  }

  static Color getSubjectColor(String subject) {
    final colors = [
      const Color(0xFF2E5C55),
      const Color(0xFF2E3A5C),
      const Color(0xFF5C2E4D),
      const Color(0xFF5C472E),
    ];
    return colors[subject.hashCode.abs() % colors.length];
  }
}
