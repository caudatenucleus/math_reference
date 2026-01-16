import 'dart:ui';
import 'package:vector_math/vector_math_64.dart';
import 'geometry_context.dart';

/// Represents a distinct object in the scene graph.
///
/// Unlike standard [GeometryNode]s which process data, [ObjectNode]s
/// represent persistent entities with transforms and hierarchy.
/// They bridge the gap between "Scene Objects" and "Nodes".
class ObjectNode extends GeometryNode {
  /// Local transformation of this object relative to its parent.
  Matrix4 localMatrix;

  /// Computed world matrix for Viewport/Gizmo (set by HierarchyManager).
  /// This is transient and not serialized.
  Matrix4 runtimeWorldMatrix = Matrix4.identity();

  ObjectNode({
    required super.id,
    required super.name,
    Offset position = Offset.zero,
    Matrix4? initialMatrix,
  }) : localMatrix = initialMatrix ?? Matrix4.identity(),
       super(
         inputs: [
           NodeSocket(
             id: 'parent',
             name: 'Parent',
             type: SocketType.matrix,
             isInput: true,
           ),
         ],
         outputs: [
           NodeSocket(
             id: 'children',
             name: 'Children',
             type: SocketType.matrix,
             isInput: false,
           ),
           NodeSocket(
             id: 'world_matrix',
             name: 'World Matrix',
             type: SocketType.matrix,
             isInput: false,
           ),
         ],
       ) {
    this.position = position;
  }

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    // 1. Get Parent Matrix
    final parentMatrix = inputs['parent'];

    // 2. Compute World Matrix
    final Matrix4 worldMatrix;
    if (parentMatrix is Matrix4) {
      worldMatrix = parentMatrix * localMatrix;
    } else {
      worldMatrix = localMatrix; // No parent, usage is local = world
    }

    // Return the world matrix for children to consume
    return worldMatrix;
  }

  @override
  Map<String, dynamic> toJson() {
    final json = super.toJson();
    // Serialize local matrix
    final storage = List<double>.filled(16, 0.0);
    localMatrix.copyIntoArray(storage);
    json['local_matrix'] = storage;
    return json;
  }

  @override
  void restoreState(Map<String, dynamic> json) {
    super.restoreState(json);
    if (json.containsKey('local_matrix')) {
      final List<dynamic> storage = json['local_matrix'];
      localMatrix = Matrix4.fromList(storage.cast<double>());
    }
  }
}

class CollectionInfoNode extends GeometryNode {
  CollectionInfoNode()
    : super(
        id: 'collection_info_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Collection Info',
        inputs: [],
        outputs: [
          NodeSocket(
            id: 'objects',
            name: 'Objects',
            type: SocketType.collection,
            isInput: false,
          ),
        ],
      );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    return {'objects': []};
  }
}
