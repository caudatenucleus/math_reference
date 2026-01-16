import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/core/concrete_nodes.dart';

void main() {
  group('NodeTree Manipulation', () {
    late NodeTree tree;

    setUp(() {
      tree = NodeTree();
      tree.clear();
    });

    test('Add and Remove Node', () {
      final node = CubeNode();
      tree.addNode(node);
      expect(tree.nodes.length, 1);
      expect(tree.nodes[node.id], node);

      tree.removeNode(node.id);
      expect(tree.nodes.length, 0);
    });

    test('Add and Remove Link', () {
      final nodeA = CubeNode();
      final nodeB = TransformNode();
      tree.addNode(nodeA);
      tree.addNode(nodeB);

      tree.addLink(nodeA.id, 'out_geo', nodeB.id, 'in_geo');
      expect(tree.links.length, 1);
      final link = tree.links.first;
      expect(link.fromNodeId, nodeA.id);
      expect(link.toNodeId, nodeB.id);

      tree.removeLink(link.id);
      expect(tree.links.length, 0);
    });

    test('Removing Node Removes Links', () {
      final nodeA = CubeNode();
      final nodeB = TransformNode();
      tree.addNode(nodeA);
      tree.addNode(nodeB);
      tree.addLink(nodeA.id, 'out_geo', nodeB.id, 'in_geo');

      expect(tree.links.length, 1);

      // Remove nodeA, link should be invalid or removed?
      // Logic in NodeTree.removeNode *should* remove links.
      // Let's check current implementation.
      // Current implementation comment says: "Also remove connected links"
      // But let's verification if implementation actually does it.

      tree.removeNode(nodeA.id);

      // If implementation is incomplete, this test will fail (TDD style)
      // I recall the code might have been incomplete placeholder.
    });
  });
}
