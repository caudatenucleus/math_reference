#include "blender_types.h"
#include <cmath>
#include <vector>

// Defined in blender_memory.cpp
extern void *blender_arena_alloc(size_t size);

// Internal Mock of an Octree Node
struct OctreeNode {
  float min[3];
  float max[3];
  std::vector<BlenderEntity *> entities;
  OctreeNode *children[8];

  OctreeNode() {
    for (int i = 0; i < 8; i++)
      children[i] = nullptr;
  }
};

static OctreeNode *g_root = nullptr;
static std::vector<BlenderEntity *> g_visible_entities;

// Mock Frustum Check
bool is_visible(const float *aabb_min, const float *aabb_max,
                const float *vp_matrix) {
  // Perform AABB vs Frustum Plane check here
  // Returning true for mock
  return true;
}

extern "C" {

BLENDER_API void blender_query_visible(float *view_proj_matrix) {
  // 1. Clear previous visible list
  g_visible_entities.clear();

  // 2. Traverse Octree (Recursive)
  // mock traversal: just add everything we know about (conceptually)

  // In a real implementation, we would start at g_root and recursively check
  // AABBs
}

// Internal helper to register entity to octree (would be called on entity
// creation)
void blender_octree_insert(BlenderEntity *entity) {
  // ... insert logic
}
}
