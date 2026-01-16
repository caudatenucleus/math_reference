import 'dart:math' as math;
import 'package:flutter/material.dart';

enum NodeType {
  // Inputs
  variableX,
  constant,

  // Operations
  add,
  subtract,
  multiply,
  divide,
  power,

  // Functions
  sin,
  cos,
  exp,

  // Integration
  integrate, // Symbolic representation or numerical accum?
}

class MathNode {
  String id;
  NodeType type;
  Offset position;
  double value; // For constants
  String label; // Custom label

  // Visual properties
  Color color;
  double strokeWidth;
  bool showInGraph;

  // Trig specific
  double amplitude;
  double frequency;

  // Input connections (Node IDs)
  // Unary ops use input[0], Binary use [0] and [1]
  List<String?> inputs = [null, null];

  MathNode({
    required this.id,
    required this.type,
    required this.position,
    this.value = 1.0,
    this.label = '',
    this.color = Colors.blue,
    this.strokeWidth = 2.0,
    this.showInGraph = false,
    this.amplitude = 1.0,
    this.frequency = 1.0,
  });

  String get displayName {
    if (label.isNotEmpty) return label;
    switch (type) {
      case NodeType.variableX:
        return 'x';
      case NodeType.constant:
        return value.toStringAsFixed(1);
      case NodeType.add:
        return '+';
      case NodeType.subtract:
        return '-';
      case NodeType.multiply:
        return '×';
      case NodeType.divide:
        return '÷';
      case NodeType.power:
        return '^';
      case NodeType.sin:
        return 'sin';
      case NodeType.cos:
        return 'cos';
      case NodeType.exp:
        return 'exp';
      case NodeType.integrate:
        return '∫';
    }
  }

  int get inputCount {
    switch (type) {
      case NodeType.variableX:
      case NodeType.constant:
        return 0;
      case NodeType.sin:
      case NodeType.cos:
      case NodeType.exp:
      case NodeType.integrate:
        return 1;
      default: // Binary ops
        return 2;
    }
  }
}

class GraphEvaluator {
  static double evaluate(List<MathNode> nodes, String targetNodeId, double x) {
    // Basic cache could go here if needed.
    return _evalRecursive(nodes, targetNodeId, x);
  }

  static double _evalRecursive(List<MathNode> nodes, String? nodeId, double x) {
    if (nodeId == null) return 0.0;

    final node = nodes.firstWhere(
      (n) => n.id == nodeId,
      orElse: () => throw Exception("Node not found"),
    );

    final v1 = node.inputCount >= 1
        ? _evalRecursive(nodes, node.inputs[0], x)
        : 0.0;
    final v2 = node.inputCount >= 2
        ? _evalRecursive(nodes, node.inputs[1], x)
        : 0.0;

    switch (node.type) {
      case NodeType.variableX:
        return x;
      case NodeType.constant:
        return node.value;
      case NodeType.add:
        return v1 + v2;
      case NodeType.subtract:
        return v1 - v2;
      case NodeType.multiply:
        return v1 * v2;
      case NodeType.divide:
        return v2 != 0 ? v1 / v2 : 0.0;
      case NodeType.power:
        return math.pow(v1, v2).toDouble();
      case NodeType.sin:
        return node.amplitude * math.sin(node.frequency * v1);
      case NodeType.cos:
        return node.amplitude * math.cos(node.frequency * v1);
      case NodeType.exp:
        return math.exp(v1);
      // Simplify integral for generic visualization: just integrate the current value assuming it's f(x)?
      // Or maybe Integrate is just a Label for now?
      // Real symbolic integration is hard. Numerical integration is slow.
      // For now, let's treat 'integrate' as a pass-through label or maybe simple numerical accum?
      // User likely wants to VISUALIZE the integral.
      // I'll return v1 for now, but in the grapher we might treat this node specially.
      case NodeType.integrate:
        return v1;
    }
  }
}
