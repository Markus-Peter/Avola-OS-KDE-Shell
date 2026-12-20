// Accent wallpaper (format accent-layer-1): picture = base + accent × layer, per channel, clamped.
// The base is already darker where the accent goes, so this is a plain add (themes chat, 20 Dec 2026).
// Compile (Qt 6.5+ can read it): qsb --qsbversion 65 --glsl "100 es,120,150" --hlsl 50 --msl 12 -o accent.frag.qsb accent.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 accent;
};
layout(binding = 1) uniform sampler2D baseImage;
layout(binding = 2) uniform sampler2D accentLayer;
void main() {
    vec3 b = texture(baseImage, qt_TexCoord0).rgb;
    float l = texture(accentLayer, qt_TexCoord0).r;
    fragColor = vec4(min(b + accent.rgb * l, vec3(1.0)), 1.0) * qt_Opacity;
}
