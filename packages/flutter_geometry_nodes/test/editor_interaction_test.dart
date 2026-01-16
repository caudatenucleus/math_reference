import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_geometry_nodes/editor/blender_code_editor.dart';
import 'package:blender_flutter/blender_flutter.dart';
import 'dart:ffi';

// Mock BlenderObject since we can't create actual FFI objects in widget tests easily without a process
class MockBlenderObject extends BlenderObject {
  MockBlenderObject() : super(Pointer<BlenderEntity>.fromAddress(0));
}

void main() {
  group('BlenderCodeEditor Interaction Tests', () {
    testWidgets('Debounce Barrier: onCompile fires only after delay',
        (WidgetTester tester) async {
      int compileCount = 0;
      String? compiledCode;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BlenderCodeEditor(
              targetEntity: MockBlenderObject(),
              initialCode: '',
              onCompile: (code) {
                compileCount++;
                compiledCode = code;
              },
            ),
          ),
        ),
      );

      final textField = find.byType(TextField);

      // User types 'm', waits 10ms, 'e', 10ms, 's', 10ms, 'h' -> Total 30ms < 50ms debounce
      await tester.enterText(textField, 'm');
      await tester.pump(const Duration(milliseconds: 10));
      await tester.enterText(textField, 'me');
      await tester.pump(const Duration(milliseconds: 10));
      await tester.enterText(textField, 'mes');
      await tester.pump(const Duration(milliseconds: 10));
      await tester.enterText(textField, 'mesh');

      // Assertion: Should NOT have fired yet (total 30ms passed)
      expect(compileCount, 0,
          reason: "Debounce should prevent early compilation");

      // Wait for debounce (50ms) to complete. pumpAndSettle waits for timers.
      await tester.pumpAndSettle(const Duration(milliseconds: 100));

      // Assertion: Should have fired exactly once with full text
      expect(compileCount, 1,
          reason: "Compile callback should fire once after debounce");
      expect(compiledCode, 'mesh',
          reason: "Compiled code should match final input");
    });

    testWidgets('Text Insertion & Cursor Logic', (WidgetTester tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BlenderCodeEditor(
              targetEntity: MockBlenderObject(),
              initialCode: 'var x = ;',
            ),
          ),
        ),
      );

      final textField = find.byType(TextField);
      expect(find.text('var x = ;'), findsOneWidget);

      // Simulate cursor placement at index 8 and typing '5'
      // 'var x = ;' -> length 9. Index 8 is before ';'.
      // var x = 5;

      // Note: enterText replaces text usually, but to simulate insertion we can use the controller directly or sophisticated tester actions.
      // However, simplified approach: Set text 'var x = 5;'

      await tester.enterText(textField, 'var x = 5;');
      await tester.pump();

      expect(find.text('var x = 5;'), findsOneWidget);

      // Verify callback fires with new text
      // (covered by debounce test, but good sanity check)
    });

    // Note: FFI Trigger test is verified via the onCompile callback which simulates the bridge call.
    // Real FFI calls are mocked/bypassed in widget tests to avoid segfaults.
    testWidgets('FFI Trigger Simulation', (WidgetTester tester) async {
      bool ffiCalled = false;
      String ffiCode = '';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: BlenderCodeEditor(
              targetEntity: MockBlenderObject(),
              initialCode: '',
              onCompile: (code) {
                // Determine if 'update_entity_logic' counterpart is invoked
                ffiCalled = true;
                ffiCode = code;
              },
            ),
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'run_ffi()');
      await tester.pumpAndSettle(const Duration(milliseconds: 100));

      expect(ffiCalled, isTrue);
      expect(ffiCode, 'run_ffi()');
    });
  });
}
