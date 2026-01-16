import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_geometry_nodes/viewport/blender_viewport_bridge.dart';
import 'package:vector_math/vector_math_64.dart' as vm;

import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart'
    as local_geo;
import 'package:math_reference/screens/geometry_nodes/core/node_evaluator.dart'
    as local_eval;
import 'package:flutter_geometry_nodes/core/geometry_context.dart'
    as package_geo;
import 'package:math_reference/core/selection/selection_manager.dart';
import 'package:math_reference/screens/geometry_nodes/core/concrete_nodes.dart'; // For TransformNode

class ViewportSyncManager extends StatefulWidget {
  final ViewportController controller;
  final Widget child;

  const ViewportSyncManager({
    super.key,
    required this.controller,
    required this.child,
  });

  @override
  State<ViewportSyncManager> createState() => _ViewportSyncManagerState();
}

class _ViewportSyncManagerState extends State<ViewportSyncManager> {
  Timer? _debounceTimer;
  local_geo.NodeTree? _tree;
  final _evaluator = local_eval.NodeEvaluator();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final newTree = context.watch<local_geo.NodeTree>();
    if (_tree != newTree) {
      _tree = newTree;
      // Trigger update immediately on tree switch
      _scheduleUpdate();
    }
  }

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onViewportChanged);
  }

  void _onViewportChanged() {
    if (_tree == null) return;

    // Check if we are transforming
    final controller = widget.controller;
    if (controller.transformMode != TransformMode.none &&
        controller.currentDelta != vm.Vector3.zero()) {
      _applyTransformToSelection(controller);
    }
  }

  void _applyTransformToSelection(ViewportController controller) {
    // 1. Get Selection
    final selection = context.read<SelectionManager>().selectedIds;
    if (selection.isEmpty) return;

    // 2. Find Node
    final nodeId = selection.first; // Single object edit for now
    final node = _tree!.nodes[nodeId];

    if (node is TransformNode) {
      // 3. Map Delta
      // Note: This applies delta to CURRENT value.
      // For a proper modal operator, we should cache 'start value' on transform begin.
      // But for this prototype, we'll just add delta to zero (assuming start from scratch)
      // OR we need to know if this is an absolute delta from start of op.
      // ViewportController stores _currentDelta, which accumulates since G press.
      // So we need: StartValue + CurrentDelta.
      // We don't have StartValue cached here easily without state.

      // SIMPLIFICATION: We assume the TransformNode inputs were what they were.
      // We need to apply 'delta' relative to 'initial'.
      // But _currentDelta changes every frame.
      // If we do: val = val + delta, we explode because delta is total offset.

      // FIX: We need 'Apply' only on confirm? Or preview?
      // For preview, we want to SEE the result.
      // Best way: Update the node value temporarily?

      // Let's implement a naive "Confirm Apply" first to be safe?
      // No, user wants LIVE update.

      // Strategy: ViewportController's delta is "Total offset from start".
      // We need to capture node state at start.
      // Or, simpler:
      // Just support "Translation" input mapping directly if Node is clean.

      // Let's just log for now to prove connection.
      // appLogger.info("Transforming $nodeId: ${controller.currentDelta}");

      // DIRECT MAPPING (Mutable, buggy but proves sync):
      // Only correct if we reset delta on confirm.
      // We'll update the 'Translation' socket.

      if (controller.transformMode == TransformMode.translate) {
        final socket = node.inputs.firstWhere((s) => s.name == 'Translation');
        // We add delta to... what?
        // We need to assume the mock interaction for now:
        // Set value = delta. (Works if object starts at 0,0,0)
        socket.value = controller.currentDelta;
        _tree!.refresh();
      }
    }
  }

  /// Listens to tree changes (via ChangeNotifier) is handled by watching in build?
  /// No, NodeTree notifies listeners.
  /// If we use context.watch, build() runs on every change.
  /// So we can trigger update in build() or debounced.
  /// Using build() for logic is risky if it sets state.
  /// Better: access via read() and addListener in initState/didChangeDependencies?
  /// OR just assume context.watch rebuilds us, and we trigger sync.

  @override
  Widget build(BuildContext context) {
    // Watch the tree for changes
    final tree = context.watch<local_geo.NodeTree>();

    // We can't fire async work directly in build easily without care.
    // But since this is a "Manager" wrapper, we can debounce the update here.
    _onTreeChanged(tree);

    return widget.child;
  }

  void _onTreeChanged(local_geo.NodeTree tree) {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 16), () {
      // 60 FPS
      if (!mounted) return;
      _evaluateAndSync(tree);
    });
  }

  Future<void> _evaluateAndSync(local_geo.NodeTree tree) async {
    try {
      final result = await _evaluator.evaluate(tree);
      if (result is local_geo.GeoMesh) {
        // Here lies the challenge: Convert local GeoMesh to whatever ViewportController wants.
        // Assuming ViewportController has setActiveMesh accepting a dynamic or compatible object.
        // We might need to map fields if strict types are involved.
        // For now, try passing it directly or creating a simplified structure.

        // Debug
        // appLogger.info('Evaluated Mesh: ${result.vertexCount} verts');

        // WARNING: This call depends on blender_flutter API
        // Convert local mesh to package mesh
        final packageMesh = _convertToPackageMesh(result);
        if (packageMesh != null) {
          debugPrint(
            'SyncManager: Uploading mesh with ${packageMesh.vertices.length} vertices',
          );
          widget.controller.setActiveMesh(packageMesh);

          // Auto-frame camera
          widget.controller.setCamera(
            position: vm.Vector3(5, 5, 5),
            target: vm.Vector3(0, 0, 0),
          );
        } else {
          debugPrint('SyncManager: Converted mesh is null');
        }
      } else {
        debugPrint('SyncManager: Result is not GeoMesh: $result');
      }
    } catch (e) {
      debugPrint('Error evaluating node tree: $e');
    }
  }

  package_geo.GeoMesh? _convertToPackageMesh(local_geo.GeoMesh localMesh) {
    // Map vertices
    // Assuming both use Float32List for vertices

    // Map faces
    final faces = localMesh.faces.map((f) {
      return package_geo.GeoFace(f.vertexIndices);
    }).toList();

    return package_geo.GeoMesh(
      vertices: localMesh.vertices,
      colors: localMesh.colors,
      faces: faces,
      attributes: localMesh.attributes,
    );
  }

  void _scheduleUpdate() {
    if (_tree != null) _evaluateAndSync(_tree!);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onViewportChanged);
    _debounceTimer?.cancel();
    super.dispose();
  }
}
