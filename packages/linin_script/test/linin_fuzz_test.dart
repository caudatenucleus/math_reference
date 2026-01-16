import 'dart:math';
import 'package:test/test.dart';
import 'package:linin_script/linin_transpiler.dart';

void main() {
  group('Linin Transpiler Fuzzer', () {
    final transpiler = LininTranspiler();
    final random = Random(12345); // Fixed seed for reproducibility

    // Helper to generate random garbage
    String generateGarbage(int length) {
      const chars =
          'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789!@#\$%^&*()-_=+[]{}|;:,.<>/?`~   \n\t';
      return List.generate(
          length, (index) => chars[random.nextInt(chars.length)]).join();
    }

    test('Survives 50 iterations of random garbage', () {
      for (int i = 0; i < 50; i++) {
        final length = random.nextInt(100) + 1; // 1 to 100 chars
        final input = generateGarbage(length);

        try {
          final result = transpiler.transpile(input);

          // Result should generally be a source string or a valid error comment
          // It should NOT be null (unless spec changed, but current impl returns string)
          expect(result, isNotNull);
        } catch (e, stack) {
          fail(
              'Transpiler crashed on input: "$input"\nError: $e\nStack: $stack');
        }
      }
    });

    test('Survives deeply nested brackets', () {
      final input = '${'(' * 500}x${')' * 500}';
      try {
        final result = transpiler.transpile(input);
        expect(result, isNotNull);
      } catch (e) {
        fail('Crashed on deep nesting');
      }
    });

    test('Survives partial assignments', () {
      final inputs = [
        'x =',
        'x = ;',
        '= y;',
        'mesh.pos +=',
      ];
      for (final input in inputs) {
        try {
          final result = transpiler.transpile(input);
          expect(result, isNotNull);
          expect(result,
              contains('Parse Error')); // Should detect error gracefully
        } catch (e) {
          fail('Crashed on partial input: "$input"');
        }
      }
    });
  });
}
