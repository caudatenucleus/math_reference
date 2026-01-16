import 'dart:typed_data';
import 'package:vector_math/vector_math_64.dart';
import 'geometry_context.dart';
import 'mesh_operations.dart';

/// The final output of the geometry tree.
class GroupOutputNode extends GeometryNode {
  GroupOutputNode()
    : super(
        id: 'output_0',
        name: 'Group Output',
        inputs: [
          NodeSocket(
            id: 'in_geo',
            name: 'Geometry',
            type: SocketType.geometry,
            isInput: true,
          ),
        ],
        outputs: [],
      );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    // Pass through valid geometry, or null if nothing connected
    return inputs['in_geo'];
  }
}

/// Generates a Cube mesh.
/// Matches Blender's "Mesh Primitive Cube" node.
class CubeNode extends GeometryNode {
  CubeNode()
    : super(
        id: 'cube_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Cube',
        inputs: [
          NodeSocket(
            id: 'size_x',
            name: 'Size X',
            type: SocketType.float,
            isInput: true,
            value: 2.0,
          ),
          NodeSocket(
            id: 'size_y',
            name: 'Size Y',
            type: SocketType.float,
            isInput: true,
            value: 2.0,
          ),
          NodeSocket(
            id: 'size_z',
            name: 'Size Z',
            type: SocketType.float,
            isInput: true,
            value: 2.0,
          ),
        ],
        outputs: [
          NodeSocket(
            id: 'out_geo',
            name: 'Geometry',
            type: SocketType.geometry,
            isInput: false,
          ),
        ],
      );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    final sizeX = (inputs['size_x'] as num?)?.toDouble() ?? 2.0;
    final sizeY = (inputs['size_y'] as num?)?.toDouble() ?? 2.0;
    final sizeZ = (inputs['size_z'] as num?)?.toDouble() ?? 2.0;

    return GeoMesh.cubeWithSize(sizeX: sizeX, sizeY: sizeY, sizeZ: sizeZ);
  }
}

/// Translates/Rotates/Scales geometry.
class TransformNode extends GeometryNode {
  TransformNode()
    : super(
        id: 'transform_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Transform',
        inputs: [
          NodeSocket(
            id: 'in_geo',
            name: 'Geometry',
            type: SocketType.geometry,
            isInput: true,
          ),
          NodeSocket(
            id: 'in_translation',
            name: 'Translation',
            type: SocketType.vector,
            isInput: true,
            value: Vector3.zero(),
          ),
          NodeSocket(
            id: 'in_rotation',
            name: 'Rotation',
            type: SocketType.rotation,
            isInput: true,
            value: Quaternion.identity(),
          ),
          NodeSocket(
            id: 'in_scale',
            name: 'Scale',
            type: SocketType.vector,
            isInput: true,
            value: Vector3(1, 1, 1),
          ),
        ],
        outputs: [
          NodeSocket(
            id: 'out_geo',
            name: 'Geometry',
            type: SocketType.geometry,
            isInput: false,
          ),
        ],
      );

  // Runtime cache for interaction (picking/gizmos). NOT serialized.
  Matrix4 runtimeWorldMatrix = Matrix4.identity();

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    final GeoMesh? inputMesh = inputs['in_geo'] as GeoMesh?;
    if (inputMesh == null) return null;

    final Vector3 translation =
        inputs['in_translation'] as Vector3? ?? Vector3.zero();
    final Quaternion rotation =
        inputs['in_rotation'] as Quaternion? ?? Quaternion.identity();
    final Vector3 scale = inputs['in_scale'] as Vector3? ?? Vector3(1, 1, 1);

    // Copy vertices to avoid mutating the original (DAG safety)
    final newVertices = Float32List.fromList(inputMesh.vertices);

    // 1. Create model matrix (T * R * S)
    final modelMatrix = Matrix4.compose(translation, rotation, scale);

    // 2. Apply transformation
    // We do it on CPU here to maintain compatibility with existing
    // software renderer until full GPU migration.
    for (int i = 0; i < newVertices.length; i += 3) {
      // Read column vector v (x, y, z, 1.0) implicitly
      final v = Vector4(
        newVertices[i],
        newVertices[i + 1],
        newVertices[i + 2],
        1.0,
      );

      // v' = M * v
      final vPrime = modelMatrix * v;

      newVertices[i] = vPrime.x;
      newVertices[i + 1] = vPrime.y;
      newVertices[i + 2] = vPrime.z;
    }

    // Update runtime cache
    runtimeWorldMatrix = modelMatrix;

    return GeoMesh(
      vertices: newVertices,
      colors: inputMesh.colors,
      faces: inputMesh.faces,
    );
  }
}

/// The input interface for a geometry group.
class GroupInputNode extends GeometryNode {
  GroupInputNode()
    : super(
        id: 'input_0',
        name: 'Group Input',
        inputs: [],
        outputs: [
          NodeSocket(
            id: 'out_geo',
            name: 'Geometry',
            type: SocketType.geometry,
            isInput: false,
          ),
        ],
      );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    return null;
  }
}

