import 'geometry_context.dart';
import 'concrete_nodes.dart';

/// Evaluates the Node Graph to produce final geometry.
class NodeEvaluator {
  /// Evaluates the graph starting from the Group Output node.
  /// Returns the final value (usually GeoMesh or GeoInstances).
  Future<dynamic> evaluate(NodeTree tree) async {
    // 1. Find the active Output Node
    GeometryNode? outputNode;
    try {
      // Logic could support multiple outputs, here we take the first GroupOutputNode
      outputNode = tree.nodes.values.firstWhere((n) => n is GroupOutputNode);
    } catch (e) {
      // No output node found
      return null;
    }

    // 2. Create Evaluation Context (holds cache)
    final context = EvaluationContext(tree: tree);

    // 3. Resolve dependencies recursively
    return _evaluateNode(outputNode, context);
  }

  /// Recursively evaluates a node by resolving its inputs.
  Future<dynamic> _evaluateNode(
    GeometryNode node,
    EvaluationContext context,
  ) async {
    // Check cache first (Memoization)
    if (context.cache.containsKey(node.id)) {
      return context.cache[node.id];
    }

    // Resolve Inputs
    final Map<String, dynamic> computedInputs = {};
    for (var socket in node.inputs) {
      dynamic inputValue;

      // Is it connected?
      try {
        final link = context.tree.links.firstWhere(
          (l) => l.toNodeId == node.id && l.toSocketId == socket.id,
        );

        final sourceNode = context.tree.nodes[link.fromNodeId];
        if (sourceNode != null) {
          // Recursively evaluate the source
          // NOTE: We assume the source output is what we want.
          // Real systems map SourceSocket -> TargetSocket.
          // Yet, standard nodes often return a single object, or execute() returns a Map of outputs.
          // CURRENT ARCHITECTURE: execute() returns the main result.
          // Multi-output nodes should return Map<String, dynamic> keyed by socket ID.
          // Single-output nodes may return the value directly.

          inputValue = await _evaluateNode(sourceNode, context);

          // Support Multi-Output Nodes:
          // If the node returns a Map keyed by socket ID, extract the specific output.
          if (inputValue is Map<String, dynamic> &&
              inputValue.containsKey(link.fromSocketId)) {
            inputValue = inputValue[link.fromSocketId];
          }
        }
      } catch (e) {
        // Not connected
        inputValue = socket.value;
      }

      computedInputs[socket.id] = inputValue;
    }

    // Execute Node Logic
    // Note: If result is a Field, it is cached and passed downstream.
    final result = await node.execute(computedInputs, context);

    // Cache result
    context.cache[node.id] = result;

    return result;
  }
}
