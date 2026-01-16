import 'dart:typed_data';
import 'dart:math' as math;
import 'package:vector_math/vector_math_64.dart';
import 'geometry_context.dart';
// import 'concrete_nodes.dart'; // Unused if we don't import specific concrete nodes.

/// Reads a named attribute from the geometry context.
class AttributeInputNode extends GeometryNode {
  AttributeInputNode()
    : super(
        id: 'attr_input_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Named Attribute',
        inputs: [
          NodeSocket(
            id: 'name',
            name: 'Name',
            type: SocketType.float,
            isInput: true,
            value: 'position',
          ), // String input hack or add SocketType.string
          // For now using default value of socket as the name if input missing?
          // SocketType.string doesn't exist yet. Using value property of socket directly for now.
        ],
        outputs: [
          NodeSocket(
            id: 'attribute',
            name: 'Attribute',
            type: SocketType.float,
            isInput: false,
          ), // Output could be any type.
          // In Blender, Attribute Node has generic outputs (Vector, Color, Float).
          // We'll expose 'result' which is a Field.
        ],
      );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    final String name = inputs['name'] as String? ?? 'position';

    // Return a Field that looks up the attribute in the context geometry?
    // Wait, "Context Geometry"?
    // Fields are evaluated *lazily* when a node (like SetPosition) runs on a Geometry.
    // The Field itself doesn't know the geometry yet.
    // So we return a `FunctionField` that expects the context to contain the geometry during evaluation.
    // Use `EvaluationContext.cache` or a specific scope?
    // Standard Field evaluation: `evaluate(index, context)`.
    // We need to store the geometry in the context when evaluating the field.

    return FunctionField<dynamic>((index, ctx) {
      // Look for the "current_geometry" in the context?
      // This requires the consumer (e.g. SetPositionNode) to push the geometry into the context
      // before evaluating this field.
      final geo = ctx.cache['_current_geometry'];

      if (name == 'position') {
        if (geo is GeoMesh) return geo.getVertex(index);
        if (geo is GeoPoints) return geo.positions[index];
      }

      if (geo is GeoMesh) {
        if (geo.attributes.containsKey(name)) {
          final attr = geo.attributes[name];
          if (attr is List) return attr[index];
        }
      } else if (geo is GeoPoints) {
        if (geo.attributes.containsKey(name)) {
          final attr = geo.attributes[name];
          if (attr is List) return attr[index];
        }
      }

      // Fallback: If we can't resolve, what do we return?
      // Ideally we check what is expected? But we don't know.
      // Returning 0.0 is risky for Vectors.
      // But we can't return Vector3.zero() blindly either.
      // Let's return 0.0 and hope it's not a Vector socket?
      // Or improve ProxyField to handle 0.0 -> Vector3 conversion (broadcast)?
      return 0.0;
    });
  }
}

