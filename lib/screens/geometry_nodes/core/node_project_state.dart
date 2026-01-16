import 'package:flutter/material.dart';
import 'geometry_context.dart';
import 'concrete_nodes.dart';
import 'advanced_nodes.dart';
import 'package:vector_math/vector_math_64.dart';
import '../demos/fractal_demo.dart';
import '../demos/terrain_demo.dart';
import '../demos/led_panel_demo.dart';
import 'primitive_nodes.dart';
import 'simulation_nodes.dart';

/// Manages the project state, including multiple node trees (scenes).
class NodeProjectState extends ChangeNotifier {
  static final NodeProjectState _instance = NodeProjectState._internal();
  factory NodeProjectState() => _instance;
  NodeProjectState._internal() {
    _initDemos();
  }

  final Map<String, NodeTree> trees = {};

  NodeTree getTree(String id) {
    if (!trees.containsKey(id)) {
      trees[id] = NodeTree(); // Fallback empty tree
    }
    return trees[id]!;
  }

  String _activeTreeId = 'main';
  String get activeTreeId => _activeTreeId;

  NodeTree get activeTree => getTree(_activeTreeId);

  void setActiveTree(String id) {
    if (_activeTreeId != id) {
      _activeTreeId = id;
      notifyListeners();
    }
  }

  void _initDemos() {
    // 1. Main (Basic Cube)
    trees['main'] = NodeTree();

    // 2. Simple Transforms
    trees['translated'] = _buildTranslatedCube();
    trees['scaled'] = _buildScaledCube();
    trees['rotated'] = _buildRotatedCube();
    trees['grid'] = _buildGridDemo();

    // 3. Features Showcase
    trees['features'] = _buildFeaturesDemo();

    // 4. Multi-Stage Workflows (Phase 1)
    trees['fractal'] = FractalDemo.build();
    trees['terrain'] = TerrainDemo.build();
    trees['led_panel'] = LedPanelDemo.build();
    trees['cellular_automata'] = _buildCellularAutomataDemo();
  }

  NodeTree _buildFeaturesDemo() {
    final tree = NodeTree();
    tree.clear();

    // Nodes
    final cube = CubeNode()..position = const Offset(50, 50);
    final sphere = UVSphereNode()..position = const Offset(50, 250);

    final switchNode = SwitchNode()..position = const Offset(300, 150);
    final booleanNode = BooleanNode()..position = const Offset(50, 150);
    switchNode.inputs[0].value = false; // Default

    final transform = TransformNode()..position = const Offset(500, 150);
    final rotationNode = RotationNode()..position = const Offset(300, 300);
    final vectorNode = VectorNode()..position = const Offset(300, 400);

    final output = GroupOutputNode()..position = const Offset(700, 150);

    // Initial Values
    booleanNode.outputs[0].value = true;
    rotationNode.outputs[0].value = Vector3(0, 45, 0);
    vectorNode.outputs[0].value = Vector3(1, 0, 0);

    tree.addNode(cube);
    tree.addNode(sphere);
    tree.addNode(switchNode);
    tree.addNode(booleanNode);
    tree.addNode(transform);
    tree.addNode(rotationNode);
    tree.addNode(vectorNode);
    tree.addNode(output);

    tree.addLink(booleanNode.id, 'value', switchNode.id, 'condition');
    tree.addLink(
      cube.id,
      'out_geo',
      switchNode.id,
      'false',
    ); // Logic: False=Cube
    tree.addLink(
      sphere.id,
      'mesh',
      switchNode.id,
      'true',
    ); // Logic: True=Sphere

    tree.addLink(switchNode.id, 'output', transform.id, 'in_geo');
    tree.addLink(rotationNode.id, 'rotation', transform.id, 'in_rotation');
    tree.addLink(vectorNode.id, 'vector', transform.id, 'in_translation');

    tree.addLink(transform.id, 'out_geo', output.id, 'in_geo');

    return tree;
  }

