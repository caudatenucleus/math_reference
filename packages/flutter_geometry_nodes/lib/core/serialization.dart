import 'package:flutter/material.dart';
import 'geometry_context.dart';
import '../registry/node_registry.dart';

class GraphSerializationResult {
  final List<GeometryNode> nodes;
  final List<NodeLink> links;

  GraphSerializationResult(this.nodes, this.links);
}

class GraphSerializer {
  /// Serializes the graph to a JSON-encodable Map.
  static Map<String, dynamic> serialize(
      List<GeometryNode> nodes, List<NodeLink> links) {
    return {
      'version': 1,
      'nodes': nodes.map((n) => _serializeNode(n)).toList(),
      'links': links.map((l) => _serializeLink(l)).toList(),
    };
  }

  /// Deserializes a JSON Map back into nodes and links.
  static GraphSerializationResult deserialize(Map<String, dynamic> json) {
    final nodeData = (json['nodes'] as List).cast<Map<String, dynamic>>();
    final linkData = (json['links'] as List).cast<Map<String, dynamic>>();

    final nodes = <GeometryNode>[];
    final links = <NodeLink>[];

    // 1. Reconstruct Nodes
    for (final data in nodeData) {
      try {
        final type = data['type'] as String;
        final entry = NodeRegistry().search(type).firstWhere(
            (e) => e.id == type,
            orElse: () => throw Exception('Unknown node type: $type'));

        // Create instance
        final node = entry.factory();

        // Restore properties
        node.id = data['id']; // Restore original ID to maintain link integrity
        node.name = data['name'] ?? node.name;

        final pos = data['position'];
        node.position = Offset(pos['dx'] as double, pos['dy'] as double);

        // Restore Input Values (socket defaults)
        final inputs = data['inputs'] as List?;
        if (inputs != null) {
          for (final inputData in inputs) {
            final value = inputData['value'];
            if (value != null) {
              // Future: apply value to socket
            }
          }
        }

        nodes.add(node);
      } catch (e) {
        debugPrint('Failed to deserialize node: $e');
      }
    }

    // 2. Reconstruct Links
    for (final data in linkData) {
      links.add(NodeLink(
        fromNodeId: data['fromNodeId'],
        fromSocketId: data['fromSocketId'],
        toNodeId: data['toNodeId'],
        toSocketId: data['toSocketId'],
      ));
    }

    return GraphSerializationResult(nodes, links);
  }

  static Map<String, dynamic> _serializeNode(GeometryNode node) {
    // Determine type from registry or heuristic
    String registryKey = 'unknown';
    // Registry keys: cube, plane, transform, output, math, vector_math
    if (node.id.startsWith('cube')) {
      registryKey = 'cube';
    } else if (node.id.startsWith('plane')) {
      registryKey = 'plane';
    } else if (node.id.startsWith('transform')) {
      registryKey = 'transform';
    } else if (node.id.startsWith('group_output') ||
        node.id.startsWith('output')) {
      registryKey = 'output';
    } else if (node.id.startsWith('blender_math')) {
      registryKey = 'math';
    } else if (node.id.startsWith('vector_math')) {
      registryKey = 'vector_math';
    }

    return {
      'id': node.id,
      'name': node.name,
      'type': registryKey,
      'position': {'dx': node.position.dx, 'dy': node.position.dy},
      'inputs': node.inputs
          .map((s) => {
                'id': s.id,
                'value': s.value?.toString() // Simple serialization for now
              })
          .toList(),
    };
  }

  static Map<String, dynamic> _serializeLink(NodeLink link) {
    return {
      'fromNodeId': link.fromNodeId,
      'fromSocketId': link.fromSocketId,
      'toNodeId': link.toNodeId,
      'toSocketId': link.toSocketId,
    };
  }
}
