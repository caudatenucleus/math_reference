import 'package:petitparser/petitparser.dart';

/// The Grammar Definition for Linin
class LininGrammarDefinition extends GrammarDefinition {
  @override
  Parser start() => ref0(statement).plus().end();

  Parser statement() =>
      (ref0(assignment) | ref0(expression)).trim(ref0(spacing)) &
      ref0(newline).optional();

  Parser assignment() =>
      ref0(identifier) &
      ref0(spacing) &
      char('=') &
      ref0(spacing) &
      ref0(expression);

  Parser expression() => ref0(term).plus();

  Parser term() =>
      ref0(methodCall) | ref0(identifier) | ref0(number) | ref0(parens);

  Parser methodCall() =>
      ref0(identifier) &
      char('.') &
      ref0(identifier) &
      char('(') &
      ref0(arguments).optional() &
      char(')');

  Parser arguments() =>
      ref0(expression).plusSeparated(char(',') & ref0(spacing));

  Parser parens() => char('(') & ref0(expression) & char(')');

  Parser identifier() => (letter() & (word() | digit()).star()).flatten();

  Parser number() => (char('-').optional() &
          digit().plus() &
          (char('.') & digit().plus()).optional())
      .flatten();

  Parser spacing() => whitespace().star();
  Parser newline() => char('\n') | char('\r');
}

/// The Linin Parser
final lininParser = LininGrammarDefinition().build();
