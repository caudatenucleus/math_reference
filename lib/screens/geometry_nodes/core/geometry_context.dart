import 'dart:math';
import 'dart:typed_data';
import 'dart:ui'; // For Offset
import 'package:flutter/foundation.dart';
import 'package:vector_math/vector_math_64.dart';
import 'concrete_nodes.dart';

/// Represents a single face (polygon) with N vertices.
class GeoFace {
  /// Indices into the vertex list for this face's corners (in order).
  final List<int> vertexIndices;

  const GeoFace(this.vertexIndices);

  /// Number of vertices/edges in this polygon.
  int get vertexCount => vertexIndices.length;

  /// Get edges as pairs of vertex indices.
  List<(int, int)> get edges {
    final edgeList = <(int, int)>[];
    for (int i = 0; i < vertexIndices.length; i++) {
      final a = vertexIndices[i];
      final b = vertexIndices[(i + 1) % vertexIndices.length];
      edgeList.add((a, b));
    }
    return edgeList;
  }
}

/// Domain where an attribute is stored.
enum AttributeDomain { point, face, edge, corner, instance }

/// A container for named attributes.
/// `Map<String, dynamic>` where dynamic is typically `List<T>` or `Field<T>`.
typedef AttributeMap = Map<String, dynamic>;

/// Abstract Field for lazy evaluation over a domain.
/// [T] is the type of value produced (double, Vector3, Color).
abstract class Field<T> {
  T evaluate(int index, EvaluationContext context);
}

/// A Constant Field that always returns the same value.
class ConstantField<T> extends Field<T> {
  final T value;
  ConstantField(this.value);

  @override
  T evaluate(int index, EvaluationContext context) => value;
}

/// A Field backed by a List (concrete attribute).
class ConcreteField<T> extends Field<T> {
  final List<T> values;
  ConcreteField(this.values);

  @override
  T evaluate(int index, EvaluationContext context) {
    if (index < 0 || index >= values.length) {
      // Return last or default? Safe clamp.
      return values.isNotEmpty
          ? values[index.clamp(0, values.length - 1)]
          : throw Exception('Empty Field');
    }
    return values[index];
  }
}

/// Computed field based on a function.
class FunctionField<T> extends Field<T> {
  final T Function(int index, EvaluationContext context) computer;
  FunctionField(this.computer);

  @override
  T evaluate(int index, EvaluationContext context) => computer(index, context);
}

/// Represents a 3D geometry with vertices, edges, and polygon faces.
/// This is a Blender-style mesh representation, not GPU triangles.
class GeoMesh {
  /// Vertex positions: x, y, z triplets (Float32List for efficiency).
  final Float32List vertices;

  /// Per-vertex colors (ARGB format).
  final Int32List colors;

  /// Polygon faces (quads, triangles, n-gons).
  final List<GeoFace> faces;

  /// Custom named attributes (position, normal, uv, etc.)
  final AttributeMap attributes;

  /// Triangulated indices for GPU rendering (generated from faces).
  Uint16List get indices => _triangulateForGPU();

  GeoMesh({
    required this.vertices,
    required this.colors,
    required this.faces,
    Map<String, dynamic>? attributes,
  }) : attributes = attributes ?? {};

  /// Get list of unique edges from all faces.
  List<(int, int)> get edges {
    final edgeSet = <String, (int, int)>{};
    for (final face in faces) {
      for (final edge in face.edges) {
        // Normalize edge order to avoid duplicates
        final key = edge.$1 < edge.$2
            ? '${edge.$1}-${edge.$2}'
            : '${edge.$2}-${edge.$1}';
        edgeSet[key] = edge;
      }
    }
    return edgeSet.values.toList();
  }

  /// Number of vertices in the mesh.
  int get vertexCount => vertices.length ~/ 3;

  /// Get a vertex position by index.
  Vector3 getVertex(int index) {
    final i = index * 3;
    return Vector3(vertices[i], vertices[i + 1], vertices[i + 2]);
  }

