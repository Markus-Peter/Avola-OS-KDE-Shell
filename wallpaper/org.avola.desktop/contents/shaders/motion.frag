// Living wallpaper (format motion-1, Midgard 2026.12.4; claude/midgard-2026-12-4-shell-handover.md §3).
// picture = base + accent × layer (as accent.frag), sampled at a point moved by the flow, then
// brightened / darkened by the pulse. The motion layer comes as two opaque pictures (avola-motion-split:
// Qt premultiplies alpha): motionRgb = R flow amount, G flow direction (0…1 = 0…360°, 0 = right,
// 90° = down), B pulse amount; motionA = pulse phase.
// The QML side adds time up times speed (so a speed change never jumps) and passes:
//   flowCells  = ∫ sp dt · speed_px / scale_px  (how far the noise has scrolled, in noise cells)
//   pulsePhase = fract(∫ sp dt · rate_hz)
//   amp        = amp_px · F · st (0 = still), scale = scale_px · F, depth = depth · st,
//   frameSize  = the picture's size on screen in px (F = screen width / 1920)
// Compile: qsb --qsbversion 65 --glsl "100 es,120,150" --hlsl 50 --msl 12 -o motion.frag.qsb motion.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 accent;
    vec2 frameSize;
    float amp;
    float scale;
    float flowCells;
    float depth;
    float pulsePhase;
};
layout(binding = 1) uniform sampler2D baseImage;
layout(binding = 2) uniform sampler2D accentLayer;
layout(binding = 3) uniform sampler2D motionRgb;
layout(binding = 4) uniform sampler2D motionA;

// value noise: a lattice of random values 0…1, spacing 1, smoothstep, tiled every 32 cells
float lattice(vec2 i) {
    i = mod(i, 32.0);
    return fract(sin(dot(i, vec2(127.1, 311.7))) * 43758.5453);
}
float vnoise(vec2 x) {
    vec2 i = floor(x);
    vec2 f = x - i;
    vec2 u = f * f * (3.0 - 2.0 * f);
    float a = lattice(i), b = lattice(i + vec2(1.0, 0.0));
    float c = lattice(i + vec2(0.0, 1.0)), d = lattice(i + vec2(1.0, 1.0));
    return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

void main() {
    vec2 uv = qt_TexCoord0;
    vec3 m = texture(motionRgb, uv).rgb;
    float phase = texture(motionA, uv).r;
    vec2 suv = uv;
    if (m.r > 0.004 && amp > 0.0) {
        float an = m.g * 6.2831853;
        vec2 cs = vec2(cos(an), sin(an));
        vec2 p = uv * frameSize;
        float n = vnoise(p / scale - flowCells * cs);
        float d = m.r * amp * (2.0 * n - 1.0);
        // base and accent layer move together
        suv = clamp(uv + d * vec2(1.5 * cs.x - 0.4 * cs.y, 1.5 * cs.y + 0.6 * cs.x) / frameSize, 0.0, 1.0);
    }
    vec3 col = texture(baseImage, suv).rgb + accent.rgb * texture(accentLayer, suv).r;
    float br = 1.0;
    if (m.b > 0.004)
        br = 1.0 + m.b * depth * sin(6.2831853 * (pulsePhase + phase));
    fragColor = vec4(min(col * br, vec3(1.0)), 1.0) * qt_Opacity;
}
