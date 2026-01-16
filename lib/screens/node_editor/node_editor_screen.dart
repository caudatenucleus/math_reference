import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../widgets/interactive_graph.dart';
import 'node_model.dart';

class NodeEditorScreen extends StatefulWidget {
  final List<MathNode>? initialNodes;

  const NodeEditorScreen({super.key, this.initialNodes});

  @override
  State<NodeEditorScreen> createState() => _NodeEditorScreenState();
}

class _NodeEditorScreenState extends State<NodeEditorScreen> {
  List<MathNode> _nodes = [];
  Offset _canvasOffset = Offset.zero;
  String? _selectedNodeId;

  // Key for the canvas stack to map global coordinates to local
  final GlobalKey _canvasKey = GlobalKey();

  // For dragging nodes
  String? _draggingNodeId;

  // For dragging connections
  String? _connectionSourceId; // The node ID we are dragging FROM
  Offset?
  _tempConnectionCurrent; // Where the finger is currently, in Canvas World Coordinates

  @override
  void initState() {
    super.initState();
    if (widget.initialNodes != null) {
      _nodes = widget.initialNodes!;
    } else {
      // Default setup
      final xNode = MathNode(
        id: '1',
        type: NodeType.variableX,
        position: const Offset(100, 300),
        color: Colors.teal,
        showInGraph: false,
      );
      final outNode = MathNode(
        id: '2',
        type: NodeType.sin,
        position: const Offset(300, 300),
        color: Colors.purpleAccent,
        showInGraph: true, // Default visible
      );
      outNode.inputs[0] = xNode.id;
      _nodes = [xNode, outNode];
      _selectedNodeId = outNode.id;
    }
  }

  void _addNode(NodeType type) {
    setState(() {
      final id = DateTime.now().millisecondsSinceEpoch.toString();
      final pos = const Offset(200, 300) - _canvasOffset;

      // Default colors based on type
      Color defaultColor = Colors.grey;
      if (type == NodeType.sin || type == NodeType.cos) {
        defaultColor = Colors.purpleAccent;
      } else if (type == NodeType.variableX) {
        defaultColor = Colors.teal;
      } else if (type == NodeType.add || type == NodeType.multiply) {
        defaultColor = Colors.orange;
      }

      _nodes.add(
        MathNode(
          id: id,
          type: type,
          position: pos,
          color: defaultColor,
          showInGraph: true,
        ),
      );
      _selectedNodeId = id;
    });
  }

  void _deleteNode(String id) {
    setState(() {
      _nodes.removeWhere((n) => n.id == id);
      // Remove connections pointing to this node
      for (final n in _nodes) {
        if (n.inputs[0] == id) n.inputs[0] = null;
        if (n.inputs[1] == id) n.inputs[1] = null;
      }
      if (_selectedNodeId == id) {
        _selectedNodeId = _nodes.isNotEmpty ? _nodes.last.id : null;
      }
    });
  }

