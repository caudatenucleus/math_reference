import 'package:flutter/material.dart';

import '../core/geometry_context.dart';
import '../core/concrete_nodes.dart';
import '../core/advanced_nodes.dart';
import '../core/field_nodes.dart';

class LedPanelDemo {
  static NodeTree build() {
    final tree = NodeTree();
    tree.clear();

    // 1. Grid (Panel Base)
    // 20x20 grid
    final grid = GridNode()..position = const Offset(100, 300);
    grid.inputs.firstWhere((s) => s.id == 'size_x').value = 4.0;
    grid.inputs.firstWhere((s) => s.id == 'size_y').value = 4.0;
    grid.inputs.firstWhere((s) => s.id == 'vert_x').value = 20.0;
    grid.inputs.firstWhere((s) => s.id == 'vert_y').value = 20.0;

    // 2. Points (Grid Vertices are points)
    // We can distribute on faces, or just use vertices as points?
    // GridNode returns GeoMesh. "Mesh to Points"?
    // We don't have MeshToPoints.
    // RandomPoints? No.
    // Use DistributePointsOnFaces with high density or 1 per face center if we had that mode.
    // Distribute Mode 1 (Poisson) ensures separation?
    // Let's use DistributePointsOnFaces with Density 50.
    final distribute = DistributePointsOnFacesNode()
      ..position = const Offset(300, 300);
    distribute.inputs.firstWhere((s) => s.id == 'density').value = 50.0;

    // 3. LED Instance (Cube)
    final cube = CubeNode()..position = const Offset(300, 100);

    // 4. Animation Logic
    final time = SceneTimeNode()..position = const Offset(100, 500);
    final noise = NoiseNode()..position = const Offset(300, 500);
    noise.inputs.firstWhere((s) => s.id == 'scale').value = 1.0;

    // Offset noise by Time (animate offset X)
    final combineOffset = CombineXYZNode()..position = const Offset(200, 600);
    // Time -> X Offset

    // Noise Fac -> Scale Z
    // Scale Vector: X=0.8, Y=0.8, Z=Noise
    final combineScale = CombineXYZNode()..position = const Offset(500, 500);
    combineScale.inputs.firstWhere((s) => s.id == 'x').value =
        0.15; // Small width
    combineScale.inputs.firstWhere((s) => s.id == 'y').value =
        0.15; // Small depth
    // Z driven by noise

    // 5. Instance On Points
    final instance = InstanceOnPointsNode()..position = const Offset(600, 300);
    final output = GroupOutputNode()..position = const Offset(800, 300);

    // Add Nodes
    tree.addNode(grid);
    tree.addNode(distribute);
    tree.addNode(cube);
    tree.addNode(time);
    tree.addNode(noise);
    tree.addNode(combineOffset);
    tree.addNode(combineScale);
    tree.addNode(instance);
    tree.addNode(output);

    // Links
    tree.addLink(grid.id, 'out_geo', distribute.id, 'mesh');
    tree.addLink(distribute.id, 'points', instance.id, 'points');
    tree.addLink(cube.id, 'out_geo', instance.id, 'instance');

    // Animation
    tree.addLink(time.id, 'seconds', combineOffset.id, 'x');
    tree.addLink(combineOffset.id, 'vector', noise.id, 'offset');

    // Scale Logic
    tree.addLink(noise.id, 'fac', combineScale.id, 'z');
    tree.addLink(combineScale.id, 'vector', instance.id, 'scale');

    // Output
    // Note: InstanceOnPoints returns Instances. GpuRenderer supports Instances?
    // Yes, but RealizeInstances is safer for now if renderer handling is basic.
    // Can we render Instances directly? GeometryPainter handles GeoMesh.
    // If we return GeoInstances to viewport, define how it is painted.
    // GeometryPainter currently handles GeoMesh or GeoPoints. It DOES NOT explicitly handle GeoInstances unless 'mesh' property is set?
    // Wait, let's check GeometryRenderTab.
    // It sets `_mesh` or `_points`.
    // If result is `GeoInstances`, it is "Neither".
    // So we MUST Realize Instances for viewability.

    final realize = RealizeInstancesNode()..position = const Offset(700, 300);
    tree.addNode(realize);
    tree.addLink(instance.id, 'instances', realize.id, 'instances');
    tree.addLink(realize.id, 'geometry', output.id, 'in_geo');

    return tree;
  }
}
