import 'geometry_context.dart';
import 'concrete_nodes.dart';
import 'advanced_nodes.dart';
import 'zone_nodes.dart';
import 'object_nodes.dart';
import 'curve_nodes.dart';
import 'primitive_nodes.dart'; // Add primitive nodes
import 'field_nodes.dart';
import 'deform_nodes.dart';
import 'simulation_nodes.dart';

/// Registry to create node instances from type strings.
class NodeRegistry {
  static final Map<String, GeometryNode Function()> _factories = {};

  static void register(String type, GeometryNode Function() factory) {
    _factories[type] = factory;
  }

  static void registerAll() {
    // Primitives
    register('CubeNode', () => CubeNode());
    register('GridNode', () => GridNode());
    register('UVSphereNode', () => UVSphereNode());
    // register('UVSphereNode', () => UVSphereNode()); // Removed duplicate
    register('ObjectNode', () => ObjectNode(id: '', name: 'Object'));
    register('ObjectInputNode', () => ObjectInputNode());
    register('BooleanNode', () => BooleanNode());
    register('ColorNode', () => ColorNode());
    register('ImageNode', () => ImageNode());
    register('IntegerNode', () => IntegerNode());
    register('RotationNode', () => RotationNode());
    register('StringNode', () => StringNode());
    register('ValueNode', () => ValueNode());
    register('VectorNode', () => VectorNode());
    register('SwitchNode', () => SwitchNode()); // Added

    // Transform
    register('TransformNode', () => TransformNode());

    // Inputs/Outputs
    register('GroupOutputNode', () => GroupOutputNode());
    // register('GroupInputNode', () => GroupInputNode()); // Not implemented yet

    // Instances
    register('InstanceOnPointsNode', () => InstanceOnPointsNode());
    register('RealizeInstancesNode', () => RealizeInstancesNode());
    register(
      'DistributePointsOnFacesNode',
      () => DistributePointsOnFacesNode(),
    );
    register('RandomPointsNode', () => RandomPointsNode());

    // Attributes/Fields
    register('AttributeInputNode', () => AttributeInputNode());
    register('SetPositionNode', () => SetPositionNode());
    register('MathNode', () => MathNode());
    register('NoiseNode', () => NoiseNode());
    register('CombineXYZNode', () => CombineXYZNode());
    register('SceneTimeNode', () => SceneTimeNode());

    // Geometry/Curve
    register('JoinGeometryNode', () => JoinGeometryNode());
    register('CurveLineNode', () => CurveLineNode());
    register('CurveCircleNode', () => CurveCircleNode());
    register('CurveToMeshNode', () => CurveToMeshNode());

    // Deform
    register('DeformNode', () => DeformNode());
    register('PhysicsModifierNode', () => PhysicsModifierNode());

    // Zones
    register('RepeatZoneNode', () => RepeatZoneNode());
    register('ZoneInputNode', () => ZoneInputNode());
    register('ZoneOutputNode', () => ZoneOutputNode());
    register('SimulationZoneNode', () => SimulationZoneNode());

    // Simulation
    register('CellularAutomata1DNode', () => CellularAutomata1DNode());
  }

  static GeometryNode? create(String type) {
    if (_factories.isEmpty) registerAll();

    final factory = _factories[type];
    if (factory != null) {
      return factory();
    }
    return null;
  }
}

extension NodeTreeSerialization on NodeTree {
  Map<String, dynamic> toJson() {
    return {
      'version': 1,
      'nodes': nodes.values.map((n) => n.toJson()).toList(),
      'links': links.map((l) => l.toJson()).toList(),
    };
  }

  void loadFromJson(Map<String, dynamic> json) {
    clear();

    final idMapping = <String, String>{}; // Map<SavedID, NewID>

    // 1. Load Nodes
    if (json['nodes'] is List) {
      final nodeList = json['nodes'] as List;
      for (final nodeData in nodeList) {
        if (nodeData is! Map) continue;

        final type = nodeData['type'] as String?;
        final savedId = nodeData['id'] as String?;

        if (type == null || savedId == null) continue;

        final node = NodeRegistry.create(type);

        if (node != null) {
          node.restoreState(nodeData.cast<String, dynamic>());

          // Capture the mapping because addNode registers the node with its NEW ID
          // Actually, addNode uses node.id.
          // Since the node is newly created, it has a randomized ID.
          // We can't change 'node.id' as it is final.
          idMapping[savedId] = node.id;

          addNode(node);
        }
      }
    }

    // 2. Load Links
    if (json['links'] is List) {
      final linkList = json['links'] as List;
      for (final linkData in linkList) {
        if (linkData is! Map) continue;

        final fromNode = linkData['fromNodeId'] as String?;
        final fromSocket = linkData['fromSocketId'] as String?;
        final toNode = linkData['toNodeId'] as String?;
        final toSocket = linkData['toSocketId'] as String?;

        if (fromNode != null &&
            toNode != null &&
            fromSocket != null &&
            toSocket != null) {
          // Remap node IDs
          final newFromNode = idMapping[fromNode];
          final newToNode = idMapping[toNode];

          if (newFromNode != null && newToNode != null) {
            addLink(newFromNode, fromSocket, newToNode, toSocket);
          }
        }
      }
    }
  }
}
