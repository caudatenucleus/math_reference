#version 460 core

// Parchment Aesthetic Shader
// Ink-on-paper look with fBM noise and sketch textures for historical narrative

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

// Hash function
float hash(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

// Value noise
float noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    
    float a = hash(i);
    float b = hash(i + vec2(1.0, 0.0));
    float c = hash(i + vec2(0.0, 1.0));
    float d = hash(i + vec2(1.0, 1.0));
    
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

// Fractional Brownian Motion for organic texture
float fbm(vec2 p) {
    float f = 0.0;
    float w = 0.5;
    for (int i = 0; i < 6; i++) {
        f += w * noise(p);
        p *= 2.0;
        w *= 0.5;
    }
    return f;
}

// Paper fiber texture
float paperFiber(vec2 p) {
    float n1 = fbm(p * 10.0);
    float n2 = fbm(p * 20.0 + vec2(5.2, 1.3));
    return mix(n1, n2, 0.5);
}

// Ink bleeding effect
float inkBleed(vec2 p, float t) {
    float n = fbm(p * 8.0 + t * 0.1);
    return smoothstep(0.3, 0.7, n);
}

// Sketch line effect
float sketchLine(vec2 p, float angle) {
    vec2 dir = vec2(cos(angle), sin(angle));
    float d = abs(dot(p, dir));
    float wave = sin(dot(p, dir) * 50.0) * 0.01;
    return smoothstep(0.02 + wave, 0.0, fract(d * 20.0));
}

void main() {
    // Normalize coordinates
    vec2 uv = (gl_FragCoord.xy * 2.0 - iResolution.xy) / min(iResolution.x, iResolution.y);
    uv = uv * u_zoom + u_pan;
    
    float t = iTime * u_flow_speed * 0.2;
    
    // Warm parchment base color
    vec3 parchment = vec3(0.95, 0.90, 0.80);
    
    // Paper texture
    float paper = paperFiber(uv);
    parchment -= vec3(0.1, 0.08, 0.05) * paper;
    
    // Age spots and stains
    float stain = fbm(uv * 3.0 + vec2(10.0, 20.0));
    stain = smoothstep(0.4, 0.6, stain);
    parchment -= vec3(0.15, 0.12, 0.05) * stain * 0.3;
    
    // Ink color (sepia/brown tones mixed with accent)
    vec3 ink = mix(vec3(0.2, 0.15, 0.1), u_color, 0.3);
    
    // Geometric sketch lines (as if hand-drawn)
    float sketch = 0.0;
    
    // Concentric circles with wobble
    float dist = length(uv);
    float wobble = fbm(uv * 5.0 + t) * 0.1;
    float circles = abs(fract((dist + wobble) * 5.0) - 0.5) * 2.0;
    circles = pow(circles, 4.0);
    sketch += circles * 0.4;
    
    // Radial lines
    float angle = atan(uv.y, uv.x);
    float radial = abs(sin(angle * 8.0 + t * 0.5));
    radial = pow(radial, 8.0) * smoothstep(0.3, 0.5, dist);
    sketch += radial * 0.3;
    
    // Cross-hatch shading
    float hatch1 = sketchLine(uv + t * 0.02, 0.785);
    float hatch2 = sketchLine(uv - t * 0.02, -0.785);
    float hatchMask = smoothstep(0.3, 0.6, dist + fbm(uv * 3.0) * 0.2);
    sketch += (hatch1 + hatch2) * hatchMask * 0.2;
    
    // Ink bleeding at edges
    float bleed = inkBleed(uv, t);
    sketch *= 1.0 + bleed * 0.3;
    
    // Apply ink to parchment
    vec3 color = parchment;
    color = mix(color, ink, sketch * u_field_strength);
    
    // Animated ink drops
    for (int i = 0; i < 5; i++) {
        float fi = float(i);
        vec2 dropPos = vec2(
            sin(t * 0.3 + fi * 1.7) * 0.6,
            cos(t * 0.4 + fi * 2.1) * 0.6
        );
        float drop = 1.0 - smoothstep(0.0, 0.05, length(uv - dropPos));
        color = mix(color, ink, drop * 0.8);
    }
    
    // Subtle edge darkening (old book look)
    float edge = max(abs(uv.x), abs(uv.y));
    edge = smoothstep(0.7, 1.2, edge);
    color *= 1.0 - edge * 0.3;
    
    // Paper grain overlay
    float grain = hash(uv * iResolution.xy * 0.5);
    color += (grain - 0.5) * 0.03;
    
    fragColor = vec4(color, 1.0);
}
