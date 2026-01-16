import 'package:flutter/material.dart'; // For Color class
import 'package:vector_math/vector_math_64.dart' hide Colors;
import 'geometry_context.dart';

// --- BLENDER NODES ---

class BlenderMathNode extends GeometryNode {
  BlenderMathNode()
    : super(
        id: 'blender_math_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Math Expression',
        inputs: [
          NodeSocket(
            id: 'expr',
            name: 'Expression',
            type: SocketType.string,
            isInput: true,
            value: "sin(x)",
          ),
        ],
        outputs: [
          NodeSocket(
            id: 'result',
            name: 'Result',
            type: SocketType.float,
            isInput: false,
          ),
        ],
      );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    return 0.0;
  }
}

class BlenderGeometryNode extends GeometryNode {
  BlenderGeometryNode()
    : super(
        id: 'blender_geo_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Blender Geometry',
        inputs: [
          NodeSocket(
            id: 'input',
            name: 'Input',
            type: SocketType.float,
            isInput: true,
          ),
        ],
        outputs: [
          NodeSocket(
            id: 'mesh',
            name: 'Mesh Data',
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
    return GeoMesh.cube();
  }
}

// --- MESH PRIMITIVES ---

class PlaneNode extends GeometryNode {
  PlaneNode()
    : super(
        id: 'plane_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Plane',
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
            id: 'verts_x',
            name: 'Vertices X',
            type: SocketType.float,
            isInput: true,
            value: 2.0,
          ), // int treated as float here
          NodeSocket(
            id: 'verts_y',
            name: 'Vertices Y',
            type: SocketType.float,
            isInput: true,
            value: 2.0,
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
            id: 'uv_map',
            name: 'UV Map',
            type: SocketType.vector,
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
    final vertsX = (inputs['verts_x'] as num?)?.toInt() ?? 2;
    final vertsY = (inputs['verts_y'] as num?)?.toInt() ?? 2;

    final mesh = GeoMesh.grid(
      sizeX: sizeX,
      sizeY: sizeY,
      verticesX: vertsX,
      verticesY: vertsY,
    );
    return {'mesh': mesh, 'uv_map': mesh.attributes['uv']};
  }
}

class UVSphereNode extends GeometryNode {
  UVSphereNode()
    : super(
        id: 'uv_sphere_${DateTime.now().millisecondsSinceEpoch}',
        name: 'UV Sphere',
        inputs: [
          NodeSocket(
            id: 'segments',
            name: 'Segments',
            type: SocketType.float,
            isInput: true,
            value: 32.0,
          ),
          NodeSocket(
            id: 'rings',
            name: 'Rings',
            type: SocketType.float,
            isInput: true,
            value: 16.0,
          ),
          NodeSocket(
            id: 'radius',
            name: 'Radius',
            type: SocketType.float,
            isInput: true,
            value: 1.0,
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
            id: 'uv_map',
            name: 'UV Map',
            type: SocketType.vector,
            isInput: false,
          ),
        ],
      );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    final segments = (inputs['segments'] as num?)?.toInt() ?? 32;
    final rings = (inputs['rings'] as num?)?.toInt() ?? 16;
    final radius = (inputs['radius'] as num?)?.toDouble() ?? 1.0;

    final mesh = GeoMesh.uvSphere(
      segments: segments,
      rings: rings,
      radius: radius,
    );
    return {'mesh': mesh, 'uv_map': mesh.attributes['uv']};
  }
}

class IcoSphereNode extends GeometryNode {
  IcoSphereNode()
    : super(
        id: 'ico_sphere_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Ico Sphere',
        inputs: [
          NodeSocket(
            id: 'radius',
            name: 'Radius',
            type: SocketType.float,
            isInput: true,
            value: 1.0,
          ),
          NodeSocket(
            id: 'subdivisions',
            name: 'Subdivisions',
            type: SocketType.float,
            isInput: true,
            value: 2.0,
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
    return GeoMesh.cube();
  }
}

class CylinderNode extends GeometryNode {
  CylinderNode()
    : super(
        id: 'cylinder_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Cylinder',
        inputs: [
          NodeSocket(
            id: 'vertices',
            name: 'Vertices',
            type: SocketType.float,
            isInput: true,
            value: 32.0,
          ),
          NodeSocket(
            id: 'radius',
            name: 'Radius',
            type: SocketType.float,
            isInput: true,
            value: 1.0,
          ),
          NodeSocket(
            id: 'depth',
            name: 'Depth',
            type: SocketType.float,
            isInput: true,
            value: 2.0,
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
            id: 'uv_map',
            name: 'UV Map',
            type: SocketType.vector,
            isInput: false,
          ),
          NodeSocket(
            id: 'top',
            name: 'Top',
            type: SocketType.geometry,
            isInput: false,
          ), // Selection mask
          NodeSocket(
            id: 'side',
            name: 'Side',
            type: SocketType.geometry,
            isInput: false,
          ), // Selection mask
          NodeSocket(
            id: 'bottom',
            name: 'Bottom',
            type: SocketType.geometry,
            isInput: false,
          ), // Selection mask
        ],
      );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    final vertices = (inputs['vertices'] as num?)?.toInt() ?? 32;
    final radius = (inputs['radius'] as num?)?.toDouble() ?? 1.0;
    final depth = (inputs['depth'] as num?)?.toDouble() ?? 2.0;

    final mesh = GeoMesh.cylinder(
      vertices: vertices,
      radius: radius,
      depth: depth,
    );
    return {'mesh': mesh, 'uv_map': mesh.attributes['uv']};
  }
}

class ConeNode extends GeometryNode {
  ConeNode()
    : super(
        id: 'cone_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Cone',
        inputs: [
          NodeSocket(
            id: 'vertices',
            name: 'Vertices',
            type: SocketType.float,
            isInput: true,
            value: 32.0,
          ),
          NodeSocket(
            id: 'radius_top',
            name: 'Radius Top',
            type: SocketType.float,
            isInput: true,
            value: 0.0,
          ),
          NodeSocket(
            id: 'radius_bottom',
            name: 'Radius Bottom',
            type: SocketType.float,
            isInput: true,
            value: 1.0,
          ),
          NodeSocket(
            id: 'depth',
            name: 'Depth',
            type: SocketType.float,
            isInput: true,
            value: 2.0,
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
            id: 'uv_map',
            name: 'UV Map',
            type: SocketType.vector,
            isInput: false,
          ),
        ],
      );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    final vertices = (inputs['vertices'] as num?)?.toInt() ?? 32;
    final radiusTop = (inputs['radius_top'] as num?)?.toDouble() ?? 0.0;
    final radiusBottom = (inputs['radius_bottom'] as num?)?.toDouble() ?? 1.0;
    final depth = (inputs['depth'] as num?)?.toDouble() ?? 2.0;

