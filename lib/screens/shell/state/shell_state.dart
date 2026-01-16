import 'package:flutter/material.dart';
import '../../../core/labels/label.dart';
import '../../../core/content/content_registry.dart';
import '../../../core/content/content_models.dart';
import '../../napkin/data/napkin_data.dart' hide ContentBlock;
import '../../napkin/section_screen.dart';

enum LabelViewMode { full, cards, compact }

enum LeftSidebarMode { library, geometryNodes }

class ShellState extends ChangeNotifier {
  // Singleton instance
  static final ShellState _instance = ShellState._internal();
  factory ShellState() => _instance;
  ShellState._internal();

  // Tab Management
  final List<ContentTab> _tabs = [];
  int _activeTabIndex = -1;

  List<ContentTab> get tabs => List.unmodifiable(_tabs);
  int get activeTabIndex => _activeTabIndex;
  ContentTab? get activeTab =>
      _activeTabIndex >= 0 && _activeTabIndex < _tabs.length
      ? _tabs[_activeTabIndex]
      : null;

  // Sidebar State
  bool _isSidebarOpen = true; // Open by default for Geometry Nodes
  bool get isSidebarOpen => _isSidebarOpen;

  LeftSidebarMode _leftSidebarMode = LeftSidebarMode.geometryNodes;
  LeftSidebarMode get leftSidebarMode => _leftSidebarMode;

  void setLeftSidebarMode(LeftSidebarMode mode) {
    if (_leftSidebarMode == mode && _isSidebarOpen) {
      // If clicking same mode, do nothing or maybe toggle?
      // User likely expects it to stay open if they just clicked the icon.
      return;
    }
    _leftSidebarMode = mode;
    if (!_isSidebarOpen) {
      _isSidebarOpen = true;
    }
    notifyListeners();
  }

  // Project View State
  final Set<String> _expandedNodes = {};
  Set<String> get expandedNodes => Set.unmodifiable(_expandedNodes);

  // Navigation History
  final List<ContentTab> _history = [];
  final List<ContentTab> _forwardHistory = [];

  bool get canGoBack => _history.length > 1;
  bool get canGoForward => _forwardHistory.isNotEmpty;

  // --- Actions ---

  void toggleSidebar() {
    _isSidebarOpen = !_isSidebarOpen;
    // Auto-close right sidebar if space is tight? For now, independent.
    notifyListeners();
  }

  // Right Sidebar State
  RightPanelMode _rightPanelMode = RightPanelMode.none;
  RightPanelMode get rightPanelMode => _rightPanelMode;

  bool get isRightSidebarOpen => _rightPanelMode != RightPanelMode.none;

  // Label Selection State
  final Set<Label> _selectedLabels = {};
  Set<Label> get selectedLabels => Set.unmodifiable(_selectedLabels);

  void toggleLabel(Label label) {
    if (_selectedLabels.any((l) => l.id == label.id)) {
      _selectedLabels.removeWhere((l) => l.id == label.id);
    } else {
      _selectedLabels.add(label);
    }
    notifyListeners();
  }

  void clearLabels() {
    _selectedLabels.clear();
    notifyListeners();
  }

  bool isLabelSelected(Label label) {
    return _selectedLabels.any((l) => l.id == label.id);
  }

  // Sidebar Selection State (Preserved across rebuilds)
  String? _selectedSidebarNodeId;
  String? get selectedSidebarNodeId => _selectedSidebarNodeId;

  void selectSidebarNode(String? id) {
    if (_selectedSidebarNodeId != id) {
      _selectedSidebarNodeId = id;

      // Auto-expand parents if selecting a block
      if (id != null) {
        final breadcrumbs = ContentRegistry().breadcrumbForBlock(id);
        for (final crumb in breadcrumbs) {
          if (crumb.type == 'subject' || crumb.type == 'section') {
            _expandedNodes.add(crumb.id);
          }
        }
      }

      notifyListeners();
    }
  }

  // Label View Mode
  LabelViewMode _labelViewMode = LabelViewMode.cards;
  LabelViewMode get labelViewMode => _labelViewMode;

  void setLabelViewMode(LabelViewMode mode) {
    _labelViewMode = mode;
    notifyListeners();
  }

  void setRightPanelMode(RightPanelMode mode) {
    _rightPanelMode = mode;
    notifyListeners();
  }

  void toggleRightSidebar() {
    // Default legacy toggle (opens search)
    setRightPanelMode(RightPanelMode.search);
  }

