#include "blender_internal.h"
#include "blender_types.h"
#include <cmath>
#include <cstdint>
#include <cstring>
#include <vector>

// ---------------------------------------------------------------------------
// External dependencies
// ---------------------------------------------------------------------------
// Defined in blender_memory.cpp via blender_internal.h
// extern void *blender_arena_alloc(size_t size); // Removed, in header now

// ---------------------------------------------------------------------------
// Internal Mocks (until Blender/SymEngine are linked)
// ---------------------------------------------------------------------------
namespace Blender {
struct Mesh {
  int totvert;
  int totpoly;  // simplified
  float *mvert; // flat array for this prototype
  int *mpoly;
};
struct Object {
  Mesh *data;
  float matrix_world[16];
};
} // namespace Blender

// ---------------------------------------------------------------------------
// API Implementation
// ---------------------------------------------------------------------------

BlenderEntityType blender_entity_get_type(BlenderEntity *entity) {
  if (!entity)
    return BLENDER_TYPE_UNKNOWN;
  return entity->type;
}

float *blender_mesh_get_verts_ptr(BlenderEntity *mesh_entity) {
  if (!mesh_entity || mesh_entity->type != BLENDER_TYPE_MESH_OBJECT)
    return nullptr;
  if (!mesh_entity->mesh_data || !mesh_entity->mesh_data->data)
    return nullptr;
  return mesh_entity->mesh_data->data->mvert;
}

int blender_mesh_get_vert_count(BlenderEntity *mesh_entity) {
  if (!mesh_entity || mesh_entity->type != BLENDER_TYPE_MESH_OBJECT)
    return 0;
  if (!mesh_entity->mesh_data || !mesh_entity->mesh_data->data)
    return 0;
  return mesh_entity->mesh_data->data->totvert;
}

int *blender_mesh_get_indices_ptr(BlenderEntity *mesh_entity) {
  if (!mesh_entity || mesh_entity->type != BLENDER_TYPE_MESH_OBJECT)
    return nullptr;
  return mesh_entity->mesh_data->data->mpoly;
}

int blender_mesh_get_index_count(BlenderEntity *mesh_entity) {
  if (!mesh_entity || mesh_entity->type != BLENDER_TYPE_MESH_OBJECT)
    return 0;
  return mesh_entity->mesh_data->data->totpoly * 3;
}

// ---------------------------------------------------------------------------
// The "Magic" Function: Math -> Mesh
// ---------------------------------------------------------------------------
BlenderEntity *blender_cast_expr_to_mesh(BlenderEntity *expr,
                                         BlenderResolution res) {
  if (expr->type != BLENDER_TYPE_MATH_EXPR &&
      expr->type != BLENDER_TYPE_SCALAR_FIELD) {
    return nullptr; // Can't cast non-math to mesh yet
  }

  BlenderEntity *new_entity =
      (BlenderEntity *)blender_arena_alloc(sizeof(BlenderEntity));
  new_entity->type = BLENDER_TYPE_MESH_OBJECT;

  // Mock Mesh Generation
  int u_count = res.resolution_u;
  int v_count = res.resolution_v;
  int num_verts = u_count * v_count;

  Blender::Mesh *mesh =
      (Blender::Mesh *)blender_arena_alloc(sizeof(Blender::Mesh));
  mesh->totvert = num_verts;
  mesh->mvert = (float *)blender_arena_alloc(sizeof(float) * num_verts * 3);

  int idx = 0;
  for (int i = 0; i < u_count; i++) {
    for (int j = 0; j < v_count; j++) {
      float u = (float)i / (float)(u_count - 1);
      float v = (float)j / (float)(v_count - 1);

      float x = res.domain_min[0] + u * (res.domain_max[0] - res.domain_min[0]);
      float y = res.domain_min[1] + v * (res.domain_max[1] - res.domain_min[1]);
      float z = sinf(x * 3.14f) * cosf(y * 3.14f);

      mesh->mvert[idx * 3 + 0] = x;
      mesh->mvert[idx * 3 + 1] = z;
      mesh->mvert[idx * 3 + 2] = y;
      idx++;
    }
  }

  Blender::Object *obj =
      (Blender::Object *)blender_arena_alloc(sizeof(Blender::Object));
  obj->data = mesh;
  new_entity->mesh_data = obj;

  return new_entity;
}

void blender_update_entity_logic(BlenderEntity *entity,
                                 const char *linin_source) {
  // In a real implementation:
  // 1. Parse linin_source to SymEngine AST
  // 2. Update the math_expr_ptr in the entity
  // 3. Flag entity for re-tessellation (dirty)
}

void blender_entity_set_transform(BlenderEntity *entity, float *matrix_4x4) {
  if (entity && entity->type == BLENDER_TYPE_MESH_OBJECT && entity->mesh_data) {
    memcpy(entity->mesh_data->matrix_world, matrix_4x4, sizeof(float) * 16);
  }
}
