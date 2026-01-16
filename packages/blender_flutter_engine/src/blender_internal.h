#ifndef BLENDER_INTERNAL_H
#define BLENDER_INTERNAL_H

#include "../include/blender_types.h"
#include <memory>

// Shared internal API
extern "C" {
BLENDER_API void *blender_arena_alloc(size_t size);
}

// Forward declarations for dependencies
namespace Blender {
struct Object;
}
namespace SymEngine {
class Basic;
template <typename T> class RCP;
} // namespace SymEngine

// The actual definition of the opaque handle
struct BlenderEntity_T {
  BlenderEntityType type;

  union {
    Blender::Object *mesh_data;
    void *math_expr_ptr;
  };
};

#endif // BLENDER_INTERNAL_H