  void _showHelp() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2C2C2C),
        title: const Text("How to Use", style: TextStyle(color: Colors.white)),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "• Drag nodes to move them.",
              style: TextStyle(color: Colors.white70),
            ),
            SizedBox(height: 8),
            Text(
              "• Drag from the Right Dot (Output) to the Left Dot (Input) to connect.",
              style: TextStyle(color: Colors.white70),
            ),
            SizedBox(height: 8),
            Text(
              "• Tap the 'Eye' icon on a node to show/hide it in the graph.",
              style: TextStyle(color: Colors.white70),
            ),
            SizedBox(height: 8),
            Text(
              "• Tap a node to select it and edit its properties (Color, Thickness).",
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Got it"),
          ),
        ],
      ),
    );
  }

  // --- Connection Logic ---

  void _startConnectionDrag(String sourceNodeId, Offset globalPos) {
    _connectionSourceId = sourceNodeId;
    _updateConnectionDrag(globalPos);
  }

  void _updateConnectionDrag(Offset globalPos) {
    final RenderBox? renderBox =
        _canvasKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox != null) {
      final localPos = renderBox.globalToLocal(globalPos);
      setState(() {
        _tempConnectionCurrent = localPos - _canvasOffset;
      });
    }
  }

  void _endConnectionDrag() {
    if (_connectionSourceId == null || _tempConnectionCurrent == null) {
      _resetConnectionState();
      return;
    }

    final dropPos = _tempConnectionCurrent!;
    const double hitRadius = 40.0;

    bool connected = false;

    for (final node in _nodes) {
      if (node.id == _connectionSourceId) continue;

      for (int i = 0; i < node.inputCount; i++) {
        final inputPos = node.position + _getInputOffset(node, i);
        if ((dropPos - inputPos).distance < hitRadius) {
          setState(() {
            node.inputs[i] = _connectionSourceId;
          });
          connected = true;
          break;
        }
      }
      if (connected) break;
    }

    _resetConnectionState();
  }

  void _resetConnectionState() {
    setState(() {
      _connectionSourceId = null;
      _tempConnectionCurrent = null;
    });
  }

  Offset _getInputOffset(MathNode node, int index) {
    return Offset(0, 46.0 + index * 24.0);
  }

  Offset _getOutputOffset(MathNode node) {
    return const Offset(110, 46);
  }

  @override
  Widget build(BuildContext context) {
    // Gather all visible functions
    final visibleNodes = _nodes.where((n) => n.showInGraph).toList();

    return Scaffold(
      backgroundColor: const Color(0xFF121212),
      appBar: AppBar(
        title: const Text('Node Formula Editor'),
        backgroundColor: const Color(0xFF1E1E1E),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: _showHelp,
          ),
        ],
      ),
      body: Column(
        children: [
          // 1. Graph Preview
          Container(
            height: 220,
            color: Colors.black,
            child: InteractiveGraph(
              objects: visibleNodes.map((node) {
                return GraphFunction(
                  function: (x) {
                    try {
                      return GraphEvaluator.evaluate(_nodes, node.id, x);
                    } catch (e) {
                      return double.nan;
                    }
                  },
                  color: node.color,
                  strokeWidth: node.strokeWidth,
                );
              }).toList(),
            ),
          ),

          // 2. Editor Canvas
          Expanded(
            child: ClipRect(
              child: GestureDetector(
                onPanUpdate: (details) {
                  setState(() => _canvasOffset += details.delta);
                },
                onTap: () {
                  // Deselect if tapping background
                  setState(() => _selectedNodeId = null);
                },
                child: Container(
                  color: const Color(0xFF1E1E1E),
                  child: Stack(
                    key: _canvasKey,
                    clipBehavior: Clip.none,
                    children: [
                      // Background Grid
                      Positioned.fill(
                        child: CustomPaint(
                          painter: GridPainter(offset: _canvasOffset),
                        ),
                      ),

                      // Connections
                      Positioned.fill(
                        child: CustomPaint(
                          painter: NodeLinkPainter(
                            nodes: _nodes,
                            offset: _canvasOffset,
                            tempStart: _connectionSourceId != null
                                ? (() {
                                    final n = _nodes.firstWhere(
                                      (n) => n.id == _connectionSourceId,
                                    );
                                    return n.position + _getOutputOffset(n);
                                  })()
                                : null,
                            tempEnd: _tempConnectionCurrent,
                          ),
                        ),
                      ),

                      // Nodes
                      ..._nodes.map((node) {
                        return Positioned(
                          left: node.position.dx + _canvasOffset.dx,
                          top: node.position.dy + _canvasOffset.dy,
                          child: _buildNodeWidget(node),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // 3. Toolbar (or Properties if Selected)
          if (_selectedNodeId != null &&
              _nodes.any((n) => n.id == _selectedNodeId))
            _buildPropertiesPanel(
              _nodes.firstWhere((n) => n.id == _selectedNodeId),
            )
          else
            _buildToolbar(),
        ],
      ),
    );
  }

  Widget _buildToolbar() {
    return Container(
      height: 80,
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: const BoxDecoration(
        color: Color(0xFF252525),
        border: Border(top: BorderSide(color: Colors.white10)),
      ),
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        children: [
          _toolGroup("Input", [NodeType.variableX, NodeType.constant]),
          const VerticalDivider(color: Colors.white24, width: 20),
          _toolGroup("Math", [
            NodeType.add,
            NodeType.subtract,
            NodeType.multiply,
            NodeType.divide,
            NodeType.power,
          ]),
          const VerticalDivider(color: Colors.white24, width: 20),
          _toolGroup("Trig", [NodeType.sin, NodeType.cos, NodeType.exp]),
        ],
      ),
    );
  }

  Widget _buildPropertiesPanel(MathNode node) {
    return Container(
      height: (node.type == NodeType.sin || node.type == NodeType.cos)
          ? 280
          : 120,
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Color(0xFF252525),
        border: Border(top: BorderSide(color: AppTheme.accentCyan, width: 2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Info / Delete
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Properties: ${node.displayName}",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
                onPressed: () => _deleteNode(node.id),
                icon: const Icon(Icons.delete, size: 16),
                label: const Text("Delete"),
              ),
            ],
          ),
          const VerticalDivider(color: Colors.white24, width: 32),

          // Color Picker (Simple presets)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Color",
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Row(
                  children:
                      [
                        Colors.teal,
                        Colors.purpleAccent,
                        Colors.orange,
                        Colors.red,
                        Colors.blue,
                        Colors.green,
                      ].map((c) {
                        return GestureDetector(
                          onTap: () => setState(() => node.color = c),
                          child: Container(
                            margin: const EdgeInsets.only(right: 8),
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: c,
                              shape: BoxShape.circle,
                              border: node.color == c
                                  ? Border.all(color: Colors.white, width: 2)
                                  : null,
                            ),
                          ),
                        );
                      }).toList(),
                ),
              ],
            ),
          ),

          // Thickness
          SizedBox(
            width: 150,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Thickness: ${node.strokeWidth.toStringAsFixed(1)}",
                  style: const TextStyle(color: Colors.white70, fontSize: 12),
                ),
                Slider(
                  value: node.strokeWidth,
                  min: 0.5,
                  max: 10.0,
                  activeColor: node.color,
                  onChanged: (v) => setState(() => node.strokeWidth = v),
                ),
                if (node.type == NodeType.sin || node.type == NodeType.cos) ...[
                  const Divider(color: Colors.white24, height: 16),
                  Text(
                    "Amplitude: ${node.amplitude.toStringAsFixed(1)}",
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  Slider(
                    value: node.amplitude,
                    min: 0.1,
                    max: 5.0,
                    activeColor: node.color,
                    onChanged: (v) => setState(() => node.amplitude = v),
                  ),
                  Text(
                    "Frequency: ${node.frequency.toStringAsFixed(1)}",
                    style: const TextStyle(color: Colors.white70, fontSize: 12),
                  ),
                  Slider(
                    value: node.frequency,
                    min: 0.1,
                    max: 5.0,
                    activeColor: node.color,
                    onChanged: (v) => setState(() => node.frequency = v),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _toolGroup(String label, List<NodeType> types) {
    return Row(children: types.map((t) => _toolBtn(t)).toList());
  }

  Widget _toolBtn(NodeType type) {
    String label = "";
    switch (type) {
      case NodeType.variableX:
        label = "x";
        break;
      case NodeType.constant:
        label = "123";
        break;
      case NodeType.add:
        label = "+";
        break;
      case NodeType.subtract:
        label = "-";
        break;
      case NodeType.multiply:
        label = "×";
        break;
      case NodeType.divide:
        label = "÷";
        break;
      case NodeType.power:
        label = "^";
        break;
      case NodeType.sin:
        label = "sin";
        break;
      case NodeType.cos:
        label = "cos";
        break;
      case NodeType.exp:
        label = "exp";
        break;
      case NodeType.integrate:
        label = "∫";
        break;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Tooltip(
        message: type.toString().split('.').last,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF333333),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 0),
            minimumSize: const Size(48, 48),
          ),
          onPressed: () => _addNode(type),
          child: Text(
            label,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget _buildNodeWidget(MathNode node) {
    final isSelected = node.id == _selectedNodeId;

    // Header color matches the visible graph color
    final headerColor = node.color.withValues(alpha: 0.8);

    return GestureDetector(
      onPanStart: (_) => _draggingNodeId = node.id,
      onPanUpdate: (d) {
        if (_draggingNodeId == node.id) {
          setState(() {
            node.position += d.delta;
          });
        }
      },
      onPanEnd: (_) => _draggingNodeId = null,
      onTap: () => setState(() => _selectedNodeId = node.id),
      child: Container(
        width: 120,
        decoration: BoxDecoration(
          color: const Color(0xFF2C2C2C),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? Colors.white : Colors.transparent,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.5),
              blurRadius: 8,
              offset: const Offset(2, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              height: 28,
              decoration: BoxDecoration(
                color: headerColor,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(8),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 4),
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 4),
                    child: Text(
                      node.displayName,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  // Eye Toggle
                  GestureDetector(
                    onTap: () =>
                        setState(() => node.showInGraph = !node.showInGraph),
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: Icon(
                        node.showInGraph
                            ? Icons.visibility
                            : Icons.visibility_off,
                        size: 16,
                        color: Colors.white70,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Body
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Imports (Left side)
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: List.generate(node.inputCount, (i) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Row(
                          children: [
                            Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                color: node.inputs[i] != null
                                    ? AppTheme.accentCyan
                                    : Colors.grey,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white38,
                                  width: 1,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ),

                  const Spacer(),

                  // Content (Middle)
                  if (node.type == NodeType.constant)
                    SizedBox(
                      width: 50,
                      height: 24,
                      child: TextField(
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white,
                        ),
                        decoration: const InputDecoration(
                          contentPadding: EdgeInsets.only(bottom: 12),
                          isDense: true,
                          border: InputBorder.none,
                        ),
                        controller:
                            TextEditingController(text: node.value.toString())
                              ..selection = TextSelection.collapsed(
                                offset: node.value.toString().length,
                              ),
                        keyboardType: TextInputType.number,
                        onSubmitted: (v) {
                          setState(
                            () => node.value = double.tryParse(v) ?? node.value,
                          );
                        },
                      ),
                    ),

                  const Spacer(),

                  // Output (Right side)
                  Listener(
                    onPointerDown: (event) {
                      _startConnectionDrag(node.id, event.position);
                    },
                    onPointerMove: (event) {
                      _updateConnectionDrag(event.position);
                    },
                    onPointerUp: (event) {
                      _endConnectionDrag();
                    },
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: node.color, // Output matches node color
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GridPainter extends CustomPainter {
  final Offset offset;

  GridPainter({required this.offset});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white10
      ..strokeWidth = 1;

    const double gridSize = 20.0;
    final double startX = offset.dx % gridSize;
    final double startY = offset.dy % gridSize;

    for (double x = startX - gridSize; x < size.width; x += gridSize) {
      for (double y = startY - gridSize; y < size.height; y += gridSize) {
        canvas.drawCircle(Offset(x, y), 1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant GridPainter oldDelegate) =>
      oldDelegate.offset != offset;
}

class NodeLinkPainter extends CustomPainter {
  final List<MathNode> nodes;
  final Offset offset;
  final Offset? tempStart;
  final Offset? tempEnd;

  NodeLinkPainter({
    required this.nodes,
    required this.offset,
    this.tempStart,
    this.tempEnd,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors
          .white24 // Dimmer base lines
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    // Draw existing links
    for (final node in nodes) {
      for (int i = 0; i < node.inputCount; i++) {
        final sourceId = node.inputs[i];
        if (sourceId != null) {
          final source = nodes.firstWhere(
            (n) => n.id == sourceId,
            orElse: () => node,
          );
          if (source == node) continue;

          final start = source.position + const Offset(110, 46);
          final end = node.position + Offset(0, 46.0 + i * 24.0);

          _drawCurve(canvas, start + offset, end + offset, paint);
        }
      }
    }

    // Draw Temp Link
    if (tempStart != null && tempEnd != null) {
      final activePaint = Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3;

      _drawCurve(canvas, tempStart! + offset, tempEnd! + offset, activePaint);
    }
  }

  void _drawCurve(Canvas canvas, Offset start, Offset end, Paint paint) {
    final path = Path();
    path.moveTo(start.dx, start.dy);

    final cx1 = start.dx + (end.dx - start.dx) / 2;
    final cx2 = end.dx - (end.dx - start.dx) / 2;

    path.cubicTo(cx1, start.dy, cx2, end.dy, end.dx, end.dy);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant NodeLinkPainter oldDelegate) => true;
}
