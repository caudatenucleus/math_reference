import 'dart:typed_data';
import 'package:vector_math/vector_math_64.dart';
import 'geometry_context.dart';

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
