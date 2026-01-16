#version 460 core

// Crystalline Aesthetic Shader
// Sharp geometric lattices and energy grids for topology and group theory

precision highp float;

layout(location = 0) out vec4 fragColor;

// Uniforms
layout(location = 0) uniform vec2 iResolution;
layout(location = 1) uniform float iTime;
layout(location = 2) uniform float u_zoom;
layout(location = 3) uniform vec2 u_pan;
layout(location = 4) uniform vec3 u_color;
layout(location = 5) uniform float u_field_strength;
layout(location = 6) uniform float u_flow_speed;

// Fractal lattice function
float lattice(vec2 p, float scale) {
    p *= scale;
    vec2 f = fract(p);
    vec2 i = floor(p);
    
    // Distance to grid lines
    float d = min(min(f.x, 1.0 - f.x), min(f.y, 1.0 - f.y));
    
    // Add some variation based on cell
    float h = fract(sin(dot(i, vec2(127.1, 311.7))) * 43758.5453);
    d += 0.02 * h;
    
    return d;
}

// Voronoi-like crystal structure
float crystal(vec2 p) {
    vec2 n = floor(p);
    vec2 f = fract(p);
    
    float d = 1.0;
    for (int y = -1; y <= 1; y++) {
        for (int x = -1; x <= 1; x++) {
            vec2 g = vec2(float(x), float(y));
            vec2 o = vec2(
                fract(sin(dot(n + g, vec2(127.1, 311.7))) * 43758.5453),
                fract(sin(dot(n + g, vec2(269.5, 183.3))) * 43758.5453)
            );
            vec2 r = g + o - f;
            d = min(d, dot(r, r));
        }
    }
    return sqrt(d);
}

// Hexagonal grid
float hexGrid(vec2 p) {
    vec2 h = vec2(1.0, sqrt(3.0));
    vec2 a = mod(p, h) - h * 0.5;
    vec2 b = mod(p - h * 0.5, h) - h * 0.5;
    return min(dot(a, a), dot(b, b));
}

void main() {
    // Normalize coordinates
    vec2 uv = (gl_FragCoord.xy * 2.0 - iResolution.xy) / min(iResolution.x, iResolution.y);
    uv = uv * u_zoom + u_pan;
    
    float t = iTime * u_flow_speed * 0.3;
    
    // Dark crystalline background
    vec3 bg = vec3(0.02, 0.02, 0.04);
    
    // Multi-scale crystal lattice
    float c1 = crystal(uv * 3.0 + t * 0.1);
    float c2 = crystal(uv * 6.0 - t * 0.15);
    float c3 = lattice(uv * 8.0, 1.0);
    
    // Hexagonal energy grid
    float hex = hexGrid(uv * 4.0 + vec2(t * 0.2, 0.0));
    hex = smoothstep(0.1, 0.0, hex);
    
    // Sharp geometric edges
    float edge1 = abs(fract(c1 * 8.0 + t) - 0.5) * 2.0;
    edge1 = pow(edge1, 8.0);
    
    float edge2 = abs(fract(c2 * 6.0 - t * 0.5) - 0.5) * 2.0;
    edge2 = pow(edge2, 6.0);
    
    // Grid lines
    float grid = smoothstep(0.02, 0.0, c3);
    
    // Combine effects
    vec3 color = bg;
    
    // Crystal edges with accent color
    color += u_color * edge1 * 0.4 * u_field_strength;
    color += u_color * 0.7 * edge2 * 0.3;
    
    // Hexagonal overlay
    color += u_color * hex * 0.2;
    
    // Grid structure
    color += vec3(0.1, 0.1, 0.15) * grid;
    
    // Pulsing energy nodes at crystal centers
    float pulse = sin(t * 3.0 + c1 * 10.0) * 0.5 + 0.5;
    float node = smoothstep(0.15, 0.1, c1);
    color += u_color * node * pulse * 0.5;
    
    // Subtle scan line effect
    float scan = sin(uv.y * 50.0 + t * 5.0) * 0.02;
    color += vec3(scan);
    
    // Vignette
    float vignette = 1.0 - length(uv) * 0.3;
    color *= vignette;
    
    fragColor = vec4(color, 1.0);
}
