import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart';
import '../geometry_nodes/core/geometry_context.dart';
import '../geometry_nodes/core/concrete_nodes.dart';
import '../geometry_nodes/core/primitive_nodes.dart';
import '../geometry_nodes/core/field_nodes.dart';
import '../geometry_nodes/core/curve_nodes.dart'; // Import Curve Nodes
import 'linin_runtime.dart';

/// Helper class to represent a Node Output reference in Linin.
class NodeOutputRef {
  final String nodeId;
  final String socketId;
  NodeOutputRef(this.nodeId, this.socketId);
}

/// Binds standard Geometry Nodes functions to the runtime.
void bindGeometryNodes(LininRuntime runtime, NodeTree tree) {
  // Helper to add node and return its main output
  NodeOutputRef _addNode(GeometryNode node, [String defaultOutput = 'mesh']) {
    // Auto-layout simple spacing (vertical stack for now)
    // In real app, we might want smarter layout or rely on manually set positions if arguments allowed.
    final count = tree.nodes.length;
    node.position = Offset(300.0, 100.0 + count * 150.0);

    tree.addNode(node);

    // Return reference to first appropriate output
    // Default to 'mesh' or 'geometry' or logic based on node type
    String outId = defaultOutput;
    if (!node.outputs.any((s) => s.id == outId) && node.outputs.isNotEmpty) {
      outId = node.outputs.first.id;
    }
    return NodeOutputRef(node.id, outId);
  }

  // --- Primitives ---

  runtime.bindFunction('mesh.cube', (pos, named) {
    final node = CubeNode();
    // Set inputs if provided
    if (named.containsKey('size')) {
      final size = named['size'];
      if (size is Vector3) {
        // CubeNode usually has 'size' inputs (Size X, Y, Z or Vector).
        // Implementation detail: CubeNode might have vector input?
        // Our CubeNode.execute currently implies 1x1x1 or inputs.
        // Let's assume generic input setting for now.
      }
    }
    return _addNode(node);
  });

  runtime.bindFunction('mesh.uv_sphere', (pos, named) {
    final node = UVSphereNode();
    if (named.containsKey('radius'))
      node.inputs.firstWhere((s) => s.id == 'radius').value = named['radius'];
    if (named.containsKey('segments'))
      node.inputs.firstWhere((s) => s.id == 'segments').value =
          named['segments'];
    if (named.containsKey('rings'))
      node.inputs.firstWhere((s) => s.id == 'rings').value = named['rings'];
    return _addNode(node);
  });

  runtime.bindFunction('mesh.plane', (pos, named) {
    return _addNode(PlaneNode());
  });

  runtime.bindFunction('mesh.cylinder', (pos, named) {
    return _addNode(CylinderNode());
  });

  runtime.bindFunction('mesh.cone', (pos, named) {
    return _addNode(ConeNode());
  });

  runtime.bindFunction('mesh.torus', (pos, named) {
    return _addNode(TorusNode());
  });

  runtime.bindFunction('mesh.extrude', (pos, named) {
    final node = ExtrudeMeshNode();
    if (pos.isNotEmpty) {
      _linkInput(tree, node, 'mesh', pos[0]);
    } else if (named.containsKey('mesh')) {
      _linkInput(tree, node, 'mesh', named['mesh']);
    }

    if (named.containsKey('selection')) {
      _linkInput(tree, node, 'selection', named['selection']);
    }

    if (named.containsKey('offset_scale')) {
      _linkInput(tree, node, 'offset_scale', named['offset_scale']);
    }

    return _addNode(node);
  });

  runtime.bindFunction('mesh.scale_elements', (pos, named) {
    final node = ScaleElementsNode();
    if (pos.isNotEmpty) {
      _linkInput(tree, node, 'mesh', pos[0]);
    } else if (named.containsKey('mesh')) {
      _linkInput(tree, node, 'mesh', named['mesh']);
    }

    if (named.containsKey('selection')) {
      _linkInput(tree, node, 'selection', named['selection']);
    }

    if (named.containsKey('scale')) {
      _linkInput(tree, node, 'scale', named['scale']);
    }

    return _addNode(node);
  });

  runtime.bindFunction('mesh.subdivide', (pos, named) {
    final node = SubdivideMeshNode();
    if (pos.isNotEmpty) {
      _linkInput(tree, node, 'mesh', pos[0]);
    } else if (named.containsKey('mesh')) {
      _linkInput(tree, node, 'mesh', named['mesh']);
    }

    if (named.containsKey('level')) {
      _linkInput(tree, node, 'level', named['level']);
    }

    return _addNode(node);
  });

  // --- Curves ---

  runtime.bindFunction('curve.line', (pos, named) {
    return _addNode(CurveLineNode(), 'curve');
  });

  runtime.bindFunction('curve.circle', (pos, named) {
    return _addNode(CurveCircleNode(), 'curve');
  });

  runtime.bindFunction('curve.to_mesh', (pos, named) {
    final node = CurveToMeshNode();
    _linkInput(tree, node, 'curve', named['curve']);
    _linkInput(tree, node, 'profile', named['profile']);
    return _addNode(node, 'mesh');
  });

  // --- Transforms ---

  runtime.bindFunction('geometry.transform', (pos, named) {
    final node = TransformNode();

    // Input Geometry
    if (pos.isNotEmpty) {
      _linkInput(tree, node, 'in_geo', pos[0]);
    } else if (named.containsKey('geometry')) {
      _linkInput(tree, node, 'in_geo', named['geometry']);
    }

    if (named.containsKey('translation')) {
      final t = named['translation'];
      if (t is Vector3) {
        node.inputs.firstWhere((s) => s.id == 'in_translation').value = t;
      }
    }

    return _addNode(node, 'out_geo');
  });

  // --- Math ---

  runtime.bindFunction('math.add', (pos, named) {
    final node = MathNode();
    // Set Operation to Add (0.0)
    node.inputs.firstWhere((s) => s.id == 'operation').value = 0.0;

    _linkInput(
      tree,
      node,
      'value1',
      named['a'] ?? (pos.isNotEmpty ? pos[0] : null),
    );
    _linkInput(
      tree,
      node,
      'value2',
      named['b'] ?? (pos.length > 1 ? pos[1] : null),
    );

    return _addNode(node, 'value');
  });

  // --- Output ---

  runtime.bindFunction('output', (pos, named) {
    // Find existing GroupOutputNode or create one?
    // Usually one exists.
    var outputNode = tree.nodes.values.whereType<GroupOutputNode>().firstOrNull;
    if (outputNode == null) {
      outputNode = GroupOutputNode();
      tree.addNode(outputNode);
    }

    if (pos.isNotEmpty) {
      _linkInput(tree, outputNode, 'in_geo', pos[0]);
    }
    return null;
  });

  // --- Construct Vector ---
  // vec3(x, y, z)
  runtime.bindFunction('vec3', (pos, named) {
    double x = 0, y = 0, z = 0;
    if (pos.isNotEmpty) x = (pos[0] as num).toDouble();
    if (pos.length > 1) y = (pos[1] as num).toDouble();
    if (pos.length > 2) z = (pos[2] as num).toDouble();
    return Vector3(x, y, z);
  });

  runtime.bindFunction('mesh.triangulate', (pos, named) {
    final node = TriangulateNode();
    if (pos.isNotEmpty) {
      _linkInput(tree, node, 'mesh', pos[0]);
    } else if (named.containsKey('mesh')) {
      _linkInput(tree, node, 'mesh', named['mesh']);
    }
    return _addNode(node);
  });
}

void _linkInput(
  NodeTree tree,
  GeometryNode node,
  String socketId,
  dynamic value,
) {
  if (value is NodeOutputRef) {
    tree.addLink(value.nodeId, value.socketId, node.id, socketId);
  } else if (value != null) {
    // Set constant value
    try {
      final socket = node.inputs.firstWhere((s) => s.id == socketId);
      socket.value = value;
    } catch (e) {
      print('Socket not found: $socketId on ${node.name}');
    }
  }
}
