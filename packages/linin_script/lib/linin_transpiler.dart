import 'linin_grammar.dart';
import 'package:petitparser/petitparser.dart';

/// The Linin -> Dart Transpiler
class LininTranspiler {
  /// Transpiles source code to Dart API calls.
  String transpile(String source) {
    final buffer = StringBuffer();

    // 1. Parse
    final result = lininParser.parse(source);

    if (result is Failure) {
      return '// Parse Error: ${result.message} at ${result.position}';
    }

    final statements = result.value as List;

    // 2. Walk AST (Simplified)
    for (var stmt in statements) {
      // Structure: [Assignment | Expression, Newline?]
      // Assignment: [Identifier, Space, =, Space, Expr]

      var node = stmt[0]; // The main part

      if (node is List && node.length >= 5 && node[2] == '=') {
        // Assignment
        final varName = node[0];
        final expr = node[4];
        buffer.writeln(_processAssignment(varName, expr));
      } else {
        // Raw expression or empty line
        buffer.writeln('// Expression: $node');
      }
    }

    return buffer.toString();
  }

  String _processAssignment(String varName, dynamic expr) {
    // Check if expr is a method call like Mesh.sphere()
    // AST for method call: [Target, ., Method, (, Args, )]

    if (expr is List && expr.length > 3 && expr[1] == '.') {
      final target = expr[0];
      final method = expr[2];

      if (target == 'Mesh' && method == 'sphere') {
        return 'final $varName = Blender.data.objects.new("Sphere");';
      }
    }

    // Fallback for demo
    return '// $varName = ... (Complex Expr)';
  }
}
