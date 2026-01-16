import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:vector_math/vector_math_64.dart' as vector_math;
import '../core/geometry_context.dart';
import '../node_graph_editor.dart';

class AttributeInspector extends StatelessWidget {
  const AttributeInspector({super.key});

  @override
  Widget build(BuildContext context) {
    // Watch selection
    final controller = context.watch<NodeGraphController>();
    final selectedId = controller.selectedNodeId;

    if (selectedId == null) {
      return const Center(
        child: Text(
          'No Node Selected',
          style: TextStyle(color: Colors.white54),
        ),
      );
    }

    // Watch tree (to get node data updates)
    final tree = context.watch<NodeTree>();
    final node = tree.nodes[selectedId];

    if (node == null) {
      return const Center(
        child: Text('Node Not Found', style: TextStyle(color: Colors.white54)),
      );
    }

    return Container(
      width: 280,
      decoration: const BoxDecoration(
        color: Color(0xFF252525),
        border: Border(left: BorderSide(color: Colors.white12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(12),
            color: Colors.black26,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  node.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  node.id,
                  style: const TextStyle(
                    color: Colors.white38,
                    fontSize: 10,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                // Transform Section
                const _SectionHeader('Transform'),
                _Vector2Row(
                  label: 'Position',
                  value: vector_math.Vector2(
                    node.position.dx,
                    node.position.dy,
                  ),
                  onChanged: (v) {
                    node.position = Offset(v.x, v.y);
                    tree.refresh();
                  },
                ),

                const SizedBox(height: 16),

                // Inputs Section
                if (node.inputs.isNotEmpty) ...[
                  const _SectionHeader('Inputs'),
                  ...node.inputs.map(
                    (socket) => _SocketEditor(
                      socket: socket,
                      onChanged: () => tree.refresh(),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          color: Colors.white54,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _SocketEditor extends StatelessWidget {
  final NodeSocket socket;
  final VoidCallback onChanged;

  const _SocketEditor({required this.socket, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    // Only show editor if socket is not connected?
    // For now, simple approach: always show "Default Value" editor.
    // In Blender, if connected, the socket value is ignored/overridden,
    // but physically editing it doesn't hurt.

    Widget? editor;

    if (socket.type == SocketType.float) {
      editor = _FloatInput(
        value: socket.value is double ? socket.value : 0.0,
        onChanged: (val) {
          socket.value = val;
          onChanged();
        },
      );
    } else if (socket.type == SocketType.vector) {
      final v = socket.value is vector_math.Vector3
          ? socket.value as vector_math.Vector3
          : vector_math.Vector3.zero();
      editor = _Vector3Input(
        value: v,
        onChanged: (val) {
          socket.value = val;
          onChanged();
        },
      );
    } else if (socket.type == SocketType.geometry) {
      // No inline editor for geometry
    }

    if (editor == null) return const SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          socket.name,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 4),
        editor,
        const SizedBox(height: 8),
      ],
    );
  }
}

class _FloatInput extends StatelessWidget {
  final double value;
  final ValueChanged<double> onChanged;

  const _FloatInput({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 28,
      child: TextFormField(
        initialValue: value.toString(),
        keyboardType: TextInputType.number,
        style: const TextStyle(color: Colors.white, fontSize: 12),
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 0,
          ),
          filled: true,
          fillColor: Colors.black38,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(4),
            borderSide: BorderSide.none,
          ),
        ),
        onChanged: (v) {
          final d = double.tryParse(v);
          if (d != null) onChanged(d);
        },
      ),
    );
  }
}

class _Vector2Row extends StatelessWidget {
  final String label;
  final vector_math.Vector2 value;
  final ValueChanged<vector_math.Vector2> onChanged;

  const _Vector2Row({
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Expanded(
              child: _FloatInput(
                value: value.x,
                onChanged: (v) => onChanged(vector_math.Vector2(v, value.y)),
              ),
            ),
            const SizedBox(width: 4),
            Expanded(
              child: _FloatInput(
                value: value.y,
                onChanged: (v) => onChanged(vector_math.Vector2(value.x, v)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Vector3Input extends StatelessWidget {
  final vector_math.Vector3 value;
  final ValueChanged<vector_math.Vector3> onChanged;

  const _Vector3Input({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            _Label('X', Colors.red),
            Expanded(
              child: _FloatInput(
                value: value.x,
                onChanged: (v) =>
                    onChanged(vector_math.Vector3(v, value.y, value.z)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            _Label('Y', Colors.green),
            Expanded(
              child: _FloatInput(
                value: value.y,
                onChanged: (v) =>
                    onChanged(vector_math.Vector3(value.x, v, value.z)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            _Label('Z', Colors.blue),
            Expanded(
              child: _FloatInput(
                value: value.z,
                onChanged: (v) =>
                    onChanged(vector_math.Vector3(value.x, value.y, v)),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  final String text;
  final Color color;
  const _Label(this.text, this.color);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 16,
      alignment: Alignment.center,
      margin: const EdgeInsets.only(right: 4),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