  /// Triangulate faces for GPU rendering (fan triangulation).
  Uint16List _triangulateForGPU() {
    final triangles = <int>[];
    for (final face in faces) {
      // Fan triangulation: vertex 0 connects to all others
      for (int i = 1; i < face.vertexCount - 1; i++) {
        triangles.add(face.vertexIndices[0]);
        triangles.add(face.vertexIndices[i]);
        triangles.add(face.vertexIndices[i + 1]);
      }
    }
    return Uint16List.fromList(triangles);
  }

  /// Creates a cube mesh with 8 vertices and 6 quad faces.
  factory GeoMesh.cube() {
    // 8 vertices of a unit cube centered at origin
    final vertices = Float32List.fromList([
      -1, -1, 1, // 0: front-bottom-left
      1, -1, 1, // 1: front-bottom-right
      1, 1, 1, // 2: front-top-right
      -1, 1, 1, // 3: front-top-left
      -1, -1, -1, // 4: back-bottom-left
      1, -1, -1, // 5: back-bottom-right
      1, 1, -1, // 6: back-top-right
      -1, 1, -1, // 7: back-top-left
    ]);

    // Per-vertex colors (ARGB)
    final colors = Int32List.fromList([
      0xFFFF0000, // Red
      0xFF00FF00, // Green
      0xFF0000FF, // Blue
      0xFFFFFF00, // Yellow
      0xFFFF00FF, // Magenta
      0xFF00FFFF, // Cyan
      0xFFFFFFFF, // White
      0xFF000000, // Black
    ]);

    // 6 quad faces (vertex indices in winding order)
    final faces = [
      GeoFace([0, 1, 2, 3]), // Front
      GeoFace([5, 4, 7, 6]), // Back
      GeoFace([4, 0, 3, 7]), // Left
      GeoFace([1, 5, 6, 2]), // Right
      GeoFace([3, 2, 6, 7]), // Top
      GeoFace([4, 5, 1, 0]), // Bottom
    ];

    return GeoMesh(vertices: vertices, colors: colors, faces: faces);
  }

  /// Creates a cube mesh with specified dimensions.
  /// Matches Blender's Mesh Primitive Cube node.
  factory GeoMesh.cubeWithSize({
    double sizeX = 2.0,
    double sizeY = 2.0,
    double sizeZ = 2.0,
  }) {
    final hx = sizeX / 2.0;
    final hy = sizeY / 2.0;
    final hz = sizeZ / 2.0;

    // 8 vertices of cube centered at origin
    final vertices = Float32List.fromList([
      -hx, -hy, hz, // 0: front-bottom-left
      hx, -hy, hz, // 1: front-bottom-right
      hx, hy, hz, // 2: front-top-right
      -hx, hy, hz, // 3: front-top-left
      -hx, -hy, -hz, // 4: back-bottom-left
      hx, -hy, -hz, // 5: back-bottom-right
      hx, hy, -hz, // 6: back-top-right
      -hx, hy, -hz, // 7: back-top-left
    ]);

    // Per-vertex colors (ARGB - Blender-style gradient)
    final colors = Int32List.fromList([
      0xFFFF5500,
      0xFFFF5500,
      0xFFFF5500,
      0xFFFF5500,
      0xFFFF5500,
      0xFFFF5500,
      0xFFFF5500,
      0xFFFF5500,
    ]);

    // 6 quad faces (vertex indices in CCW winding order)
    final faces = [
      GeoFace([0, 1, 2, 3]), // Front (+Z)
      GeoFace([5, 4, 7, 6]), // Back (-Z)
      GeoFace([4, 0, 3, 7]), // Left (-X)
      GeoFace([1, 5, 6, 2]), // Right (+X)
      GeoFace([3, 2, 6, 7]), // Top (+Y)
      GeoFace([4, 5, 1, 0]), // Bottom (-Y)
    ];

    return GeoMesh(vertices: vertices, colors: colors, faces: faces);
  }

