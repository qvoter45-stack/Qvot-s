#version 330
#extension GL_ARB_separate_shader_objects : require

uniform sampler2D SceneSampler;
uniform sampler2D B0Sampler;
uniform sampler2D B1Sampler;
uniform sampler2D B2Sampler;
uniform sampler2D B3Sampler;

layout(std140) uniform SamplerInfo {
    vec2 OutSize;
    vec2 SceneSize;
    vec2 B0Size;
    vec2 B1Size;
    vec2 B2Size;
    vec2 B3Size;
};

// Weights = per-level strength (small -> wide glow)
// Mix     = x intensity, yzw tint (rgb)
layout(std140) uniform CompositeConfig {
    vec4 Weights;
    vec4 Mix;
};

layout(location = 0) in vec2 texCoord;
layout(location = 0) out vec4 fragColor;

void main() {
    vec3 scene = texture(SceneSampler, texCoord).rgb;
    vec3 bloom = texture(B0Sampler, texCoord).rgb * Weights.x
               + texture(B1Sampler, texCoord).rgb * Weights.y
               + texture(B2Sampler, texCoord).rgb * Weights.z
               + texture(B3Sampler, texCoord).rgb * Weights.w;
    fragColor = vec4(scene + bloom * Mix.x * Mix.yzw, 1.0);
}
