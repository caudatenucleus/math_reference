/// Token types for Linin.
enum TokenType {
  identifier,
  number,
  string,
  dot,
  comma,
  colon,
  lParen,
  rParen,
  equals,
  plus,
  minus,
  forwardSlash,
  asterisk,
  eof,
  newline,
}

class Token {
  final TokenType type;
  final String text;
  final int line;
  final int column;

  Token(this.type, this.text, this.line, this.column);

  @override
  String toString() => 'Token($type, "$text", $line:$column)';
}

/// Lexer to tokenize Linin source code.
class LininLexer {
  final String input;
  int _pos = 0;
  int _line = 1;
  int _col = 1;

  LininLexer(this.input);

  Token _makeToken(TokenType type, String text) {
    return Token(type, text, _line, _col);
  }

  Token nextToken() {
    _skipWhitespace();

    if (_pos >= input.length) {
      return _makeToken(TokenType.eof, '');
    }

    final char = input[_pos];

    if (_isAlpha(char)) {
      return _identifier();
    }

    if (_isDigit(char)) {
      return _number();
    }

    if (char == '"' || char == "'") {
      return _string(char);
    }

    // Comments
    if (char == '/' && _pos + 1 < input.length && input[_pos + 1] == '/') {
      _skipComment();
      return nextToken(); // Recurse to find real token
    }

    _pos++;
    final col = _col++;

    switch (char) {
      case '.':
        return Token(TokenType.dot, '.', _line, col);
      case ',':
        return Token(TokenType.comma, ',', _line, col);
      case ':':
        return Token(TokenType.colon, ':', _line, col);
      case '(':
        return Token(TokenType.lParen, '(', _line, col);
      case ')':
        return Token(TokenType.rParen, ')', _line, col);
      case '=':
        return Token(TokenType.equals, '=', _line, col);
      case '+':
        return Token(TokenType.plus, '+', _line, col);
      case '-':
        return Token(TokenType.minus, '-', _line, col);
      case '/':
        return Token(TokenType.forwardSlash, '/', _line, col);
      case '*':
        return Token(TokenType.asterisk, '*', _line, col);
      case '\n':
        _line++;
        _col = 1;
        return Token(TokenType.newline, '\n', _line - 1, col);
      default:
        // Skip unknown chars or throw?
        // Let's treat as identifier start or error?
        // For now, simple error handling: return unknown identifier or skip
        return Token(TokenType.identifier, char, _line, col);
    }
  }

  void _skipWhitespace() {
    while (_pos < input.length) {
      final char = input[_pos];
      if (char == ' ' || char == '\t' || char == '\r') {
        _pos++;
        _col++;
      } else if (char == '\n') {
        // Technically Newline is significant in some languages,
        // but often we want to parse Statements separated by newlines.
        // Let's treat Newline as a whitespace that resets line counter but maybe return a token if we want statement separators?
        // Ideally, we treat newline as a separator.
        // For now, let's CONSUME it here but update line counters.
        // wait, we need statement separation.
        // Let Lexer return Newline token?
        // Let's rely on switch case for Newline.
        break;
      } else {
        break;
      }
    }
  }

  void _skipComment() {
    // consume until newline
    while (_pos < input.length && input[_pos] != '\n') {
      _pos++;
    }
    // Don't consume newline itself here, let next loop handle it so we generate Newline token
  }

  Token _identifier() {
    final start = _pos;
    final startCol = _col;
    while (_pos < input.length &&
        (_isAlphaNumeric(input[_pos]) || input[_pos] == '_')) {
      _pos++;
      _col++;
    }
    return Token(
      TokenType.identifier,
      input.substring(start, _pos),
      _line,
      startCol,
    );
  }

  Token _number() {
    final start = _pos;
    final startCol = _col;
    bool hasDot = false;

    while (_pos < input.length) {
      final char = input[_pos];
      if (_isDigit(char)) {
        _pos++;
        _col++;
      } else if (char == '.') {
        if (hasDot) break;
        hasDot = true;
        _pos++;
        _col++;
      } else {
        break;
      }
    }
    return Token(
      TokenType.number,
      input.substring(start, _pos),
      _line,
      startCol,
    );
  }