    final mesh = GeoMesh.cone(
      vertices: vertices,
      radiusTop: radiusTop,
      radiusBottom: radiusBottom,
      depth: depth,
    );
    return {'mesh': mesh, 'uv_map': mesh.attributes['uv']};
  }
}

class TorusNode extends GeometryNode {
  TorusNode()
    : super(
        id: 'torus_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Torus',
        inputs: [
          NodeSocket(
            id: 'major_segments',
            name: 'Major Segments',
            type: SocketType.float,
            isInput: true,
            value: 48.0,
          ),
          NodeSocket(
            id: 'minor_segments',
            name: 'Minor Segments',
            type: SocketType.float,
            isInput: true,
            value: 12.0,
          ),
          NodeSocket(
            id: 'major_radius',
            name: 'Major Radius',
            type: SocketType.float,
            isInput: true,
            value: 1.0,
          ),
          NodeSocket(
            id: 'minor_radius',
            name: 'Minor Radius',
            type: SocketType.float,
            isInput: true,
            value: 0.25,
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
            id: 'uv_map',
            name: 'UV Map',
            type: SocketType.vector,
            isInput: false,
          ),
        ],
      );
  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    final majorSegments = (inputs['major_segments'] as num?)?.toInt() ?? 48;
    final minorSegments = (inputs['minor_segments'] as num?)?.toInt() ?? 12;
    final majorRadius = (inputs['major_radius'] as num?)?.toDouble() ?? 1.0;
    final minorRadius = (inputs['minor_radius'] as num?)?.toDouble() ?? 0.25;

