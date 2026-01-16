#ifndef BLENDER_TYPES_H
#define BLENDER_TYPES_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#if defined(_WIN32)
#define BLENDER_API __declspec(dllexport)
#else
#define BLENDER_API __attribute__((visibility("default")))
#endif

#ifdef __cplusplus
extern "C" {
#endif

// ---------------------------------------------------------------------------
// Enums & Constants
// ---------------------------------------------------------------------------

typedef enum {
  BLENDER_TYPE_UNKNOWN = 0,
  BLENDER_TYPE_MESH_OBJECT = 1,  // Standard Blender Mesh Object
  BLENDER_TYPE_MATH_EXPR = 2,    // Symbolic Expression (SymEngine)
  BLENDER_TYPE_VECTOR_FIELD = 3, // Vector Field Function
  BLENDER_TYPE_SCALAR_FIELD = 4  // Scalar Field Function
} BlenderEntityType;

typedef struct {
  int resolution_u;
  int resolution_v;
  float domain_min[3];
  float domain_max[3];
} BlenderResolution;

// ---------------------------------------------------------------------------
// Opaque Handles (Forward Declarations)
// ---------------------------------------------------------------------------
typedef struct BlenderEntity_T BlenderEntity;

// ---------------------------------------------------------------------------
// API: Memory Management (The Arena)
// ---------------------------------------------------------------------------

// Initialize the per-frame arena
BLENDER_API void blender_arena_init(size_t size_bytes);

// Reset the arena, invalidating all per-frame pointers.
BLENDER_API void blender_arena_reset();

// ---------------------------------------------------------------------------
// API: Entity Management
// ---------------------------------------------------------------------------

// Check the type of an entity
BLENDER_API BlenderEntityType blender_entity_get_type(BlenderEntity *entity);

// Cast/Sample a Math Expression into a Blender Mesh.
BLENDER_API BlenderEntity *blender_cast_expr_to_mesh(BlenderEntity *expr,
                                                     BlenderResolution res);

// Update the logic/expression of an entity dynamically (Hot-Swap)
BLENDER_API void blender_update_entity_logic(BlenderEntity *entity,
                                             const char *linin_source);

// ---------------------------------------------------------------------------
// API: Rendering (Phase 4)
// ---------------------------------------------------------------------------

typedef struct {
  float *vertices; // 3 floats per vertex (x, y, z)
  float *normals;  // 3 floats per vertex
  float *uvs;      // 2 floats per vertex
  int *indices;    // 1 int per index
  int vertex_count;
  int index_count;
  float transform[16]; // Model Matrix
} BlenderRenderPacket;

// Get a pointer to a temporary RenderPacket for this frame.
// The Packet itself is allocated in the Arena, as are its internal pointers
// usually.
BLENDER_API BlenderRenderPacket *
blender_get_render_packet(BlenderEntity *entity);

// ---------------------------------------------------------------------------
// API: Optimization (Phase 7 - Instancing & Culling)
// ---------------------------------------------------------------------------

typedef struct {
  float *model_matrices; // Flat array of 4x4 matrices (16 floats per instance)
  int instance_count;
  int mesh_id; // ID of the mesh these instances share
} BlenderInstanceBuffer;

// Query the octree to find visible entities for the camera
// Populates an internal "Visible List" for the frame
BLENDER_API void blender_query_visible(float *view_proj_matrix);

// Get the Instance Buffer for a specific mesh ID (populated after query)
BLENDER_API BlenderInstanceBuffer *blender_get_instance_buffer(int mesh_id);

// Double-Buffer Swap (Thread Safe)
BLENDER_API void blender_swap_render_state();

// ---------------------------------------------------------------------------
// API: Direct Memory Access (Zero-Copy)
// ---------------------------------------------------------------------------

BLENDER_API float *blender_mesh_get_verts_ptr(BlenderEntity *mesh_entity);
BLENDER_API int blender_mesh_get_vert_count(BlenderEntity *mesh_entity);
BLENDER_API int *blender_mesh_get_indices_ptr(BlenderEntity *mesh_entity);
BLENDER_API int blender_mesh_get_index_count(BlenderEntity *mesh_entity);

// ---------------------------------------------------------------------------
// API: Transformation
// ---------------------------------------------------------------------------
BLENDER_API void blender_entity_set_transform(BlenderEntity *entity,
                                              float *matrix_4x4);

#ifdef __cplusplus
}
#endif

// ---------------------------------------------------------------------------
// C++ Internal Definition
// ---------------------------------------------------------------------------
// Internal definitions moved to src/blender_internal.h

#endif // BLENDER_TYPES_H
