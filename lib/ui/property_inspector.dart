import 'package:flutter/material.dart';
import 'package:flutter_geometry_nodes/core/geometry_context.dart';
import 'package:vector_math/vector_math_64.dart' hide Colors;

class PropertyInspector extends StatelessWidget {
  final GeometryNode? node;
  final Function(String socketId, dynamic value)? onValueChanged;

  const PropertyInspector({super.key, this.node, this.onValueChanged});

  @override
  Widget build(BuildContext context) {
    if (node == null) {
      return const Center(
        child: Text("No Object Selected", style: TextStyle(color: Colors.grey)),
      );
    }

    return Container(
      color: const Color(0xFF2B2D30),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            node!.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "Type: ${node!.runtimeType}",
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
          const Divider(color: Colors.grey),
          const SizedBox(height: 16),
          const Text(
            "Inputs",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              children: node!.inputs.map((socket) {
                return _buildInputRow(socket);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputRow(NodeSocket socket) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            socket.name,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 4),
          _buildEditor(socket),
        ],
      ),
    );
  }

  Widget _buildEditor(NodeSocket socket) {
    if (socket.type == SocketType.vector) {
      final vec = socket.value is Vector3
          ? socket.value as Vector3
          : Vector3.zero();
      return Row(
        children: [
          _compactField(
            "X",
            vec.x,
            Colors.red,
            (v) => _updateVector(socket, v, 0),
          ),
          const SizedBox(width: 4),
          _compactField(
            "Y",
            vec.y,
            Colors.green,
            (v) => _updateVector(socket, v, 1),
          ),
          const SizedBox(width: 4),
          _compactField(
            "Z",
            vec.z,
            Colors.blue,
            (v) => _updateVector(socket, v, 2),
          ),
        ],
      );
    } else if (socket.type == SocketType.float ||
        socket.type == SocketType.integer) {
      return _compactField(
        "",
        socket.value,
        Colors.grey,
        (v) => onValueChanged?.call(socket.id, v),
      );
    }
    return Text("${socket.value}", style: const TextStyle(color: Colors.grey));
  }

  Widget _compactField(
    String label,
    dynamic value,
    Color color,
    Function(double) onChanged,
  ) {
    return Expanded(
      child: Container(
        height: 24,
        decoration: BoxDecoration(
          color: const Color(0xFF1E1F22),
          border: Border(bottom: BorderSide(color: color, width: 2)),
          borderRadius: BorderRadius.circular(4),
        ),
        child: TextField(
          controller: TextEditingController(text: value.toString())
            ..selection = TextSelection.collapsed(offset: 0), // Basic handling
          style: const TextStyle(color: Colors.white, fontSize: 12),
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 4,
              vertical: 0,
            ),
            border: InputBorder.none,
            isDense: true,
            prefixText: label.isNotEmpty ? "$label " : null,
            prefixStyle: TextStyle(color: color, fontSize: 10),
          ),
          keyboardType: TextInputType.number,
          onSubmitted: (val) {
            final d = double.tryParse(val) ?? 0.0;
            onChanged(d);
          },
        ),
      ),
    );
  }

  void _updateVector(NodeSocket socket, double val, int axis) {
    final vec = socket.value is Vector3
        ? (socket.value as Vector3).clone()
        : Vector3.zero();
    if (axis == 0) vec.x = val;
    if (axis == 1) vec.y = val;
    if (axis == 2) vec.z = val;
    onValueChanged?.call(socket.id, vec);
  }
}