    final mesh = GeoMesh.torus(
      majorSegments: majorSegments,
      minorSegments: minorSegments,
      majorRadius: majorRadius,
      minorRadius: minorRadius,
    );
    return {'mesh': mesh, 'uv_map': mesh.attributes['uv']};
  }
}

// --- CURVE PRIMITIVES ---

class BezierCurveNode extends GeometryNode {
  BezierCurveNode()
    : super(
        id: 'bezier_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Bezier Segment',
        inputs: [
          NodeSocket(
            id: 'start',
            name: 'Start',
            type: SocketType.vector,
            isInput: true,
            value: Vector3(-1, 0, 0),
          ),
          NodeSocket(
            id: 'start_handle',
            name: 'Start Handle',
            type: SocketType.vector,
            isInput: true,
            value: Vector3(-0.5, 0.5, 0),
          ),
          NodeSocket(
            id: 'end_handle',
            name: 'End Handle',
            type: SocketType.vector,
            isInput: true,
            value: Vector3(0.5, 0.5, 0),
          ),
          NodeSocket(
            id: 'end',
            name: 'End',
            type: SocketType.vector,
            isInput: true,
            value: Vector3(1, 0, 0),
          ),
          NodeSocket(
            id: 'resolution',
            name: 'Resolution',
            type: SocketType.float,
            isInput: true,
            value: 16.0,
          ),
        ],
        outputs: [
          NodeSocket(
            id: 'curve',
            name: 'Curve',
            type: SocketType.geometry,
            isInput: false,
          ), // Using geometry type for now
        ],
      );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    final start = inputs['start'] as Vector3;
    final startHandle = inputs['start_handle'] as Vector3;
    final endHandle = inputs['end_handle'] as Vector3;
    final end = inputs['end'] as Vector3;
    final resolution = (inputs['resolution'] as double).toInt().clamp(2, 256);

    final points = <Vector3>[];
    for (int i = 0; i <= resolution; i++) {
      final t = i / resolution;
      final u = 1 - t;
      final tt = t * t;
      final uu = u * u;
      final uuu = uu * u;
      final ttt = tt * t;

      final p =
          (start * uuu) +
          (startHandle * 3 * uu * t) +
          (endHandle * 3 * u * tt) +
          (end * ttt);
      points.add(p);
    }

    return GeoCurve(controlPoints: points, type: CurveType.poly);
  }
}

