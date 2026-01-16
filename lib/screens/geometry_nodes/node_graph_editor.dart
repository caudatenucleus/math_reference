import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:ui'; // For PointMode
import 'package:provider/provider.dart';
import 'dart:convert';
import 'dart:io';
import 'package:vector_math/vector_math_64.dart' as vector_math;
import 'package:vector_math/vector_math_64.dart' hide Colors;

import 'package:math_reference/screens/geometry_nodes/core/concrete_nodes.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/core/serialization.dart';
import 'package:math_reference/screens/geometry_nodes/core/command.dart';
import 'package:math_reference/screens/geometry_nodes/core/commands/node_commands.dart';
import 'package:math_reference/core/selection/selection_manager.dart';

/// Controller for the [NodeGraphEditor].
/// Manages selection, connection drafting, and other non-persistent state.
class NodeGraphController extends ChangeNotifier {
  final TransformationController viewportController =
      TransformationController();

  String? _selectedNodeId;
  String? get selectedNodeId => _selectedNodeId;

  // Hover state
  String? _hoveredLinkId;
  String? get hoveredLinkId => _hoveredLinkId;

  void setHoveredLink(String? linkId) {
    if (_hoveredLinkId != linkId) {
      _hoveredLinkId = linkId;
      notifyListeners();
    }
  }

  // Temporary state for connection dragging
  Offset? _dragConnectionStart;
  Offset? _dragConnectionCurrent;

  // Knife Tool state
  List<Offset> _knifePath = [];
  List<Offset> get knifePath => _knifePath;

  void startKnife(Offset pos) {
    _knifePath = [pos];
    notifyListeners();
  }

  void updateKnife(Offset pos) {
    _knifePath.add(pos);
    notifyListeners();
  }

  void endKnife() {
    _knifePath.clear();
    notifyListeners();
  }

  void selectNode(String? nodeId) {
    if (_selectedNodeId != nodeId) {
      _selectedNodeId = nodeId;
      notifyListeners();
    }
  }

  void startConnectionDrag(
    String nodeId,
    String socketId,
    bool isInput,
    Offset globalPos,
  ) {
    _dragConnectionStart = globalPos;
    _dragConnectionCurrent = globalPos;
    notifyListeners();
  }

  void updateConnectionDrag(Offset globalPos) {
    _dragConnectionCurrent = globalPos;
    notifyListeners();
  }

  void endConnectionDrag() {
    _dragConnectionStart = null;
    _dragConnectionCurrent = null;
    notifyListeners();
  }
}

class NodeGraphEditor extends StatefulWidget {
  final NodeTree? tree;
  const NodeGraphEditor({super.key, this.tree});

  @override
  State<NodeGraphEditor> createState() => _NodeGraphEditorState();
}

class _NodeGraphEditorState extends State<NodeGraphEditor> {
  late NodeGraphController _controller;
  late NodeUndoManager _undoManager;
  final GlobalKey _canvasKey = GlobalKey();
  final FocusNode _focusNode = FocusNode();
  bool _isSearchPaletteVisible = false;

  @override
  void initState() {
    super.initState();
    _controller = NodeGraphController();
    _undoManager = NodeUndoManager();
  }

