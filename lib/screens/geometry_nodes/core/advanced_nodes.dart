import 'dart:math' as math;
import 'dart:typed_data';
import 'package:vector_math/vector_math_64.dart';
import 'geometry_context.dart';

/// Generates a Grid mesh.
class GridNode extends GeometryNode {
  GridNode()
    : super(
        id: 'grid_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Grid',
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
            id: 'vert_x',
            name: 'Vertices X',
            type: SocketType.float,
            isInput: true,
            value: 3.0,
          ),
          NodeSocket(
            id: 'vert_y',
            name: 'Vertices Y',
            type: SocketType.float,
            isInput: true,
            value: 3.0,
          ),
        ],
        outputs: [
          NodeSocket(
            id: 'out_geo',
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
    final double sizeX = inputs['size_x'] as double? ?? 2.0;
    final double sizeY = inputs['size_y'] as double? ?? 2.0;
    final int vertX = (inputs['vert_x'] as double? ?? 3.0).toInt();
    final int vertY = (inputs['vert_y'] as double? ?? 3.0).toInt();

    return GeoMesh.grid(
      sizeX: sizeX,
      sizeY: sizeY,
      verticesX: vertX,
      verticesY: vertY,
    );
  }
}

/// Generates a UV Sphere mesh.

/// Distributes points on mesh faces.
/// Supports Random and Poisson Disk distribution modes.
class DistributePointsOnFacesNode extends GeometryNode {
  DistributePointsOnFacesNode()
    : super(
        id: 'dist_points_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Distribute Points on Faces',
        inputs: [
          NodeSocket(
            id: 'mesh',
            name: 'Mesh',
            type: SocketType.geometry,
            isInput: true,
          ),
          // Mode: 0 = Random, 1 = Poisson (Using Float as generic for now until Integer type added)
          NodeSocket(
            id: 'mode',
            name: 'Mode',
            type: SocketType.float,
            isInput: true,
            value: 0.0,
          ),
          NodeSocket(
            id: 'density',
            name: 'Density',
            type: SocketType.float,
            isInput: true,
            value: 10.0,
          ),
          NodeSocket(
            id: 'dist_min',
            name: 'Distance Min',
            type: SocketType.float,
            isInput: true,
            value: 0.1,
          ),
          NodeSocket(
            id: 'seed',
            name: 'Seed',
            type: SocketType.float,
            isInput: true,
            value: 0.0,
          ),
        ],
        outputs: [
          NodeSocket(
            id: 'points',
            name: 'Points',
            type: SocketType.points,
            isInput: false,
          ),
          NodeSocket(
            id: 'normal',
            name: 'Normal',
            type: SocketType.vector,
            isInput: false,
          ),
          NodeSocket(
            id: 'rotation',
            name: 'Rotation',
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
    final GeoMesh? mesh = inputs['mesh'] as GeoMesh?;
    if (mesh == null) return null;

    final int mode = (inputs['mode'] as double? ?? 0.0).toInt();

    dynamic densityInput = inputs['density'];
    double densityVal = 10.0;
    if (densityInput is double) densityVal = densityInput;

    final double distMin = inputs['dist_min'] ?? 0.1;
    final int seed = (inputs['seed'] as double? ?? 0.0).toInt();

    final rng = math.Random(seed);
    final positions = <Vector3>[];
    final normals = <Vector3>[];

    for (final face in mesh.faces) {
      Vector3 v0 = mesh.getVertex(face.vertexIndices[0]);
      Vector3 v1 = mesh.getVertex(face.vertexIndices[1]);
      Vector3 v2 = mesh.getVertex(face.vertexIndices[2]);

      Vector3 edge1 = v1 - v0;
      Vector3 edge2 = v2 - v0;
      Vector3 normal = edge1.cross(edge2).normalized();

      double area = 0.5 * edge1.cross(edge2).length;

      if (face.vertexCount == 4) {
        Vector3 v3 = mesh.getVertex(face.vertexIndices[3]);
        Vector3 edge3b = v3 - v0;
        area += 0.5 * (v2 - v0).cross(edge3b).length;
      }

      int count = (area * densityVal).round();

      for (int i = 0; i < count; i++) {
        double r1 = rng.nextDouble();
        double r2 = rng.nextDouble();
        if (r1 + r2 > 1.0) {
          r1 = 1.0 - r1;
          r2 = 1.0 - r2;
        }

        Vector3 p = v0 + (edge1 * r1) + (edge2 * r2);

        bool reject = false;
        // Mode 1: Poisson Disk (Naive)
        if (mode == 1 && distMin > 0) {
          for (final existing in positions) {
            if (existing.distanceTo(p) < distMin) {
              reject = true;
              break;
            }
          }
        }

        if (!reject) {
          positions.add(p);
          normals.add(normal);
        }
      }
    }

    final pointsFn = GeoPoints(positions: positions);
    pointsFn.attributes['normal'] = normals;

    final rotations = normals
        .map((n) => Quaternion.fromTwoVectors(Vector3(0, 0, 1), n))
        .toList();
    pointsFn.attributes['rotation'] = rotations;

    return pointsFn;
  }
}

/// Generates random points within a bounding box.
class RandomPointsNode extends GeometryNode {
  RandomPointsNode()
    : super(
        id: 'random_points_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Random Points',
        inputs: [
          NodeSocket(
            id: 'count',
            name: 'Count',
            type: SocketType.float,
            isInput: true,
            value: 100.0,
          ),
          NodeSocket(
            id: 'min',
            name: 'Min',
            type: SocketType.vector,
            isInput: true,
            value: Vector3(-1, -1, -1),
          ),
          NodeSocket(
            id: 'max',
            name: 'Max',
            type: SocketType.vector,
            isInput: true,
            value: Vector3(1, 1, 1),
          ),
          NodeSocket(
            id: 'seed',
            name: 'Seed',
            type: SocketType.float,
            isInput: true,
            value: 0.0,
          ),
        ],
        outputs: [
          NodeSocket(
            id: 'points',
            name: 'Points',
            type: SocketType.points,
            isInput: false,
          ),
        ],
      );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    final int count = (inputs['count'] as double? ?? 100.0).toInt();
    final Vector3 min = inputs['min'] ?? Vector3(-1, -1, -1);
    final Vector3 max = inputs['max'] ?? Vector3(1, 1, 1);
    final int seed = (inputs['seed'] as double? ?? 0.0).toInt();

    final rng = math.Random(seed);
    final positions = <Vector3>[];

    for (int i = 0; i < count; i++) {
      final x = min.x + rng.nextDouble() * (max.x - min.x);
      final y = min.y + rng.nextDouble() * (max.y - min.y);
      final z = min.z + rng.nextDouble() * (max.z - min.z);
      positions.add(Vector3(x, y, z));
    }

    return GeoPoints(positions: positions);
  }
}

/// Instances geometry on points.
class InstanceOnPointsNode extends GeometryNode {
  InstanceOnPointsNode()
    : super(
        id: 'inst_on_points_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Instance on Points',
        inputs: [
          NodeSocket(
            id: 'points',
            name: 'Points',
            type: SocketType.points,
            isInput: true,
          ),
          NodeSocket(
            id: 'instance',
            name: 'Instance',
            type: SocketType.geometry,
            isInput: true,
          ),
          NodeSocket(
            id: 'scale',
            name: 'Scale',
            type: SocketType.vector,
            isInput: true,
            value: Vector3(1, 1, 1),
          ),
          NodeSocket(
            id: 'rotation',
            name: 'Rotation',
            type: SocketType.vector,
            isInput: true,
            value: Vector3.zero(),
          ),
        ],
        outputs: [
          NodeSocket(
            id: 'instances',
            name: 'Instances',
            type: SocketType.instances,
            isInput: false,
          ),
        ],
      );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    final GeoPoints? points = inputs['points'] as GeoPoints?;
    final GeoMesh? instance = inputs['instance'] as GeoMesh?;