class CircleCurveNode extends GeometryNode {
  CircleCurveNode()
    : super(
        id: 'circle_curve_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Curve Circle',
        inputs: [
          NodeSocket(
            id: 'resolution',
            name: 'Resolution',
            type: SocketType.float,
            isInput: true,
            value: 32.0,
          ),
          NodeSocket(
            id: 'radius',
            name: 'Radius',
            type: SocketType.float,
            isInput: true,
            value: 1.0,
          ),
        ],
        outputs: [
          NodeSocket(
            id: 'curve',
            name: 'Curve',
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

class LineCurveNode extends GeometryNode {
  LineCurveNode()
    : super(
        id: 'line_curve_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Curve Line',
        inputs: [
          NodeSocket(
            id: 'start',
            name: 'Start',
            type: SocketType.vector,
            isInput: true,
            value: Vector3.zero(),
          ),
          NodeSocket(
            id: 'end',
            name: 'End',
            type: SocketType.vector,
            isInput: true,
            value: Vector3(0, 0, 1),
          ),
        ],
        outputs: [
          NodeSocket(
            id: 'curve',
            name: 'Curve',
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

// --- MATH & UTILITIES ---

class MathObjectNode extends GeometryNode {
  MathObjectNode()
    : super(
        id: 'math_obj_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Math Object',
        inputs: [
          NodeSocket(
            id: 'function',
            name: 'Function',
            type: SocketType.float,
            isInput: true,
          ), // Enum placeholder
        ],
        outputs: [
          NodeSocket(
            id: 'value',
            name: 'Value',
            type: SocketType.float,
            isInput: false,
          ),
        ],
      );
  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    return 0.0;
  }
}

class FractalNode extends GeometryNode {
  FractalNode()
    : super(
        id: 'fractal_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Fractal Noise',
        inputs: [
          NodeSocket(
            id: 'scale',
            name: 'Scale',
            type: SocketType.float,
            isInput: true,
            value: 5.0,
          ),
          NodeSocket(
            id: 'detail',
            name: 'Detail',
            type: SocketType.float,
            isInput: true,
            value: 2.0,
          ),
          NodeSocket(
            id: 'roughness',
            name: 'Roughness',
            type: SocketType.float,
            isInput: true,
            value: 0.5,
          ),
        ],
        outputs: [
          NodeSocket(
            id: 'fac',
            name: 'Fac',
            type: SocketType.float,
            isInput: false,
          ),
          NodeSocket(
            id: 'color',
            name: 'Color',
            type: SocketType.color,
            isInput: false,
          ),
        ],
      );
  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    return 0.0;
  }
}

class VectorMathNode extends GeometryNode {
  VectorMathNode()
    : super(
        id: 'vec_math_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Vector Math',
        inputs: [
          NodeSocket(
            id: 'vec1',
            name: 'Vector',
            type: SocketType.vector,
            isInput: true,
            value: Vector3.zero(),
          ),
          NodeSocket(
            id: 'vec2',
            name: 'Vector',
            type: SocketType.vector,
            isInput: true,
            value: Vector3.zero(),
          ),
          NodeSocket(
            id: 'scale',
            name: 'Scale',
            type: SocketType.float,
            isInput: true,
            value: 1.0,
          ),
          NodeSocket(
            id: 'operation',
            name: 'Op',
            type: SocketType.float,
            isInput: true,
            value: 0.0,
          ),
        ],
        outputs: [
          NodeSocket(
            id: 'vector',
            name: 'Vector',
            type: SocketType.vector,
            isInput: false,
          ),
          NodeSocket(
            id: 'float',
            name: 'Value',
            type: SocketType.float,
            isInput: false,
          ),
        ],
      );
  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    final v1 = inputs['vec1'] as Vector3? ?? Vector3.zero();
    final v2 = inputs['vec2'] as Vector3? ?? Vector3.zero();
    final scale = (inputs['scale'] as num?)?.toDouble() ?? 1.0;
    final op = (inputs['operation'] as num?)?.toInt() ?? 0;

    Vector3 resultVec = Vector3.zero();
    double resultFloat = 0.0;

    switch (op) {
      case 0: // Add
        resultVec = v1 + v2;
        break;
      case 1: // Subtract
        resultVec = v1 - v2;
        break;
      case 2: // Multiply (element-wise)
        resultVec = Vector3(v1.x * v2.x, v1.y * v2.y, v1.z * v2.z);
        break;
      case 3: // Divide (element-wise)
        resultVec = Vector3(
          v2.x != 0 ? v1.x / v2.x : 0,
          v2.y != 0 ? v1.y / v2.y : 0,
          v2.z != 0 ? v1.z / v2.z : 0,
        );
        break;
      case 4: // Cross Product
        resultVec = v1.cross(v2);
        break;
      case 5: // Dot Product
        resultFloat = v1.dot(v2);
        break;
      case 6: // Normalize
        resultVec = v1.normalized();
        break;
      case 7: // Length
        resultFloat = v1.length;
        break;
      case 8: // Distance
        resultFloat = (v1 - v2).length;
        break;
      case 9: // Scale
        resultVec = v1 * scale;
        break;
      case 10: // Reflect
        resultVec = v1.reflected(v2.normalized());
        break;
      case 11: // Project
        final denom = v2.dot(v2);
        resultVec = denom != 0 ? v2 * (v1.dot(v2) / denom) : Vector3.zero();
        break;
    }

    return {'vector': resultVec, 'float': resultFloat};
  }
}

class BooleanMathNode extends GeometryNode {
  BooleanMathNode()
    : super(
        id: 'bool_math_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Boolean Math',
        inputs: [
          NodeSocket(
            id: 'a',
            name: 'A',
            type: SocketType.float,
            isInput: true,
            value: 0.0,
          ), // Using float as bool for now
          NodeSocket(
            id: 'b',
            name: 'B',
            type: SocketType.float,
            isInput: true,
            value: 0.0,
          ),
        ],
        outputs: [
          NodeSocket(
            id: 'result',
            name: 'Result',
            type: SocketType.float,
            isInput: false,
          ),
        ],
      );
  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    return 0.0;
  }
}

class BooleanNode extends GeometryNode {
  BooleanNode()
    : super(
        id: 'boolean_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Boolean',
        inputs: [],
        outputs: [
          NodeSocket(
            id: 'value',
            name: 'Boolean',
            type: SocketType.boolean,
            isInput: false,
            value: false, // Default value storage
          ),
        ],
      );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    // The output value is stored in the socket's value directly?
    // Usually outputs computations. For a constant node, we might look up its own socket value?
    // Or we provide a way to set it in UI.
    // Let's assume the UI updates the output socket's 'value' field directly (like inputs).
    // But 'outputs' usually don't have stored values that persist, inputs do.
    // However, for a "Input Node" (like Integer, Boolean), the *node itself* holds the state.
    // Let's store it in the first output socket's value for now, or a separate field.
    // To be consistent with inputs, let's treat it as a property we read.

    // Actually, `execute` returns the outputs.
    // We need to know the current *user set* value.
    // Usually these nodes have a public property or storing it in the socket 'value' field is fine.
    // See `inputs` logic: `_SocketWidget` updates `socket.value`.
    // But direct Output sockets aren't usually edited in UI.
    // Exception: Input Nodes (Value, RGB, Boolean).
    // So YES, we will render a widget for the *Output* socket if it's an Input Node?
    // Or just render a custom body for the node?
    // Blender puts the toggle inside the node body.
    // I need to implement a "custom body" or "internal parameter" system.
    // For simplicity: I'll stick to `outputs[0].value`.

    final bool val = outputs[0].value as bool? ?? false;
    return {'value': val}; // Map id -> value
    // Note: Consumers expect a Field ideally? Or raw value?
    // MathNode expects List/Field.
    // Let's return raw boolean for now, and `getField` can wrap it.
    // Boolean is not a standard type in my `getField` yet, assume float (1.0/0.0) or implement generic.
  }
}

class ColorNode extends GeometryNode {
  ColorNode()
    : super(
        id: 'color_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Color',
        inputs: [],
        outputs: [
          NodeSocket(
            id: 'color',
            name: 'Color',
            type: SocketType.color,
            isInput: false,
            value: const Color(0xFFE8D540), // Default yellow/white
          ),
        ],
      );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    // Return Color object or Vector4?
    // Geometry Nodes usually treat color as Vector4 (RGBA).
    // But for Flutter UI compat, we store Color.
    // Consumers (Shader) will need Vector4.
    // Let's store Color for now.
    final color = outputs[0].value as Color? ?? Colors.white;
    return {'color': color};
  }
}

class ImageNode extends GeometryNode {
  ImageNode()
    : super(
        id: 'image_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Image',
        inputs: [],
        outputs: [
          NodeSocket(
            id: 'image',
            name: 'Image',
            type: SocketType.image,
            isInput: false,
            value: null, // Stores image path or data
          ),
        ],
      );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    // Return image data reference
    return {'image': outputs[0].value};
  }
}

class IntegerNode extends GeometryNode {
  IntegerNode()
    : super(
        id: 'integer_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Integer',
        inputs: [],
        outputs: [
          NodeSocket(
            id: 'value',
            name: 'Integer',
            type: SocketType.integer,
            isInput: false,
            value: 0,
          ),
        ],
      );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    final int val = outputs[0].value as int? ?? 0;
    return {'value': val};
  }
}

