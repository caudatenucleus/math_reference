import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/linin/linin_parser.dart';
import 'package:math_reference/screens/linin/linin_runtime.dart';

void main() {
  group('Linin Runtime', () {
    test('Runtime binds and executes functions', () async {
      final runtime = LininRuntime();
      bool called = false;

      runtime.bindFunction('print', (pos, named) {
        called = true;
        expect(pos.first, 'Hello');
      });

      // AST: print("Hello")
      final program = Program([
        ExpressionStatement(FunctionCall('', 'print', {}, [Literal('Hello')])),
      ]);

      await runtime.execute(program);
      expect(called, true);
    });

    test('Runtime handles variables', () async {
      final runtime = LininRuntime();

      // AST: x = 10
      final program1 = Program([Assignment('x', Literal(10.0))]);
      await runtime.execute(program1);

      expect(runtime.getVariable('x'), 10.0);

      // AST: y = x + 5
      final program2 = Program([
        Assignment(
          'y',
          BinaryOperation(VariableAccess('x'), '+', Literal(5.0)),
        ),
      ]);
      await runtime.execute(program2);

      expect(runtime.getVariable('y'), 15.0);
    });

    test('Runtime integration with Parser', () async {
      final parser = LininParser('res = math.add(a: 10, b: 20)');
      final program = parser.parse();
      final runtime = LininRuntime();

      runtime.bindFunction('math.add', (pos, named) {
        final a = named['a'] as double;
        final b = named['b'] as double;
        return a + b;
      });

      await runtime.execute(program);
      expect(runtime.getVariable('res'), 30.0);
    });
  });
}
