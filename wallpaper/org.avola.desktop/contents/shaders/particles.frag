// Particles of a living wallpaper (motion-1, Midgard 2026.12.4): rain and snow, drawn on the GPU.
// The reference player (claude/midgard-motion-1-reference-player.md) moves single drops on a canvas;
// here the same drops sit in a grid of cells that scrolls with them – one drop per cell, LAYERS depth
// layers (z = the layer's middle), the same count per megapixel, sizes, speeds, alphas and sway.
// Nothing is computed per frame on the CPU.
//   kind 1 = rain: a line from the head back along angle, length lerp(len, z)·F, width lerp(w, z)·F,
//            alpha · (0.4 + 0.6 z), speed lerp(speed, z)·F·(0.5 + z)·sp; density × 810 per megapixel
//   kind 2 = snow: a dot of radius max(0.6, lerp(size, z²)·F), alpha 0.55 + 0.45 z, falling
//            lerp(speed, z)·F·(0.5 + z)·sp, drifting sin(0.7 t + phase)·sway·F·(0.5 + z) px/s;
//            density × 500 per megapixel
// fallT = ∫ sp dt, kept below PERIOD by the QML side; the cells repeat after exactly PERIOD seconds,
// so the wrap is seamless. swayT = 0.7 · real time, mod 2π (sway is not scaled by speed).
// Compile: qsb --qsbversion 65 --glsl "100 es,120,150" --hlsl 50 --msl 12 -o particles.frag.qsb particles.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 colour;
    vec2 screenSize;
    float kind;
    float fallT;
    float swayT;
    float fScale;
    float angle;        // radians (rain); snow falls straight down
    float density;
    vec2 widthRange;    // rain: width; snow: size
    vec2 lengthRange;
    vec2 speedRange;
    float sway;
    float alpha;
};

const float LAYERS = 6.0;
const float PERIOD = 600.0;

float hash(vec3 p) {
    return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453);
}

void main() {
    vec2 p = qt_TexCoord0 * screenSize;
    float a = 0.0;
    bool rain = kind < 1.5;
    vec2 D = rain ? vec2(cos(angle), sin(angle)) : vec2(0.0, 1.0);
    vec2 N = vec2(-D.y, D.x);
    float u = dot(p, D), v = dot(p, N);
    float perMp = density * (rain ? 810.0 : 500.0) / LAYERS;
    float side = sqrt(1.0e6 / max(perMp, 0.001));
    for (float k = 0.0; k < LAYERS; k += 1.0) {
        float z = (k + 0.5) / LAYERS;
        float vel = mix(speedRange.x, speedRange.y, z) * fScale * (0.5 + z);
        // the cell length along the fall is chosen so the grid repeats after PERIOD seconds
        float m = max(1.0, floor(vel * PERIOD / side + 0.5));
        float Lu = vel * PERIOD / m;
        float Lv = side * side / Lu;
        float us = u - fallT * vel;
        float i0 = floor(us / Lu);
        if (rain) {
            float len = mix(lengthRange.x, lengthRange.y, z) * fScale;
            float w = max(0.6, mix(widthRange.x, widthRange.y, z) * fScale);
            float j = floor(v / Lv);
            for (float di = 0.0; di < 2.0; di += 1.0) {
                float i = i0 + di;
                vec3 h = vec3(mod(i, m), j, k);
                float hu = (i + hash(h)) * Lu;
                float hv = (j + 0.15 + 0.7 * hash(h + 17.0)) * Lv;
                float along = hu - us;                  // 0 at the head … len at the tail
                float cov = clamp(along + 0.5, 0.0, 1.0) * clamp(len - along + 0.5, 0.0, 1.0)
                          * clamp(w * 0.5 + 0.5 - abs(v - hv), 0.0, 1.0);
                a = max(a, cov * alpha * (0.4 + 0.6 * z));
            }
        } else {
            float r = max(0.6, mix(widthRange.x, widthRange.y, z * z) * fScale);
            float drift = sway * fScale * (0.5 + z) / 0.7;
            for (float dj = -1.0; dj < 2.0; dj += 1.0) {
                float j = floor(v / Lv) + dj;
                for (float di = -1.0; di < 2.0; di += 1.0) {
                    float i = i0 + di;
                    vec3 h = vec3(mod(i, m), j, k);
                    float ph = hash(h + 31.0) * 6.2831853;
                    float cu = (i + hash(h)) * Lu;
                    // snow: N = (-1, 0), so moving right is −v
                    float cv = (j + hash(h + 17.0)) * Lv + drift * cos(swayT + ph);
                    float dist = length(vec2(cu - us, v - cv));
                    float cov = clamp(r + 0.5 - dist, 0.0, 1.0);
                    a = max(a, cov * (0.55 + 0.45 * z));
                }
            }
        }
    }
    fragColor = vec4(colour.rgb * a, a) * qt_Opacity;
}
