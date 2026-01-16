import 'dart:async';
import 'linin_parser.dart';

typedef LininFunction =
    dynamic Function(List<dynamic> positional, Map<String, dynamic> named);

/// Executes a Linin Program.
class LininRuntime {
  final Map<String, dynamic> _variables = {};
  final Map<String, LininFunction> _functions = {};

  LininRuntime();

  void bindFunction(String name, LininFunction callback) {
    _functions[name] = callback;
  }

  void setVariable(String name, dynamic value) {
    _variables[name] = value;
  }

  dynamic getVariable(String name) => _variables[name];

  Future<void> execute(Program program) async {
    for (final stmt in program.statements) {
      await _executeStatement(stmt);
    }
  }

  Future<void> _executeStatement(Statement stmt) async {
    if (stmt is Assignment) {
      final value = await _evaluateExpression(stmt.value);
      _variables[stmt.variableName] = value;
    } else if (stmt is ExpressionStatement) {
      await _evaluateExpression(stmt.expression);
    }
  }

  Future<dynamic> _evaluateExpression(Expression expr) async {
    if (expr is Literal) {
      return expr.value;
    }

    if (expr is VariableAccess) {
      if (!_variables.containsKey(expr.name)) {
        throw Exception("Undefined variable '${expr.name}'");
      }
      return _variables[expr.name];
    }

    if (expr is FunctionCall) {
      final name = expr.namespace.isEmpty
          ? expr.functionName
          : '${expr.namespace}.${expr.functionName}';

      if (!_functions.containsKey(name)) {
        throw Exception("Undefined function '$name'");
      }

      // Evaluate Arguments
      final posArgs = <dynamic>[];
      for (final arg in expr.positionalArguments) {
        posArgs.add(await _evaluateExpression(arg));
      }

      final namedArgs = <String, dynamic>{};
      for (final entry in expr.arguments.entries) {
        namedArgs[entry.key] = await _evaluateExpression(entry.value);
      }

      return _functions[name]!(posArgs, namedArgs);
    }

    if (expr is BinaryOperation) {
      final left = await _evaluateExpression(expr.left);
      final right = await _evaluateExpression(expr.right);

      // Basic Math (Assume num for now)
      if (left is num && right is num) {
        switch (expr.operator) {
          case '+':
            return left + right;
          case '-':
            return left - right;
          case '*':
            return left * right;
          case '/':
            return left / right;
        }
      }
      // Vector Math Support (Future)
      // If we import vector_math, we can handle it.
      // For now, let's keep it simple.
      throw Exception(
        "Unsupported operation ${expr.operator} for types ${left.runtimeType} and ${right.runtimeType}",
      );
    }

    throw Exception("Unknown expression type: ${expr.runtimeType}");
  }
}
