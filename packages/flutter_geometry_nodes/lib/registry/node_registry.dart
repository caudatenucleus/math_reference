import '../core/geometry_context.dart';
import '../core/concrete_nodes.dart';
import '../core/primitive_nodes.dart';

typedef NodeFactory = GeometryNode Function();

class NodeEntry {
  final String id;
  final String label;
  final NodeFactory factory;
  final List<String> tags;

  const NodeEntry({
    required this.id,
    required this.label,
    required this.factory,
    this.tags = const [],
  });
}

class NodeRegistry {
  static final NodeRegistry _instance = NodeRegistry._internal();
  factory NodeRegistry() => _instance;
  NodeRegistry._internal() {
    _registerDefaults();
  }

  final Map<String, NodeEntry> _nodes = {};

  void register(String id, String label, NodeFactory factory,
      {List<String> tags = const []}) {
    _nodes[id] = NodeEntry(id: id, label: label, factory: factory, tags: tags);
  }

  List<NodeEntry> search(String query) {
    if (query.isEmpty) return _nodes.values.toList();

    final lowerQuery = query.toLowerCase();
    return _nodes.values.where((entry) {
      return entry.label.toLowerCase().contains(lowerQuery) ||
          entry.tags.any((tag) => tag.toLowerCase().contains(lowerQuery));
    }).toList();
  }

  void _registerDefaults() {
    // Input / Value
    register('boolean', 'Boolean', () => BooleanNode(),
        tags: ['input', 'logic']);
    register('color', 'Color', () => ColorNode(), tags: ['input', 'look']);
    register('integer', 'Integer', () => IntegerNode(),
        tags: ['input', 'number']);
    register('value', 'Value', () => ValueNode(),
        tags: ['input', 'number', 'float']);
    register('vector', 'Vector', () => VectorNode(),
        tags: ['input', 'vector3']);
    register('string', 'String', () => StringNode(), tags: ['input', 'text']);

    // Geometry
    register('cube', 'Cube', () => CubeNode(), tags: ['mesh', 'primitive']);
    register('plane', 'Plane', () => PlaneNode(), tags: ['mesh', 'primitive']);
    register('transform', 'Transform', () => TransformNode(),
        tags: ['operation', 'move', 'rotate', 'scale']);
    register('output', 'Group Output', () => GroupOutputNode(),
        tags: ['output']);

    // Math
    register('math', 'Math Expression', () => BlenderMathNode(),
        tags: ['calculate', 'formula']);
    register('vector_math', 'Vector Math', () => VectorMathNode(), tags: [
      'vector',
      'operation'
    ]); // Assuming VectorMathNode exists or similar
  }
}
