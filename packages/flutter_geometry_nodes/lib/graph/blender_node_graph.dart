import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_geometry_nodes/core/geometry_context.dart';
import 'package:flutter_geometry_nodes/core/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';
import '../ui/node_search_palette.dart';

import '../core/concrete_nodes.dart';
import 'package:vector_math/vector_math_64.dart' hide Colors;

class BlenderNodeGraph extends StatefulWidget {
  final Function(String lininCode) onGraphChanged;
  final Function(NodeSocket source, NodeSocket target)? onConnect;
  final Function(GeometryNode?)? onSelectionChanged;
  final Function(GeoMesh)? onMeshEvaluated;

  const BlenderNodeGraph({
    super.key,
    required this.onGraphChanged,
    this.onConnect,
    this.onSelectionChanged,
    this.onMeshEvaluated,
  });

  @override
  State<BlenderNodeGraph> createState() => BlenderNodeGraphState();
}

class BlenderNodeGraphState extends State<BlenderNodeGraph> {
  final List<GeometryNode> _nodes = [];
  final List<NodeLink> _links = [];

  // Interaction State
  NodeSocket? _draggingSocket;
  Offset? _dragPosition;
  Offset? _dragStart;
  final Set<GeometryNode> _selectedNodes = {};

  // Box Selection
  Offset? _boxSelectionStart;
  Offset? _boxSelectionEnd;
  bool _isBoxSelecting = false;

  @override
  void initState() {
    super.initState();
    if (_nodes.isEmpty) {
      _initDefaultGraph();
    }
  }

  // --- Public API for Shell ---
  void selectNodes(Set<String> nodeIds) {
    if (!mounted) return;
    setState(() {
      _selectedNodes.clear();
      for (final node in _nodes) {
        if (nodeIds.contains(node.name)) {
          // Using name as ID for now
          _selectedNodes.add(node);
        }
      }
    });
  }

  void updateNodeValue(String nodeId, String socketId, dynamic value) {
    // Only update if it comes from external source (Properties Panel)
    // Avoid double-update loops if possible
    setState(() {
      try {
        final node = _nodes.firstWhere((n) => n.id == nodeId);
        final socket = node.inputs.firstWhere((s) => s.id == socketId);
        socket.value = value;
        _notifyGraphChange("${node.name}.$socketId = $value");
      } catch (_) {}
    });
  }

  void showAddNodePalette([Size? explicitSize]) {
    Size size = MediaQuery.of(context).size;
    if (explicitSize != null) {
      size = explicitSize;
    } else {
      final RenderObject? renderObj = context.findRenderObject();
      if (renderObj is RenderBox && renderObj.hasSize) {
        size = renderObj.size;
      }
    }

    final center = Offset(size.width / 2 - 75, size.height / 2 - 25);

    showDialog(
      context: context,
      barrierColor: Colors.transparent,
      builder: (context) => NodeSearchPalette(
        onNodeSelected: (node) {
          Navigator.pop(context);
          setState(() {
            node.position = center;
            _nodes.add(node);
            _notifyGraphChange("Added Node ${node.name}");
          });
        },
      ),
    );
  }

  @visibleForTesting
  void testAddNode(GeometryNode node) {
    setState(() {
      _nodes.add(node);
      _notifyGraphChange("Added Test Node ${node.name}");
    });
  }

  // --- Internals ---

  void _initDefaultGraph() {
    final cube = CubeNode()..position = const Offset(100, 300);
    final output = GroupOutputNode()..position = const Offset(500, 300);

    setState(() {
      _nodes.add(cube);
      _nodes.add(output);

      // Auto-connect
      if (cube.outputs.isNotEmpty && output.inputs.isNotEmpty) {
        _links.add(NodeLink(
          fromNodeId: cube.id,
          fromSocketId: cube.outputs.first.id,
          toNodeId: output.id,
          toSocketId: output.inputs.first.id,
        ));
      }
    });

    Future.microtask(() {
      if (mounted) _notifyGraphChange("Init Default Graph");
    });
  }

  void _notifyGraphChange(String changeDescription) {
    widget.onGraphChanged(changeDescription);
    // Trigger Evaluation
    _evaluateGraph();
  }

