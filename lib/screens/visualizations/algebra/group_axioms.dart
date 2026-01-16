import 'package:flutter/material.dart';

class GroupAxiomsVisualizer extends StatefulWidget {
  const GroupAxiomsVisualizer({super.key});

  @override
  State<GroupAxiomsVisualizer> createState() => _GroupAxiomsVisualizerState();
}

class _GroupAxiomsVisualizerState extends State<GroupAxiomsVisualizer> {
  String selectedSet = "Integers (Z)";
  String selectedOperation = "Addition (+)";

  // Checking logic (simulated for demo)
  bool get closure => true; // Z is closed under +
  bool get associativity => true; // + is associative
  bool get identity => true; // 0 exists
  bool get inverses => true; // -a exists

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF2B2D31),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Group Axioms Checker",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 12,
            children: [
              _buildDropdown(
                "Set",
                ["Integers (Z)", "Natural Numbers (N)"],
                selectedSet,
                (v) => setState(() => selectedSet = v!),
              ),
              _buildDropdown(
                "Operation",
                ["Addition (+)", "Multiplication (*)"],
                selectedOperation,
                (v) => setState(() => selectedOperation = v!),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildCheckItem("Closure", closure, "a + b is always an integer"),
          _buildCheckItem("Associativity", associativity, "(a+b)+c = a+(b+c)"),
          _buildCheckItem("Identity", identity, "0 + a = a"),
          _buildCheckItem("Inverses", inverses, "a + (-a) = 0"),

          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(8),
            color: Colors.green.withValues(alpha: 0.2),
            child: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: 16),
                SizedBox(width: 8),
                Text(
                  "This is a Group!",
                  style: TextStyle(
                    color: Colors.greenAccent,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown(
    String label,
    List<String> items,
    String value,
    ValueChanged<String?> onChanged,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white54, fontSize: 10),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.black26,
            borderRadius: BorderRadius.circular(4),
          ),
          child: DropdownButton<String>(
            value: value,
            items: items
                .map(
                  (e) => DropdownMenuItem(
                    value: e,
                    child: Text(e, style: const TextStyle(fontSize: 12)),
                  ),
                )
                .toList(),
            onChanged: onChanged,
            underline: Container(),
            style: const TextStyle(color: Colors.white),
            dropdownColor: const Color(0xFF3C3F41),
          ),
        ),
      ],
    );
  }

  Widget _buildCheckItem(String title, bool pass, String detail) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Icon(
            pass ? Icons.check : Icons.close,
            color: pass ? Colors.green : Colors.red,
            size: 16,
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              detail,
              style: const TextStyle(color: Colors.white30, fontSize: 11),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