  /// Creates a grid mesh.
  factory GeoMesh.grid({
    int verticesX = 3,
    int verticesY = 3,
    double sizeX = 2.0,
    double sizeY = 2.0,
  }) {
    final vertList = <double>[];
    final colorList = <int>[];
    final uvList = <double>[];
    final faces = <GeoFace>[];

    final dx = sizeX / (verticesX - 1);
    final dy = sizeY / (verticesY - 1);
    final startX = -sizeX / 2.0;
    final startY = -sizeY / 2.0;

    // Vertices
    for (int y = 0; y < verticesY; y++) {
      final v = y / (verticesY - 1); // 0 to 1
      for (int x = 0; x < verticesX; x++) {
        final u = x / (verticesX - 1); // 0 to 1

        vertList.add(startX + x * dx);
        vertList.add(startY + y * dy);
        vertList.add(0.0);

        colorList.add(0xFFFFFFFF);
        uvList.add(u);
        uvList.add(v);
      }
    }

    // Faces
    for (int y = 0; y < verticesY - 1; y++) {
      for (int x = 0; x < verticesX - 1; x++) {
        final bl = y * verticesX + x;
        final br = y * verticesX + (x + 1);
        final tl = (y + 1) * verticesX + x;
        final tr = (y + 1) * verticesX + (x + 1);
        faces.add(GeoFace([bl, br, tr, tl]));
      }
    }

    return GeoMesh(
      vertices: Float32List.fromList(vertList),
      colors: Int32List.fromList(colorList),
      faces: faces,
      attributes: {'uv': Float32List.fromList(uvList)},
    );
  }

  /// Creates a UV Sphere mesh using spherical coordinates.
  /// Matches Blender's UV Sphere primitive.
  factory GeoMesh.uvSphere({
    int segments = 32,
    int rings = 16,
    double radius = 1.0,
  }) {
    final vertList = <double>[];
    final colorList = <int>[];
    final uvList = <double>[];
    final faces = <GeoFace>[];

    // Grid generation: (rings + 1) rows, (segments + 1) columns
    // This allows duplicated vertices at the seam (seg=0 and seg=segments) for correct UVs.
    for (int ring = 0; ring <= rings; ring++) {
      final v = 1.0 - (ring / rings); // v=1 at top, v=0 at bottom usually
      final phi = (ring / rings) * pi; // 0 (Top) to PI (Bottom)

      for (int seg = 0; seg <= segments; seg++) {
        final u = seg / segments;
        final theta = u * 2 * pi;

        // Spherical coordinates (Y up)
        final x = -radius * sin(phi) * cos(theta);
        final y = radius * cos(phi);
        final z = radius * sin(phi) * sin(theta);

        vertList.add(x);
        vertList.add(y);
        vertList.add(z);

        colorList.add(0xFFFFFFFF);
        uvList.add(u);
        uvList.add(v);
      }
    }

    // Faces
    for (int ring = 0; ring < rings; ring++) {
      for (int seg = 0; seg < segments; seg++) {
        final tl = ring * (segments + 1) + seg;
        final tr = ring * (segments + 1) + (seg + 1);
        final bl = (ring + 1) * (segments + 1) + seg;
        final br = (ring + 1) * (segments + 1) + (seg + 1);

        // Quad faces (CCW)
        faces.add(GeoFace([tl, bl, br, tr]));
      }
    }

    return GeoMesh(
      vertices: Float32List.fromList(vertList),
      colors: Int32List.fromList(colorList),
      faces: faces,
      attributes: {'uv': Float32List.fromList(uvList)},
    );
  }

