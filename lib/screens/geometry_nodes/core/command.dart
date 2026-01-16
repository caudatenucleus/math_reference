import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Abstract base class for all reversible actions.
abstract class Command {
  /// User-friendly name for UI specific undo/redo lists (e.g. "Add Node")
  String get name;

  /// Execute the command logic.
  void execute();

  /// Revert the command logic.
  void undo();
}

/// Manages the history of commands for Undo/Redo.
class NodeUndoManager extends ChangeNotifier {
  final List<Command> _undoStack = [];
  final List<Command> _redoStack = [];

  /// Maximum stack depth to prevent memory bloat (optional, can be infinite).
  final int maxHistory;

  NodeUndoManager({this.maxHistory = 50});

  bool get canUndo => _undoStack.isNotEmpty;
  bool get canRedo => _redoStack.isNotEmpty;

  String? get curUndoName => canUndo ? _undoStack.last.name : null;
  String? get curRedoName => canRedo ? _redoStack.last.name : null;

  /// Execute a new command and push to stack.
  void execute(Command command) {
    command.execute();
    _undoStack.add(command);
    _redoStack.clear();

    // Trim history
    if (_undoStack.length > maxHistory) {
      _undoStack.removeAt(0);
    }

    notifyListeners();
  }

  /// Undo the last command.
  void undo() {
    if (!canUndo) return;
    final command = _undoStack.removeLast();
    command.undo();
    _redoStack.add(command);
    notifyListeners();
  }

  /// Redo the previously undone command.
  void redo() {
    if (!canRedo) return;
    final command = _redoStack.removeLast();
    command.execute();
    _undoStack.add(command);
    notifyListeners();
  }

  /// Clear history (e.g. on new project).
  void clear() {
    _undoStack.clear();
    _redoStack.clear();
    notifyListeners();
  }
}