/// Performs math on Fields.
class MathNode extends GeometryNode {
  MathNode()
    : super(
        id: 'math_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Math',
        inputs: [
          NodeSocket(
            id: 'a',
            name: 'A',
            type: SocketType.float,
            isInput: true,
            value: 0.0,
          ),
          NodeSocket(
            id: 'b',
            name: 'B',
            type: SocketType.float,
            isInput: true,
            value: 0.0,
          ),
          NodeSocket(
            id: 'operation',
            name: 'Op (0:Add, 1:Mul)',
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
    final fieldA = getField<double>(inputs['a'], 0.0);
    final fieldB = getField<double>(inputs['b'], 0.0);
    final op = (inputs['operation'] as double? ?? 0.0).toInt();

    return FunctionField<double>((index, ctx) {
      final a = fieldA.evaluate(index, ctx);
      final b = fieldB.evaluate(index, ctx);

      switch (op) {
        case 0:
          return a + b; // Add
        case 1:
          return a * b; // Multiply
        case 2:
          return a - b; // Subtract
        case 3:
          return b != 0 ? a / b : 0.0; // Divide
        case 4:
          return math.min(a, b); // Minimum
        case 5:
          return math.max(a, b); // Maximum
        case 6:
          return math.pow(a, b).toDouble(); // Power
        case 7:
          return b != 0 ? a % b : 0.0; // Modulo
        case 8:
          return math.sqrt(a.abs()); // Square Root
        case 9:
          return a.abs(); // Absolute
        case 10:
          return math.sin(a); // Sine
        case 11:
          return math.cos(a); // Cosine
        case 12:
          return math.tan(a); // Tangent
        case 13:
          return math.asin(a.clamp(-1.0, 1.0)); // Arcsine
        case 14:
          return math.acos(a.clamp(-1.0, 1.0)); // Arccosine
        case 15:
          return math.atan(a); // Arctangent
        case 16:
          return math.atan2(a, b); // Atan2
        case 17:
          return a.floorToDouble(); // Floor
        case 18:
          return a.ceilToDouble(); // Ceil
        case 19:
          return a.roundToDouble(); // Round
        case 20:
          return a - a.floorToDouble(); // Fraction
        case 21:
          return a < b ? 1.0 : 0.0; // Less Than
        case 22:
          return a > b ? 1.0 : 0.0; // Greater Than
        case 23:
          return (a - b).abs() < 0.0001 ? 1.0 : 0.0; // Compare
        default:
          return a + b;
      }
    });
  }
}

/// Provides current scene time.
class SceneTimeNode extends GeometryNode {
  SceneTimeNode()
    : super(
        id: 'scene_time_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Scene Time',
        inputs: [],
        outputs: [
          NodeSocket(
            id: 'seconds',
            name: 'Seconds',
            type: SocketType.float,
            isInput: false,
          ),
          NodeSocket(
            id: 'frame',
            name: 'Frame',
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
    // Return constant fields
    return {
      'seconds': FunctionField<double>((i, ctx) => ctx.time),
      'frame': FunctionField<double>((i, ctx) => ctx.frame.toDouble()),
    };
  }
}

/// Set Position Node: Applies fields to geometry.
class SetPositionNode extends GeometryNode {
  SetPositionNode()
    : super(
        id: 'set_pos_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Set Position',
        inputs: [
          NodeSocket(
            id: 'geometry',
            name: 'Geometry',
            type: SocketType.geometry,
            isInput: true,
          ),
          NodeSocket(
            id: 'offset',
            name: 'Offset',
            type: SocketType.vector,
            isInput: true,
            value: Vector3.zero(),
          ),
        ],
        outputs: [
          NodeSocket(
            id: 'geometry',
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
    final GeoMesh? mesh = inputs['geometry'] as GeoMesh?;
    if (mesh == null) return null;

    final offsetField = getField<Vector3>(inputs['offset'], Vector3.zero());

    final newVertices = Float32List(mesh.vertices.length);

    // Push geometry to context for Field Evaluation
    context.cache['_current_geometry'] = mesh;

    for (int i = 0; i < mesh.vertexCount; i++) {
      final currentPos = mesh.getVertex(i);
      final offset = offsetField.evaluate(i, context);
      final newPos = currentPos + offset;

      newVertices[i * 3] = newPos.x;
      newVertices[i * 3 + 1] = newPos.y;
      newVertices[i * 3 + 2] = newPos.z;
    }

    // Pop geometry? Not strictly necessary if cache is transient or overwritten.
    // context.cache.remove('_current_geometry');

    return GeoMesh(
      vertices: newVertices,
      colors: mesh.colors,
      faces: mesh.faces,
      attributes: mesh.attributes, // transform might update attributes?
    );
  }
}

/// Generates procedural noise.
class NoiseNode extends GeometryNode {
  NoiseNode()
    : super(
        id: 'noise_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Noise Texture',
        inputs: [
          NodeSocket(
            id: 'scale',
            name: 'Scale',
            type: SocketType.float,
            isInput: true,
            value: 0.1,
          ),
          NodeSocket(
            id: 'offset',
            name: 'Offset',
            type: SocketType.vector,
            isInput: true,
            value: Vector3.zero(),
          ),
        ],
        outputs: [
          NodeSocket(
            id: 'fac',
            name: 'Fac',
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
    final scaleField = getField<double>(inputs['scale'], 0.1);
    final offsetField = getField<Vector3>(inputs['offset'], Vector3.zero());

    return FunctionField<double>((index, ctx) {
      final geo = ctx.cache['_current_geometry'];
      Vector3 pos = Vector3.zero();

      if (geo is GeoMesh) {
        pos = geo.getVertex(index);
      } else if (geo is GeoPoints) {
        pos = geo.positions[index];
      }

      final scale = scaleField.evaluate(index, ctx);
      final offset = offsetField.evaluate(index, ctx);

      final p = (pos + offset) * scale;

      // Pseudo-random noise
      final dot = p.x * 12.9898 + p.y * 78.233 + p.z * 37.719;
      final sin = math.sin(dot);
      return (sin * 43758.5453) - (sin * 43758.5453).floor();
    });
  }
}

/// Combines floats into a vector.
class CombineXYZNode extends GeometryNode {
  CombineXYZNode()
    : super(
        id: 'combine_xyz_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Combine XYZ',
        inputs: [
          NodeSocket(
            id: 'x',
            name: 'X',
            type: SocketType.float,
            isInput: true,
            value: 0.0,
          ),
          NodeSocket(
            id: 'y',
            name: 'Y',
            type: SocketType.float,
            isInput: true,
            value: 0.0,
          ),
          NodeSocket(
            id: 'z',
            name: 'Z',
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
        ],
      );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    final xField = getField<double>(inputs['x'], 0.0);
    final yField = getField<double>(inputs['y'], 0.0);
    final zField = getField<double>(inputs['z'], 0.0);

    return FunctionField<Vector3>((index, ctx) {
      final x = xField.evaluate(index, ctx);
      final y = yField.evaluate(index, ctx);
      final z = zField.evaluate(index, ctx);
      return Vector3(x, y, z);
    });
  }
}