  /// Creates a cylinder mesh with top and bottom caps.
  factory GeoMesh.cylinder({
    int vertices = 32,
    double radius = 1.0,
    double depth = 2.0,
  }) {
    final vertList = <double>[];
    final colorList = <int>[];
    final uvList = <double>[];
    final faces = <GeoFace>[];
    final halfDepth = depth / 2.0;

    // --- Side Mesh (Unwrapped) ---
    // (vertices + 1) columns for seam, 2 rows (top, bottom)
    final int sideStart = 0;
    for (int i = 0; i <= vertices; i++) {
      final u = i / vertices;
      final theta = u * 2 * pi;
      final x = radius * cos(theta);
      final z = radius * sin(theta);

      // Top vertex (v=1)
      vertList.addAll([x, halfDepth, z]);
      uvList.addAll([u, 1.0]);
      colorList.add(0xFFFFFFFF);

      // Bottom vertex (v=0)
      vertList.addAll([x, -halfDepth, z]);
      uvList.addAll([u, 0.0]);
      colorList.add(0xFFFFFFFF);
    }

    // Side Faces
    for (int i = 0; i < vertices; i++) {
      final topCurr = sideStart + i * 2;
      final botCurr = sideStart + i * 2 + 1;
      final topNext = sideStart + (i + 1) * 2;
      final botNext = sideStart + (i + 1) * 2 + 1;
      faces.add(GeoFace([topCurr, botCurr, botNext, topNext]));
    }

    // --- Top Cap ---
    final int topCapStart = vertList.length ~/ 3;
    // Center
    vertList.addAll([0.0, halfDepth, 0.0]);
    uvList.addAll([0.5, 0.5]);
    colorList.add(0xFFFFFFFF);

    // Ring
    for (int i = 0; i < vertices; i++) {
      final theta = 2 * pi * i / vertices;
      final x = radius * cos(theta);
      final z = radius * sin(theta);
      final u = 0.5 + 0.5 * (x / radius);
      final v = 0.5 + 0.5 * (z / radius); // Planar mapping

      vertList.addAll([x, halfDepth, z]);
      uvList.addAll([u, v]);
      colorList.add(0xFFFFFFFF);
    }

    // Top Faces
    for (int i = 0; i < vertices; i++) {
      final center = topCapStart;
      final current = topCapStart + 1 + i;
      final next = topCapStart + 1 + ((i + 1) % vertices);
      faces.add(
        GeoFace([center, next, current]),
      ); // CCW check? Usually Top is visible from top.
      // Normal Up: (Center -> Next -> Current) or (Center -> Current -> Next)?
      // Center=0, Next=(angle+), Current=(angle).
      // If CCW, (x,z) -> Angle increases.
      // Center -> Right -> Up.
    }

    // --- Bottom Cap ---
    final int botCapStart = vertList.length ~/ 3;
    // Center
    vertList.addAll([0.0, -halfDepth, 0.0]);
    uvList.addAll([0.5, 0.5]);
    colorList.add(0xFFFFFFFF);

    // Ring
    for (int i = 0; i < vertices; i++) {
      final theta = 2 * pi * i / vertices;
      final x = radius * cos(theta);
      final z = radius * sin(theta);
      // Bottom is usually mirrored or direct projection. Let's do direct.
      // But facing down.
      final u = 0.5 + 0.5 * (x / radius);
      final v = 0.5 + 0.5 * (z / radius);

      vertList.addAll([x, -halfDepth, z]);
      uvList.addAll([u, v]);
      colorList.add(0xFFFFFFFF);
    }

    // Bottom Faces (Visible from bottom, so winding reversed relative to top)
    for (int i = 0; i < vertices; i++) {
      final center = botCapStart;
      final current = botCapStart + 1 + i;
      final next = botCapStart + 1 + ((i + 1) % vertices);
      faces.add(GeoFace([center, current, next]));
    }

    return GeoMesh(
      vertices: Float32List.fromList(vertList),
      colors: Int32List.fromList(colorList),
      faces: faces,
      attributes: {'uv': Float32List.fromList(uvList)},
    );
  }

