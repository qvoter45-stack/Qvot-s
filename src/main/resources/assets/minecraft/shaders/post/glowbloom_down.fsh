#version 330
#extension GL_ARB_separate_shader_objects : require

uniform sampler2D InSampler;

layout(std140) uniform SamplerInfo {
    vec2 OutSize;
    vec2 InSize;
};

layout(location = 0) in vec2 texCoord;
layout(location = 0) out vec4 fragColor;

// 13-tap downsample (bilinear sampling expected).
void main() {
    vec2 t = 1.0 / InSize;
    vec3 a = texture(InSampler, texCoord + t * vec2(-2.0, -2.0)).rgb;
    vec3 b = texture(InSampler, texCoord + t * vec2( 0.0, -2.0)).rgb;
    vec3 c = texture(InSampler, texCoord + t * vec2( 2.0, -2.0)).rgb;
    vec3 d = texture(InSampler, texCoord + t * vec2(-2.0,  0.0)).rgb;
    vec3 e = texture(InSampler, texCoord).rgb;
    vec3 f = texture(InSampler, texCoord + t * vec2( 2.0,  0.0)).rgb;
    vec3 g = texture(InSampler, texCoord + t * vec2(-2.0,  2.0)).rgb;
    vec3 h = texture(InSampler, texCoord + t * vec2( 0.0,  2.0)).rgb;
    vec3 i = texture(InSampler, texCoord + t * vec2( 2.0,  2.0)).rgb;
    vec3 j = texture(InSampler, texCoord + t * vec2(-1.0, -1.0)).rgb;
    vec3 k = texture(InSampler, texCoord + t * vec2( 1.0, -1.0)).rgb;
    vec3 l = texture(InSampler, texCoord + t * vec2(-1.0,  1.0)).rgb;
    vec3 m = texture(InSampler, texCoord + t * vec2( 1.0,  1.0)).rgb;

    vec3 result = e * 0.125
                + (a + c + g + i) * 0.03125
                + (b + d + f + h) * 0.0625
                + (j + k + l + m) * 0.125;
    fragColor = vec4(result, 1.0);
}
