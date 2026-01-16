#include "../src/blender_internal.h"
#include "blender_types.h"
#include <gtest/gtest.h>
#include <vector>

// ---------------------------------------------------------------------------
// Test Suite: Memory Arena
// ---------------------------------------------------------------------------
class BlenderArenaTest : public ::testing::Test {
protected:
  void SetUp() override {
    blender_arena_init(1024 * 1024); // 1MB
  }

  void TearDown() override { blender_arena_reset(); }
};

TEST_F(BlenderArenaTest, AllocationAndReset) {
  // 1. Alloc
  BlenderEntity *e1 =
      (BlenderEntity *)blender_arena_alloc(sizeof(BlenderEntity));
  ASSERT_NE(e1, nullptr);
  e1->type = BLENDER_TYPE_MESH_OBJECT;

  // 2. Reset
  blender_arena_reset();

  // 3. Re-Alloc (Should technically be same/similar ptr if deterministic, but
  // mainly checking no crash)
  BlenderEntity *e2 =
      (BlenderEntity *)blender_arena_alloc(sizeof(BlenderEntity));
  ASSERT_NE(e2, nullptr);
}

// ---------------------------------------------------------------------------
// Test Suite: Entity Logic
// ---------------------------------------------------------------------------
TEST(BlenderEntityTest, CastExprToMesh) {
  blender_arena_init(1024 * 1024);

  BlenderEntity expr;
  expr.type = BLENDER_TYPE_MATH_EXPR;

  BlenderResolution res = {10, 10, {-1, -1, -1}, {1, 1, 1}};

  BlenderEntity *mesh = blender_cast_expr_to_mesh(&expr, res);

  ASSERT_NE(mesh, nullptr);
  ASSERT_EQ(mesh->type, BLENDER_TYPE_MESH_OBJECT);

  // Check internal data (via mocked accessors or direct check if friend)
  // Here we rely on the API accessors
  int vert_count = blender_mesh_get_vert_count(mesh);
  ASSERT_EQ(vert_count, 100); // 10 * 10

  blender_arena_reset();
}

// ---------------------------------------------------------------------------
// Test Suite: Stress Test (Leak Check)
// ---------------------------------------------------------------------------
TEST(BlenderStressTest, StabilityLoop) {
  blender_arena_init(10 * 1024 * 1024); // 10MB

  for (int i = 0; i < 10000; i++) {
    blender_arena_reset();

    BlenderEntity expr;
    expr.type = BLENDER_TYPE_MATH_EXPR;
    BlenderResolution res = {20, 20, {-1, -1, -1}, {1, 1, 1}}; // 400 verts

    BlenderEntity *mesh = blender_cast_expr_to_mesh(&expr, res);
    ASSERT_NE(mesh, nullptr);

    // If there was a memory leak in the arena logic (e.g. expanding vector
    // infinitely), this would eventually crash or easy to spot in profiler. For
    // O(1) assertion, we'd need internal access to g_arena.memory.size().
  }
}
