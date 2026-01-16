import 'dart:ui';
import 'package:flutter/foundation.dart';
import '../command.dart';
import '../geometry_context.dart';

// --------------------------------------------------------------------------
// NODE COMMANDS
// --------------------------------------------------------------------------

class AddNodeCommand extends Command {
  final NodeTree tree;
  final GeometryNode node;

  AddNodeCommand(this.tree, this.node);

  @override
  String get name => 'Add ${node.name}';

  @override
  void execute() {
    tree.addNode(node);
  }

  @override
  void undo() {
    tree.removeNode(node.id);
  }
}

class RemoveNodeCommand extends Command {
  final NodeTree tree;
  final String nodeId;

  // State to restore
  late GeometryNode? _removedNode;
  late List<NodeLink> _removedLinks;

  RemoveNodeCommand(this.tree, this.nodeId);

  @override
  String get name => 'Delete Node';

  @override
  void execute() {
    _removedNode = tree.nodes[nodeId];
    if (_removedNode == null) return;

    // Capture links connected to this node before removal
    _removedLinks = tree.links
        .where((link) => link.fromNodeId == nodeId || link.toNodeId == nodeId)
        .toList();

    tree.removeNode(nodeId);
    // Tree.removeNode might care about links, but let's assume valid state updates
    // Actually, tree.removeNode usually only removes the node.
    // We should explicitly remove links if the tree doesn't handle it automatically.
    // Checking internal NodeTree implementation...
    // If it doesn't auto-remove links, we must do it here.
    // For safety, let's remove them from the tree explicitly.
    for (final link in _removedLinks) {
      tree.removeLink(link.id);
    }
  }

  @override
  void undo() {
    if (_removedNode != null) {
      tree.addNode(_removedNode!);
      for (final link in _removedLinks) {
        // We use the raw add method or recreate?
        // NodeTree usually has addLink.
        // We need to support restoring exact link objects or IDs.
        tree.restoreLink(link);
      }
    }
  }
}

class MoveNodeCommand extends Command {
  final NodeTree tree;
  final String nodeId;
  final Offset oldPos;
  final Offset newPos;

  MoveNodeCommand(this.tree, this.nodeId, this.oldPos, this.newPos);

  @override
  String get name => 'Move Node';

  @override
  void execute() {
    final node = tree.nodes[nodeId];
    if (node != null) {
      node.position = newPos;
      tree.refresh();
    }
  }

  @override
  void undo() {
    final node = tree.nodes[nodeId];
    if (node != null) {
      node.position = oldPos;
      tree.refresh();
    }
  }
}

// --------------------------------------------------------------------------
// LINK COMMANDS
// --------------------------------------------------------------------------

class AddLinkCommand extends Command {
  final NodeTree tree;
  final String fromNodeId;
  final String fromSocketId;
  final String toNodeId;
  final String toSocketId;

  // Capture the created link ID for undo
  String? _createdLinkId;
  // Capture removed links (replacement) for undo
  final List<NodeLink> _replacedLinks = [];

  AddLinkCommand(
    this.tree, {
    required this.fromNodeId,
    required this.fromSocketId,
    required this.toNodeId,
    required this.toSocketId,
  });

  @override
  String get name => 'Connect Link';

  @override
  void execute() {
    // 0. Validate socket type compatibility
    final fromNode = tree.nodes[fromNodeId];
    final toNode = tree.nodes[toNodeId];
    if (fromNode == null || toNode == null) return;

    final fromSocket = fromNode.outputs
        .where((s) => s.id == fromSocketId)
        .firstOrNull;
    final toSocket = toNode.inputs.where((s) => s.id == toSocketId).firstOrNull;
    if (fromSocket == null || toSocket == null) return;

    // Type compatibility check - reject mismatched types
    if (!_areTypesCompatible(fromSocket.type, toSocket.type)) {
      debugPrint('Type mismatch: ${fromSocket.type} → ${toSocket.type}');
      return;
    }

    // 1. Check for existing links to the target socket (Replacement Logic)
    // We assume input sockets generally only accept one connection unless specified otherwise.
    // For now, enforce single connection for all inputs.
    final existingLinks = tree.links
        .where((l) => l.toSocketId == toSocketId)
        .toList();
    for (final link in existingLinks) {
      _replacedLinks.add(link);
      tree.removeLink(link.id);
    }

    // 2. Add the new link
    // Prevent duplicates
    final bool alreadyExists = tree.links.any(
      (l) =>
          l.fromNodeId == fromNodeId &&
          l.fromSocketId == fromSocketId &&
          l.toNodeId == toNodeId &&
          l.toSocketId == toSocketId,
    );

    if (alreadyExists) return;

    final link = NodeLink(
      fromNodeId: fromNodeId,
      fromSocketId: fromSocketId,
      toNodeId: toNodeId,
      toSocketId: toSocketId,
    );
    _createdLinkId = link.id;
    tree.restoreLink(link);
  }

  /// Check if source and target socket types are compatible.
  /// Compatible types: same type, or float↔integer implicit conversion
  bool _areTypesCompatible(SocketType source, SocketType target) {
    if (source == target) return true;

    // Implicit numeric conversions (Blender allows float↔int)
    const numericTypes = {SocketType.float, SocketType.integer};
    if (numericTypes.contains(source) && numericTypes.contains(target)) {
      return true;
    }

    // No other implicit conversions allowed
    return false;
  }

  @override
  void undo() {
    // 1. Remove the link we created
    if (_createdLinkId != null) {
      tree.removeLink(_createdLinkId!);
    }

    // 2. Restore any links we replaced
    for (final link in _replacedLinks) {
      tree.restoreLink(link);
    }
  }
}

class RemoveLinkCommand extends Command {
  final NodeTree tree;
  final String linkId;

  late NodeLink? _removedLink;

  RemoveLinkCommand(this.tree, this.linkId);

  @override
  String get name => 'Remove Link';

  @override
  void execute() {
    _removedLink = tree.links.firstWhere(
      (l) => l.id == linkId,
      orElse: () => throw Exception('Link not found'),
    );
    tree.removeLink(linkId);
  }

  @override
  void undo() {
    if (_removedLink != null) {
      tree.restoreLink(_removedLink!);
    }
  }
}
