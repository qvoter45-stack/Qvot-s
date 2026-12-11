#version 330
#extension GL_ARB_separate_shader_objects : require

uniform sampler2D InSampler;
uniform sampler2D DepthSampler;

layout(std140) uniform SamplerInfo {
    vec2 OutSize;
    vec2 InSize;
    vec2 DepthSize;
};

// Params: x = fallback threshold, y = soft knee, z = white suppression, w = fallback strength (0 = mask only)
// Mask:   x = boost for pixels marked as emissive by terrain.fsh
layout(std140) uniform PrefilterConfig {
    vec4 Params;
    vec4 Mask;
};

layout(location = 0) in vec2 texCoord;
layout(location = 0) out vec4 fragColor;

void main() {
    vec4 s = texture(InSampler, texCoord);
    vec3 c = s.rgb;

    // 1) Emissive mask: terrain.fsh writes alpha = 0.5 on glowing pixels.
    float mark = 1.0 - smoothstep(0.03, 0.09, abs(s.a - 0.5));
    vec3 maskGlow = c * mark * Mask.x;

    // 2) Fallback: brightness threshold (reverse-Z: sky has depth ~ 0.0).
    float depth = texture(DepthSampler, texCoord).r;
    vec3 fallbackGlow = vec3(0.0);
    if (depth > 0.00001) {
        float peak = max(c.r, max(c.g, c.b));
        float low = min(c.r, min(c.g, c.b));
        float knee = max(Params.y, 1e-4);
        float soft = clamp(peak - Params.x + knee, 0.0, 2.0 * knee);
        soft = soft * soft / (4.0 * knee);
        float contrib = max(soft, peak - Params.x);
        float w = contrib / max(1.0 - Params.x, 0.05) / max(peak, 1e-4);
        float chroma = (peak - low) / max(peak, 1e-4);
        float colorGate = mix(1.0 - Params.z, 1.0, smoothstep(0.08, 0.40, chroma));
        fallbackGlow = c * w * colorGate * Params.w;
    }

    fragColor = vec4(max(maskGlow, fallbackGlow), 1.0);
}