  Token _string(String quote) {
    _pos++; // skip quote
    _col++;
    final start = _pos;
    final startCol = _col;

    while (_pos < input.length && input[_pos] != quote) {
      _pos++;
      _col++;
    }

    final text = input.substring(start, _pos);

    if (_pos < input.length) {
      _pos++; // skip closing quote
      _col++;
    }

    return Token(TokenType.string, text, _line, startCol);
  }

  bool _isAlpha(String char) {
    final code = char.codeUnitAt(0);
    return (code >= 65 && code <= 90) ||
        (code >= 97 && code <= 122) ||
        char == '_';
  }

  bool _isDigit(String char) {
    final code = char.codeUnitAt(0);
    return code >= 48 && code <= 57;
  }

  bool _isAlphaNumeric(String char) => _isAlpha(char) || _isDigit(char);
}

// AST Nodes

abstract class LininNode {}

abstract class Expression extends LininNode {}

abstract class Statement extends LininNode {}

class Program extends LininNode {
  final List<Statement> statements;
  Program(this.statements);
}

class Assignment extends Statement {
  final String variableName;
  final Expression value;
  Assignment(this.variableName, this.value);
}

class ExpressionStatement extends Statement {
  final Expression expression;
  ExpressionStatement(this.expression);
}

class FunctionCall extends Expression {
  final String namespace; // e.g. 'mesh' or 'math' or empty
  final String functionName;
  final Map<String, Expression> arguments; // Named arguments
  final List<Expression> positionalArguments;

  FunctionCall(
    this.namespace,
    this.functionName,
    this.arguments, [
    this.positionalArguments = const [],
  ]);
}

class Literal extends Expression {
  final dynamic value;
  Literal(this.value);
}

class VariableAccess extends Expression {
  final String name;
  VariableAccess(this.name);
}

class BinaryOperation extends Expression {
  final Expression left;
  final String operator;
  final Expression right;
  BinaryOperation(this.left, this.operator, this.right);
}

/// Simple Recursive Descent Parser
class LininParser {
  final LininLexer _lexer;
  Token _currentToken;

  LininParser(String input)
    : _lexer = LininLexer(input),
      _currentToken = Token(TokenType.eof, '', 0, 0) {
    _advance();
  }

  void _advance() {
    _currentToken = _lexer.nextToken();
    // Skip newlines everywhere? Or treat as statement terminators?
    // Let's skip newlines in expression parsing, but respect them in statement lists.
  }

  void _eat(TokenType type) {
    if (_currentToken.type == type) {
      _advance();
    } else {
      throw Exception(
        'Expected $type but found ${_currentToken.type} at ${_currentToken.line}:${_currentToken.column}',
      );
    }
  }

  Program parse() {
    final statements = <Statement>[];
    while (_currentToken.type != TokenType.eof) {
      // Skip empty newlines
      if (_currentToken.type == TokenType.newline) {
        _advance();
        continue;
      }
      statements.add(_parseStatement());
    }
    return Program(statements);
  }

  Statement _parseStatement() {
    // Identifier could be:
    // var = ... (Assignment)
    // func(...) (Function Call Statement)

    if (_currentToken.type == TokenType.identifier) {
      final name = _currentToken.text;
      _advance();

      // Check for Assignment '='
      if (_currentToken.type == TokenType.equals) {
        _eat(TokenType.equals);
        final expr = _parseExpression();
        return Assignment(name, expr);
      }

      // Check for dot (Member access / Namespace Function) or LParen (Function call)
      // Actually we need to backtrack or lookahead.
      // But let's restart parsing as an expression and wrap in ExpressionStatement?
      // Revert is hard without buffer.
      // Let's assume ExpressionStatement logic handles it.
      // But we already consumed 'name'.

      // Reconstruct the start of an expression
      return ExpressionStatement(_parseExpressionRest(name));
    }

    // Default to expression statement
    return ExpressionStatement(_parseExpression());
  }

  Expression _parseExpression() {
    // Term (+/- Term)*
    var left = _parseTerm();

    while (_currentToken.type == TokenType.plus ||
        _currentToken.type == TokenType.minus) {
      final op = _currentToken.text;
      _advance();
      final right = _parseTerm();
      left = BinaryOperation(left, op, right);
    }

    return left;
  }

