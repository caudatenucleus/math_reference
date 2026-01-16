import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/core/concrete_nodes.dart';
import 'package:math_reference/screens/geometry_nodes/core/command.dart';
import 'package:math_reference/screens/geometry_nodes/core/commands/node_commands.dart';

void main() {
  group('Undo/Redo System', () {
    late NodeTree tree;
    late NodeUndoManager undoManager;

    setUp(() {
      tree = NodeTree();
      tree.clear();
      undoManager = NodeUndoManager();
    });

    test('Undo Add Node', () {
      final node = CubeNode();
      final command = AddNodeCommand(tree, node);

      undoManager.execute(command);
      expect(tree.nodes.length, 1);

      undoManager.undo();
      expect(tree.nodes.length, 0);

      undoManager.redo();
      expect(tree.nodes.length, 1);
    });

    test('Undo Move Node', () {
      final node = CubeNode();
      node.position = const Offset(0, 0);
      tree.addNode(node);

      final startPos = const Offset(0, 0);
      final endPos = const Offset(100, 100);

      final command = MoveNodeCommand(tree, node.id, startPos, endPos);

      undoManager.execute(command);
      expect(node.position, endPos);

      undoManager.undo();
      expect(node.position, startPos);

      undoManager.redo();
      expect(node.position, endPos);
    });
  });
}