/// Extrude Mesh Node
/// Extrudes selected faces of a mesh.
class ExtrudeMeshNode extends GeometryNode {
  ExtrudeMeshNode()
      : super(
          id: 'extrude_mesh_${DateTime.now().millisecondsSinceEpoch}',
          name: 'Extrude Mesh',
          inputs: [
            NodeSocket(
              id: 'mesh',
              name: 'Mesh',
              type: SocketType.geometry,
              isInput: true,
            ),
            NodeSocket(
              id: 'selection',
              name: 'Selection',
              type: SocketType.boolean,
              isInput: true,
              value: true, // Default to all selected
            ),
            NodeSocket(
              id: 'offset_scale',
              name: 'Offset Scale',
              type: SocketType.vector, // or float for normal direction
              isInput: true,
              value: Vector3(0, 0, 1),
            ),
          ],
          outputs: [
            NodeSocket(
              id: 'mesh',
              name: 'Mesh',
              type: SocketType.geometry,
              isInput: false,
            ),
            NodeSocket(
              id: 'top',
              name: 'Top',
              type: SocketType.boolean,
              isInput: false,
            ),
             NodeSocket(
              id: 'side',
              name: 'Side',
              type: SocketType.boolean,
              isInput: false,
            ),
          ],
        );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    final mesh = inputs['mesh'];
    if (mesh is! GeoMesh) return mesh;

    // Evaluate selection field
    // TODO: Support Field Evaluation context proper (using Field/Context)
    // For now, assume uniform bool or evaluate simple fields?
    // Current EvaluationContext is very basic.
    // If input 'selection' is a list<bool> (evaluated field), use it.
    // If it's a single bool, expand it.
    
    final rawSel = inputs['selection'];
    List<bool> selection;
    if (rawSel is List) {
       selection = rawSel.cast<bool>(); // Dangerous cast?
    } else if (rawSel is bool) {
       selection = List.filled(mesh.faces.length, rawSel);
    } else {
       selection = List.filled(mesh.faces.length, true);
    }

    final offset = (inputs['offset_scale'] as Vector3?) ?? Vector3(0, 0, 1);

    return MeshOperations.extrudeMesh(mesh, selection, offset);
  }
}

/// Scale Elements Node
/// Scales selected elements (faces) relative to their centers.
class ScaleElementsNode extends GeometryNode {
  ScaleElementsNode()
      : super(
          id: 'scale_elements_${DateTime.now().millisecondsSinceEpoch}',
          name: 'Scale Elements',
          inputs: [
            NodeSocket(
              id: 'mesh',
              name: 'Mesh',
              type: SocketType.geometry,
              isInput: true,
            ),
            NodeSocket(
              id: 'selection',
              name: 'Selection',
              type: SocketType.boolean,
              isInput: true,
              value: true,
            ),
            NodeSocket(
              id: 'scale',
              name: 'Scale',
              type: SocketType.vector,
              isInput: true,
              value: Vector3(1, 1, 1),
            ),
          ],
          outputs: [
            NodeSocket(
              id: 'mesh',
              name: 'Mesh',
              type: SocketType.geometry,
              isInput: false,
            ),
          ],
        );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    final mesh = inputs['mesh'];
    if (mesh is! GeoMesh) return mesh;

    // Evaluate selection
    final rawSel = inputs['selection'];
    List<bool> selection;
    if (rawSel is List) {
       selection = rawSel.cast<bool>();
    } else if (rawSel is bool) {
       selection = List.filled(mesh.faces.length, rawSel);
    } else {
       selection = List.filled(mesh.faces.length, true);
    }

    // Evaluate scale
    // If float provided instead of vector, uniform scale
    var scale = inputs['scale'];
    if (scale is num) {
      double s = scale.toDouble();
      scale = Vector3(s, s, s);
    } else if (scale is! Vector3) {
      scale = Vector3(1, 1, 1);
    }

    return MeshOperations.scaleElements(mesh, selection, scale);
  }
}

/// Subdivide Mesh Node
class SubdivideMeshNode extends GeometryNode {
  SubdivideMeshNode()
      : super(
          id: 'subdivide_mesh_${DateTime.now().millisecondsSinceEpoch}',
          name: 'Subdivide Mesh',
          inputs: [
            NodeSocket(
              id: 'mesh',
              name: 'Mesh',
              type: SocketType.geometry,
              isInput: true,
            ),
            NodeSocket(
              id: 'level',
              name: 'Level',
              type: SocketType.integer,
              isInput: true,
              value: 1,
            ),
          ],
          outputs: [
            NodeSocket(
              id: 'mesh',
              name: 'Mesh',
              type: SocketType.geometry,
              isInput: false,
            ),
          ],
        );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    final mesh = inputs['mesh'];
    if (mesh is! GeoMesh) return mesh;

    final level = (inputs['level'] as num?)?.toInt() ?? 1;

    return MeshOperations.subdivideMesh(mesh, level);
  }
}

/// Triangulate Mesh Node
class TriangulateNode extends GeometryNode {
  TriangulateNode()
      : super(
          id: 'triangulate_mesh_${DateTime.now().millisecondsSinceEpoch}',
          name: 'Triangulate',
          inputs: [
            NodeSocket(
              id: 'mesh',
              name: 'Mesh',
              type: SocketType.geometry,
              isInput: true,
            ),
          ],
          outputs: [
            NodeSocket(
              id: 'mesh',
              name: 'Mesh',
              type: SocketType.geometry,
              isInput: false,
            ),
          ],
        );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    final mesh = inputs['mesh'];
    if (mesh is! GeoMesh) return mesh;
    return MeshOperations.triangulateMesh(mesh);
  }
}
