import 'dart:ffi';
import 'dart:typed_data';

// ---------------------------------------------------------------------------
// FFI Type Definitions (Mirroring blender_types.h)
// ---------------------------------------------------------------------------

/// Opaque handle to BlenderEntity
base class BlenderEntity extends Opaque {}

/// Enum values
const int blenderTypeUnknown = 0;
const int blenderTypeMeshObject = 1;
const int blenderTypeMathExpr = 2;

// ---------------------------------------------------------------------------
// The Bridge Implementation
// ---------------------------------------------------------------------------

class BlenderBridge {
  static final BlenderBridge _instance = BlenderBridge._internal();
  factory BlenderBridge() => _instance;
  BlenderBridge._internal() {
    // _blenderGetType = _lib.lookupFunction<...>(...);
  }

  int getType(Pointer<BlenderEntity> entity) => 0; // Mock

  /// THE VM HOOK: Zero-Copy View
  Float32List getMeshVertices(Pointer<BlenderEntity> entity) {
    return Float32List(0);
  }
}
