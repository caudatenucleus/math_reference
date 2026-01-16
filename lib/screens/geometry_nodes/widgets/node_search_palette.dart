import 'package:flutter/material.dart';
import '../core/primitive_nodes.dart';
import '../core/concrete_nodes.dart';
import '../core/advanced_nodes.dart';
import '../core/field_nodes.dart';
import '../core/curve_nodes.dart';
import '../core/zone_nodes.dart';
import '../core/deform_nodes.dart';
import '../core/geometry_context.dart';
import '../core/simulation_nodes.dart';
import '../core/object_nodes.dart';
import '../core/material_nodes.dart';

class NodeSearchPalette extends StatefulWidget {
  final Function(GeometryNode) onNodeSelected;
  final VoidCallback onDismiss;

  const NodeSearchPalette({
    super.key,
    required this.onNodeSelected,
    required this.onDismiss,
  });

  @override
  State<NodeSearchPalette> createState() => _NodeSearchPaletteState();
}

class _NodeSearchPaletteState extends State<NodeSearchPalette> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  final Map<String, List<GeometryNode Function()>> _categories = {
    'Mesh Primitives': [
      () => CubeNode(),
      () => UVSphereNode(),
      () => IcoSphereNode(),
      () => CylinderNode(),
      () => ConeNode(),
      () => PlaneNode(),
      () => GridNode(),
      () => TorusNode(),
      // Mesh Operations
      () => ExtrudeMeshNode(),
      () => ScaleElementsNode(),
      () => SubdivideMeshNode(),
      () => TriangulateNode(),
    ],
    'Curve Primitives': [
      () => BezierCurveNode(),
      () => CircleCurveNode(),
      () => LineCurveNode(),
      () => CurveToMeshNode(),
    ],
    'Geometry Operations': [
      () => TransformNode(),
      () => JoinGeometryNode(),
      () => SetPositionNode(),
    ],
    'Point & Instances': [
      () => DistributePointsOnFacesNode(),
      () => RandomPointsNode(),
      () => InstanceOnPointsNode(),
      () => RealizeInstancesNode(),
    ],
    'Math & Logic': [
      () => MathNode(),
      () => VectorMathNode(),
      () => MathNode(),
      () => VectorMathNode(),
      () => BooleanNode(), // Simple boolean
      () => BooleanMathNode(), // Logic ops
      () => MathObjectNode(),
      () => SwitchNode(), // Added
      () => FractalNode(),
      () => CombineXYZNode(),
    ],
    'Scene & Data': [
      () => SceneTimeNode(),
      () => AttributeInputNode(),
      () => CollectionInfoNode(),
      () => MaterialNode(),
      () => ObjectInputNode(), // Added
    ],
    'Zones': [() => RepeatZoneNode(), () => SimulationZoneNode()],
    'Simulation': [() => CellularAutomata1DNode()],
    'Physics': [() => DeformNode(), () => PhysicsModifierNode()],
    'Output': [() => GroupOutputNode()],
  };

  @override
  Widget build(BuildContext context) {
    // Flatten list for search
    final allNodes = <MapEntry<String, GeometryNode Function()>>[];
    _categories.forEach((cat, builders) {
      for (var b in builders) {
        allNodes.add(MapEntry(cat, b));
      }
    });

    final filtered = allNodes.where((entry) {
      final node = entry.value(); // Temp instantiate to get name
      return node.name.toLowerCase().contains(_query.toLowerCase());
    }).toList();

    return Material(
      color: Colors.transparent,
      child: Stack(
        children: [
          GestureDetector(
            onTap: widget.onDismiss,
            child: Container(color: Colors.black54),
          ),
          Center(
            child: Container(
              width: 300,
              height: 400,
              decoration: BoxDecoration(
                color: const Color(0xFF2E2E2E),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white24),
                boxShadow: const [
                  BoxShadow(color: Colors.black54, blurRadius: 20),
                ],
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextField(
                      controller: _searchCtrl,
                      autofocus: true,
                      decoration: const InputDecoration(
                        hintText: 'Search Nodes...',
                        prefixIcon: Icon(Icons.search, color: Colors.white54),
                        border: InputBorder.none,
                        filled: true,
                        fillColor: Color(0xFF1E1E1E),
                      ),
                      style: const TextStyle(color: Colors.white),
                      onChanged: (val) => setState(() => _query = val),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final entry = filtered[index];
                        final tempNode = entry.value();
                        return ListTile(
                          leading: const Icon(
                            Icons.add_box,
                            color: Colors.white70,
                          ),
                          title: Text(
                            tempNode.name,
                            style: const TextStyle(color: Colors.white),
                          ),
                          subtitle: Text(
                            entry.key,
                            style: const TextStyle(color: Colors.grey),
                          ),
                          onTap: () {
                            widget.onNodeSelected(entry.value());
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