  void _onAddObject(GeometryNode node) {
    setState(() {
      _isSearchPaletteVisible = false;
    });

    final tree = widget.tree ?? context.read<NodeTree>();
    final undoManager = context.read<NodeUndoManager>();

    // Position node at center of viewport or mouse cursor?
    // For now, center of viewport logic or fixed offset?
    // Let's use a safe default position near the center.
    // Ideally we project viewport center to graph space, but for now fixed.
    // _controller.viewportController...
    // Let's just place it at (100, 300) to start.

    // Better: Get viewport center in scene coordinates.
    // Matrix4 transform = _controller.viewportController.value;
    // Offset center = -transform.getTranslation().xy / transform.getMaxScaleOnAxis() + Offset(400, 300);
    // Rough approx logic for now.

    node.position = const Offset(100, 200);

    undoManager.execute(AddNodeCommand(tree, node));

    // Auto-Connect logic (Basic)
    // If there is a Group Output and it's not connected, connect to it.
    final outputNode = tree.nodes.values
        .whereType<GroupOutputNode>()
        .firstOrNull;
    if (outputNode != null && outputNode.inputs.isNotEmpty) {
      // Check if outputNode input 0 is connected
      final isConnected = tree.links.any((l) => l.toNodeId == outputNode.id);
      if (!isConnected &&
          node.outputs.isNotEmpty &&
          node.outputs[0].type == SocketType.geometry) {
        undoManager.execute(
          AddLinkCommand(
            tree,
            fromNodeId: node.id,
            fromSocketId: node.outputs[0].id,
            toNodeId: outputNode.id,
            toSocketId: outputNode.inputs[0].id,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _showSearchPalette() {
    // Capture tree from parent context or widget
    final nodeTree = widget.tree ?? context.read<NodeTree>();
    // Use the state's undo manager directly
    final undoManager = _undoManager;

    showDialog(
      context: context,
      builder: (context) => Center(
        child: SizedBox(
          width: 400,
          height: 500,
          child: Material(
            color: Colors.transparent,
            child: NodeSearchPalette(
              onDismiss: () => Navigator.of(context).pop(),
              onNodeSelected: (node) {
                Navigator.of(context).pop();

                // Determine insertion position (center of viewport)
                node.position = const Offset(100, 100);

                undoManager.execute(AddNodeCommand(nodeTree, node));
              },
            ),
          ),
        ),
      ),
    );
  }

  /// Delete all selected nodes using RemoveNodeCommand
  void _deleteSelectedNodes() {
    final nodeTree = widget.tree ?? context.read<NodeTree>();
    final selectionManager = context.read<SelectionManager>();

    final selectedIds = selectionManager.selectedIds.toList();
    if (selectedIds.isEmpty) return;

    // Delete each selected node
    for (final nodeId in selectedIds) {
      _undoManager.execute(RemoveNodeCommand(nodeTree, nodeId));
    }

    // Clear selection after deletion
    selectionManager.clear();
  }

  /// Duplicate all selected nodes with offset positions
  void _duplicateSelectedNodes() {
    final nodeTree = widget.tree ?? context.read<NodeTree>();
    final selectionManager = context.read<SelectionManager>();

    final selectedIds = selectionManager.selectedIds.toList();
    if (selectedIds.isEmpty) return;

    selectionManager.clear();

    // Duplicate each selected node
    for (final nodeId in selectedIds) {
      final originalNode = nodeTree.nodes[nodeId];
      if (originalNode == null) continue;

      // Create new node of same type using NodeRegistry
      final typeString = originalNode.runtimeType.toString();
      final newNode = NodeRegistry.create(typeString);
      if (newNode == null) continue;

      // Copy state from original (position, socket values)
      final json = originalNode.toJson();
      newNode.restoreState(json);

      // Offset position so duplicate is visible
      newNode.position = originalNode.position + const Offset(50, 50);

      _undoManager.execute(AddNodeCommand(nodeTree, newNode));

      // Select the new duplicate
      selectionManager.select(newNode.id, clearOthers: false);
    }
  }

  Future<void> _saveGraph() async {
    final nodeTree = widget.tree ?? context.read<NodeTree>();
    final json = nodeTree.toJson();
    final jsonString = const JsonEncoder.withIndent('  ').convert(json);

    // Simplistic File Picker for Linux Desktop (since we are on Linux)
    // In production, use file_picker package.
    // Ensure .gemini/antigravity/graphs exists
    final dir = Directory('/home/kaljit/.gemini/antigravity/graphs');
    if (!dir.existsSync()) dir.createSync(recursive: true);

    // Show dialog to get filename
    final fileNameController = TextEditingController(
      text: 'graph_${DateTime.now().millisecondsSinceEpoch}',
    );
    final fileName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Save Graph'),
        content: TextField(
          controller: fileNameController,
          decoration: const InputDecoration(labelText: 'Filename'),
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, fileNameController.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (fileName != null && fileName.isNotEmpty) {
      final file = File('${dir.path}/$fileName.json');
      await file.writeAsString(jsonString);
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Saved to ${file.path}')));
    }
  }

  Future<void> _loadGraph() async {
    final dir = Directory('/home/kaljit/.gemini/antigravity/graphs');
    if (!dir.existsSync()) dir.createSync(recursive: true);

    final files = dir
        .listSync()
        .where((f) => f.path.endsWith('.json'))
        .toList();

    final file = await showDialog<File>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Load Graph'),
        content: SizedBox(
          width: 400,
          height: 300,
          child: ListView.builder(
            itemCount: files.length,
            itemBuilder: (context, index) {
              final f = files[index];
              return ListTile(
                title: Text(f.path.split('/').last),
                onTap: () => Navigator.pop(context, f as File),
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );

    if (file != null) {
      final jsonString = await file.readAsString();
      final json = jsonDecode(jsonString);
      if (!mounted) return;
      final nodeTree = widget.tree ?? context.read<NodeTree>();
      nodeTree.loadFromJson(json);
      // Clear undo stack on load
      context.read<NodeUndoManager>().clear();
    }
  }

  // Add Toolbar Overlay
  Widget _buildToolbar() {
    return Positioned(
      top: 16,
      left: 16,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFF2D2D2D),
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
          border: Border.all(color: Colors.white10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.save, color: Colors.white70),
              tooltip: 'Save Graph',
              onPressed: _saveGraph, // Now accessible
            ),
            IconButton(
              icon: const Icon(Icons.folder_open, color: Colors.white70),
              tooltip: 'Load Graph',
              onPressed: _loadGraph, // Now accessible
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.add, color: Colors.white70),
              tooltip: 'Add Node (Shift+A)',
              onPressed: _showSearchPalette,
            ),
            Container(
              width: 1,
              height: 24,
              color: Colors.white10,
              margin: const EdgeInsets.symmetric(horizontal: 8),
            ),
            IconButton(
              icon: const Icon(Icons.undo, color: Colors.white70),
              tooltip: 'Undo (Ctrl+Z)',
              onPressed: () => _undoManager.undo(),
            ),
            IconButton(
              icon: const Icon(Icons.redo, color: Colors.white70),
              tooltip: 'Redo (Ctrl+Y)',
              onPressed: () => _undoManager.redo(),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // 1. Resolve the tree to use (local parameter or global provider)
    // We use read() for the fallback because we will re-provide and watch it below.
    final nodeTree = widget.tree ?? context.read<NodeTree>();

    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: _controller),
        // 2. IMPORTANT: Provide the specific tree to children!
        ChangeNotifierProvider.value(value: nodeTree),
        // 3. Undo Manager
        ChangeNotifierProvider.value(value: _undoManager),
      ],
      child: Builder(
        builder: (context) {
          // 3. LISTEN to the tree so the Editor rebuilds when nodes move/add
          context.watch<NodeTree>();

          return FocusableActionDetector(
            focusNode: _focusNode,
            autofocus: true,
            shortcuts: {
              const SingleActivator(LogicalKeyboardKey.keyA, shift: true):
                  const _ShowSearchIntent(),
              const SingleActivator(LogicalKeyboardKey.keyZ, control: true):
                  const _UndoIntent(),
              const SingleActivator(
                LogicalKeyboardKey.keyZ,
                control: true,
                shift: true,
              ): _RedoIntent(),
              const SingleActivator(LogicalKeyboardKey.keyY, control: true):
                  _RedoIntent(),
              // Node deletion shortcuts
              const SingleActivator(LogicalKeyboardKey.keyX):
                  const _DeleteNodeIntent(),
              const SingleActivator(LogicalKeyboardKey.delete):
                  const _DeleteNodeIntent(),
              // Node duplication shortcut
              const SingleActivator(LogicalKeyboardKey.keyD, shift: true):
                  const _DuplicateNodeIntent(),
            },
            actions: {
              _ShowSearchIntent: CallbackAction<_ShowSearchIntent>(
                onInvoke: (_) => _showSearchPalette(),
              ),
              _UndoIntent: CallbackAction<_UndoIntent>(
                onInvoke: (_) => _undoManager.undo(),
              ),
              _RedoIntent: CallbackAction<_RedoIntent>(
                onInvoke: (_) => _undoManager.redo(),
              ),
              _DeleteNodeIntent: CallbackAction<_DeleteNodeIntent>(
                onInvoke: (_) => _deleteSelectedNodes(),
              ),
              _DuplicateNodeIntent: CallbackAction<_DuplicateNodeIntent>(
                onInvoke: (_) => _duplicateSelectedNodes(),
              ),
            },
            child: Container(
              color: Colors.transparent,
              child: Row(
                children: [
                  Expanded(
                    child: Stack(
                      children: [
                        // Main Graph Area with Background Deselection
                        GestureDetector(
                          onTap: () {
                            // Clear Selection on background tap
                            context.read<SelectionManager>().clear();
                            // Also clear local selection for safety (though deprecated)
                            _controller.selectNode(null);
                            _focusNode.requestFocus();
                          },
                          child: Stack(
                            children: [
                              Listener(
                                onPointerDown: (event) {
                                  final isCtrl = HardwareKeyboard
                                      .instance
                                      .isControlPressed;
                                  if (isCtrl) {
                                    final RenderBox renderBox =
                                        _canvasKey.currentContext!
                                                .findRenderObject()
                                            as RenderBox;
                                    final localPos = renderBox.globalToLocal(
                                      event.position,
                                    );
                                    _controller.startKnife(localPos);
                                    return;
                                  }
                                },
                                onPointerMove: (event) {
                                  if (_controller.knifePath.isNotEmpty) {
                                    final RenderBox renderBox =
                                        _canvasKey.currentContext!
                                                .findRenderObject()
                                            as RenderBox;
                                    final localPos = renderBox.globalToLocal(
                                      event.position,
                                    );
                                    _controller.updateKnife(localPos);
                                  }
                                },
                                onPointerUp: (event) {
                                  if (_controller.knifePath.isNotEmpty) {
                                    _handleKnifeCut();
                                    _controller.endKnife();
                                  }
                                },
                                child: InteractiveViewer(
                                  transformationController:
                                      _controller.viewportController,
                                  boundaryMargin: const EdgeInsets.all(
                                    double.infinity,
                                  ),
                                  minScale: 0.1,
                                  maxScale: 2.0,
                                  constrained: false,
                                  child: SizedBox(
                                    width: 10000,
                                    height: 10000,
                                    child: Stack(
                                      key: _canvasKey,
                                      children: [
                                        // 1. Background Grid
                                        Positioned.fill(
                                          child: CustomPaint(
                                            painter: _GridPainter(
                                              viewportTransform: _controller
                                                  .viewportController,
                                            ),
                                          ),
                                        ),
                                        // 2. Connections
                                        Positioned.fill(
                                          child: MouseRegion(
                                            hitTestBehavior:
                                                HitTestBehavior.translucent,
                                            onHover: (event) {
                                              // Hit test connections
                                              final RenderBox? renderBox =
                                                  _canvasKey.currentContext
                                                          ?.findRenderObject()
                                                      as RenderBox?;
                                              if (renderBox == null) {
                                                return;
                                              }

                                              final localPos = renderBox
                                                  .globalToLocal(
                                                    event.position,
                                                  );
                                              String? hoveredLink;
                                              double minDistance =
                                                  20.0; // Hit radius

                                              for (final link
                                                  in nodeTree.links) {
                                                final fromNode = nodeTree
                                                    .nodes[link.fromNodeId];
                                                final toNode = nodeTree
                                                    .nodes[link.toNodeId];
                                                if (fromNode == null ||
                                                    toNode == null) {
                                                  continue;
                                                }

                                                // Re-calculate positions (duplicate logic from painter)
                                                // In a real engine, we'd cache this or use a layout system.
                                                final fromIndex = fromNode
                                                    .outputs
                                                    .indexWhere(
                                                      (s) =>
                                                          s.id ==
                                                          link.fromSocketId,
                                                    );
                                                final toIndex = toNode.inputs
                                                    .indexWhere(
                                                      (s) =>
                                                          s.id ==
                                                          link.toSocketId,
                                                    );
                                                if (fromIndex == -1 ||
                                                    toIndex == -1) {
                                                  continue;
                                                }

                                                const header = 40.0;
                                                const spacing = 24.0;
                                                const padding =
                                                    12.0; // Initial Padding
                                                // Estimate dynamic height if needed, but for linking we rely on socket order
                                                // For precise hit testing with inline params, we might need more logic.
                                                // For now, assume standard layout approximation.

                                                double inHeight = 0.0;
                                                for (final s
                                                    in fromNode.inputs) {
                                                  bool isConnected = nodeTree
                                                      .links
                                                      .any(
                                                        (l) =>
                                                            l.toNodeId ==
                                                                fromNode.id &&
                                                            l.toSocketId ==
                                                                s.id,
                                                      );
                                                  // Estimate height: if unconnected float/vector/int -> 44 (inline), else 24
                                                  bool showInline =
                                                      !isConnected &&
                                                      (s.type ==
                                                              SocketType
                                                                  .float ||
                                                          s.type ==
                                                              SocketType
                                                                  .integer ||
                                                          s.type ==
                                                              SocketType
                                                                  .vector ||
                                                          s.type ==
                                                              SocketType.color);
                                                  inHeight += showInline
                                                      ? 40.0
                                                      : 24.0;
                                                }
                                                if (fromNode
                                                    .inputs
                                                    .isNotEmpty) {
                                                  inHeight +=
                                                      12.0; // Padding between inputs/outputs
                                                }

                                                final start =
                                                    fromNode.position +
                                                    Offset(
                                                      180, // OLD WIDTH, visual update might change this
                                                      header +
                                                          padding +
                                                          inHeight +
                                                          (fromIndex *
                                                              spacing) +
                                                          10,
                                                    );
                                                final end =
                                                    toNode.position +
                                                    Offset(
                                                      12,
                                                      header +
                                                          padding +
                                                          (toIndex * spacing) +
                                                          20,
                                                    );

                                                for (int i = 0; i <= 10; i++) {
                                                  final t = i / 10.0;
                                                  final dist =
                                                      (end.dx - start.dx)
                                                          .abs() *
                                                      0.5;
                                                  final cp1 =
                                                      start + Offset(dist, 0);
                                                  final cp2 =
                                                      end - Offset(dist, 0);

                                                  final p1 = _lerp(
                                                    start,
                                                    cp1,
                                                    t,
                                                  );
                                                  final p2 = _lerp(cp1, cp2, t);
                                                  final p3 = _lerp(cp2, end, t);
                                                  final p4 = _lerp(p1, p2, t);
                                                  final p5 = _lerp(p2, p3, t);
                                                  final p = _lerp(p4, p5, t);

                                                  final d =
                                                      (p - localPos).distance;
                                                  if (d < minDistance) {
                                                    minDistance = d;
                                                    hoveredLink = link.id;
                                                  }
                                                }
                                              }

                                              _controller.setHoveredLink(
                                                hoveredLink,
                                              );
                                            },
                                            child: RepaintBoundary(
                                              child: CustomPaint(
                                                painter: _ConnectionPainter(
                                                  tree: nodeTree,
                                                  nodes: nodeTree.nodes,
                                                  controller: _controller,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        // 3. Nodes
                                        ...nodeTree.nodes.values.map((node) {
                                          return Positioned(
                                            left: node.position.dx,
                                            top: node.position.dy,
                                            child: _NodeWidget(
                                              key: ValueKey(node.id),
                                              node: node,
                                              tree: nodeTree,
                                            ),
                                          );
                                        }),
                                        // 4. Active Connection Drag
                                        Positioned.fill(
                                          child: IgnorePointer(
                                            ignoring:
                                                _controller
                                                    ._dragConnectionStart ==
                                                null,
                                            child: AnimatedBuilder(
                                              animation: _controller,
                                              builder: (context, child) {
                                                if (_controller
                                                        ._dragConnectionStart ==
                                                    null) {
                                                  return const SizedBox();
                                                }
                                                return CustomPaint(
                                                  painter: _DragConnectionPainter(
                                                    start: _controller
                                                        ._dragConnectionStart!,
                                                    end: _controller
                                                        ._dragConnectionCurrent!,
                                                    canvasKey: _canvasKey,
                                                    viewportTransform:
                                                        _controller
                                                            .viewportController
                                                            .value,
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                        ),
                                        // 5. Knife Tool Path
                                        Positioned.fill(
                                          child: IgnorePointer(
                                            ignoring:
                                                _controller.knifePath.isEmpty,
                                            child: AnimatedBuilder(
                                              animation: _controller,
                                              builder: (context, child) {
                                                if (_controller
                                                    .knifePath
                                                    .isEmpty) {
                                                  return const SizedBox();
                                                }
                                                return CustomPaint(
                                                  painter: _KnifePainter(
                                                    path: _controller.knifePath,
                                                  ),
                                                );
                                              },
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                right: 16,
                                bottom: 16,
                                child: FloatingActionButton(
                                  mini: true,
                                  heroTag:
                                      'reset_view_${widget.key.toString()}',
                                  child: const Icon(Icons.center_focus_strong),
                                  onPressed: () {
                                    _controller.viewportController.value =
                                        Matrix4.identity();
                                  },
                                ),
                              ),

                              // Toolbar Overlay
                              _buildToolbar(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Attribute Inspector REMOVED

                  // Search Palette Overlay
                  if (_isSearchPaletteVisible)
                    Positioned.fill(
                      child: NodeSearchPalette(
                        onNodeSelected: _onAddObject,
                        onDismiss: () =>
                            setState(() => _isSearchPaletteVisible = false),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Offset _lerp(Offset a, Offset b, double t) {
    return Offset(a.dx + (b.dx - a.dx) * t, a.dy + (b.dy - a.dy) * t);
  }

  void _handleKnifeCut() {
    final tree = widget.tree ?? context.read<NodeTree>();
    final undoManager = context.read<NodeUndoManager>();
    final knifePath = _controller.knifePath;
    if (knifePath.length < 2) return;

    final linksToRemove = <String>{};

    for (final link in tree.links) {
      final fromNode = tree.nodes[link.fromNodeId];
      final toNode = tree.nodes[link.toNodeId];
      if (fromNode == null || toNode == null) continue;

      // Approximate link path (Bezier)
      // Similar to _ConnectionPainter logic
      final fromSocketIndex = fromNode.outputs.indexWhere(
        (s) => s.id == link.fromSocketId,
      );
      final toSocketIndex = toNode.inputs.indexWhere(
        (s) => s.id == link.toSocketId,
      );
      if (fromSocketIndex == -1 || toSocketIndex == -1) continue;

      // Positions
      const double headerHeight = 40.0;
      const double socketSpacing = 24.0;
      const double initialPadding = 12.0;
      final double inputsHeight =
          fromNode.inputs.length * socketSpacing +
          (fromNode.inputs.isNotEmpty ? 20 : 0);

      final start =
          fromNode.position +
          Offset(
            168,
            headerHeight +
                initialPadding +
                inputsHeight +
                (fromSocketIndex * socketSpacing) +
                10,
          );
      final end =
          toNode.position +
          Offset(
            12,
            headerHeight +
                initialPadding +
                (toSocketIndex * socketSpacing) +
                20,
          );

      // Simple segment check: Start->Cp1->Cp2->End
      // A full Bezier intersection is expensive.
      // We'll subdivide the curve into straight segments and check intersection with knife segments.
      final List<Offset> curvePoints = [];
      final dist = (end.dx - start.dx).abs() * 0.5;
      final cp1 = start + Offset(dist, 0);
      final cp2 = end - Offset(dist, 0);

      for (int i = 0; i <= 10; i++) {
        final t = i / 10.0;
        final p1 = _lerp(start, cp1, t);
        final p2 = _lerp(cp1, cp2, t);
        final p3 = _lerp(cp2, end, t);
        final p4 = _lerp(p1, p2, t);
        final p5 = _lerp(p2, p3, t);
        curvePoints.add(_lerp(p4, p5, t));
      }

      // Check intersection
      bool intersected = false;
      for (int k = 0; k < knifePath.length - 1; k++) {
        final k1 = knifePath[k];
        final k2 = knifePath[k + 1];

        for (int c = 0; c < curvePoints.length - 1; c++) {
          final c1 = curvePoints[c];
          final c2 = curvePoints[c + 1];
          if (_segmentsIntersect(k1, k2, c1, c2)) {
            intersected = true;
            break;
          }
        }
        if (intersected) break;
      }

      if (intersected) {
        linksToRemove.add(link.id);
      }
    }

    for (final linkId in linksToRemove) {
      undoManager.execute(RemoveLinkCommand(tree, linkId));
    }
  }

  bool _segmentsIntersect(Offset p1, Offset p2, Offset p3, Offset p4) {
    // Standard segment intersection test
    final d =
        (p2.dx - p1.dx) * (p4.dy - p3.dy) - (p2.dy - p1.dy) * (p4.dx - p3.dx);
    if (d == 0) return false;
    final u =
        ((p3.dx - p1.dx) * (p4.dy - p3.dy) -
            (p3.dy - p1.dy) * (p4.dx - p3.dx)) /
        d;
    final v =
        ((p3.dx - p1.dx) * (p2.dy - p1.dy) -
            (p3.dy - p1.dy) * (p2.dx - p1.dx)) /
        d;
    return (u >= 0 && u <= 1) && (v >= 0 && v <= 1);
  }
}

class _KnifePainter extends CustomPainter {
  final List<Offset> path;
  _KnifePainter({required this.path});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.red
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    if (path.length > 1) {
      canvas.drawPoints(PointMode.polygon, path, paint);
    }
  }

  @override
  bool shouldRepaint(_KnifePainter oldDelegate) => true;
}

// --------------------------------------------------------------------------
// PAINTERS
// --------------------------------------------------------------------------

class _GridPainter extends CustomPainter {
  final TransformationController viewportTransform;

  _GridPainter({required this.viewportTransform})
    : super(repaint: viewportTransform);

  @override
  void paint(Canvas canvas, Size size) {
    final Paint gridPaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.05)
      ..strokeWidth = 1;

    // For now, simple spacing.
    const double spacing = 40.0;

    // Draw vertical
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    // Draw horizontal
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) => false;
}

class _ConnectionPainter extends CustomPainter {
  final NodeTree tree;
  final Map<String, GeometryNode> nodes;
  final NodeGraphController controller;

  _ConnectionPainter({
    required this.tree,
    required this.nodes,
    required this.controller,
  }) : super(repaint: controller);

  @override
  void paint(Canvas canvas, Size size) {
    final Paint linePaint = Paint()
      ..color = Colors.grey
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final Paint hoverPaint = Paint()
      ..color = Colors.white
      ..strokeWidth = 4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    for (final link in tree.links) {
      final isHovered = link.id == controller.hoveredLinkId;
      final paint = isHovered ? hoverPaint : linePaint;

      final fromNode = nodes[link.fromNodeId];
      final toNode = nodes[link.toNodeId];

      if (fromNode == null || toNode == null) {
        continue;
      }

      final fromSocketIndex = fromNode.outputs.indexWhere(
        (s) => s.id == link.fromSocketId,
      );
      final toSocketIndex = toNode.inputs.indexWhere(
        (s) => s.id == link.toSocketId,
      );

      if (fromSocketIndex == -1 || toSocketIndex == -1) {
        continue;
      }

      // Estimate positions
      const double headerHeight = 40.0;
      const double socketSpacing = 24.0;
      const double initialPadding = 12.0;

      final double inputsHeight =
          fromNode.inputs.length * socketSpacing +
          (fromNode.inputs.isNotEmpty ? 20 : 0);

      final Offset startPos =
          fromNode.position +
          Offset(
            180 - 12,
            headerHeight +
                initialPadding +
                inputsHeight +
                (fromSocketIndex * socketSpacing) +
                10,
          );

      final Offset endPos =
          toNode.position +
          Offset(
            12,
            headerHeight +
                initialPadding +
                (toSocketIndex * socketSpacing) +
                20,
          );

      _drawBezierCurve(canvas, startPos, endPos, paint);
    }
  }

  void _drawBezierCurve(Canvas canvas, Offset start, Offset end, Paint paint) {
    final Path path = Path();
    path.moveTo(start.dx, start.dy);

    final double dist = (end.dx - start.dx).abs();
    final double controlDist = dist * 0.5; // Control point distance

    final Offset cp1 = start + Offset(controlDist, 0);
    final Offset cp2 = end - Offset(controlDist, 0);

    path.cubicTo(cp1.dx, cp1.dy, cp2.dx, cp2.dy, end.dx, end.dy);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_ConnectionPainter oldDelegate) => true;
}

class _DragConnectionPainter extends CustomPainter {
  final Offset start;
  final Offset end;
  final GlobalKey canvasKey;
  final Matrix4 viewportTransform;

  _DragConnectionPainter({
    required this.start,
    required this.end,
    required this.canvasKey,
    required this.viewportTransform,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Start and End are Global positions.
    // The Canvas is in the Local space of the Stack inside InteractiveViewer.
    // We need to convert Global to Local.
    final RenderBox? renderBox =
        canvasKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) {
      return;
    }

    final Offset localStart = renderBox.globalToLocal(start);
    final Offset localEnd = renderBox.globalToLocal(end);

    final Paint paint = Paint()
      ..color = Colors.white
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Simple line for drag, or curve if preferred
    canvas.drawLine(localStart, localEnd, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

// --------------------------------------------------------------------------
// UI COMPONENTS
// --------------------------------------------------------------------------

class _NodeWidget extends StatefulWidget {
  final GeometryNode node;
  final NodeTree tree;
  const _NodeWidget({super.key, required this.node, required this.tree});

  @override
  State<_NodeWidget> createState() => _NodeWidgetState();
}

class _NodeWidgetState extends State<_NodeWidget> {
  Offset? _dragStartPos;

  @override
  Widget build(BuildContext context) {
    // Listen to SelectionManager
    final selectionManager = context.watch<SelectionManager>();
    final isSelected = selectionManager.selectedIds.contains(widget.node.id);

    // Listen to local tree for refresh
    final tree = context.watch<NodeTree>();
    final undoManager = context.read<NodeUndoManager>();
    final controller = context.read<NodeGraphController>();

    // Parent already wraps in Positioned, so return GestureDetector directly
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      // Use onTapDown for immediate response without gesture disambiguation wait
      onTapDown: (_) {
        debugPrint('DEBUG: onTapDown triggered for node ${widget.node.id}');
        final isMulti = HardwareKeyboard.instance.isShiftPressed;
        if (isMulti) {
          context.read<SelectionManager>().toggle(widget.node.id);
        } else {
          context.read<SelectionManager>().select(widget.node.id);
        }
        controller.selectNode(widget.node.id);
      },
      onPanStart: (details) {
        _dragStartPos = widget.node.position;
        // Also select on drag start
        if (!isSelected) {
          final isMulti = HardwareKeyboard.instance.isShiftPressed;
          if (isMulti) {
            context.read<SelectionManager>().toggle(widget.node.id);
          } else {
            context.read<SelectionManager>().select(widget.node.id);
          }
          // Legacy controller sync
          controller.selectNode(widget.node.id);
        }
      },
      onPanUpdate: (details) {
        final scale = controller.viewportController.value.getMaxScaleOnAxis();
        widget.node.position += details.delta / scale;
        tree.refresh();
      },
      onPanEnd: (details) {
        if (_dragStartPos != null && _dragStartPos != widget.node.position) {
          undoManager.execute(
            MoveNodeCommand(
              widget.tree,
              widget.node.id,
              _dragStartPos!,
              widget.node.position,
            ),
          );
        }
        _dragStartPos = null;
      },
      child: Container(
        width: 200, // Fixed width
        decoration: BoxDecoration(
          color: const Color(0xFF2B2D31),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected
                ? const Color(0xFFFFCC00)
                : Colors.black, // Orange highlight
            width: isSelected ? 2 : 1,
          ),
          boxShadow: isSelected
              ? [
                  const BoxShadow(
                    color: Color(0x40FFCC00),
                    blurRadius: 8,
                    spreadRadius: 2,
                  ),
                ]
              : [
                  const BoxShadow(
                    color: Colors.black45,
                    blurRadius: 6,
                    offset: Offset(4, 4),
                  ),
                ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Container(
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: _getNodeHeaderColor(widget.node),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(8),
                ),
              ),
              alignment: Alignment.centerLeft,
              child: Text(
                widget.node.name,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            // Body
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  // Inputs
                  ...widget.node.inputs.map((socket) {
                    return _SocketRow(
                      nodeId: widget.node.id,
                      socket: socket,
                      isInput: true,
                      isConnected: false, // In real app, check implementation
                      onChanged: () => tree.refresh(),
                    );
                  }),

                  if (widget.node.inputs.isNotEmpty &&
                      widget.node.outputs.isNotEmpty)
                    const Divider(color: Colors.white12, height: 16),

                  // Outputs
                  ...widget.node.outputs.map((socket) {
                    return _SocketRow(
                      nodeId: widget.node.id,
                      socket: socket,
                      isInput: false,
                      isConnected: false,
                      onChanged: () {},
                    );
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getNodeHeaderColor(GeometryNode node) {
    if (node is GroupOutputNode) {
      return const Color(0xFFB04040); // Output: Red/Rose
    }
    if (node is CubeNode) {
      return const Color(0xFF309080); // Geometry: Teal
    }
    if (node is TransformNode) {
      return const Color(0xFF309080); // Geometry: Teal
    }
    // Add other types as needed
    return const Color(0xFF406090); // Default/Function: Blue
  }
}

class _SocketRow extends StatelessWidget {
  final String nodeId;
  final NodeSocket socket;
  final bool isInput;
  final bool isConnected;
  final VoidCallback onChanged;

  const _SocketRow({
    required this.nodeId,
    required this.socket,
    required this.isInput,
    required this.isConnected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: isInput
                ? MainAxisAlignment.start
                : MainAxisAlignment.end,
            children: [
              // Input Dot
              if (isInput) ...[
                _SocketDot(nodeId: nodeId, socket: socket, isInput: true),
                const SizedBox(width: 8),
              ],

              // Label
              Flexible(
                child: Text(
                  socket.name,
                  textAlign: isInput ? TextAlign.left : TextAlign.right,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFE0E0E0), // Brighter Text
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

              // Output Dot
              if (!isInput) ...[
                const SizedBox(width: 8),
                _SocketDot(nodeId: nodeId, socket: socket, isInput: false),
              ],
            ],
          ),

          // Inline Parameter
          if (isInput &&
              !isConnected &&
              (socket.type == SocketType.float ||
                  socket.type == SocketType.integer ||
                  socket.type == SocketType.boolean ||
                  socket.type == SocketType.string ||
                  socket.type == SocketType.color ||
                  socket.type == SocketType.vector))
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 16, right: 4),
              child: _InlineParameterEditor(
                socket: socket,
                onChanged: onChanged,
              ),
            ),
        ],
      ),
    );
  }
}

class _InlineParameterEditor extends StatelessWidget {
  final NodeSocket socket;
  final VoidCallback onChanged;

  const _InlineParameterEditor({required this.socket, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    if (socket.type == SocketType.float) {
      return SizedBox(
        height: 22,
        child: _CompactNumberField(
          value: socket.value is double ? socket.value : 0.0,
          onChanged: (v) {
            socket.value = v;
            onChanged();
          },
        ),
      );
    } else if (socket.type == SocketType.integer) {
      return SizedBox(
        height: 22,
        child: _CompactNumberField(
          value: socket.value is int ? (socket.value as int).toDouble() : 0.0,
          isInteger: true,
          onChanged: (v) {
            socket.value = v.toInt();
            onChanged();
          },
        ),
      );
    } else if (socket.type == SocketType.boolean) {
      final val = socket.value is bool ? socket.value as bool : false;
      return SizedBox(
        height: 22,
        child: Row(
          children: [
            Checkbox(
              value: val,
              onChanged: (v) {
                socket.value = v ?? false;
                onChanged();
              },
              fillColor: WidgetStateProperty.all(const Color(0xFFCC66CC)),
            ),
            const Text(
              'True/False',
              style: TextStyle(color: Colors.white70, fontSize: 11),
            ),
          ],
        ),
      );
    } else if (socket.type == SocketType.string) {
      return Container(
        height: 22,
        decoration: BoxDecoration(
          color: const Color(0xFF404040),
          borderRadius: BorderRadius.circular(4),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: TextFormField(
          initialValue: socket.value is String ? socket.value as String : '',
          style: const TextStyle(color: Colors.white, fontSize: 12),
          decoration: const InputDecoration(
            border: InputBorder.none,
            isDense: true,
            contentPadding: EdgeInsets.only(bottom: 12),
          ),
          onChanged: (v) {
            socket.value = v;
            onChanged();
          },
        ),
      );
    } else if (socket.type == SocketType.color) {
      final color = socket.value is Color
          ? socket.value as Color
          : Colors.white;
      return GestureDetector(
        onTap: () {
          // Simplified color cycle for now
          final colors = [
            Colors.red,
            Colors.green,
            Colors.blue,
            Colors.yellow,
            Colors.white,
            Colors.black,
          ];
          final nextIndex = (colors.indexOf(color) + 1) % colors.length;
          socket.value = colors[nextIndex];
          onChanged();
        },
        child: Container(
          height: 22,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.white30),
          ),
          alignment: Alignment.center,
          child: Text(
            '#${color.toARGB32().toRadixString(16).toUpperCase().substring(2)}',
            style: TextStyle(
              color: color.computeLuminance() > 0.5
                  ? Colors.black
                  : Colors.white,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      );
    } else if (socket.type == SocketType.vector) {
      final v = socket.value is vector_math.Vector3
          ? socket.value
          : vector_math.Vector3.zero();
      return Column(
        children: [
          SizedBox(
            height: 22,
            child: Row(
              children: [
                _AxisLabel('X', const Color(0xFFFF5050)), // Red
                Expanded(
                  child: _CompactNumberField(
                    value: v.x,
                    onChanged: (val) {
                      socket.value = vector_math.Vector3(val, v.y, v.z);
                      onChanged();
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 22,
            child: Row(
              children: [
                _AxisLabel('Y', const Color(0xFF60C060)), // Green
                Expanded(
                  child: _CompactNumberField(
                    value: v.y,
                    onChanged: (val) {
                      socket.value = vector_math.Vector3(v.x, val, v.z);
                      onChanged();
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 22,
            child: Row(
              children: [
                _AxisLabel('Z', const Color(0xFF5090FF)), // Blue
                Expanded(
                  child: _CompactNumberField(
                    value: v.z,
                    onChanged: (val) {
                      socket.value = vector_math.Vector3(v.x, v.y, val);
                      onChanged();
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    } else if (socket.type == SocketType.rotation && socket.isInput) {
      // Rotation (Quaternion XYZW)
      final quat = socket.value is vector_math.Quaternion
          ? (socket.value as vector_math.Quaternion)
          : vector_math.Quaternion.identity();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: Text(
              socket.name,
              style: const TextStyle(color: Colors.white70, fontSize: 10),
            ),
          ),
          SizedBox(
            height: 20,
            child: Row(
              children: [
                _AxisLabel('X', const Color(0xFFFF5050)),
                Expanded(
                  child: _CompactNumberField(
                    value: quat.x,
                    onChanged: (val) {
                      socket.value = vector_math.Quaternion(
                        val,
                        quat.y,
                        quat.z,
                        quat.w,
                      );
                      onChanged();
                    },
                  ),
                ),
                const SizedBox(width: 4),
                _AxisLabel('Y', const Color(0xFF60C060)),
                Expanded(
                  child: _CompactNumberField(
                    value: quat.y,
                    onChanged: (val) {
                      socket.value = vector_math.Quaternion(
                        quat.x,
                        val,
                        quat.z,
                        quat.w,
                      );
                      onChanged();
                    },
                  ),
                ),
                const SizedBox(width: 4),
                _AxisLabel('Z', const Color(0xFF5090FF)),
                Expanded(
                  child: _CompactNumberField(
                    value: quat.z,
                    onChanged: (val) {
                      socket.value = vector_math.Quaternion(
                        quat.x,
                        quat.y,
                        val,
                        quat.w,
                      );
                      onChanged();
                    },
                  ),
                ),
                const SizedBox(width: 4),
                _AxisLabel('W', const Color(0xFFE0E0E0)),
                Expanded(
                  child: _CompactNumberField(
                    value: quat.w,
                    onChanged: (val) {
                      socket.value = vector_math.Quaternion(
                        quat.x,
                        quat.y,
                        quat.z,
                        val,
                      );
                      onChanged();
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    // Vector Socket (XYZ Fields)
    if (socket.type == SocketType.vector) {
      final Vector3 val = (socket.value is Vector3)
          ? socket.value
          : Vector3.zero();

      Widget buildAxisField(
        String label,
        double val,
        ValueChanged<double> onChanged,
      ) {
        return Row(
          children: [
            _AxisLabel(
              label,
              label == 'X'
                  ? Colors.red
                  : (label == 'Y' ? Colors.green : Colors.blue),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: _CompactNumberField(value: val, onChanged: onChanged),
            ),
          ],
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildAxisField('X', val.x, (v) {
            val.x = v;
            socket.value = val;
            onChanged();
          }),
          const SizedBox(height: 2),
          buildAxisField('Y', val.y, (v) {
            val.y = v;
            socket.value = val;
            onChanged();
          }),
          const SizedBox(height: 2),
          buildAxisField('Z', val.z, (v) {
            val.z = v;
            socket.value = val;
            onChanged();
          }),
        ],
      );
    }

    return const SizedBox();
  }
}

class _AxisLabel extends StatelessWidget {
  final String label;
  final Color color;
  const _AxisLabel(this.label, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      alignment: Alignment.centerLeft,
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _CompactNumberField extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;
  final bool isInteger;

  const _CompactNumberField({
    required this.value,
    required this.onChanged,
    this.isInteger = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF505050), // Standard Blender Field Grey
        borderRadius: BorderRadius.circular(12), // Rounded corners
      ),
      child: TextFormField(
        initialValue: isInteger ? value.toInt().toString() : value.toString(),
        style: const TextStyle(color: Colors.white, fontSize: 12),
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 0,
          ),
          isDense: true,
          border: InputBorder.none,
          suffixIcon: const Icon(
            Icons.code,
            size: 10,
            color: Colors.white30,
          ), // Little indicator
          suffixIconConstraints: const BoxConstraints(
            maxHeight: 12,
            maxWidth: 20,
          ),
        ),
        keyboardType: TextInputType.number,
        onChanged: (val) {
          final d = double.tryParse(val);
          if (d != null) onChanged(d);
        },
      ),
    );
  }
}

class _SocketDot extends StatelessWidget {
  final String nodeId;
  final NodeSocket socket;
  final bool isInput;

  const _SocketDot({
    required this.nodeId,
    required this.socket,
    required this.isInput,
  });

  @override
  Widget build(BuildContext context) {
    final tree = context.read<NodeTree>();
    bool isConnected = false;
    NodeLink? existingLink;

    if (isInput) {
      // Find the link connected to this input socket
      try {
        existingLink = tree.links.firstWhere(
          (l) => l.toNodeId == nodeId && l.toSocketId == socket.id,
        );
        isConnected = true;
      } catch (_) {
        isConnected = false;
      }
    }

    Color color;
    switch (socket.type) {
      case SocketType.geometry:
        color = const Color(0xFF00D6A3); // Teal
        break;
      case SocketType.vector:
        color = const Color(0xFF6363C7); // Purple
        break;
      case SocketType.rotation:
        color = const Color(0xFFD65CE5); // Pink
        break;
      case SocketType.float:
        color = const Color(0xFFA1A1A1); // Grey
        break;
      case SocketType.boolean:
        color = const Color(0xFFCC66CC); // Pinkish Purple
        break;
      case SocketType.string:
        color = const Color(0xFFE5B85C); // Light Orange/Sand
        break;
      case SocketType.object:
      case SocketType.collection:
        color = const Color(0xFFDDDDDD); // White/Light Grey
        break;
      case SocketType.instances:
        color = const Color(0xFFE88540); // Orange
        break;
      case SocketType.points:
        color = const Color(0xFF00D6A3); // Teal (Same as Geo usually)
        break;
      case SocketType.matrix:
        color = const Color(0xFFE8D540); // Yellow/Amber
        break;
      case SocketType.color:
        color = const Color(0xFFE8D540); // Yellow
        break;
      case SocketType.image:
        color = const Color(0xFF8D58AD); // Violet
        break;
      case SocketType.integer:
        color = const Color(0xFF509950); // Green
        break;
      case SocketType.material:
        color = const Color(0xFFE08080); // Salmon/Pink
        break;
    }

    final dotWidget = Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.black, width: 2),
      ),
    );

    // If Input, logic depends on connection state
    if (isInput) {
      // If connected, allow Drag-to-Disconnect (Relocate)
      if (isConnected && existingLink != null) {
        return Draggable<_SocketConnectionData>(
          data: _SocketConnectionData(
            nodeId: existingLink.fromNodeId,
            socketId: existingLink.fromSocketId,
            // We assume socketType is compatible, or look up source node if needed.
            // For dragging, type matching usually checks source type.
            socketType: socket.type,
          ),
          feedback: Transform.scale(scale: 1.2, child: dotWidget),
          childWhenDragging: Container(
            // Visual indication that link is being moved?
            // Maybe empty dot or dimmed.
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.3),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white30, width: 2),
            ),
          ),
          onDragStarted: () {
            // Disconnect immediately on start
            final undoManager = context.read<NodeUndoManager>();
            undoManager.execute(RemoveLinkCommand(tree, existingLink!.id));

            // Start drag visual from the SOURCE of the old link
            final rb = context.findRenderObject() as RenderBox;
            final position = rb.localToGlobal(Offset(6, 6));

            // We need to tell controller we are dragging from the SOURCE
            context.read<NodeGraphController>().startConnectionDrag(
              existingLink.fromNodeId,
              existingLink.fromSocketId,
              false, // source is an output
              position,
            );
          },
          onDragUpdate: (details) {
            context.read<NodeGraphController>().updateConnectionDrag(
              details.globalPosition,
            );
          },
          onDragEnd: (details) {
            context.read<NodeGraphController>().endConnectionDrag();
          },
          // Still accept drops to replace!
          child: DragTarget<_SocketConnectionData>(
            builder: (context, candidateData, rejectedData) {
              return dotWidget;
            },
            onWillAcceptWithDetails: (details) {
              final data = details.data;
              if (data.nodeId == nodeId) return false;
              return true;
            },
            onAcceptWithDetails: (details) {
              // Same accept logic as empty input
              final data = details.data;
              final undoManager = context.read<NodeUndoManager>();
              undoManager.execute(
                AddLinkCommand(
                  tree,
                  fromNodeId: data.nodeId,
                  fromSocketId: data.socketId,
                  toNodeId: nodeId,
                  toSocketId: socket.id,
                ),
              );
            },
          ),
        );
      }

      // If Disconnected Input, just a Drop Target
      return DragTarget<_SocketConnectionData>(
        builder: (context, candidateData, rejectedData) {
          final isHovering = candidateData.isNotEmpty;
          return Container(
            padding: const EdgeInsets.all(4),
            decoration: isHovering
                ? BoxDecoration(
                    color: color.withValues(alpha: 0.3),
                    shape: BoxShape.circle,
                  )
                : null,
            child: dotWidget,
          );
        },
        onWillAcceptWithDetails: (details) {
          final data = details.data;
          if (data.nodeId == nodeId) {
            return false;
          }
          // Strict type mismatch logic here if needed
          // if (data.socketType != socket.type) return false;
          return true;
        },
        onAcceptWithDetails: (details) {
          final data = details.data;
          final tree = context.read<NodeTree>();
          final undoManager = context.read<NodeUndoManager>();

          undoManager.execute(
            AddLinkCommand(
              tree,
              fromNodeId: data.nodeId,
              fromSocketId: data.socketId,
              toNodeId: nodeId,
              toSocketId: socket.id,
            ),
          );
        },
      );
    }

    // If Output, it's a Drag Source
    return Draggable<_SocketConnectionData>(
      data: _SocketConnectionData(
        nodeId: nodeId,
        socketId: socket.id,
        socketType: socket.type,
      ),
      feedback: Transform.scale(scale: 1.2, child: dotWidget),
      childWhenDragging: dotWidget,
      onDragStarted: () {
        final rb = context.findRenderObject() as RenderBox;
        final position = rb.localToGlobal(Offset(6, 6)); // Center
        context.read<NodeGraphController>().startConnectionDrag(
          nodeId,
          socket.id,
          isInput,
          position,
        );
      },
      onDragUpdate: (details) {
        context.read<NodeGraphController>().updateConnectionDrag(
          details.globalPosition,
        );
      },
      onDragEnd: (details) {
        context.read<NodeGraphController>().endConnectionDrag();
      },
      child: dotWidget,
    );
  }
}

class _SocketConnectionData {
  final String nodeId;
  final String socketId;
  final SocketType socketType;

  _SocketConnectionData({
    required this.nodeId,
    required this.socketId,
    required this.socketType,
  });
}

class _ShowSearchIntent extends Intent {
  const _ShowSearchIntent();
}

class _UndoIntent extends Intent {
  const _UndoIntent();
}

class _DeleteNodeIntent extends Intent {
  const _DeleteNodeIntent();
}

class _DuplicateNodeIntent extends Intent {
  const _DuplicateNodeIntent();
}

class _RedoIntent extends Intent {}

class NodeSearchPalette extends StatefulWidget {
  final ValueChanged<GeometryNode> onNodeSelected;
  final VoidCallback onDismiss;

  const NodeSearchPalette({
    super.key,
    required this.onNodeSelected,
    required this.onDismiss,
  });

  @override
  State<NodeSearchPalette> createState() => _NodeSearchPaletteState();
}

class _NodeSearchPaletteState extends State<NodeSearchPalette> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  final Map<String, GeometryNode Function()> _nodeRegistry = {
    // Geometry
    'Cube': () => CubeNode(),
    // 'UV Sphere': () => UVSphereNode(), // Not implemented yet
    'Transform Geometry': () => TransformNode(),
    // 'Set Position': () => SetPositionNode(),

    // Inputs
    // 'Value': () => InputValueNode(),
    // 'Vector': () => InputVectorNode(),
    // 'Scene Time': () => SceneTimeNode(),

    // Math
    // 'Math': () => MathNode(),
    // 'Vector Math': () => VectorMathNode(),

    // System
    'Group Input': () =>
        GroupInputNode(), // Ensure GroupInputNode exists or comment out
    'Group Output': () => GroupOutputNode(),
  };

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filteredNodes = _nodeRegistry.keys
        .where((key) => key.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    return GestureDetector(
      onTap: widget.onDismiss,
      child: Container(
        color: Colors.black54,
        alignment: Alignment.center,
        child: GestureDetector(
          onTap: () {}, // Consume taps
          child: Container(
            width: 300,
            height: 400,
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E1E),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.white24),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black54,
                  blurRadius: 16,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: TextField(
                    controller: _searchController,
                    autofocus: true,
                    style: const TextStyle(color: Colors.white),
                    decoration: const InputDecoration(
                      hintText: 'Search Nodes...',
                      hintStyle: TextStyle(color: Colors.white54),
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.search, color: Colors.white54),
                      filled: true,
                      fillColor: Color(0xFF2B2B2B),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: filteredNodes.length,
                    itemBuilder: (context, index) {
                      final name = filteredNodes[index];
                      return ListTile(
                        title: Text(
                          name,
                          style: const TextStyle(color: Colors.white),
                        ),
                        hoverColor: Colors.white10,
                        onTap: () {
                          final nodeFactory = _nodeRegistry[name];
                          if (nodeFactory != null) {
                            widget.onNodeSelected(nodeFactory());
                          }
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
