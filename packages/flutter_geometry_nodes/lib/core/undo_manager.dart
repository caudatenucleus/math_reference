import 'dart:ui';
import 'geometry_context.dart';

abstract class GraphCommand {
  void execute();
  void undo();
}

class UndoManager {
  static final UndoManager instance = UndoManager._internal();
  UndoManager._internal();

  final List<GraphCommand> _undoStack = [];
  final List<GraphCommand> _redoStack = [];
  static const int _maxHistory = 50;

  bool get canUndo => _undoStack.isNotEmpty;
  bool get canRedo => _redoStack.isNotEmpty;

  void push(GraphCommand command) {
    _undoStack.add(command);
    if (_undoStack.length > _maxHistory) {
      _undoStack.removeAt(0);
    }
    _redoStack.clear(); // Clear redo on new action
  }

  void undo() {
    if (!canUndo) return;
    final command = _undoStack.removeLast();
    command.undo();
    _redoStack.add(command);
  }

  void redo() {
    if (!canRedo) return;
    final command = _redoStack.removeLast();
    command.execute();
    _undoStack.add(command);
  }
}

// --- Concrete Commands ---

class MoveNodesCommand implements GraphCommand {
  final List<GeometryNode> nodes;
  final Offset delta;

  MoveNodesCommand(this.nodes, this.delta);

  @override
  void execute() {
    for (var node in nodes) {
      node.position += delta;
    }
  }

  @override
  void undo() {
    for (var node in nodes) {
      node.position -= delta;
    }
  }
}

class AddNodeCommand implements GraphCommand {
  final List<GeometryNode> graphList;
  final GeometryNode node;

  AddNodeCommand(this.graphList, this.node);

  @override
  void execute() {
    graphList.add(node);
  }

  @override
  void undo() {
    graphList.remove(node);
  }
}

class DeleteNodeCommand implements GraphCommand {
  final List<GeometryNode> graphList;
  final List<NodeLink> linkList;
  final GeometryNode node;
  final List<NodeLink> connectedLinks;

  DeleteNodeCommand(
      this.graphList, this.linkList, this.node, this.connectedLinks);

  @override
  void execute() {
    graphList.remove(node);
    for (var link in connectedLinks) {
      linkList.remove(link);
    }
  }

  @override
  void undo() {
    graphList.add(node);
    for (var link in connectedLinks) {
      linkList.add(link);
    }
  }
}

class AddLinkCommand implements GraphCommand {
  final List<NodeLink> linkList;
  final NodeLink link;

  AddLinkCommand(this.linkList, this.link);

  @override
  void execute() {
    linkList.add(link);
  }

  @override
  void undo() {
    linkList.remove(link);
  }
}
