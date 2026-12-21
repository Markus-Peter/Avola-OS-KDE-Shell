// The night side of the world clock map (equirectangular, x = longitude, y = latitude), with a
// soft dusk edge. Drawn once a minute while the card is open.
// Compile: qsb --qsbversion 65 --glsl "100 es,120,150" --hlsl 50 --msl 12 -o night.frag.qsb night.frag
#version 440
layout(location = 0) in vec2 qt_TexCoord0;
layout(location = 0) out vec4 fragColor;
layout(std140, binding = 0) uniform buf {
    mat4 qt_Matrix;
    float qt_Opacity;
    vec4 shade;        // night colour
    float strength;    // 0…1
    float subLat;      // radians
    float subLon;      // radians
};
void main() {
    float lon = qt_TexCoord0.x * 6.2831853 - 3.1415927;
    float lat = 1.5707963 - qt_TexCoord0.y * 3.1415927;
    float cz = sin(lat) * sin(subLat) + cos(lat) * cos(subLat) * cos(lon - subLon);
    float a = smoothstep(0.0, 1.0, clamp((0.06 - cz) / 0.16, 0.0, 1.0)) * strength;
    fragColor = vec4(shade.rgb * a, a) * qt_Opacity;
}