  Expression _parseTerm() {
    // Factor (* / Factor)*
    var left = _parseFactor();

    while (_currentToken.type == TokenType.asterisk ||
        _currentToken.type == TokenType.forwardSlash) {
      final op = _currentToken.text;
      _advance();
      final right = _parseFactor();
      left = BinaryOperation(left, op, right);
    }

    return left;
  }

  Expression _parseFactor() {
    final token = _currentToken;

    if (token.type == TokenType.number) {
      _advance();
      return Literal(double.tryParse(token.text) ?? 0.0);
    }

    if (token.type == TokenType.string) {
      _advance();
      return Literal(token.text);
    }

    if (token.type == TokenType.identifier) {
      final name = token.text;
      _advance();
      return _parseExpressionRest(name);
    }

    if (token.type == TokenType.lParen) {
      _advance();
      final expr = _parseExpression();
      _eat(TokenType.rParen);
      return expr;
    }

    throw Exception('Unexpected token in expression: $token');
  }

  Expression _parseExpressionRest(String name) {
    // We have an identifier 'name'.
    // Could be:
    // name (VariableAccess)
    // name.func(...) (FunctionCall with namespace)
    // name(...) (FunctionCall global)

    if (_currentToken.type == TokenType.dot) {
      _eat(TokenType.dot);
      final funcName = _currentToken.text;
      _eat(TokenType.identifier);
      return _parseFunctionCall(name, funcName);
    }

    if (_currentToken.type == TokenType.lParen) {
      return _parseFunctionCall('', name);
    }

    return VariableAccess(name);
  }

  FunctionCall _parseFunctionCall(String namespace, String funcName) {
    _eat(TokenType.lParen);

    final namedArgs = <String, Expression>{};
    final posArgs = <Expression>[];

    while (_currentToken.type != TokenType.rParen &&
        _currentToken.type != TokenType.eof) {
      // Check for 'name:'

      if (_currentToken.type == TokenType.identifier) {
        // Warning: This could be a variable `val`.
        // We need to peek. Since we don't have peek, we cheat for MVP.
        // We actually need peek. Limiting syntax: Named args MUST be identifiers.

        // Let's require named args to be explicitly `name: val`.
        // How to peek?
        // Let's implement primitive peek in Lexer if needed, or valid parser logic.
        // Let's try to parse as Expression. If we hit colon, we backtrack?
        // No, let's look at Lexer usage.

        // MVP: If cur is identifier, we read it.
        final idToken = _currentToken;
        // If we consume, we are committed.
        // But what if `identifier` is a variable in an expression? `func(x)` vs `func(x: 1)`

        // Since we don't have peek, let's defer.
        // We will read as expression.
        // Wait, standard Dart/Python args.
        // `func(a=1, b=2)` (Python) -> `identifier = expr`
        // `func(a: 1)` (Swift/Dart naming) -> `identifier : expr`

        // Let's implement `identifier : expr`.
        // Checking next char in input directly? Unsafe.

        // Let's just consume identifier.
        final argOrVar = idToken.text;
        _advance();

        if (_currentToken.type == TokenType.colon) {
          // It IS a named argument
          _eat(TokenType.colon);
          final expr = _parseExpression();
          namedArgs[argOrVar] = expr;
        } else {
          // It was just a variable access (positional arg start)
          // We need to stitch it back into an expression parsing flow.
          // This is tricky without `_parseExpressionRest`.
          // We can construct a VariableAccess and treat it as the "Left" of an expression.

          var expr = VariableAccess(argOrVar) as Expression;

          // Continue parsing binary ops if needed
          while (_currentToken.type == TokenType.plus ||
              _currentToken.type == TokenType.minus ||
              _currentToken.type == TokenType.asterisk ||
              _currentToken.type == TokenType.forwardSlash) {
            // Re-use logic (simplified)
            final op = _currentToken.text;
            _advance();
            final right =
                _parseTerm(); // Precedence might be messed up if we jumped in middle?
            // Actually Factor level calls ExpressionRest.
            // So we are at Expression level.
            // Let's assume we are at Term.
            expr = BinaryOperation(expr, op, right);
          }
          posArgs.add(expr);
        }
      } else {
        // Typically expression (number, string, etc)
        posArgs.add(_parseExpression());
      }

      if (_currentToken.type == TokenType.comma) {
        _advance();
      }
    }

    _eat(TokenType.rParen);

    return FunctionCall(namespace, funcName, namedArgs, posArgs);
  }
}
