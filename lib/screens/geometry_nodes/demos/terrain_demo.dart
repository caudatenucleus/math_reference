import 'package:flutter/material.dart';
import 'package:vector_math/vector_math_64.dart';
import '../core/geometry_context.dart';
import '../core/concrete_nodes.dart';
import '../core/advanced_nodes.dart';
import '../core/field_nodes.dart';

class TerrainDemo {
  static NodeTree build() {
    final tree = NodeTree();
    tree.clear();

    // 1. Grid (Terrain Base)
    final grid = GridNode()..position = const Offset(100, 300);
    grid.inputs.firstWhere((s) => s.id == 'size_x').value = 10.0;
    grid.inputs.firstWhere((s) => s.id == 'size_y').value = 10.0;
    grid.inputs.firstWhere((s) => s.id == 'vert_x').value = 50.0;
    grid.inputs.firstWhere((s) => s.id == 'vert_y').value = 50.0;

    // 2. Set Position (Displacement)
    final setPos = SetPositionNode()..position = const Offset(300, 300);
    final combineXYZ = CombineXYZNode()..position = const Offset(300, 500);

    // Noise -> Multiply -> Z
    final noise = NoiseNode()..position = const Offset(100, 500);
    noise.inputs.firstWhere((s) => s.id == 'scale').value = 0.3;

    final mathMul = MathNode()..position = const Offset(200, 600);
    mathMul.inputs.firstWhere((s) => s.id == 'operation').value =
        1.0; // Multiply
    mathMul.inputs.firstWhere((s) => s.id == 'b').value =
        2.0; // Height Strength

    // 3. Scattering (Grass)
    final distribute = DistributePointsOnFacesNode()
      ..position = const Offset(500, 100);
    distribute.inputs.firstWhere((s) => s.id == 'density').value =
        20.0; // Dense

    final smallCube = CubeNode()
      ..position = const Offset(500, 0); // Grass Blade
    final transformGrass = TransformNode()..position = const Offset(650, 0);
    transformGrass.inputs.firstWhere((s) => s.id == 'in_scale').value = Vector3(
      0.05,
      0.5,
      0.05,
    );

    final instance = InstanceOnPointsNode()..position = const Offset(700, 200);
    final realize = RealizeInstancesNode()..position = const Offset(850, 200);

    // 4. Join & Output
    final join = JoinGeometryNode()..position = const Offset(1000, 300);
    final output = GroupOutputNode()..position = const Offset(1200, 300);

    // Add Nodes
    tree.addNode(grid);
    tree.addNode(setPos);
    tree.addNode(combineXYZ);
    tree.addNode(noise);
    tree.addNode(mathMul);
    tree.addNode(distribute);
    tree.addNode(smallCube);
    tree.addNode(transformGrass);
    tree.addNode(instance);
    tree.addNode(realize);
    tree.addNode(join);
    tree.addNode(output);

    // Links

    // Terrain Displacement
    tree.addLink(grid.id, 'out_geo', setPos.id, 'geometry');
    tree.addLink(
      setPos.id,
      'geometry',
      join.id,
      'geo1',
    ); // Explicitly link SetPos Output used by Join & Distribute

    // Noise -> Math -> Combine Z -> SetPos Offset
    tree.addLink(noise.id, 'fac', mathMul.id, 'a');
    tree.addLink(mathMul.id, 'result', combineXYZ.id, 'z');
    tree.addLink(combineXYZ.id, 'vector', setPos.id, 'offset');

    // Scattering (on Displaced Terrain)
    tree.addLink(setPos.id, 'geometry', distribute.id, 'mesh');
    tree.addLink(distribute.id, 'points', instance.id, 'points');

    // Instance Geometry (Grass)
    tree.addLink(smallCube.id, 'out_geo', transformGrass.id, 'in_geo');
    tree.addLink(transformGrass.id, 'out_geo', instance.id, 'instance');

    // Realize -> Join
    tree.addLink(instance.id, 'instances', realize.id, 'instances');
    tree.addLink(realize.id, 'geometry', join.id, 'geo2');

    // Output
    tree.addLink(join.id, 'joined', output.id, 'in_geo');

    return tree;
  }
}