    final scaleField = getField<Vector3>(inputs['scale'], Vector3(1, 1, 1));
    final rotationField = getField<Vector3>(inputs['rotation'], Vector3.zero());

    if (points == null || instance == null) return null;

    final transforms = <Matrix4>[];

    // Push points geometry to context so fields can read "normal", "position" etc.
    context.cache['_current_geometry'] = points;

    for (int i = 0; i < points.count; i++) {
      final pos = points.positions[i];
      final scale = scaleField.evaluate(i, context);
      final rot = rotationField.evaluate(i, context);

      final q = Quaternion.euler(rot.x, rot.y, rot.z);

      // T * R * S
      final matrix = Matrix4.compose(pos, q, scale);
      transforms.add(matrix);
    }

    return GeoInstances(referenceMesh: instance, transforms: transforms);
  }
}

/// Realizes instances into a single mesh.
class RealizeInstancesNode extends GeometryNode {
  RealizeInstancesNode()
    : super(
        id: 'realize_instances_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Realize Instances',
        inputs: [
          NodeSocket(
            id: 'instances',
            name: 'Instances',
            type: SocketType.instances,
            isInput: true,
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
    final GeoInstances? instances = inputs['instances'] as GeoInstances?;
    if (instances == null) return null;

    final int totalVerts =
        instances.count * instances.referenceMesh.vertexCount;
    final allVertices = Float32List(totalVerts * 3);
    final allColors = Int32List(totalVerts);
    final allFaces = <GeoFace>[];

    int vertOffset = 0;
    int colorOffset = 0;
    int indexOffset = 0;

    for (final transform in instances.transforms) {
      // 1. Transform Vertices
      final srcVerts = instances.referenceMesh.vertices;
      for (int i = 0; i < srcVerts.length; i += 3) {
        final v = Vector4(srcVerts[i], srcVerts[i + 1], srcVerts[i + 2], 1.0);
        final vPrime = transform * v;

        allVertices[vertOffset + i] = vPrime.x;
        allVertices[vertOffset + i + 1] = vPrime.y;
        allVertices[vertOffset + i + 2] = vPrime.z;
      }

      // 2. Copy Colors
      allColors.setRange(
        colorOffset,
        colorOffset + instances.referenceMesh.colors.length,
        instances.referenceMesh.colors,
      );

      // 3. Offset Faces
      for (final face in instances.referenceMesh.faces) {
        final newIndices = face.vertexIndices
            .map((i) => i + indexOffset)
            .toList();
        allFaces.add(GeoFace(newIndices));
      }

      vertOffset += srcVerts.length;
      colorOffset += instances.referenceMesh.colors.length;
      indexOffset += instances.referenceMesh.vertexCount;
    }

    return GeoMesh(vertices: allVertices, colors: allColors, faces: allFaces);
  }
}

/// Joins multiple geometries into one.
/// Currently only supports joining Meshes into a single Mesh.
class JoinGeometryNode extends GeometryNode {
  JoinGeometryNode()
    : super(
        id: 'join_geo_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Join Geometry',
        inputs: [
          NodeSocket(
            id: 'geo1',
            name: 'Geometry A',
            type: SocketType.geometry,
            isInput: true,
          ),
          NodeSocket(
            id: 'geo2',
            name: 'Geometry B',
            type: SocketType.geometry,
            isInput: true,
          ),
        ],
        outputs: [
          NodeSocket(
            id: 'joined',
            name: 'Joined',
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
    final geo1 = inputs['geo1'];
    final geo2 = inputs['geo2'];

    // Handle nulls
    if (geo1 == null && geo2 == null) return null;
    if (geo1 == null) return geo2;
    if (geo2 == null) return geo1;

    // Join Meshes
    if (geo1 is GeoMesh && geo2 is GeoMesh) {
      return _joinMeshes(geo1, geo2);
    }

    // Join Points
    if (geo1 is GeoPoints && geo2 is GeoPoints) {
      return _joinPoints(geo1, geo2);
    }

    // Mixed/Other? Return first for now or create a GeometrySet container (TODO)
    // For Crystal Demo, we assume Mesh+Mesh.
    return geo1;
  }

  GeoMesh _joinMeshes(GeoMesh m1, GeoMesh m2) {
    // Collect all vertices
    final newVertices = Float32List(m1.vertices.length + m2.vertices.length);
    newVertices.setAll(0, m1.vertices);
    newVertices.setAll(m1.vertices.length, m2.vertices);

    // Collect all colors
    final newColors = Int32List(m1.colors.length + m2.colors.length);
    newColors.setAll(0, m1.colors);
    newColors.setAll(m1.colors.length, m2.colors);

    // Offset m2 indices
    final offset = m1.vertexCount;
    final newFaces = <GeoFace>[...m1.faces];

    for (final face in m2.faces) {
      final newIndices = face.vertexIndices.map((i) => i + offset).toList();
      newFaces.add(GeoFace(newIndices));
    }

    return GeoMesh(vertices: newVertices, colors: newColors, faces: newFaces);
  }

  GeoPoints _joinPoints(GeoPoints p1, GeoPoints p2) {
    final newPositions = [...p1.positions, ...p2.positions];
    // Merge attributes logic needed...
    return GeoPoints(positions: newPositions);
  }
}
