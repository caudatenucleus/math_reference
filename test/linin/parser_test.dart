import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/screens/linin/linin_parser.dart';

void main() {
  group('Linin Semantic Analysis', () {
    test('Lexer tokenizes basic string', () {
      final input = 'mesh.cube(size: 2)';
      final lexer = LininLexer(input);

      final tokens = <Token>[];
      var token = lexer.nextToken();
      while (token.type != TokenType.eof) {
        tokens.add(token);
        token = lexer.nextToken();
      }

      expect(tokens.length, 8);
      expect(tokens[0].type, TokenType.identifier); // mesh
      expect(tokens[1].type, TokenType.dot); // .
      expect(tokens[2].type, TokenType.identifier); // cube
      expect(tokens[3].type, TokenType.lParen); // (
      expect(tokens[4].type, TokenType.identifier); // size
      expect(tokens[5].type, TokenType.colon); // :
      expect(tokens[6].type, TokenType.number); // 2
      expect(tokens[7].type, TokenType.rParen); // )
    });

    test('Parser handles Assignment', () {
      final input = 'cube = mesh.primitive_cube_add()';
      final parser = LininParser(input);
      final program = parser.parse();

      expect(program.statements.length, 1);
      final stmt = program.statements.first;
      expect(stmt, isA<Assignment>());

      final assign = stmt as Assignment;
      expect(assign.variableName, 'cube');
      expect(assign.value, isA<FunctionCall>());
      final call = assign.value as FunctionCall;
      expect(call.namespace, 'mesh');
      expect(call.functionName, 'primitive_cube_add');
    });

    test('Parser handles Named Arguments', () {
      final input = 'func(a: 1, b: 2)';
      final parser = LininParser(input);
      final program = parser.parse();

      final stmt = program.statements.first as ExpressionStatement;
      final call = stmt.expression as FunctionCall;

      expect(call.functionName, 'func');
      expect(call.arguments.length, 2);
      expect(call.arguments.containsKey('a'), true);
      expect(call.arguments.containsKey('b'), true); // b is named arg
    });

    test('Parser handles Math Expressions', () {
      final input = 'x = 1 + 2 * 3';
      final parser = LininParser(input);
      final program = parser.parse();

      final stmt = program.statements.first as Assignment;
      expect(stmt.variableName, 'x');

      // AST structure: 1 + (2 * 3)
      final expr = stmt.value as BinaryOperation;
      expect(expr.operator, '+');

      final right = expr.right as BinaryOperation;
      expect(right.operator, '*');
    });
  });
}