  /// Creates a cone mesh (can be truncated with radiusTop > 0).
  factory GeoMesh.cone({
    int vertices = 32,
    double radiusTop = 0.0,
    double radiusBottom = 1.0,
    double depth = 2.0,
  }) {
    final vertList = <double>[];
    final colorList = <int>[];
    final uvList = <double>[];
    final faces = <GeoFace>[];
    final halfDepth = depth / 2.0;

    // --- Side Mesh (Unwrapped) ---
    // (vertices + 1) columns for seam
    // 2 rows: Top Ring (or Apex) and Bottom Ring.
    // Even if Top is Apex (radius 0), we generate (vertices+1) vertices for it
    // so we can have unique UVs (u, 1.0) for each segment meeting at the tip.
    final int sideStart = 0;
    for (int i = 0; i <= vertices; i++) {
      final u = i / vertices;
      final theta = u * 2 * pi;

      // Top Vertex
      final xTop = radiusTop * cos(theta);
      final zTop = radiusTop * sin(theta);
      vertList.addAll([xTop, halfDepth, zTop]);
      uvList.addAll([u, 1.0]);
      colorList.add(0xFFFFFFFF);

      // Bottom Vertex
      final xBot = radiusBottom * cos(theta);
      final zBot = radiusBottom * sin(theta);
      vertList.addAll([xBot, -halfDepth, zBot]);
      uvList.addAll([u, 0.0]);
      colorList.add(0xFFFFFFFF);
    }

    // Side Faces
    for (int i = 0; i < vertices; i++) {
      final topCurr = sideStart + i * 2;
      final botCurr = sideStart + i * 2 + 1;
      final topNext = sideStart + (i + 1) * 2;
      final botNext = sideStart + (i + 1) * 2 + 1;

      if (radiusTop == 0) {
        // Triangle: Top(Apex) -> BotNext -> BotCurr
        // But structurally we have quads where TopCurr == TopNext == Apex Position.
        // Using Quad is fine, or explicit Tri. Let's use Quad for topology consistency?
        // Or Tri for cleanliness. Let's use Quad to match loop logic.
        // Wait, if points are same, Quad is degenerate triangle.
        // Let's stick to Quad logic for simplicity of code, unless it causes issues.
        faces.add(GeoFace([topCurr, botCurr, botNext, topNext]));
      } else {
        faces.add(GeoFace([topCurr, botCurr, botNext, topNext]));
      }
    }

    // --- Top Cap (if radiusTop > 0) ---
    if (radiusTop > 0) {
      final int topCapStart = vertList.length ~/ 3;
      // Center
      vertList.addAll([0.0, halfDepth, 0.0]);
      uvList.addAll([0.5, 0.5]);
      colorList.add(0xFFFFFFFF);

      // Ring
      for (int i = 0; i < vertices; i++) {
        final theta = 2 * pi * i / vertices;
        final x = radiusTop * cos(theta);
        final z = radiusTop * sin(theta);
        final u = 0.5 + 0.5 * (x / radiusTop);
        final v = 0.5 + 0.5 * (z / radiusTop);

        vertList.addAll([x, halfDepth, z]);
        uvList.addAll([u, v]);
        colorList.add(0xFFFFFFFF);
      }

      // Top Faces
      for (int i = 0; i < vertices; i++) {
        final center = topCapStart;
        final current = topCapStart + 1 + i;
        final next = topCapStart + 1 + ((i + 1) % vertices);
        faces.add(GeoFace([center, next, current]));
      }
    }

    // --- Bottom Cap ---
    final int botCapStart = vertList.length ~/ 3;
    // Center
    vertList.addAll([0.0, -halfDepth, 0.0]);
    uvList.addAll([0.5, 0.5]);
    colorList.add(0xFFFFFFFF);

    // Ring
    for (int i = 0; i < vertices; i++) {
      final theta = 2 * pi * i / vertices;
      final x = radiusBottom * cos(theta);
      final z = radiusBottom * sin(theta);
      // Direct projection facing down? Or mirrored?
      // Usually bottom cap is viewed from bottom.
      final u = 0.5 + 0.5 * (x / radiusBottom);
      final v = 0.5 + 0.5 * (z / radiusBottom);

      vertList.addAll([x, -halfDepth, z]);
      uvList.addAll([u, v]);
      colorList.add(0xFFFFFFFF);
    }

    // Bottom Faces
    for (int i = 0; i < vertices; i++) {
      final center = botCapStart;
      final current = botCapStart + 1 + i;
      final next = botCapStart + 1 + ((i + 1) % vertices);
      faces.add(GeoFace([center, current, next]));
    }

    return GeoMesh(
      vertices: Float32List.fromList(vertList),
      colors: Int32List.fromList(colorList),
      faces: faces,
      attributes: {'uv': Float32List.fromList(uvList)},
    );
  }

