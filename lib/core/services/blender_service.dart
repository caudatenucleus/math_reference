import 'package:blender_flutter/blender_flutter.dart';
import 'package:flutter/foundation.dart';

/// Abstract service for interacting with the Blender Engine.
abstract class BlenderService {
  /// Initialize the engine (if needed).
  void init();

  /// Update the logic script for a specific entity.
  void updateEntityScript(BlenderObject entity, String script);
}

/// Real implementation calling actual FFI bindings.
class RealBlenderService implements BlenderService {
  @override
  void init() {
    BlenderEngine.init();
  }

  @override
  void updateEntityScript(BlenderObject entity, String script) {
    // In a real implementation:
    // Blender.data.objects.updateScript(entity, script);
    debugPrint("RealBlenderService: Sending script to Blender for entity");
  }
}

/// Mock implementation for testing.
class MockBlenderService implements BlenderService {
  final List<String> updateScriptCalls = [];

  @override
  void init() {
    // No-op
  }

  @override
  void updateEntityScript(BlenderObject entity, String script) {
    updateScriptCalls.add(script);
  }
}
