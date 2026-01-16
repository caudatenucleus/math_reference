import 'package:flutter/material.dart';
import 'package:math_reference/screens/library/library_controller.dart';

class LabelPill extends StatelessWidget {
  final String label;
  final Color color;

  const LabelPill({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withValues(alpha: 0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getLabelIcon(label),
            size: 10,
            color: color.withValues(alpha: 0.6),
          ),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color.withValues(alpha: 0.8),
              fontSize: 9,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  IconData _getLabelIcon(String label) {
    if (label == "Definition") return Icons.description;
    if (label == "Theorem") return Icons.verified;
    if (label == "Example") return Icons.lightbulb;
    if (label == "Visualization") return Icons.auto_graph;
    if (label == "Note") return Icons.info;
    return label.contains('.') ? Icons.bookmark : Icons.school;
  }
}

Color getPillColor(String label) {
  final types = [
    "Definition",
    "Theorem",
    "Example",
    "Visualization",
    "Theory",
    "Note",
  ];
  if (types.contains(label)) {
    return LibraryController.getTypeColor(label);
  }
  return LibraryController.getSubjectColor(label);
}
