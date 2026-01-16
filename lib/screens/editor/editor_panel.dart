import 'package:flutter/material.dart';
import 'package:math_reference/ui/resizable_split_view.dart';
import 'package:math_reference/screens/geometry_nodes/node_graph_editor.dart';
import 'package:math_reference/core/selection/selection_manager.dart';
import 'package:provider/provider.dart';
import 'package:math_reference/screens/geometry_nodes/core/commands/node_commands.dart';
import 'package:math_reference/screens/geometry_nodes/core/concrete_nodes.dart';
import 'package:math_reference/screens/geometry_nodes/core/primitive_nodes.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/core/command.dart';

/// Editor Panel with toggle buttons for Linin Editor and Node Editor.
/// When both are enabled, shows a vertical resizable split.
class EditorPanel extends StatefulWidget {
  const EditorPanel({super.key});

  @override
  State<EditorPanel> createState() => _EditorPanelState();
}

class _EditorPanelState extends State<EditorPanel> {
  bool _lininEditorEnabled = true;
  bool _nodeEditorEnabled = true;

  @override
  Widget build(BuildContext context) {
    // No header here - ToolPanelContainer provides the title header
    // We just provide toggle buttons and content
    return Column(
      children: [
        // Toggle buttons row (will be overlaid on the header by ToolPanelContainer)
        _buildToggleButtons(),
        // Content area
        Expanded(child: _buildContent()),
      ],
    );
  }

  /// Toggle buttons to be placed in the header area
  Widget _buildToggleButtons() {
    return Container(
      height: 24,
      padding: const EdgeInsets.only(right: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Linin Editor toggle
          _ToggleButton(
            icon: Icons.code,
            tooltip: 'Linin Editor',
            isActive: _lininEditorEnabled,
            onToggle: () =>
                setState(() => _lininEditorEnabled = !_lininEditorEnabled),
          ),
          const SizedBox(width: 4),
          // Node Editor toggle
          _ToggleButton(
            icon: Icons.account_tree,
            tooltip: 'Node Editor',
            isActive: _nodeEditorEnabled,
            onToggle: () =>
                setState(() => _nodeEditorEnabled = !_nodeEditorEnabled),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    final bool showLinin = _lininEditorEnabled;
    final bool showNode = _nodeEditorEnabled;

    if (!showLinin && !showNode) {
      return const Center(
        child: Text(
          'Enable an editor above',
          style: TextStyle(color: Colors.white24, fontSize: 12),
        ),
      );
    }

    if (showLinin && showNode) {
      // Both enabled: vertical resizable split
      return ResizableSplitView(
        vertical: true,
        initialRatio: 0.5,
        persistenceKey: 'editor_panel_split',
        left: const LininCodeEditor(),
        right: const NodeGraphEditor(),
      );
    }

    // Only one enabled
    if (showLinin) {
      return const LininCodeEditor();
    }
    return const NodeGraphEditor();
  }
}

class _ToggleButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final bool isActive;
  final VoidCallback onToggle;

  const _ToggleButton({
    required this.icon,
    required this.tooltip,
    required this.isActive,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onToggle,
        borderRadius: BorderRadius.circular(4),
        child: Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: isActive
                ? const Color(0xFF3574F0).withValues(alpha: 0.2)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: isActive ? const Color(0xFF3574F0) : Colors.white24,
              width: 1,
            ),
          ),
          child: Icon(
            icon,
            size: 12,
            color: isActive ? const Color(0xFF3574F0) : Colors.white38,
          ),
        ),
      ),
    );
  }
}

class LininCodeEditor extends StatefulWidget {
  const LininCodeEditor({super.key});

  @override
  State<LininCodeEditor> createState() => _LininCodeEditorState();
}

