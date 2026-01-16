import 'dart:ui';
import 'package:flutter/foundation.dart';

class ShaderManager {
  static final ShaderManager instance = ShaderManager._internal();

  ShaderManager._internal();

  final Map<String, FragmentProgram> _programs = {};

  /// Preloads all essential shaders.
  /// Call this before runApp() to ensure zero-latency access.
  Future<void> preloadAll() async {
    try {
      await _load('bioluminescent', 'assets/shaders/bioluminescent.frag');
    } catch (e) {
      // Log simple warning, don't crash app if shader is missing/broken during dev
      debugPrint('⚠️ ShaderManager: Failed to load core shaders: $e');
    }
  }

  Future<void> _load(String key, String assetPath) async {
    try {
      final program = await FragmentProgram.fromAsset(assetPath);
      _programs[key] = program;
    } catch (e) {
      debugPrint('⚠️ Failed to load shader "$key" at $assetPath: $e');
      // Rethrow if we want strictness, but for now we catch to allow partial load
    }
  }

  /// Returns a loaded FragmentProgram.
  /// Throws if [preloadAll] wasn't called or load failed.
  FragmentProgram getProgram(String key) {
    if (!_programs.containsKey(key)) {
      throw Exception(
          "Shader '$key' not found. Did you call ShaderManager.instance.preloadAll()?");
    }
    return _programs[key]!;
  }

  /// Safe getter that returns null if missing
  FragmentProgram? tryGetProgram(String key) => _programs[key];
}
