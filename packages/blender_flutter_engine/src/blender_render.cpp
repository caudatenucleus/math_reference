#include "blender_internal.h"
#include "blender_types.h"
#include <cstring>

// Defined in blender_memory.cpp via blender_internal.h
// extern void *blender_arena_alloc(size_t size);

namespace Blender {
struct Mesh {
  int totvert;
  int totpoly;
  float *mvert;
  int *mpoly;
  float *mloopuv; // Mocking UVs
  float *mloopno; // Mocking Normals
};
struct Object {
  Mesh *data;
  float matrix_world[16];
};
} // namespace Blender

// Internal definitions to match blender_core.cpp's mocked structures
// ideally these would be in a common internal header.

extern "C" {

BLENDER_API BlenderRenderPacket *
blender_get_render_packet(BlenderEntity *entity) {
  if (!entity || entity->type != BLENDER_TYPE_MESH_OBJECT ||
      !entity->mesh_data) {
    return nullptr;
  }

  Blender::Object *obj = entity->mesh_data;
  Blender::Mesh *mesh = obj->data;

  if (!mesh)
    return nullptr;

  BlenderRenderPacket *packet =
      (BlenderRenderPacket *)blender_arena_alloc(sizeof(BlenderRenderPacket));

  // Direct Pointers (Zero-Copy potential)
  // For now, in our mock, mesh->mvert is a flat float array [x,y,z, x,y,z...]
  packet->vertices = mesh->mvert;
  packet->vertex_count = mesh->totvert;

  // Indices (mocked as triangle list)
  packet->indices = mesh->mpoly;
  packet->index_count = mesh->totpoly * 3;

  // TODO: Normals and UVs are not yet mocked in `blender_core.cpp`.
  // We will return nulls or defaults for now.
  packet->normals = nullptr;
  packet->uvs = nullptr;

  // Copy Transform
  memcpy(packet->transform, obj->matrix_world, sizeof(float) * 16);

  return packet;
}

BLENDER_API BlenderInstanceBuffer *blender_get_instance_buffer(int mesh_id) {
  // 1. Allocate Buffer in Arena
  BlenderInstanceBuffer *buffer = (BlenderInstanceBuffer *)blender_arena_alloc(
      sizeof(BlenderInstanceBuffer));

  // 2. Mock Data: Let's say we have 100 instances of this mesh
  int count = 100;
  buffer->instance_count = count;
  buffer->mesh_id = mesh_id;
  buffer->model_matrices =
      (float *)blender_arena_alloc(sizeof(float) * 16 * count);

  // 3. Fill with dummy transforms (e.g., a grid)
  for (int i = 0; i < count; i++) {
    float *mat = &buffer->model_matrices[i * 16];
    // Identity mock
    memset(mat, 0, sizeof(float) * 16);
    mat[0] = 1;
    mat[5] = 1;
    mat[10] = 1;
    mat[15] = 1;

    // Offset x
    mat[12] = (float)i * 2.0f;
  }

  return buffer;
}

BLENDER_API void blender_swap_render_state() {
  // Atomic pointer swap logic would go here
}
}
