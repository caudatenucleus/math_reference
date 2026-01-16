import 'package:flutter/material.dart';

class CayleyTableVisualizer extends StatefulWidget {
  const CayleyTableVisualizer({super.key});

  @override
  State<CayleyTableVisualizer> createState() => _CayleyTableVisualizerState();
}

class _CayleyTableVisualizerState extends State<CayleyTableVisualizer> {
  // Example Group: Z4 {0, 1, 2, 3} under addition mod 4
  final List<int> elements = [0, 1, 2, 3];

  int _operation(int a, int b) {
    return (a + b) % 4;
  }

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
            "Cayley Table for Z₄ (Integers mod 4)",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          Table(
            border: TableBorder.all(color: Colors.white24),
            children: [
              // Header Row
              TableRow(
                children: [
                  _buildCell(""),
                  for (var e in elements)
                    _buildCell(e.toString(), isHeader: true),
                ],
              ),
              // Data Rows
              for (var row in elements)
                TableRow(
                  children: [
                    _buildCell(row.toString(), isHeader: true), // Row Header
                    for (var col in elements)
                      _buildCell(_operation(row, col).toString()),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            "Observe: The row for '0' is identical to the top header row, confirming 0 is the identity.",
            style: TextStyle(
              color: Colors.white54,
              fontSize: 12,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCell(String text, {bool isHeader = false}) {
    return Container(
      padding: const EdgeInsets.all(8),
      color: isHeader ? Colors.white10 : Colors.transparent,
      alignment: Alignment.center,
      child: Text(
        text,
        style: TextStyle(
          color: isHeader ? Colors.white : Colors.white70,
          fontWeight: isHeader ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}
