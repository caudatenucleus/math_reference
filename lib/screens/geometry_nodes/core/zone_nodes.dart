import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/core/concrete_nodes.dart';
import 'package:math_reference/screens/geometry_nodes/core/node_evaluator.dart'; // Circular dep if NodeEvaluator needed?
// Zone Nodes usually hold a subtree.
// They need to invoke evaluation on the subtree.
// Since NodeEvaluator is a service class, we might need to pass an evaluator instance or use a default one.

/// A node that repeats a subgraph N times.
class RepeatZoneNode extends GeometryNode {
  final NodeTree subgraph;

  RepeatZoneNode({NodeTree? subgraph})
    : subgraph = subgraph ?? NodeTree(),
      super(
        id: 'repeat_zone_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Repeat Zone',
        inputs: [
          NodeSocket(
            id: 'geometry',
            name: 'Geometry',
            type: SocketType.geometry,
            isInput: true,
          ),
          NodeSocket(
            id: 'iterations',
            name: 'Iterations',
            type: SocketType.float,
            isInput: true,
            value: 1.0,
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
    final int iterations = (inputs['iterations'] as double? ?? 1.0).toInt();
    dynamic currentGeometry = inputs['geometry'];

    if (iterations <= 0) return currentGeometry;

    // We need an evaluator to run the subgraph.
    // Creating a new one is safe as stateless logic (mostly).
    final evaluator = NodeEvaluator();

    for (int i = 0; i < iterations; i++) {
      // Prepare Subgraph Inputs
      // The subgraph should have a "Group Input" node.
      // We inject 'geometry' into it.
      // How? The Evaluator starts from Output. It pulls from Input.
      // We need to allow GroupInputNode to return values passed from the parent graph.

      // This requires "Subgraph Context" or "Input Injection".
      // Let's assume evaluator.evaluate() can take overrides or we set Subgraph Input Node values directly?

      // Strategy: Find GroupInputNode in subgraph. Set its sockets?
      // GroupInputNode doesn't have storage usually.
      // Better: EvaluationContext supports "Parent Scope" or "Input Values".

      // Let's make a new Context for the subgraph.
      final subContext = EvaluationContext(
        tree: subgraph,
        frame: context.frame,
        time: context.time,
        deltaTime: context.deltaTime,
        simulationState: context.simulationState, // Share sim state? Maybe.
      );

      // Inject inputs into context cache for Group Input to read.
      // We need a standard key for "Group Input".
      // Or GroupInputNode executes by looking up 'group_inputs' in context.cache.

      subContext.cache['group_input_geometry'] = currentGeometry;
      subContext.cache['loop_index'] = i; // Expose generic loop index

      // Evaluate
      currentGeometry = await evaluator.evaluate(subgraph);
    }

    return currentGeometry;
  }
}

/// A node that persists state across frames.
class SimulationZoneNode extends GeometryNode {
  final NodeTree subgraph;

  SimulationZoneNode({NodeTree? subgraph})
    : subgraph = subgraph ?? NodeTree(),
      super(
        id: 'sim_zone_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Simulation Zone',
        inputs: [
          NodeSocket(
            id: 'geometry',
            name: 'Geometry',
            type: SocketType.geometry,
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
    final inputGeometry = inputs['geometry'];

    // key for this zone's state
    final stateKey = '${id}_state';

    // If frame 1 (or reset), use input geometry
    if (context.frame <= 1 || !context.simulationState.containsKey(stateKey)) {
      context.simulationState[stateKey] = inputGeometry;
      return inputGeometry;
    }

    // Otherwise, run simulation step.
    // Input to step is Previous State.
    final previousState = context.simulationState[stateKey];

    final evaluator = NodeEvaluator();
    final subContext = EvaluationContext(
      tree: subgraph,
      frame: context.frame,
      time: context.time,
      deltaTime: context.deltaTime,
      simulationState: context.simulationState,
    );

    subContext.cache['group_input_geometry'] = previousState;

    final newState = await evaluator.evaluate(subgraph);

    // Store new state
    context.simulationState[stateKey] = newState;

    return newState;
  }
}

/// Input node for a Zone subgraph.
/// Reads data injected into the context by the parent Zone node.
class ZoneInputNode extends GeometryNode {
  ZoneInputNode()
    : super(
        id: 'zone_input_${DateTime.now().millisecondsSinceEpoch}',
        name: 'Zone Input',
        inputs: [],
        outputs: [
          NodeSocket(
            id: 'geometry',
            name: 'Geometry',
            type: SocketType.geometry,
            isInput: false,
          ),
          NodeSocket(
            id: 'index',
            name: 'Index',
            type: SocketType.float,
            isInput: false,
          ),
        ],
      );

  @override
  Future<dynamic> execute(
    Map<String, dynamic> inputs,
    EvaluationContext context,
  ) async {
    final geometry = context.cache['group_input_geometry'];
    // Default index to 0.0 if not found
    final index = (context.cache['loop_index'] as int? ?? 0).toDouble();

    // Return Map matching socket IDs
    return {'geometry': geometry, 'index': index};
  }
}

/// Helper alias if we want specific output node types,
/// but generic GroupOutputNode works for now.
typedef ZoneOutputNode = GroupOutputNode;
