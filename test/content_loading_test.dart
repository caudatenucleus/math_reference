import 'package:flutter_test/flutter_test.dart';
import 'package:math_reference/core/content/content_adapter.dart';
import 'package:math_reference/core/content/content_registry.dart';
import 'package:math_reference/screens/napkin/data/napkin_data.dart' as napkin;

void main() {
  group('Content Loading Tests', () {
    setUp(() {
      ContentRegistry().clear();
      ContentAdapter().reset();
    });

    test('Adapter should populate Registry from Napkin Data', () {
      final registry = ContentRegistry();

      // key check: Registry should be empty initially
      expect(registry.subjects.isEmpty, true);

      // Initialize
      ContentAdapter().initializeFromNapkinData();

      // Check if populated
      expect(registry.subjects.isNotEmpty, true);

      // Verify counts match roughly what we expect (at least the Napkin chapters)
      expect(
        registry.subjects.length,
        greaterThanOrEqualTo(napkin.napkinChapters.length),
      );

      // Verify specific data integrity
      final firstSubject = registry.subjects.first;
      expect(firstSubject.sections.isNotEmpty, true);
      expect(firstSubject.sections.first.blocks.isNotEmpty, true);
    });

    test('Registry Singleton should persist data', () {
      ContentAdapter().initializeFromNapkinData();

      final registry1 = ContentRegistry();
      final registry2 = ContentRegistry(); // Different reference to Singleton

      expect(registry1, equals(registry2));
      expect(registry2.subjects.isNotEmpty, true);
    });
  });
}