  Future<void> _evaluateGraph() async {
    try {
      final outputNode = _nodes.firstWhere((n) => n is GroupOutputNode,
          orElse: () => GroupOutputNode());
      if (!_nodes.contains(outputNode)) return; // No output node

      final inputSocket = outputNode.inputs.first;

      // Find Link
      final link = _links.firstWhere(
        (l) => l.toNodeId == outputNode.id && l.toSocketId == inputSocket.id,
        orElse: () => NodeLink(
            fromNodeId: '', fromSocketId: '', toNodeId: '', toSocketId: ''),
      );

      if (link.fromNodeId.isNotEmpty) {
        final sourceNode = _nodes.firstWhere((n) => n.id == link.fromNodeId);
        final context = EvaluationContext(tree: NodeTree());

        // Pass input values to source node
        // (Simplified: In a real system, we'd recursively eval dependencies)
        final result = await sourceNode.execute({}, context);

        if (result is GeoMesh && widget.onMeshEvaluated != null) {
          widget.onMeshEvaluated!(result);
        }
      }
    } catch (e) {
      debugPrint("Eval Error: $e");
    }
  }

  // --- Interaction Implementation ---

  Offset _getSocketPosition(GeometryNode node, String socketId) {
    // Header 28 + Padding 8 = 36
    double y = 36.0;

    // Inputs
    for (final s in node.inputs) {
      if (s.id == socketId) return node.position + Offset(0, y + 13);
      y += 26.0;
    }

    y += 8.0; // Divider

    // Outputs
    for (final s in node.outputs) {
      if (s.id == socketId) return node.position + Offset(200, y + 13);
      y += 26.0;
    }
    return node.position;
  }

  void _handleSocketDragStart(NodeSocket socket, Offset globalPos) {
    final RenderBox? box = context.findRenderObject() as RenderBox?;
    final localPos = box?.globalToLocal(globalPos) ?? globalPos;

    setState(() {
      // If dragging an INPUT that is already connected, DETACH it first (Pull to disconnect)
      if (socket.isInput) {
        final existingLinkIndex =
            _links.indexWhere((l) => l.toSocketId == socket.id);
        if (existingLinkIndex != -1) {
          // Found existing link, remove it and start dragging from the SOURCE of that link
          final link = _links[existingLinkIndex];
          _links.removeAt(existingLinkIndex);

          // We want to drag from the OUTPUT meant to be reconnected
          // Find the source node/socket
          final sourceNode = _nodes.firstWhere((n) => n.id == link.fromNodeId);
          final sourceSocket =
              sourceNode.outputs.firstWhere((s) => s.id == link.fromSocketId);

          _draggingSocket = sourceSocket;
          _dragStart = _getSocketPosition(sourceNode, sourceSocket.id);
          _dragPosition = localPos;

          _notifyGraphChange("Disconnected Link");
          return;
        }
      }

      _draggingSocket = socket;
      _dragStart = localPos; // Or specific socket pos
      _dragPosition = localPos;
    });
  }

  void _handleSocketDragUpdate(Offset globalPos) {
    final RenderBox? box = context.findRenderObject() as RenderBox?;
    final localPos = box?.globalToLocal(globalPos) ?? globalPos;
    setState(() => _dragPosition = localPos);
  }

  void _handleSocketDragEnd(GeometryNode targetNode, NodeSocket targetSocket) {
    if (_draggingSocket == null) return;

    final source = _draggingSocket!;
    final target = targetSocket;

    // Validation
    if (source.isInput == target.isInput) {
      return; // Cannot connect Input-Input or Output-Output
    }
    if (source.type != target.type &&
        source.type != SocketType.geometry &&
        target.type != SocketType.geometry) {
      // Allow strict type matching unless Geometry (generic-ish)
      // Actually, strict for now:
      if (source.type != target.type) return;
    }

    final fromLink = source.isInput ? target : source;
    final toLink = source.isInput ? source : target;
    final fromNode = source.isInput ? targetNode : _findNodeBySocket(source);
    final toNode = source.isInput ? _findNodeBySocket(source) : targetNode;

    if (fromNode == null || toNode == null) return;

    // Check Cycles (Simple self-check)
    if (fromNode == toNode) return;

    setState(() {
      // Remove existing connections to the target input (Single input only)
      _links.removeWhere((l) => l.toSocketId == toLink.id);

      _links.add(NodeLink(
          fromNodeId: fromNode.id,
          fromSocketId: fromLink.id,
          toNodeId: toNode.id,
          toSocketId: toLink.id));

      _draggingSocket = null;
      _dragPosition = null;

      _notifyGraphChange("Connected ${fromNode.name} to ${toNode.name}");
    });
  }

  GeometryNode? _findNodeBySocket(NodeSocket socket) {
    for (final n in _nodes) {
      if (n.inputs.contains(socket) || n.outputs.contains(socket)) return n;
    }
    return null;
  }

