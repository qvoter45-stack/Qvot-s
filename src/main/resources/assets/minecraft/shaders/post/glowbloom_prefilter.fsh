#version 330
#extension GL_ARB_separate_shader_objects : require

uniform sampler2D InSampler;
uniform sampler2D DepthSampler;

layout(std140) uniform SamplerInfo {
    vec2 OutSize;
    vec2 InSize;
    vec2 DepthSize;
};

// x = threshold, y = soft knee, z = white suppression (0..1), w = unused
layout(std140) uniform PrefilterConfig {
    vec4 Params;
};

layout(location = 0) in vec2 texCoord;
layout(location = 0) out vec4 fragColor;

void main() {
    // Minecraft 26.x uses reverse-Z: the depth buffer is cleared to 0.0,
    // so sky / sun / far background has depth ~ 0.0. Never bloom those.
    float depth = texture(DepthSampler, texCoord).r;
    if (depth <= 0.00001) {
        fragColor = vec4(0.0, 0.0, 0.0, 1.0);
        return;
    }

    vec3 c = texture(InSampler, texCoord).rgb;
    float peak = max(c.r, max(c.g, c.b));
    float low = min(c.r, min(c.g, c.b));

    // Soft-knee threshold on the brightest channel.
    float knee = max(Params.y, 1e-4);
    float soft = clamp(peak - Params.x + knee, 0.0, 2.0 * knee);
    soft = soft * soft / (4.0 * knee);
    float contrib = max(soft, peak - Params.x);
    // Rescale so a pixel at full brightness gives full output (otherwise only
    // (peak - threshold) survives and the glow is nearly invisible).
    float w = contrib / max(1.0 - Params.x, 0.05) / max(peak, 1e-4);

    // Coloured light glows more than plain white (snow, bright full blocks).
    float chroma = (peak - low) / max(peak, 1e-4);
    float colorGate = mix(1.0 - Params.z, 1.0, smoothstep(0.08, 0.40, chroma));

    fragColor = vec4(c * w * colorGate, 1.0);
}
