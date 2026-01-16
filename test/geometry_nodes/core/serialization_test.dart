import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/core/concrete_nodes.dart';
import 'package:math_reference/screens/geometry_nodes/core/serialization.dart';
// For Offset
import 'package:vector_math/vector_math_64.dart';

void main() {
  group('GeometryNode Serialization', () {
    test('CubeNode toJson includes properties', () {
      final node = CubeNode();
      node.position = const Offset(100, 200);

      final json = node.toJson();

      expect(json['type'], 'CubeNode');
      expect(json['id'], node.id);
      expect(json['name'], 'Cube');
      expect(json['position']['dx'], 100.0);
      expect(json['position']['dy'], 200.0);
    });

    test('Node restoreState restores inputs', () {
      final node = TransformNode();
      final translationSocket = node.inputs.firstWhere(
        (s) => s.name == 'Translation',
      );

      // Simulate saved state where Translation is (10, 20, 30)
      final json = {
        'id': 'old-id',
        'type': 'TransformNode',
        'position': {'dx': 0, 'dy': 0},
        'inputs': {
          translationSocket.id: {'x': 10, 'y': 20, 'z': 30},
        },
      };

      node.restoreState(json);

      expect(translationSocket.value, isA<Vector3>());
      final vec = translationSocket.value as Vector3;
      expect(vec.x, 10.0);
      expect(vec.y, 20.0);
      expect(vec.z, 30.0);
    });
  });

  group('NodeTree Serialization', () {
    test('Full graph roundtrip', () {
      final tree = NodeTree();
      tree.clear(); // remove default graph

      // 1. Setup Graph
      final node1 = CubeNode();
      final node2 = TransformNode();

      node1.position = const Offset(10, 10);
      node2.position = const Offset(200, 10);

      tree.addNode(node1);
      tree.addNode(node2);

      // Link: Cube.out -> Transform.in
      tree.addLink(node1.id, 'out_geo', node2.id, 'in_geo');

      // 2. Serialize
      final json = tree.toJson();

      expect(json['nodes'].length, 2);
      expect(json['links'].length, 1);

      // 3. Deserialize into NEW tree
      final newTree = NodeTree();
      newTree.loadFromJson(json);

      expect(newTree.nodes.length, 2);
      expect(newTree.links.length, 1);

      // Verify Nodes
      final newNodes = newTree.nodes.values.toList();
      final hasCube = newNodes.any((n) => n is CubeNode);
      final hasTransform = newNodes.any((n) => n is TransformNode);

      expect(hasCube, true);
      expect(hasTransform, true);

      // Verify Link connection (IDs are remapped, so check types/structure)
      final link = newTree.links.first;
      final fromNode = newTree.nodes[link.fromNodeId];
      final toNode = newTree.nodes[link.toNodeId];

      expect(fromNode, isA<CubeNode>());
      expect(toNode, isA<TransformNode>());
    });
  });
}