  void _canvasPanEnd() {
    if (_draggingSocket != null) {
      setState(() {
        _draggingSocket = null;
        _dragPosition = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      return GestureDetector(
        onTap: () {
          widget.onSelectionChanged?.call(null);
          setState(() => _selectedNodes.clear());
        },
        onPanStart: (details) {
          if (!details.kind.toString().contains('trackpad')) {
            _isBoxSelecting = true;
            _boxSelectionStart = details.localPosition;
            _boxSelectionEnd = details.localPosition;
            setState(() {});
          }
        },
        onPanUpdate: (details) {
          if (_isBoxSelecting) {
            setState(() => _boxSelectionEnd = details.localPosition);
          }
        },
        onPanEnd: (details) {
          if (_isBoxSelecting) {
            _commitBoxSelection();
          }
          setState(() {
            _isBoxSelecting = false;
            _boxSelectionStart = null;
            _boxSelectionEnd = null;
          });
          _canvasPanEnd();
        },
        child: Container(
          color: AppTheme.background, // Deep Black Canvas
          child: ClipRect(
            child: CustomPaint(
              painter: _GraphOverlayPainter(
                links: _links,
                draggingSocket: _draggingSocket,
                dragStart: _dragStart,
                dragPosition: _dragPosition,
                boxStart: _boxSelectionStart,
                boxEnd: _boxSelectionEnd,
                nodes: _nodes,
                getSocketPosition: _getSocketPosition,
              ),
              child: Stack(
                children: [
                  ..._nodes.map((node) => Positioned(
                        left: node.position.dx,
                        top: node.position.dy,
                        child: GestureDetector(
                          onPanUpdate: (d) {
                            setState(() {
                              if (_selectedNodes.contains(node)) {
                                for (final n in _selectedNodes) {
                                  n.position += d.delta;
                                }
                              } else {
                                node.position += d.delta;
                              }
                            });
                          },
                          onTap: () {
                            if (!HardwareKeyboard.instance.isShiftPressed) {
                              _selectedNodes.clear();
                            }
                            setState(() => _selectedNodes.add(node));
                            widget.onSelectionChanged?.call(node);
                          },
                          child: _NodeWidget(
                            node: node,
                            isSelected: _selectedNodes.contains(node),
                            isSocketConnected: (id) =>
                                _links.any((l) => l.toSocketId == id),
                            onSocketDragStart: _handleSocketDragStart,
                            onSocketDragUpdate: _handleSocketDragUpdate,
                            onSocketDragEnd: (s) =>
                                _handleSocketDragEnd(node, s),
                            onValueChanged: (sid, val) {
                              // Internal update -> notify parent
                              updateNodeValue(node.id, sid, val);
                            },
                          ),
                        ),
                      )),
                  // FAB for adding nodes (Traditional fallback)
                  Positioned(
                    right: 20,
                    bottom: 20,
                    child: FloatingActionButton(
                      backgroundColor: AppTheme.surfaceLight,
                      child: const Icon(Icons.add, color: Colors.white),
                      onPressed: () => showAddNodePalette(constraints.biggest),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  void _commitBoxSelection() {
    if (_boxSelectionStart == null || _boxSelectionEnd == null) return;
    final rect = Rect.fromPoints(_boxSelectionStart!, _boxSelectionEnd!);

    setState(() {
      if (!HardwareKeyboard.instance.isShiftPressed) _selectedNodes.clear();
      for (final n in _nodes) {
        final nRect = Rect.fromLTWH(
            n.position.dx, n.position.dy, 200, 100); // approx size
        if (rect.overlaps(nRect)) _selectedNodes.add(n);
      }

      if (_selectedNodes.isNotEmpty) {
        widget.onSelectionChanged?.call(_selectedNodes.first);
      }
    });
  }
}

class _NodeWidget extends StatelessWidget {
  final GeometryNode node;
  final bool isSelected;
  final bool Function(String) isSocketConnected;
  final Function(NodeSocket, Offset) onSocketDragStart;
  final Function(Offset) onSocketDragUpdate;
  final Function(NodeSocket) onSocketDragEnd;
  final Function(String, dynamic) onValueChanged;

  const _NodeWidget({
    required this.node,
    required this.isSelected,
    required this.isSocketConnected,
    required this.onSocketDragStart,
    required this.onSocketDragUpdate,
    required this.onSocketDragEnd,
    required this.onValueChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      decoration: BoxDecoration(
        color: AppTheme.surface.withValues(alpha: 0.95), // Theme Surface
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
            color: isSelected ? AppTheme.accentOrange : AppTheme.border,
            width: isSelected ? 2 : 1),
        boxShadow: const [
          BoxShadow(color: Colors.black45, blurRadius: 10, offset: Offset(0, 4))
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            height: 28,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: _getNodeColor(node)
                  .withValues(alpha: 0.2), // Semantic Header Color
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(8)),
            ),
            alignment: Alignment.centerLeft,
            child: Text(node.name,
                style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.white)),
          ),
          // Body
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              children: [
                ...node.inputs.map((s) => _SocketRow(
                      socket: s,
                      isInput: true,
                      isConnected: isSocketConnected(s.id),
                      onDragStart: onSocketDragStart,
                      onDragUpdate: onSocketDragUpdate,
                      onDragEnd: onSocketDragEnd,
                      onValueChanged: (v) => onValueChanged(s.id, v),
                    )),
                if (node.inputs.isNotEmpty && node.outputs.isNotEmpty)
                  const Divider(color: AppTheme.border, height: 16),
                ...node.outputs.map((s) => _SocketRow(
                      socket: s,
                      isInput: false,
                      isConnected: true,
                      onDragStart: onSocketDragStart,
                      onDragUpdate: onSocketDragUpdate,
                      onDragEnd: onSocketDragEnd,
                      onValueChanged: (_) {},
                    )),
              ],
            ),
          )
        ],
      ),
    );
  }

  Color _getNodeColor(GeometryNode node) {
    if (node is GroupOutputNode) return AppTheme.accentRed;
    if (node is CubeNode) return AppTheme.accentOrange;
    return AppTheme.accentBlue;
  }
}

class _SocketRow extends StatelessWidget {
  final NodeSocket socket;
  final bool isInput;
  final bool isConnected;
  final Function(NodeSocket, Offset) onDragStart;
  final Function(Offset) onDragUpdate;
  final Function(NodeSocket) onDragEnd;
  final Function(dynamic) onValueChanged;

  const _SocketRow(
      {required this.socket,
      required this.isInput,
      required this.isConnected,
      required this.onDragStart,
      required this.onDragUpdate,
      required this.onDragEnd,
      required this.onValueChanged});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment:
            isInput ? MainAxisAlignment.start : MainAxisAlignment.end,
        children: [
          if (isInput) _buildPort(context),
          if (isInput) const SizedBox(width: 8),
          if (isInput)
            Expanded(
              child: isConnected
                  ? Text(socket.name, style: _labelStyle)
                  : _buildInputField(),
            )
          else
            Text(socket.name, style: _labelStyle),
          if (!isInput) const SizedBox(width: 8),
          if (!isInput) _buildPort(context),
        ],
      ),
    );
  }

  TextStyle get _labelStyle =>
      GoogleFonts.inter(fontSize: 11, color: AppTheme.textPrimary);

  Widget _buildPort(BuildContext context) {
    return DragTarget<NodeSocket>(
      builder: (context, candidates, rejs) {
        return MouseRegion(
          cursor: SystemMouseCursors.click,
          child: GestureDetector(
            onPanStart: (d) => onDragStart(socket, d.globalPosition),
            onPanUpdate: (d) => onDragUpdate(d.globalPosition),
            onPanEnd: (d) => onDragEnd(
                socket), // Self-drop for disconnect logic handled, but dragging TO this port is different
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                  color: _getSocketColor(socket.type),
                  shape: BoxShape.circle,
                  border: Border.all(
                      color:
                          candidates.isNotEmpty ? Colors.white : Colors.black54,
                      width: 1.5)),
            ),
          ),
        );
      },
      onWillAcceptWithDetails: (d) =>
          d.data.isInput != socket.isInput && d.data != socket,
      onAcceptWithDetails: (d) => onDragEnd(socket),
    );
  }

