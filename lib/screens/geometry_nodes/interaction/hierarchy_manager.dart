import 'package:vector_math/vector_math_64.dart';
import '../core/geometry_context.dart';
import '../core/object_nodes.dart';

/// Helper to manage the Object Hierarchy (Parent/Child relationships).
///
/// In the Node Graph, hierarchy is explicit via Links.
/// This manager traverses the graph to update World Matrices.
class HierarchyManager {
  final NodeTree tree;

  HierarchyManager(this.tree);

  /// Recomputes world matrices for all [ObjectNode]s in the graph.
  /// Should be called after any transform change or topology change.
  void updateMatrices() {
    // 1. Find all ObjectNodes
    final objectNodes = tree.nodes.values.whereType<ObjectNode>().toList();

    // 2. Identify Roots (no incoming parent link)
    final roots = <ObjectNode>[];
    for (final node in objectNodes) {
      final parentSocket = node.inputs.firstWhere((s) => s.id == 'parent');
      final isLinked = tree.links.any(
        (l) => l.toNodeId == node.id && l.toSocketId == parentSocket.id,
      );
      if (!isLinked) {
        roots.add(node);
      }
    }

    // 3. Traverse from Roots
    for (final root in roots) {
      _updateRecursive(root, Matrix4.identity());
    }
  }

  void _updateRecursive(ObjectNode node, Matrix4 parentWorldMatrix) {
    // Update World Matrix
    // Note: This effectively duplicates the 'execute' logic, but for immediate UI updates
    // without running the full massive async eval graph.
    final world = parentWorldMatrix * node.localMatrix;

    // We can't easily push this 'world' matrix back into the node's output socket value directly
    // because sockets don't hold state, the NodeEvaluator does.
    // However, for the Viewport, we might want to store a cached world matrix on the node itself?
    // Let's assume we can attach it to the node instance for now, or use EvaluationContext cache.
    // For Phase 1, we defined 'ObjectNode' has 'execute' returning world matrix.
    // But for Gizmos, we need it *now*.
    // Using a transient field on ObjectNode (if we modify it) or just relying on this manager?
    // Let's assume ObjectNode has a Runtime Cache or we force-feed it.

    // Actually, SceneGraph needs this.
    // Let's store it in a map for the Viewport to consume.
    node.runtimeWorldMatrix = world;

    // Find Children
    final childrenSocket = node.outputs.firstWhere((s) => s.id == 'children');
    final childLinks = tree.links.where(
      (l) => l.fromNodeId == node.id && l.fromSocketId == childrenSocket.id,
    );

    for (final link in childLinks) {
      final childNode = tree.nodes[link.toNodeId];
      if (childNode is ObjectNode) {
        _updateRecursive(childNode, world);
      }
    }
  }
}

// Extension to add runtime storage to ObjectNode without polluting core too much?
// Or just modify ObjectNode class to add `Matrix4? runtimeWorldMatrix`.
// Let's modify ObjectNode to add this field.
