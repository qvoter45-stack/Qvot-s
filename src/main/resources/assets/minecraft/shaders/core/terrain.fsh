#version 330
#extension GL_ARB_separate_shader_objects : require

#include <minecraft:fog.glsl>
#include <minecraft:globals.glsl>
#include <minecraft:texture_sampling.glsl>
#include <minecraft:oit.glsl>
#include <minecraft:terrainglobals.glsl>
#ifndef MULTIDRAW_TERRAIN
    #include <minecraft:chunksection.glsl>
#endif

uniform sampler2D Sampler0;

layout(location = 0) in float sphericalVertexDistance;
layout(location = 1) in float cylindricalVertexDistance;
layout(location = 2) in vec4 vertexColor;
layout(location = 3) in vec2 texCoord0;
layout(location = 4) in float chunkVisibility;
layout(location = 5) in float blockLightLevel; // glowbloom

#ifndef OIT_ALPHA_ONLY
layout(location = 0) out vec4 fragColor;
#endif

// glowbloom: glowing opaque pixels get alpha 0.5 in the frame buffer.
// The bloom post effect reads this mask, so only glowing surfaces bloom.
const float GLOWBLOOM_MARK = 0.5;
#ifdef ALPHA_CUTOUT
const float glowbloomBlended = ALPHA_CUTOUT < 0.3 ? 1.0 : 0.0; // translucent pipelines blend alpha, never mark those
#else
const float glowbloomBlended = 0.0;
#endif

vec4 calculateFinalColor(vec4 color) {
    #ifdef OIT_ACCUMULATE
    color = sampleColorForAccumulation(color);
    vec4 fogColor = vec4(FogColor.rgb * color.a, FogColor.a);
    #else
    vec4 fogColor = FogColor;
    #endif
    return apply_fog(color, sphericalVertexDistance, cylindricalVertexDistance, FogEnvironmentalStart, FogEnvironmentalEnd, FogRenderDistanceStart, FogRenderDistanceEnd, fogColor);
}

void main() {
    vec4 texel = (UseRgss == 1 ? sampleRGSS(Sampler0, texCoord0, 1.0f / TextureSize) : sampleNearest(Sampler0, texCoord0, 1.0f / TextureSize));
    vec4 color = texel * vertexColor;
    #ifndef OIT_ALPHA_ONLY
    color = mix(FogColor * vec4(1, 1, 1, color.a), color, chunkVisibility);
    #endif
    #ifdef ALPHA_CUTOUT
    if (color.a < ALPHA_CUTOUT) {
        discard;
    }
    #endif

    #ifdef OIT_ALPHA_ONLY
    executeAlphaOnlyPhase(gl_FragCoord.z, color.a);
    #else
    fragColor = calculateFinalColor(color);
    #ifndef OIT_ACCUMULATE
    // glowing = lit by a light source of level 14-15 (emissive models, lanterns, lava, lamps)
    // and the texture itself is bright (so dull stone next to lava is not marked)
    float cbLit = step(13.5, blockLightLevel);
    float cbBright = smoothstep(0.62, 0.80, max(texel.r, max(texel.g, texel.b)));
    float cbMark = cbLit * cbBright * step(0.99, texel.a) * (1.0 - glowbloomBlended);
    fragColor.a = mix(fragColor.a, GLOWBLOOM_MARK, step(0.5, cbMark));
    #endif
    #endif
}
