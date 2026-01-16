#version 460 core

// Strict alignment for Uniform Buffer Object
layout(std140) uniform PerFrameData {
    mat4 mvp;      // Combined Model-View-Projection (64 bytes)
    vec4 color;    // Object color (16 bytes)
} u_data;

in vec3 position; // From DeviceBuffer (Vertex Attribute)

void main() {
    // Expand vec3 position to vec4 (w=1.0) for translation to work
    gl_Position = u_data.mvp * vec4(position, 1.0);
}