  /// Creates a torus mesh (donut shape).
  factory GeoMesh.torus({
    int majorSegments = 48,
    int minorSegments = 12,
    double majorRadius = 1.0,
    double minorRadius = 0.25,
  }) {
    final vertList = <double>[];
    final colorList = <int>[];
    final uvList = <double>[]; // Add UVs
    final faces = <GeoFace>[];

    // Generate vertices using parametric equations
    // Loop (majorSegments + 1) times to handle UV seam
    for (int i = 0; i <= majorSegments; i++) {
      final u = i / majorSegments;
      final theta = u * 2 * pi;

      for (int j = 0; j <= minorSegments; j++) {
        final v = j / minorSegments;
        final phi = v * 2 * pi;

        final x = (majorRadius + minorRadius * cos(phi)) * cos(theta);
        final y = minorRadius * sin(phi);
        final z = (majorRadius + minorRadius * cos(phi)) * sin(theta);

        vertList.addAll([x, y, z]);
        uvList.addAll([u, v]);
        colorList.add(0xFFFF5500);
      }
    }

    // Generate quad faces
    final minorCount = minorSegments + 1;
    for (int i = 0; i < majorSegments; i++) {
      for (int j = 0; j < minorSegments; j++) {
        final current = i * minorCount + j;
        final nextVertical = i * minorCount + (j + 1);
        final nextHorizontal = (i + 1) * minorCount + j;
        final diagonal = (i + 1) * minorCount + (j + 1);

        // Quad: current -> nextVertical -> diagonal -> nextHorizontal
        // Winding order check:
        // current (i,j) -> nextVertical (i, j+1) -> diagonal (i+1, j+1) -> nextHorizontal (i+1, j)
        // CCW?
        // i -> theta (around Y), j -> phi (tube section).
        // Standard grid logic usually works.
        faces.add(GeoFace([current, nextHorizontal, diagonal, nextVertical]));
      }
    }

    return GeoMesh(
      vertices: Float32List.fromList(vertList),
      colors: Int32List.fromList(colorList),
      faces: faces,
      attributes: {'uv': Float32List.fromList(uvList)},
    );
  }
}

/// A socket represents an input or output point on a node.
enum SocketType {
  geometry,
  float,
  vector,
  color,
  rotation,
  instances,
  points,
  matrix,
  boolean,
  collection,
  object,
  image,
  integer,
  string,
  material,
}

class NodeSocket {
  final String id;
  final String name;
  final SocketType type;
  final bool isInput;
  dynamic value; // Default value if not connected

  NodeSocket({
    required this.id,
    required this.name,
    required this.type,
    required this.isInput,
    this.value,
  });
}

/// Context passed during node evaluation.
class EvaluationContext {
  final NodeTree tree;
  final Map<String, dynamic> cache;

  // Simulation / Animation Context
  final int frame;
  final double time;
  final double deltaTime;
  // Persistent state for simulation zones (key: Zone ID, value: State data)
  final Map<String, dynamic> simulationState;

