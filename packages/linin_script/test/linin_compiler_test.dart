import 'package:flutter_test/flutter_test.dart';
import 'package:linin_script/linin_transpiler.dart';

void main() {
  group('Linin Compiler Tests', () {
    late LininTranspiler transpiler;

    setUp(() {
      transpiler = LininTranspiler();
    });

    test('Grammar: Standard Assignment', () {
      const source = 'cube.radius = 5.0';
      final result = transpiler.transpile(source);

      // Our mock transpiler currently output comments or simplified code
      expect(result, contains('// cube.radius = 5.0'));
    });

    test('Grammar: Method Call', () {
      const source = 'Mesh.sphere(1.0)';
      final result = transpiler.transpile(source);

      expect(result, contains('Blender.data.objects.new("Sphere")'));
    });

    test('Negative Testing: Syntax Error', () {
      const source = 'cube.pos = ;'; // Missing expression
      final result = transpiler.transpile(source);

      // The PetitParser should fail
      expect(result, contains('Parse Error'));
    });
  });
}
