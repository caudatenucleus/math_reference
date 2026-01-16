#version 460 core

layout(location = 0) out vec4 fragColor;

layout(location = 0) in vec2 uvs;

uniform float uTime;
uniform vec2 uResolution;

void main() {
    vec2 st = gl_FragCoord.xy/uResolution.xy;
    vec3 color = vec3(0.0);

    // Deep space background
    color = mix(vec3(0.05, 0.05, 0.08), vec3(0.0, 0.0, 0.02), st.y);
    
    // Grid
    vec2 gridSv = st * 20.0;
    vec2 gridFv = fract(gridSv);
    float grid = step(0.98, gridFv.x) + step(0.98, gridFv.y);
    color += vec3(0.1, 0.2, 0.3) * grid * 0.5;

    fragColor = vec4(color, 1.0);
}