  EvaluationContext({
    required this.tree,
    Map<String, dynamic>? cache,
    this.frame = 1,
    this.time = 0.0,
    this.deltaTime = 1.0 / 60.0,
    Map<String, dynamic>? simulationState,
  }) : cache = cache ?? {},
       simulationState = simulationState ?? {};

  /// Helper to get a cached value or compute it
  // Logic would reside in NodeEvaluator usually, but context carries the cache.
}

/// Represents a set of points (cloud) with attributes.
class GeoPoints {
  final List<Vector3> positions;
  final List<double>? radii;
  final AttributeMap attributes;

  GeoPoints({
    required this.positions,
    this.radii,
    Map<String, dynamic>? attributes,
  }) : attributes = attributes ?? {};

  int get count => positions.length;
}

/// Represents a mathematical curve (spline).
enum CurveType { poly, bezier, catmullRom }

class GeoCurve {
  final List<Vector3> controlPoints;
  final bool cyclic;
  final CurveType type;
  final AttributeMap attributes;

  const GeoCurve({
    required this.controlPoints,
    this.cyclic = false,
    this.type = CurveType.poly,
    this.attributes = const {},
  });

  int get count => controlPoints.length;
}

/// Represents instances of a mesh at specific transforms.
class GeoInstances {
  final GeoMesh referenceMesh;
  final List<Matrix4> transforms;

  const GeoInstances({required this.referenceMesh, required this.transforms});

  int get count => transforms.length;
}

/// Abstract base class for all geometry nodes.
abstract class GeometryNode {
  final String id;
  final String name;
  final List<NodeSocket> inputs;
  final List<NodeSocket> outputs;
  Offset position = Offset.zero;

  GeometryNode({
    required this.id,
    required this.name,
    List<NodeSocket>? inputs,
    List<NodeSocket>? outputs,
  }) : inputs = inputs ?? [],
       outputs = outputs ?? [];

  /// Process the node logic.
  /// [inputs] maps socket IDs to their computed values.
  /// Returns a Map of socket IDs to output values, or just the main value usually?
  /// Let's simplify: execute returns the computation result of *all* outputs?
  /// Or better: execute takes computed inputs and returns computed outputs.
  /// Process the node logic.
  /// [inputs] maps socket IDs to their computed values.
  /// [context] provides access to the evaluation environment (unused by simple nodes).
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  );

  /// Serialize node state to JSON.
  /// Subclasses can override to add more data.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': runtimeType.toString(),
      'name': name,
      'position': {'dx': position.dx, 'dy': position.dy},
      'inputs': {
        for (final s in inputs)
          if (s.value != null) s.id: _serializeValue(s.value),
      },
      'data': {}, // Placeholder for subclass data
    };
  }

  dynamic _serializeValue(dynamic value) {
    if (value is Vector3) {
      return {'x': value.x, 'y': value.y, 'z': value.z};
    }
    if (value is Color) {
      return {'color': value.toARGB32()};
    }
    return value;
  }

  /// Restore node state from JSON.
  void restoreState(Map<String, dynamic> json) {
    if (json['position'] is Map) {
      final pos = json['position'];
      position = Offset(
        (pos['dx'] as num).toDouble(),
        (pos['dy'] as num).toDouble(),
      );
    }

    // Restore inputs
    if (json['inputs'] is Map) {
      final inputsMap = json['inputs'] as Map;
      for (final s in inputs) {
        if (inputsMap.containsKey(s.id)) {
          s.value = _deserializeValue(inputsMap[s.id], s);
        }
      }
    }
  }

  dynamic _deserializeValue(dynamic json, NodeSocket socket) {
    if (json is Map) {
      if (json.containsKey('x')) {
        return Vector3(
          (json['x'] as num).toDouble(),
          (json['y'] as num).toDouble(),
          (json['z'] as num).toDouble(),
        );
      }
      if (json.containsKey('color')) {
        return Color(json['color'] as int);
      }
    }
    if (socket.type == SocketType.float && json is num) {
      return json.toDouble();
    }
    return json;
  }
}