  void openTab(ContentTab tab, {bool addToHistory = true}) {
    if (addToHistory) {
      if (_history.isNotEmpty && _history.last != tab) {
        _history.add(tab);
      } else if (_history.isEmpty) {
        _history.add(tab);
      }
      _forwardHistory.clear();
    }

    // Check if duplicate exists (by ID)
    final existingIndex = _tabs.indexWhere((t) => t.id == tab.id);
    if (existingIndex != -1) {
      // Replace the existing tab and promote to permanent
      _tabs[existingIndex] = tab.copyWith(isPreview: false);
      _activeTabIndex = existingIndex;
    } else {
      // Add as new permanent tab
      _tabs.add(tab.copyWith(isPreview: false));
      _activeTabIndex = _tabs.length - 1;
    }
    notifyListeners();
  }

  void openPreviewTab(ContentTab tab) {
    // 1. If tab is already open (permanent or preview), update content and activate
    final existingIndex = _tabs.indexWhere((t) => t.id == tab.id);
    if (existingIndex != -1) {
      // Determine if we keep it as preview or it was already permanent
      // Logic: If it was permanent, it stays permanent. If preview, stays preview.
      // But we UPDATE the content (e.g. for scrolling).
      final wasPreview = _tabs[existingIndex].isPreview;
      _tabs[existingIndex] = tab.copyWith(isPreview: wasPreview);
      _activeTabIndex = existingIndex;
      notifyListeners();
      return;
    }

    // 2. Reuse existing preview tab if available
    final previewIndex = _tabs.indexWhere((t) => t.isPreview);
    if (previewIndex != -1) {
      _tabs[previewIndex] = tab.copyWith(isPreview: true);
      _activeTabIndex = previewIndex;
    } else {
      // 3. Open new preview tab
      _tabs.add(tab.copyWith(isPreview: true));
      _activeTabIndex = _tabs.length - 1;
    }
    notifyListeners();
  }

  void setActiveTab(int index) {
    if (index >= 0 && index < _tabs.length) {
      _activeTabIndex = index;
      notifyListeners();
    }
  }

  void closeTab(String id) {
    final index = _tabs.indexWhere((t) => t.id == id);
    if (index != -1) {
      _tabs.removeAt(index);
      if (_activeTabIndex >= _tabs.length) {
        _activeTabIndex = _tabs.length - 1;
      }
      notifyListeners();
    }
  }

  void goBack() {
    if (canGoBack) {
      final current = _history.removeLast();
      _forwardHistory.add(current);
      final previous = _history.last;
      openTab(previous, addToHistory: false);
    }
    notifyListeners();
  }

  void goForward() {
    if (canGoForward) {
      final next = _forwardHistory.removeLast();
      _history.add(next);
      openTab(next, addToHistory: false);
    }
    notifyListeners();
  }

  void toggleNodeExpansion(String nodeId) {
    if (_expandedNodes.contains(nodeId)) {
      _expandedNodes.remove(nodeId);
    } else {
      _expandedNodes.add(nodeId);
    }
    notifyListeners();
  }

  void setExpandedNodes(Set<String> nodeIds) {
    _expandedNodes.clear();
    _expandedNodes.addAll(nodeIds);
    notifyListeners();
  }

  void openSection(Section section) {
    final registry = ContentRegistry();
    final parentSubject = registry.parentSubjectForSection(section.id);

    Widget content = Center(child: Text("Loading ${section.title}..."));

    if (parentSubject != null) {
      final chapter = napkinChapters.firstWhere(
        (c) => c.id == parentSubject.id,
        orElse: () => napkinChapters.first,
      );
      final napkinSection = chapter.sections.firstWhere(
        (s) => s.id == section.id,
        orElse: () => chapter.sections.first,
      );
      content = SectionScreen(chapter: chapter, section: napkinSection);
    }

    openTab(
      ContentTab(
        id: section.id,
        title: section.title,
        content: content,
        icon: Icons.article_outlined,
      ),
    );
  }

  void openBlock(ContentBlock block) {
    final registry = ContentRegistry();
    final section = registry.parentSectionForBlock(block.id);
    if (section != null) {
      openSection(section);
      // Optional: Logic to scroll to block could be added here if needed
    }
  }
}

class ContentTab {
  final String id;
  final String title;
  final Widget content;
  final IconData? icon;
  final Color? iconColor;
  final bool isPreview;

  const ContentTab({
    required this.id,
    required this.title,
    required this.content,
    this.icon,
    this.iconColor,
    this.isPreview = false,
  });

  ContentTab copyWith({
    String? id,
    String? title,
    Widget? content,
    IconData? icon,
    Color? iconColor,
    bool? isPreview,
  }) {
    return ContentTab(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      icon: icon ?? this.icon,
      iconColor: iconColor ?? this.iconColor,
      isPreview: isPreview ?? this.isPreview,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ContentTab && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

enum RightPanelMode { none, search, labels, viewport }
