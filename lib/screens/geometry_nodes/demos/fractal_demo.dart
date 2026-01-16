import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart';
import '../core/geometry_context.dart';
import '../core/concrete_nodes.dart';
import '../core/advanced_nodes.dart';
import '../core/zone_nodes.dart';

class FractalDemo {
  static NodeTree build() {
    final tree = NodeTree();
    tree.clear();

    // 1. Base Geometry: Size 2 Cube at origin
    final cube = CubeNode()..position = const Offset(100, 250);

    // 2. Repeat Zone (The Recursion)
    final repeatZone = RepeatZoneNode()..position = const Offset(400, 250);
    repeatZone.inputs.firstWhere((s) => s.id == 'iterations').value =
        3.0; // 3 Iterations

    // 3. Output
    final output = GroupOutputNode()..position = const Offset(700, 250);

    // --- Subgraph Creation ---
    _buildSubgraph(repeatZone.subgraph);

    // --- Main Graph Linking ---
    tree.addNode(cube);
    tree.addNode(repeatZone);
    tree.addNode(output);

    tree.addLink(cube.id, 'out_geo', repeatZone.id, 'geometry');
    tree.addLink(repeatZone.id, 'geometry', output.id, 'in_geo');

    return tree;
  }

  static void _buildSubgraph(NodeTree sub) {
    // Nodes inside the loop
    final zoneInput = ZoneInputNode()..position = const Offset(0, 200);

    // Distribute Points on Faces of current geometry
    final distribute = DistributePointsOnFacesNode()
      ..position = const Offset(200, 100);
    // Use loop index as seed to vary distribution per layer
    // Index comes from zoneInput 'index' socket

    // Instance Geometry: Small Cube
    final smallCube = CubeNode()
      ..position = const Offset(200, 300); // Instance source
    // Scale down instance based on... constant for now.
    // Ideally scale = 0.5 ^ index?
    // For now, let's just use a fixed small transform on the instance node inputs?
    // Or Transform Node on the cube.
    final transformSmall = TransformNode()..position = const Offset(350, 300);
    transformSmall.inputs.firstWhere((s) => s.id == 'in_scale').value = Vector3(
      0.5,
      0.5,
      0.5,
    );

    final instanceOnPoints = InstanceOnPointsNode()
      ..position = const Offset(500, 100);
    final realize = RealizeInstancesNode()..position = const Offset(700, 100);

    final join = JoinGeometryNode()..position = const Offset(900, 200);

    final zoneOutput = ZoneOutputNode()..position = const Offset(1100, 200);

    // Add Nodes
    sub.addNode(zoneInput);
    sub.addNode(distribute);
    sub.addNode(smallCube);
    sub.addNode(transformSmall);
    sub.addNode(instanceOnPoints);
    sub.addNode(realize);
    sub.addNode(join);
    sub.addNode(zoneOutput);

    // Links
    // 1. Input Geometry -> Distribute Mesh
    sub.addLink(zoneInput.id, 'geometry', distribute.id, 'mesh');
    // 2. Input Index -> Distribute Seed
    sub.addLink(zoneInput.id, 'index', distribute.id, 'seed');

    // 3. Small Cube -> Transform -> Instance Geometry
    sub.addLink(smallCube.id, 'out_geo', transformSmall.id, 'in_geo');
    sub.addLink(transformSmall.id, 'out_geo', instanceOnPoints.id, 'instance');

    // 4. Distribute Points -> Instance Points
    sub.addLink(distribute.id, 'points', instanceOnPoints.id, 'points');

    // 5. Instance -> Realize
    sub.addLink(instanceOnPoints.id, 'instances', realize.id, 'instances');

    // 6. Join: Input Geometry + Realized Instances
    sub.addLink(zoneInput.id, 'geometry', join.id, 'geo1');
    sub.addLink(realize.id, 'geometry', join.id, 'geo2');

    // 7. Join -> Output
    sub.addLink(join.id, 'joined', zoneOutput.id, 'geometry');

    // Configure Distribute Node
    // Density 5
    distribute.inputs.firstWhere((s) => s.id == 'density').value = 2.0;
  }
}