class RotationNode extends GeometryNode {
  RotationNode()
    : super(
        id: 'rotation_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Rotation',
        inputs: [],
        outputs: [
          NodeSocket(
            id: 'rotation',
            name: 'Rotation',
            type: SocketType.rotation,
            isInput: false,
            value: Vector3.zero(),
          ),
        ],
      );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    final Vector3 val = outputs[0].value as Vector3? ?? Vector3.zero();
    return {'rotation': val};
  }
}

class ValueNode extends GeometryNode {
  ValueNode()
    : super(
        id: 'value_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Value',
        inputs: [],
        outputs: [
          NodeSocket(
            id: 'value',
            name: 'Value',
            type: SocketType.float,
            isInput: false,
            value: 0.5,
          ),
        ],
      );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    final double val = (outputs[0].value is double) ? outputs[0].value : 0.0;
    return {'value': val};
  }
}

class VectorNode extends GeometryNode {
  VectorNode()
    : super(
        id: 'vector_input_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Vector',
        inputs: [],
        outputs: [
          NodeSocket(
            id: 'vector',
            name: 'Vector',
            type: SocketType.vector,
            isInput: false,
            value: Vector3.zero(),
          ),
        ],
      );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    final Vector3 val = outputs[0].value as Vector3? ?? Vector3.zero();
    return {'vector': val};
  }
}

