import 'geometry_context.dart';

class MaterialNode extends GeometryNode {
  MaterialNode()
    : super(
        id: 'material_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Material',
        inputs: [],
        outputs: [
          NodeSocket(
            id: 'material',
            name: 'Material',
            type: SocketType.material,
            isInput: false,
          ),
        ],
      );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    // In future, this returns a Material object
    return {'material': null};
  }
}
