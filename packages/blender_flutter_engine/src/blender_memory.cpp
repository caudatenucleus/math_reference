#include "blender_types.h"
#include <cstdlib>
#include <cstring>
#include <vector>

// ---------------------------------------------------------------------------
// Memory Arena Implementation
// ---------------------------------------------------------------------------

struct ArenaState {
  std::vector<uint8_t> memory;
  size_t offset;

  ArenaState() : offset(0) { memory.resize(16 * 1024 * 1024); }
};

static ArenaState g_arena;

extern "C" {

BLENDER_API void blender_arena_init(size_t size_bytes) {
  g_arena.memory.resize(size_bytes);
  g_arena.offset = 0;
}

BLENDER_API void blender_arena_reset() { g_arena.offset = 0; }

// Internal allocator used by blender_core.cpp
BLENDER_API void *blender_arena_alloc(size_t size) {
  size_t aligned_size = (size + 7) & ~7;

  if (g_arena.offset + aligned_size > g_arena.memory.size()) {
    g_arena.memory.resize(g_arena.memory.size() * 2 + aligned_size);
  }

  void *ptr = &g_arena.memory[g_arena.offset];
  g_arena.offset += aligned_size;

  memset(ptr, 0, size);

  return ptr;
}

} // extern C