  /// Cellular Automata 1D
  NodeTree _buildCellularAutomataDemo() {
    final tree = NodeTree();
    tree.clear();

    final caNode = CellularAutomata1DNode()..position = const Offset(300, 100);

    // Input Nodes driving the CA
    final ruleNode = IntegerNode()..position = const Offset(50, 50);
    ruleNode.inputs.isEmpty
        ? null
        : null; // IntegerNode has no inputs, just output.
    // Set value directly on output socket for now (or via UI)
    ruleNode.outputs[0].value = 30; // Rule 30

    final widthNode = ValueNode()..position = const Offset(50, 150);
    widthNode.outputs[0].value = 100.0;

    final stepsNode = IntegerNode()..position = const Offset(50, 250);
    stepsNode.outputs[0].value = 100;

    final output = GroupOutputNode()..position = const Offset(600, 100);

    tree.addNode(ruleNode);
    tree.addNode(widthNode);
    tree.addNode(stepsNode);
    tree.addNode(caNode);
    tree.addNode(output);

    // Link Inputs to CA Node
    // CA Node inputs: 'rule' (int/float), 'width' (float), 'steps' (int/float), 'cell_size'
    tree.addLink(ruleNode.id, 'value', caNode.id, 'rule');
    tree.addLink(widthNode.id, 'value', caNode.id, 'width');
    tree.addLink(stepsNode.id, 'value', caNode.id, 'steps');

    tree.addLink(caNode.id, 'mesh', output.id, 'in_geo');

    return tree;
  }

  /// Cube translated to (3, 2, 0) - clearly visible offset from origin
  NodeTree _buildTranslatedCube() {
    final tree = NodeTree();
    tree.clear();

    final cube = CubeNode()..position = const Offset(100, 100);
    final transform = TransformNode()..position = const Offset(350, 100);
    final output = GroupOutputNode()..position = const Offset(600, 100);

    // Big obvious translation
    transform.inputs.firstWhere((s) => s.id == 'in_translation').value =
        Vector3(3, 2, 0);

    tree.addNode(cube);
    tree.addNode(transform);
    tree.addNode(output);

    tree.addLink(cube.id, 'out_geo', transform.id, 'in_geo');
    tree.addLink(transform.id, 'out_geo', output.id, 'in_geo');

    return tree;
  }

  /// Cube scaled 2x bigger
  NodeTree _buildScaledCube() {
    final tree = NodeTree();
    tree.clear();

    final cube = CubeNode()..position = const Offset(100, 100);
    final transform = TransformNode()..position = const Offset(350, 100);
    final output = GroupOutputNode()..position = const Offset(600, 100);

    // 2x scale
    transform.inputs.firstWhere((s) => s.id == 'in_scale').value = Vector3(
      2,
      2,
      2,
    );

    tree.addNode(cube);
    tree.addNode(transform);
    tree.addNode(output);

    tree.addLink(cube.id, 'out_geo', transform.id, 'in_geo');
    tree.addLink(transform.id, 'out_geo', output.id, 'in_geo');

    return tree;
  }

  /// Cube rotated 45 degrees around Y axis
  NodeTree _buildRotatedCube() {
    final tree = NodeTree();
    tree.clear();

    final cube = CubeNode()..position = const Offset(100, 100);
    final transform = TransformNode()..position = const Offset(350, 100);
    final output = GroupOutputNode()..position = const Offset(600, 100);

    // 45 degree Y rotation
    transform.inputs.firstWhere((s) => s.id == 'in_rotation').value =
        Quaternion.axisAngle(Vector3(0, 1, 0), 0.785398); // PI/4

    tree.addNode(cube);
    tree.addNode(transform);
    tree.addNode(output);

    tree.addLink(cube.id, 'out_geo', transform.id, 'in_geo');
    tree.addLink(transform.id, 'out_geo', output.id, 'in_geo');

    return tree;
  }

  /// Simple Grid mesh (flat plane at Y=0)
  NodeTree _buildGridDemo() {
    final tree = NodeTree();
    tree.clear();

    final grid = GridNode()..position = const Offset(100, 100);
    final output = GroupOutputNode()..position = const Offset(350, 100);

    // Configure grid to be larger
    grid.inputs.firstWhere((s) => s.id == 'size_x').value = 4.0;
    grid.inputs.firstWhere((s) => s.id == 'size_y').value = 4.0;
    grid.inputs.firstWhere((s) => s.id == 'vert_x').value = 5.0;
    grid.inputs.firstWhere((s) => s.id == 'vert_y').value = 5.0;

    tree.addNode(grid);
    tree.addNode(output);

    tree.addLink(grid.id, 'out_geo', output.id, 'in_geo');

    return tree;
  }
}
