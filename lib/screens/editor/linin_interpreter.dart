import 'package:flutter/material.dart'; // For Colors? No, maybe logic only.
// Actually Node logic is pure dart mostly, but Colors might be used?
// Inputs use Vector3.
import 'package:vector_math/vector_math_64.dart';
import '../geometry_nodes/core/geometry_context.dart';
import '../geometry_nodes/core/concrete_nodes.dart';
import '../geometry_nodes/core/primitive_nodes.dart';
import '../geometry_nodes/core/field_nodes.dart';

class LininInterpreter {
  /// Parses and executes a Linin script to modify the Node Tree.
  /// Returns the number of nodes added.
  static int run(String script, NodeTree tree) {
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
      } else if (trimmed.contains('geometry.set_position')) {
        nodeToAdd = SetPositionNode();
      } else if (trimmed.contains('input.value')) {
        nodeToAdd = ValueNode();
      } else if (trimmed.startsWith('math.')) {
        nodeToAdd = MathNode();
        double op = 0.0;
        if (trimmed.contains('multiply'))
          op = 1.0;
        else if (trimmed.contains('subtract'))
          op = 2.0;
        else if (trimmed.contains('divide'))
          op = 3.0;
        else if (trimmed.contains('pow'))
          op = 6.0;
        else if (trimmed.contains('sin'))
          op = 10.0;
        else if (trimmed.contains('cos'))
          op = 11.0;
        else if (trimmed.contains('min'))
          op = 4.0;
        else if (trimmed.contains('max'))
          op = 5.0;
        // Default is 0.0 (Add)

        // Find operation socket
        try {
          nodeToAdd.inputs.firstWhere((s) => s.id == 'operation').value = op;
        } catch (_) {}
      } else if (trimmed.startsWith('vector_math.')) {
        nodeToAdd = VectorMathNode();
        double op = 0.0;
        if (trimmed.contains('subtract'))
          op = 1.0;
        else if (trimmed.contains('multiply'))
          op =
              2.0; // Wait, Vector Math ops map: Add=0, Sub=1, Mul=2, Div=3, Cross=4, Dot=5...
        // My previous step logic in editor_panel.dart might have been incomplete or different.
        // I'll stick to basic mapping.
        else if (trimmed.contains('divide'))
          op = 3.0;
        else if (trimmed.contains('cross'))
          op = 4.0;
        else if (trimmed.contains('dot'))
          op = 5.0;
        else if (trimmed.contains('normalize'))
          op = 6.0;

        try {
          nodeToAdd.inputs.firstWhere((s) => s.id == 'operation').value = op;
        } catch (_) {}
      }

      if (nodeToAdd != null) {
        // Offset node position to avoid overlap
        // We'll just pile them or stratify?
        // tree.addNode doesn't position them. Access position via node.position (Offset).
        // Let's stagger them based on count.
        nodeToAdd.position = Offset(
          100.0 + (addedCount * 20),
          100.0 + (addedCount * 50),
        );

        tree.addNode(nodeToAdd);
        addedCount++;
      }
    }
    return addedCount;
  }
}
