#version 460 core

layout(location = 0) in vec3 position;
layout(location = 1) in vec3 normal;
layout(location = 2) in vec2 uv;

layout(location = 0) out vec3 v_normal;
layout(location = 1) out vec2 v_uv;
layout(location = 2) out vec3 v_world_pos;

layout(std140, binding = 0) uniform Camera {
    mat4 view;
    mat4 projection;
} camera;

layout(std140, binding = 1) uniform Model {
    mat4 transform;
} model;

void main() {
    vec4 world_pos = model.transform * vec4(position, 1.0);
    gl_Position = camera.projection * camera.view * world_pos;
    
    v_world_pos = world_pos.xyz;
    v_normal = mat3(transpose(inverse(model.transform))) * normal;
    v_uv = uv;
}
