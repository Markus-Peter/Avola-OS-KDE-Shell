// Focus blur (Markus 2026-12-20), like Lightroom's radial and graduated filters:
//   kind 0 – radial: sharp inside a circle, blurred outside: smoothstep(radius, radius + feather, distance)
//   kind 1 – linear: a horizontal line; one side sharp, the other blurred, the soft edge starting at
//            the line: smoothstep(0, feather, (y - line) × side), side +1 = below blurred, -1 = above.
// All lengths in px. Compile (Qt 6.5+ can read it):
//   qsb --qsbversion 65 --glsl "100 es,120,150" --hlsl 50 --msl 12 -o focus.frag.qsb focus.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec2 centre;      // radial: px
    vec2 area;        // px (width, height)
    float radius;     // radial: sharp radius, px
    float feather;    // the soft edge, px
    float kind;       // 0 radial, 1 linear
    float line;       // linear: y of the line, px
    float side;       // linear: +1 blur below the line, -1 blur above
};
layout(binding = 1) uniform sampler2D sharpTex;
layout(binding = 2) uniform sampler2D blurTex;
void main() {
    vec2 p = qt_TexCoord0 * area;
    float f = max(feather, 0.5);
    float t = kind < 0.5 ? smoothstep(radius, radius + f, distance(p, centre))
                         : smoothstep(0.0, f, (p.y - line) * side);
    fragColor = mix(texture(sharpTex, qt_TexCoord0), texture(blurTex, qt_TexCoord0), t) * qt_Opacity;
}