  Color _getSocketColor(SocketType type) {
    switch (type) {
      case SocketType.geometry:
        return AppTheme.accentGreen;
      case SocketType.vector:
        return AppTheme.accentPurple;
      case SocketType.float:
        return Colors.grey;
      case SocketType.integer:
        return Colors.blueGrey;
      case SocketType.boolean:
        return AppTheme.accentOrange;
      default:
        return Colors.white;
    }
  }

  Widget _buildInputField() {
    if (socket.type == SocketType.float || socket.type == SocketType.integer) {
      return Row(
        children: [
          Text(socket.name, style: _labelStyle),
          const SizedBox(width: 6),
          Expanded(
              child: SizedBox(
            height: 20,
            child: TextField(
              style: const TextStyle(fontSize: 11, color: Colors.white),
              decoration: _inputDecor,
              controller:
                  TextEditingController(text: socket.value?.toString() ?? "0"),
              onSubmitted: (v) => onValueChanged(double.tryParse(v) ?? 0),
            ),
          ))
        ],
      );
    }

    if (socket.type == SocketType.vector) {
      final v =
          socket.value is Vector3 ? socket.value as Vector3 : Vector3.zero();
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(socket.name, style: _labelStyle),
        const SizedBox(height: 2),
        Row(children: [
          _miniField(
              v.x, (val) => onValueChanged(Vector3(val, v.y, v.z)), Colors.red),
          const SizedBox(width: 2),
          _miniField(v.y, (val) => onValueChanged(Vector3(v.x, val, v.z)),
              Colors.green),
          const SizedBox(width: 2),
          _miniField(v.z, (val) => onValueChanged(Vector3(v.x, v.y, val)),
              Colors.blue),
        ])
      ]);
    }

    return Text(socket.name, style: _labelStyle);
  }

  Widget _miniField(double val, Function(double) ch, Color c) {
    return Expanded(
        child: Container(
      height: 16,
      decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: c, width: 2)),
          color: Colors.black26),
      child: TextField(
        controller: TextEditingController(text: val.toStringAsFixed(1)),
        style: const TextStyle(fontSize: 9, color: Colors.white),
        decoration: const InputDecoration(
            isDense: true,
            border: InputBorder.none,
            contentPadding: EdgeInsets.fromLTRB(2, 2, 0, 0)),
        onSubmitted: (v) => ch(double.tryParse(v) ?? 0),
      ),
    ));
  }

  InputDecoration get _inputDecor => InputDecoration(
      filled: true,
      fillColor: AppTheme.surfaceLight,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(4), borderSide: BorderSide.none));
}