class _LininCodeEditorState extends State<LininCodeEditor> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: '''// Linin Script
// Define procedural geometry here

function createCube() {
  return Mesh.primitive(PrimitiveType.CUBE);
}

// Main entry point
void main() {
  final cube = createCube();
  Scene.add(cube);
}
''',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF1E1F22),
      child: Column(
        children: [
          // Editor Toolbar / Breadcrumbs
          Container(
            height: 32,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            color: const Color(0xFF2B2D31),
            child: Row(
              children: [
                const Icon(
                  Icons.description,
                  size: 14,
                  color: Colors.blueAccent,
                ),
                const SizedBox(width: 8),
                const Text(
                  'script.linin',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(
                    Icons.play_arrow,
                    size: 16,
                    color: Colors.green,
                  ),
                  tooltip: 'Run Script',
                  onPressed: _runScript,
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: TextField(
                controller: _controller,
                maxLines: null,
                expands: true,
                style: const TextStyle(
                  fontFamily: 'JetBrains Mono',
                  fontSize: 13,
                  color: Color(0xFFA9B7C6),
                  height: 1.5,
                ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                ),
                cursorColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final selectionManager = context.watch<SelectionManager>();
    if (selectionManager.selectedIds.isNotEmpty) {
      final id = selectionManager.selectedIds.first;
      if (id.startsWith('cube')) {
        _highlightRange(155, 157); // Heuristic for createCube
      } else if (id.startsWith('transform')) {
        _highlightRange(162, 162); // Heuristic for Scene.add(cube) usage
      }
    }
  }

  void _highlightRange(int lineStart, int lineEnd) {
    // Very basic heuristic text selection
    // In real app, map line numbers to character indices.
    // For demo, we just search for substring "createCube".
    final text = _controller.text;
    final index = text.indexOf('createCube');
    if (index != -1) {
      _controller.selection = TextSelection(
        baseOffset: index,
        extentOffset: index + 'createCube'.length,
      );
    }
  }

  void _runScript() {
    final script = _controller.text;
    NodeTree? tree;
    try {
      tree = context.read<NodeTree>();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: NodeTree not found in context')),
      );
      return;
    }

    NodeUndoManager? undoManager;
    try {
      undoManager = context.read<NodeUndoManager>();
    } catch (_) {}

    final lines = script.split('\n');
    int addedCount = 0;

    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.startsWith('//') || trimmed.isEmpty) continue;

      GeometryNode? nodeToAdd;

      if (trimmed.contains('mesh.primitive_cube_add')) {
        nodeToAdd = CubeNode();
      } else if (trimmed.contains('mesh.primitive_uv_sphere_add') ||
          trimmed.contains('PrimitiveType.UV_SPHERE')) {
        nodeToAdd = UVSphereNode();
      } else if (trimmed.contains('mesh.primitive_cylinder_add') ||
          trimmed.contains('PrimitiveType.CYLINDER')) {
        nodeToAdd = CylinderNode();
      } else if (trimmed.contains('mesh.primitive_cone_add') ||
          trimmed.contains('PrimitiveType.CONE')) {
        nodeToAdd = ConeNode();
      } else if (trimmed.contains('mesh.primitive_torus_add') ||
          trimmed.contains('PrimitiveType.TORUS')) {
        nodeToAdd = TorusNode();
      } else if (trimmed.contains('mesh.primitive_grid_add') ||
          trimmed.contains('PrimitiveType.GRID') ||
          trimmed.contains('PrimitiveType.PLANE')) {
        nodeToAdd = PlaneNode();
      } else if (trimmed.contains('PrimitiveType.CUBE')) {
        nodeToAdd = CubeNode();
      } else if (trimmed.contains('geometry.transform') ||
          trimmed.contains('TransformNode')) {
        nodeToAdd = TransformNode();
      }

      if (nodeToAdd != null) {
        nodeToAdd.position = Offset(
          100.0 + (addedCount * 50),
          200.0 + (addedCount * 50),
        );

        if (undoManager != null) {
          undoManager.execute(AddNodeCommand(tree, nodeToAdd));
        } else {
          tree.addNode(nodeToAdd);
        }
        addedCount++;
      }
    }

    if (addedCount > 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Executed script: Added $addedCount nodes')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No recognized commands executed')),
      );
    }
  }
}
