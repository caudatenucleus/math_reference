import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../registry/node_registry.dart';
import '../core/geometry_context.dart';

class NodeSearchPalette extends StatefulWidget {
  final Function(GeometryNode) onNodeSelected;

  const NodeSearchPalette({super.key, required this.onNodeSelected});

  @override
  State<NodeSearchPalette> createState() => _NodeSearchPaletteState();
}

class _NodeSearchPaletteState extends State<NodeSearchPalette> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  List<NodeEntry> _results = [];
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _results = NodeRegistry().search('');
    _searchController.addListener(_onSearchChanged);

    // Auto-focus the search field
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });

    _focusNode.onKeyEvent = (node, event) {
      if (event is KeyDownEvent) {
        if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
          setState(() {
            _selectedIndex = (_selectedIndex + 1) % _results.length;
          });
          return KeyEventResult.handled;
        } else if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
          setState(() {
            _selectedIndex =
                (_selectedIndex - 1 + _results.length) % _results.length;
          });
          return KeyEventResult.handled;
        } else if (event.logicalKey == LogicalKeyboardKey.enter) {
          if (_results.isNotEmpty) {
            _selectNode(_results[_selectedIndex]);
            return KeyEventResult.handled;
          }
        }
      }
      return KeyEventResult.ignored;
    };
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _results = NodeRegistry().search(_searchController.text);
      _selectedIndex = 0; // Reset selection
    });
  }

  void _selectNode(NodeEntry entry) {
    final node = entry.factory();
    widget.onNodeSelected(node);
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          width: 400,
          height: 500,
          decoration: BoxDecoration(
            color: const Color(0xFF2B2B2B), // Blender-like dark grey
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
            border: Border.all(color: Colors.white24, width: 1),
          ),
          child: Column(
            children: [
              // Search Field
              Padding(
                padding: const EdgeInsets.all(12),
                child: TextField(
                  controller: _searchController,
                  focusNode: _focusNode,
                  style: const TextStyle(color: Colors.white),
                  decoration: const InputDecoration(
                    hintText: 'Search...',
                    hintStyle: TextStyle(color: Colors.white38),
                    prefixIcon: Icon(Icons.search, color: Colors.white38),
                    border: InputBorder.none,
                    filled: true,
                    fillColor: Color(0xFF1F1F1F),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  ),
                  onSubmitted: (_) {
                    if (_results.isNotEmpty) {
                      _selectNode(_results[_selectedIndex]);
                    }
                  },
                ),
              ),

              const Divider(height: 1, color: Colors.white12),

              // Results List
              Expanded(
                child: ListView.builder(
                  itemCount: _results.length,
                  itemBuilder: (context, index) {
                    final entry = _results[index];
                    final isSelected = index == _selectedIndex;
                    return ListTile(
                      dense: true,
                      tileColor: isSelected
                          ? const Color(0xFF4772B3)
                          : null, // Blender selection blue
                      title: Text(
                        entry.label,
                        style: const TextStyle(color: Colors.white),
                      ),
                      subtitle: entry.tags.isNotEmpty
                          ? Text(
                              entry.tags.join(', '),
                              style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.5),
                                  fontSize: 10),
                            )
                          : null,
                      onTap: () => _selectNode(entry),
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
