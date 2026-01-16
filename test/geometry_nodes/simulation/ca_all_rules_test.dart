import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/geometry_nodes/core/geometry_context.dart';
import 'package:math_reference/screens/geometry_nodes/core/simulation_nodes.dart';

void main() {
  test('Verify all 256 Wolfram CA Rules generate valid meshes', () async {
    final node = CellularAutomata1DNode();
    final context = EvaluationContext(tree: NodeTree());

    for (int rule = 0; rule < 256; rule++) {
      final inputs = {
        'rule': rule.toDouble(),
        'width': 51.0,
        'steps': 20.0,
        'cell_size': 1.0,
      };

      final result = await node.execute(inputs, context);

      // Some rules might produce no output if they immediately die (e.g. Rule 0 implies 0->0, 1->0 etc usually yields empty if start is sparse?
      // Rule 0: 000->0, ... 111->0. If we start with one cell '1', and 000->0, 001->0, 010->0...
      // Rule 0 maps EVERYTHING to 0. So simulation will be empty after 1st gen (or even immediate if start state dies).
      // Actually standard wolfram starts with single 1.
      // Rule 0: all patterns -> 0. Next gen is all 0s.
      // The mesh might be just the initial row?
      // My implementation adds quads for '1's.
      // So even Rule 0 should have the *initial* cell if I render T=0.
      // My loop: for (int t = 0; t < steps; t++) { check currentGen; render; update; }
      // So T=0 maps to initial state (single 1). Logic should produce at least 1 quad for all rules iff input is valid.
      // Wait, if Rule=0, nextGen becomes all 0.
      // But loop runs for T=0 (initial state). Initial state has one '1'. So it should produce 1 quad.

      expect(
        result,
        isA<GeoMesh>(),
        reason: 'Rule $rule should return a GeoMesh',
      );
      final mesh = result as GeoMesh;

      // Every rule should produce at least the start cell (1 quad = 2 triangles = 1 face? No, I did 2 faces per quad).
      // Actually my code: addQuad adds 2 faces.
      expect(
        mesh.faces.isNotEmpty,
        true,
        reason: 'Rule $rule produced empty mesh',
      );
      expect(mesh.vertices.isNotEmpty, true);
    }
  });
}