/// A Field that wraps another field and casts/converts its output.
class ProxyField<T> extends Field<T> {
  final Field<dynamic> source;
  ProxyField(this.source);

  @override
  T evaluate(int index, EvaluationContext context) {
    final val = source.evaluate(index, context);
    return val as T;
  }
}

/// Helper to evaluate an input as a `Field<T>`, converting constant T to `ConstantField<T>`.
Field<T> getField<T>(dynamic input, T defaultValue) {
  if (input is Field<T>) {
    return input;
  }
  if (input is Field<dynamic>) {
    return ProxyField<T>(input);
  }
  if (input is T) {
    return ConstantField<T>(input);
  }
  if (input == null) {
    return ConstantField<T>(defaultValue);
  }
  return ConstantField<T>(defaultValue);
}

/// The entire node graph structure.
class NodeTree extends ChangeNotifier {
  final Map<String, GeometryNode> nodes = {};
  final List<NodeLink> links = []; // Store connections between sockets

  // Cache for quick lookup of outputs from a node
  // key: fromNodeId, value: list of links from that node
  // implementation detail, can be added later if optimization needed.

  NodeTree() {
    _initDefaultGraph();
  }

  void _initDefaultGraph() {
    // Create default Cube -> Transform -> Output
    final cube = CubeNode();
    final transform = TransformNode();
    final output = GroupOutputNode();

    // Add Nodes
    addNode(cube);
    addNode(transform);
    addNode(output);

    // Add Links
    // Cube.out -> Transform.in
    addLink(cube.id, 'out_geo', transform.id, 'in_geo');
    // Transform.out -> Output.in
    addLink(transform.id, 'out_geo', output.id, 'in_geo');
  }

  void addNode(GeometryNode node) {
    nodes[node.id] = node;
    notifyListeners();
  }

  void clear() {
    nodes.clear();
    links.clear();
    notifyListeners();
  }

  void addLink(
    String fromNode,
    String fromSocket,
    String toNode,
    String toSocket,
  ) {
    links.add(
      NodeLink(
        fromNodeId: fromNode,
        fromSocketId: fromSocket,
        toNodeId: toNode,
        toSocketId: toSocket,
      ),
    );
    notifyListeners();
  }

  void removeNode(String nodeId) {
    nodes.remove(nodeId);
    links.removeWhere(
      (link) => link.fromNodeId == nodeId || link.toNodeId == nodeId,
    );
    notifyListeners();
  }

  void removeLink(String linkId) {
    links.removeWhere((l) => l.id == linkId);
    notifyListeners();
  }

  void restoreLink(NodeLink link) {
    links.add(link);
    notifyListeners();
  }

  void refresh() {
    print("NodeTree refresh called!");
    notifyListeners();
  }
}

class NodeLink {
  final String id;
  final String fromNodeId;
  final String fromSocketId;
  final String toNodeId;
  final String toSocketId;

  NodeLink({
    String? id,
    required this.fromNodeId,
    required this.fromSocketId,
    required this.toNodeId,
    required this.toSocketId,
  }) : id = id ?? '${DateTime.now().millisecondsSinceEpoch}_$fromNodeId';

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fromNodeId': fromNodeId,
      'fromSocketId': fromSocketId,
      'toNodeId': toNodeId,
      'toSocketId': toSocketId,
    };
  }

  factory NodeLink.fromJson(Map<String, dynamic> json) {
    return NodeLink(
      id: json['id'],
      fromNodeId: json['fromNodeId'],
      fromSocketId: json['fromSocketId'],
      toNodeId: json['toNodeId'],
      toSocketId: json['toSocketId'],
    );
  }
}
