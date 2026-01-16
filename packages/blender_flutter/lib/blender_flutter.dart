import 'dart:ffi';
import 'package:logging/logging.dart';
import 'src/ffi/blender_bindings.dart';
export 'src/ffi/blender_bindings.dart';
export 'src/bridge/live_link_server.dart';

/// The Python-like access point: `Blender.data...`
class Blender {
  static final DataAccess data = DataAccess();
}

class DataAccess {
  final ObjectCollection objects = ObjectCollection();
  final MeshCollection meshes = MeshCollection();
}

/// The Engine Controller
class BlenderEngine {
  /// Start the C++ subsystems
  static void init() {
    // In a real implementation, this would call:
    // _lib.lookupFunction<Void Function(), void Function()>('blender_core_init').call();
    Logger('BlenderEngine').info('BlenderEngine C++ System Initialized');
  }
}

class ObjectCollection {
  /// Create a new object (Python: `bpy.data.objects.new`)
  BlenderObject newObject(String name) {
    // Call FFI to create entity in Arena
    return BlenderObject(nullptr);
  }
}

class MeshCollection {
  // ...
}

/// Base wrapper for C++ Entities
class BlenderObject {
  // ignore: unused_field
  final Pointer<BlenderEntity> _ptr;

  BlenderObject(this._ptr);

  /// Zero-Copy access to transform matrix
  set location(List<double> xyz) {
    // FFI call using direct memory writing
  }
}