class SwitchNode extends GeometryNode {
  SwitchNode()
    : super(
        id: 'switch_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Switch',
        inputs: [
          NodeSocket(
            id: 'condition',
            name: 'Switch',
            type: SocketType.boolean,
            isInput: true,
            value: false,
          ),
          NodeSocket(
            id: 'false',
            name: 'False',
            type: SocketType.geometry,
            isInput: true,
          ),
          NodeSocket(
            id: 'true',
            name: 'True',
            type: SocketType.geometry,
            isInput: true,
          ),
        ],
        outputs: [
          NodeSocket(
            id: 'output',
            name: 'Output',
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
    final condition = inputs['condition'] as bool? ?? false;
    return condition ? inputs['true'] : inputs['false'];
  }
}

class StringNode extends GeometryNode {
  StringNode()
    : super(
        id: 'string_${DateTime.now().millisecondsSinceEpoch}',
        name: 'String',
        inputs: [],
        outputs: [
          NodeSocket(
            id: 'string',
            name: 'String',
            type: SocketType.string,
            isInput: false,
            value: 'Text',
          ),
        ],
      );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    final String val = (outputs[0].value is String) ? outputs[0].value : '';
    return {'string': val};
  }
}

class ObjectInputNode extends GeometryNode {
  ObjectInputNode()
    : super(
        id: 'object_input_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Object Info',
        inputs: [],
        outputs: [
          NodeSocket(
            id: 'object',
            name: 'Object',
            type: SocketType.object,
            isInput: false,
          ),
        ],
      );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    // In a real implementation, this would return the selected object.
    // For now, we return null or a placeholder.
    return {'object': outputs[0].value};
  }
}
