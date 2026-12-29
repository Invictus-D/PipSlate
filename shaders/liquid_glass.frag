#version 460 core
#include <flutter/runtime_effect.glsl>

// First uniform must be vec2: Impeller ImageFilter.shader automatically sets it to the bound texture size.
uniform vec2 uTexSize;
uniform vec2 uSize;      // Glass widget size in physical pixels
uniform vec4 uRadius;    // (bottomRight, topRight, bottomLeft, topLeft) in physical pixels
uniform float uThickness;
uniform float uRefractIndex;
uniform float uRefractIntensity;
uniform vec4 uTintColor; // Premultiplied RGBA
uniform sampler2D uTexture;

out vec4 fragColor;

float sdfRect(vec2 p, vec2 halfSize, vec4 r) {
    r.xy = (p.x > 0.0) ? r.xy : r.zw;
    r.x  = (p.y > 0.0) ? r.x  : r.y;
    vec2 q = abs(p) - halfSize + r.x;
    return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r.x;
}

vec4 srcOver(vec4 src, vec4 dst) {
    vec3 outRGB = src.rgb + dst.rgb * (1.0 - src.a);
    float outA = src.a + (1.0 - src.a) * dst.a;
    return vec4(outRGB, outA);
}

void main() {
    vec2 texSize = max(uTexSize, vec2(1.0));
    vec2 fragCoord = FlutterFragCoord().xy;
    vec2 halfSize = (uSize.x > 0.0 && uSize.y > 0.0) ? (uSize * 0.5) : (texSize * 0.5);
    vec2 center = texSize * 0.5;
    vec2 p = fragCoord - center;

    float sdRaw = sdfRect(p, halfSize, uRadius);
    float sd = min(sdRaw, 0.0);
    float sdX = sdfRect(p + vec2(1.0, 0.0), halfSize, uRadius);
    float sdY = sdfRect(p + vec2(0.0, 1.0), halfSize, uRadius);

    float thickness = max(uThickness, 1.0);
    float nCos = max(thickness + sd, 0.0) / thickness;
    float nSin = sqrt(max(1.0 - nCos * nCos, 0.0));
    vec3 normal = normalize(vec3((sdX - sdRaw) * nCos, (sdY - sdRaw) * nCos, nSin));

    vec3 refractVec = refract(vec3(0.0, 0.0, -1.0), normal, 1.0 / max(uRefractIndex, 1.01));
    float h = sd < -thickness ? thickness : sqrt(max(sd * (-2.0 * thickness - sd), 0.0));
    float refractLength = (h + 8.0 * thickness) / max(-refractVec.z, 0.001);

    vec2 refractedCoord = fragCoord + refractVec.xy * refractLength * uRefractIntensity;
    refractedCoord = clamp(refractedCoord, center - halfSize + 0.5, center + halfSize - 0.5);

    vec2 uv = clamp(refractedCoord / texSize, vec2(0.0), vec2(1.0));
#ifdef IMPELLER_TARGET_OPENGLES
    uv.y = 1.0 - uv.y;
#endif
    vec4 bg = texture(uTexture, uv);

    fragColor = srcOver(uTintColor, bg);
}
