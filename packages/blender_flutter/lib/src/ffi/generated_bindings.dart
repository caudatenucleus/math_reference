// AUTO-GENERATED BINDINGS (Blender Protocol)
import 'dart:ffi';
import 'package:ffi/ffi.dart';

class BlenderBindings {
  final DynamicLibrary _dylib;
  BlenderBindings(this._dylib);

  // blender_arena_init
  late final _blender_arena_init =
      _dylib.lookupFunction<Void Function(Size), void Function(int)>(
          'blender_arena_init');

  void blender_arena_init(int size_bytes) {
    return _blender_arena_init(size_bytes);
  }

  // blender_arena_reset
  late final _blender_arena_reset = _dylib
      .lookupFunction<Void Function(), void Function()>('blender_arena_reset');

  void blender_arena_reset() {
    return _blender_arena_reset();
  }

  // blender_entity_get_type
  late final _blender_entity_get_type = _dylib.lookupFunction<
      Void Function(Pointer<Void>),
      void Function(Pointer<Void>)>('blender_entity_get_type');

  void blender_entity_get_type(Pointer<Void> entity) {
    return _blender_entity_get_type(entity);
  }

  // blender_get_render_packet
  late final _blender_get_render_packet = _dylib.lookupFunction<
      Pointer<Void> Function(Pointer<Void>),
      Pointer<Void> Function(Pointer<Void>)>('blender_get_render_packet');

  Pointer<Void> blender_get_render_packet(Pointer<Void> entity) {
    return _blender_get_render_packet(entity);
  }

  // blender_query_visible
  late final _blender_query_visible = _dylib.lookupFunction<
      Void Function(Pointer<Float>),
      void Function(Pointer<Float>)>('blender_query_visible');

  void blender_query_visible(Pointer<Float> view_proj_matrix) {
    return _blender_query_visible(view_proj_matrix);
  }

  // blender_swap_render_state
  late final _blender_swap_render_state =
      _dylib.lookupFunction<Void Function(), void Function()>(
          'blender_swap_render_state');

  void blender_swap_render_state() {
    return _blender_swap_render_state();
  }

  // blender_mesh_get_vert_count
  late final _blender_mesh_get_vert_count = _dylib.lookupFunction<
      Int32 Function(Pointer<Void>),
      int Function(Pointer<Void>)>('blender_mesh_get_vert_count');

  int blender_mesh_get_vert_count(Pointer<Void> mesh_entity) {
    return _blender_mesh_get_vert_count(mesh_entity);
  }

  // blender_mesh_get_index_count
  late final _blender_mesh_get_index_count = _dylib.lookupFunction<
      Int32 Function(Pointer<Void>),
      int Function(Pointer<Void>)>('blender_mesh_get_index_count');

  int blender_mesh_get_index_count(Pointer<Void> mesh_entity) {
    return _blender_mesh_get_index_count(mesh_entity);
  }
}