class _GraphOverlayPainter extends CustomPainter {
  final List<NodeLink> links;
  final NodeSocket? draggingSocket;
  final Offset? dragStart;
  final Offset? dragPosition;
  final Offset? boxStart;
  final Offset? boxEnd;
  final List<GeometryNode> nodes;
  final Offset Function(GeometryNode, String) getSocketPosition;

  _GraphOverlayPainter(
      {required this.links,
      this.draggingSocket,
      this.dragStart,
      this.dragPosition,
      this.boxStart,
      this.boxEnd,
      required this.nodes,
      required this.getSocketPosition});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    // Draw Links
    for (final l in links) {
      final src = nodes.firstWhere((n) => n.id == l.fromNodeId,
          orElse: () => CubeNode()); // Safe fallback
      final dst =
          nodes.firstWhere((n) => n.id == l.toNodeId, orElse: () => CubeNode());
      if (src.id != l.fromNodeId && src is CubeNode) {
        continue; // Skip invalid if fallback was used for ID
      }

      final p1 = getSocketPosition(src, l.fromSocketId);
      final p2 = getSocketPosition(dst, l.toSocketId);

      paint.color = _getLinkColor(l.fromSocketId, src);
      _drawBezier(canvas, p1, p2, paint);
    }

    // Dragging
    if (draggingSocket != null && dragStart != null && dragPosition != null) {
      paint.color = Colors.white;
      paint.style = PaintingStyle.stroke;
      _drawBezier(canvas, dragStart!, dragPosition!, paint);
    }

    // Box Select
    if (boxStart != null && boxEnd != null) {
      final rect = Rect.fromPoints(boxStart!, boxEnd!);
      canvas.drawRect(
          rect,
          Paint()
            ..color = Colors.white10
            ..style = PaintingStyle.fill);
      canvas.drawRect(
          rect,
          Paint()
            ..color = Colors.white30
            ..style = PaintingStyle.stroke);
    }
  }

  void _drawBezier(Canvas canvas, Offset p1, Offset p2, Paint paint) {
    final path = Path();
    path.moveTo(p1.dx, p1.dy);
    final cx = (p1.dx + p2.dx) / 2;
    path.cubicTo(cx, p1.dy, cx, p2.dy, p2.dx, p2.dy);
    canvas.drawPath(path, paint);
  }

  Color _getLinkColor(String socketId, GeometryNode node) {
    try {
      final s = node.outputs.firstWhere((s) => s.id == socketId);
      if (s.type == SocketType.geometry) return AppTheme.accentGreen;
      if (s.type == SocketType.vector) return AppTheme.accentPurple;
    } catch (_) {}
    return Colors.grey;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
