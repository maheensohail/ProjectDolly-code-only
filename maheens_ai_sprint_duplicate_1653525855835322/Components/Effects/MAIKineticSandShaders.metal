// MAIKineticSandShaders.metal - Kinetic Sand Particle Effect
// Adapted from Meta AI Libraries

#include <metal_stdlib>
using namespace metal;

// Constants
constant float NOISE_OFFSET_1 = 100.0;
constant float NOISE_OFFSET_2 = 50.0;
constant float NOISE_OFFSET_4 = 25.0;
constant float TRANSITION_NOISE_SCALE = 2.3;
constant float TRANSITION_NOISE_OFFSET = 100.0;
constant float GRADIENT_ZOOM = 0.4;
constant float GRADIENT_NOISE_SCALE = 0.8;
constant float PARTICLE_EDGE_FADE = 0.2;
constant float TAPER_END_OFFSET = 0.98;
constant float TAPER_RANDOM_VARIATION = 0.1;
constant float RANDOM_SEED_1 = 123.456;
constant float RANDOM_SEED_2 = 789.012;

constant float PARTICLE_SIZE_LOW = 10.0;
constant float PARTICLE_SIZE_MEDIUM = 8.0;
constant float PARTICLE_SIZE_HIGH = 4.5;

constant float WAVE_AMPLITUDE = 0.8;
constant float WAVE_SPEED = 0.04;
constant float NOISE_SCALE = 0.6;
constant float LARGE_FLOW_WEIGHT = 0.77;
constant float MEDIUM_FLOW_WEIGHT = 0.06;
constant float SMALL_FLOW_WEIGHT = 0.71;
constant float RANDOM_MOTION_AMPLITUDE = 0.086;
constant float LARGE_FLOW_SCALE = 1.54;
constant float MEDIUM_FLOW_SCALE = 0.20;
constant float SMALL_FLOW_SCALE = 1.5;
constant float EDGE_TAPER_START = 0.85;
constant float BACKGROUND_DARKNESS_DEFAULT = 0.12;
constant float PARTICLE_RANDOM_BRIGHTNESS = 0.09;
constant float FBM_SCALE_DEFAULT = 1.2;
constant float TRANSITION_STAGGER_RANGE = 0.2;
constant float TRANSITION_INDIVIDUAL_DURATION = 0.5;

// Gradient colors
constant float4 DARK_MODE_LOW = float4(0.137, 0.180, 0.204, 1.0);
constant float4 DARK_MODE_HIGH = float4(0.680, 0.720, 0.751, 1.0);
constant float4 LIGHT_MODE_LOW = float4(0.361, 0.380, 0.400, 1.0);
constant float4 LIGHT_MODE_HIGH = float4(0.929, 0.965, 1.000, 1.0);

// Particle data structure
struct Particle {
    float2 position;
    float2 basePosition;
    float random;
    float amplitude;
    float fadeDelay;
    float transitionDelay;
};

// Shader parameters
struct ShaderUniforms {
    float time;
    float2 resolution;
    float aspectRatio;
    float blendFactor;
    float particleOpacity;
    float useGradient;
    float fadeProgress;
    float fadeDirection;
    float transitionProgress;
    float isTransitioning;
    float backgroundTransitionProgress;
    float gradientSeed;
    float transitioningToGradient;
    float oldGradientSeed;
    float transitioningGradients;
    float currentlyOnGradient;
    float darkMode;
    float3x3 uvTransformA;
    float3x3 uvTransformB;
    float particleCountSetting;
};

// Vertex output
struct VertexOut {
    float4 position [[position]];
    float pointSize [[point_size]];
    float2 uv01Center;
    float amplitude;
    float random;
    float fadeDelay;
    float transitionDelay;
};

// Noise functions
float randomParticle(float2 st) {
    return fract(sin(dot(st, float2(12.9898, 78.233))) * 43758.5453123);
}

float noiseParticle(float2 st) {
    float2 i = floor(st);
    float2 f = fract(st);
    float a = randomParticle(i);
    float b = randomParticle(i + float2(1.0, 0.0));
    float c = randomParticle(i + float2(0.0, 1.0));
    float d = randomParticle(i + float2(1.0, 1.0));
    float2 u = f * f * (3.0 - 2.0 * f);
    return mix(a, b, u.x) + (c - a) * u.y * (1.0 - u.x) + (d - b) * u.x * u.y;
}

float fbmParticle(float2 st, float scale) {
    float2 pos = st * scale;
    float value = 0.0;
    float amplitude = 0.5;
    float frequency = 1.0;
    value += amplitude * noiseParticle(pos * frequency);
    frequency *= 2.0; amplitude *= 0.5;
    value += amplitude * noiseParticle(pos * frequency);
    frequency *= 2.0; amplitude *= 0.5;
    value += amplitude * noiseParticle(pos * frequency);
    return value * 1.12;
}

float2 calculateFlowScale(float2 pos, float time, float scale, float timeSpeed, float offsetX, float offsetY, float fbmScale, float aspectRatio) {
    float ar = aspectRatio;
    float2 aspectScale = float2(max(ar, 1.0), max(1.0/ar, 1.0));
    float2 aspectPos = pos * aspectScale;
    float2 timeOffset = float2(time * timeSpeed, time * timeSpeed * 0.7) * 6.0;
    float2 scaledPos = aspectPos * NOISE_SCALE * scale + timeOffset;
    float angle = time * 0.1;
    float sr = sin(angle);
    float cr = cos(angle);
    float2x2 rot = float2x2(cr, -sr, sr, cr);
    scaledPos = rot * scaledPos;
    return float2(fbmParticle(scaledPos + float2(offsetX, offsetY), fbmScale) - 0.5,
                  fbmParticle(scaledPos + float2(offsetX + NOISE_OFFSET_1, offsetY), fbmScale) - 0.5);
}

float2 getFlowFieldParticle(float2 pos, float time, float aspectRatio) {
    float2 flow = float2(0.0);
    flow += calculateFlowScale(pos, time, LARGE_FLOW_SCALE, 0.5, 0.0, 0.0, FBM_SCALE_DEFAULT, aspectRatio) * LARGE_FLOW_WEIGHT;
    flow += calculateFlowScale(pos, time, MEDIUM_FLOW_SCALE, 0.8, NOISE_OFFSET_2, 0.0, FBM_SCALE_DEFAULT, aspectRatio) * MEDIUM_FLOW_WEIGHT;
    flow += calculateFlowScale(pos, time, SMALL_FLOW_SCALE, 1.2, NOISE_OFFSET_4, 0.0, FBM_SCALE_DEFAULT, aspectRatio) * SMALL_FLOW_WEIGHT;
    return flow;
}

float4 generateBlobbyGradient(float2 uv, float seed, constant ShaderUniforms& uniforms) {
    float2 zoomedUV = uv * GRADIENT_ZOOM;
    float2 offset = float2(sin(seed * 0.5), cos(seed * 0.7)) * 0.1;
    zoomedUV += offset;
    float noise = noiseParticle(zoomedUV * GRADIENT_NOISE_SCALE * 3.0 + float2(seed * 10.0));
    noise += noiseParticle(zoomedUV * GRADIENT_NOISE_SCALE * 7.0 + float2(seed * 20.0 + 100.0)) * 0.4;
    noise *= 0.71;
    float finalNoise = smoothstep(0.1, 0.9, noise);
    float4 colorLow = uniforms.darkMode > 0.5 ? DARK_MODE_LOW : LIGHT_MODE_LOW;
    float4 colorHigh = uniforms.darkMode > 0.5 ? DARK_MODE_HIGH : LIGHT_MODE_HIGH;
    return mix(colorLow, colorHigh, finalNoise);
}

float calculateTransitionNoise(float2 position, float aspectRatio) {
    float ar = aspectRatio;
    float2 aspectScale = float2(max(ar, 1.0), max(1.0/ar, 1.0));
    float2 aspectPos = position * aspectScale;
    float2 noisePos = aspectPos * TRANSITION_NOISE_SCALE + float2(TRANSITION_NOISE_OFFSET, TRANSITION_NOISE_OFFSET);
    return fbmParticle(noisePos, 1.0);
}

float calculateTransitionBlend(float delay, float progress, float individualDuration, float staggerRange, float transitionNoise) {
    float adjustedNoise = smoothstep(0.2, 0.8, transitionNoise);
    float startTime = adjustedNoise * staggerRange + 0.001;
    float endTime = min(startTime + individualDuration, 1.0);
    float adjustedProgress = saturate((progress - startTime) / (endTime - startTime));
    return progress >= 0.999 ? 1.0 : smoothstep(0.0, 1.0, adjustedProgress);
}

// Compute kernel to update particle positions
kernel void updateParticles(device Particle* particles [[buffer(0)]],
                           constant ShaderUniforms& uniforms [[buffer(1)]],
                           uint id [[thread_position_in_grid]],
                           constant uint& particleCount [[buffer(2)]]) {
    if (id >= particleCount) return;

    Particle particle = particles[id];
    float2 basePos = particle.basePosition;
    float time = uniforms.time * WAVE_SPEED;

    if (particle.transitionDelay == 0.0) {
        float ar = uniforms.aspectRatio;
        float2 aspectScale = float2(max(ar, 1.0), max(1.0/ar, 1.0));
        float2 aspectPos = basePos * aspectScale;
        float2 noisePos = aspectPos * TRANSITION_NOISE_SCALE + float2(TRANSITION_NOISE_OFFSET, TRANSITION_NOISE_OFFSET);
        float transitionNoise = fbmParticle(noisePos, 1.0);
        transitionNoise = smoothstep(0.2, 0.8, transitionNoise);
        particle.transitionDelay = transitionNoise * TRANSITION_STAGGER_RANGE + 0.001;
    }

    float2 flowField = getFlowFieldParticle(basePos, time, uniforms.aspectRatio);
    float edgeDistance = max(abs(basePos.x), abs(basePos.y));
    float randomOffset = (particle.random - 0.5) * 0.05;
    float displacementAttenuation = 1.0 - smoothstep(0.9 + randomOffset, 1.0 + randomOffset, edgeDistance);
    float2 displacement = flowField * WAVE_AMPLITUDE * displacementAttenuation;

    if (RANDOM_MOTION_AMPLITUDE > 0.01) {
        float seed1 = particle.random * RANDOM_SEED_1;
        float seed2 = particle.random * RANDOM_SEED_2;
        float s1 = sin(seed1 + time * 2.9);
        float c1 = cos(seed1 + time * 2.9);
        float s2 = sin(seed2 + time * 3.3);
        float c2 = cos(seed2 + time * 3.3);
        displacement += float2(0.7 * s1 + 0.3 * c1, 0.7 * s2 + 0.3 * c2) * RANDOM_MOTION_AMPLITUDE * WAVE_AMPLITUDE * displacementAttenuation;
    }

    particle.position = basePos + displacement;
    float rv = (particle.random - 0.5) * TAPER_RANDOM_VARIATION;
    float edgeFactor = 1.0 - smoothstep(EDGE_TAPER_START + rv, TAPER_END_OFFSET + rv, max(abs(particle.position.x), abs(particle.position.y)));
    particle.amplitude = edgeFactor;
    particles[id] = particle;
}

// Vertex shader for point sprites
vertex VertexOut particleVertex(uint vertexID [[vertex_id]],
                               device const Particle* particles [[buffer(0)]],
                               constant ShaderUniforms& uniforms [[buffer(1)]]) {
    VertexOut out;
    Particle particle = particles[vertexID];
    float2 p = particle.position;
    out.position = float4(p, 0.0, 1.0);

    float particleSize;
    if (uniforms.particleCountSetting < 0.5) {
        particleSize = PARTICLE_SIZE_LOW;
    } else if (uniforms.particleCountSetting < 1.5) {
        particleSize = PARTICLE_SIZE_MEDIUM;
    } else {
        particleSize = PARTICLE_SIZE_HIGH;
    }
    out.pointSize = particleSize;
    out.uv01Center = particle.basePosition * 0.5 + 0.5;
    out.amplitude = particle.amplitude;
    out.random = particle.random;
    out.fadeDelay = particle.fadeDelay;
    out.transitionDelay = particle.transitionDelay;
    return out;
}

// Fragment shader for particles
fragment half4 particleFragment(VertexOut in [[stage_in]],
                               float2 pointCoord [[point_coord]],
                               texture2d<half> texA [[texture(0)]],
                               texture2d<half> texB [[texture(1)]],
                               sampler s [[sampler(0)]],
                               constant ShaderUniforms& uniforms [[buffer(0)]]) {
    half2 pc = half2(pointCoord * 2.0 - 1.0);
    if (dot(pc, pc) > half(1.0)) discard_fragment();

    float2 uv01 = float2(in.uv01Center.x, 1.0 - in.uv01Center.y);
    half4 a = half4(texA.sample(s, (uniforms.uvTransformA * float3(uv01, 1.0)).xy));
    half4 b = half4(texB.sample(s, (uniforms.uvTransformB * float3(uv01, 1.0)).xy));

    float particleBlendFactor = uniforms.blendFactor;
    if (uniforms.isTransitioning > 0.5) {
        float startTime = in.transitionDelay;
        float endTime = min(startTime + TRANSITION_INDIVIDUAL_DURATION, 1.0);
        float t = saturate((uniforms.transitionProgress - startTime) / (endTime - startTime));
        particleBlendFactor = smoothstep(0.0, 1.0, t);
    }

    half bf = half(particleBlendFactor);
    half4 sourceColor = (uniforms.useGradient > 0.5)
        ? half4(generateBlobbyGradient(uv01, uniforms.gradientSeed, uniforms))
        : a;
    half4 particleColor;
    if (uniforms.isTransitioning > 0.5) {
        bool targetIsGradient = (uniforms.oldGradientSeed > 0.0) || (uniforms.transitioningToGradient > 0.5);
        half4 targetColor = targetIsGradient
            ? half4(generateBlobbyGradient(uv01, uniforms.gradientSeed, uniforms))
            : b;
        if (uniforms.oldGradientSeed > 0.0 || uniforms.useGradient > 0.5) {
            float srcSeed = uniforms.oldGradientSeed > 0.0 ? uniforms.oldGradientSeed : uniforms.gradientSeed;
            sourceColor = half4(generateBlobbyGradient(uv01, srcSeed, uniforms));
        }
        particleColor = mix(sourceColor, targetColor, bf);
    } else {
        particleColor = sourceColor;
    }

    if (PARTICLE_RANDOM_BRIGHTNESS > 0.0) {
        half brightnessAmount = half((in.random - 0.5) * 2.0 * PARTICLE_RANDOM_BRIGHTNESS);
        particleColor.rgb = mix(particleColor.rgb,
                                select(half3(0.0), half3(1.0), brightnessAmount > 0.0),
                                abs(brightnessAmount));
    }

    half dist = length(pc);
    half opacityFactor = half(smoothstep(0.0, PARTICLE_EDGE_FADE, in.amplitude));
    half finalAlpha = (half(1.0) - dist) * opacityFactor * half(uniforms.particleOpacity);
    return half4(particleColor.rgb * finalAlpha, finalAlpha);
}

// Background shaders
struct BackgroundVertexOut {
    float4 position [[position]];
    float2 uv01;
};

vertex BackgroundVertexOut backgroundVertex(uint vertexID [[vertex_id]],
                                           constant ShaderUniforms& uniforms [[buffer(0)]]) {
    BackgroundVertexOut out;
    float2 positions[4] = {
        float2(-1, -1), float2(1, -1), float2(-1, 1), float2(1, 1)
    };
    float2 texCoords[4] = {
        float2(0, 1), float2(1, 1), float2(0, 0), float2(1, 0)
    };
    out.position = float4(positions[vertexID], 0.0, 1.0);
    out.uv01 = texCoords[vertexID];
    return out;
}

fragment half4 backgroundFragment(BackgroundVertexOut in [[stage_in]],
                                 texture2d<half> texture1 [[texture(0)]],
                                 texture2d<half> texture2 [[texture(1)]],
                                 sampler s [[sampler(0)]],
                                 constant ShaderUniforms& uniforms [[buffer(0)]]) {
    half4 finalColor;
    if (uniforms.isTransitioning > 0.5) {
        float2 ndcPos = in.uv01 * 2.0 - 1.0;
        float transitionNoise = calculateTransitionNoise(ndcPos, uniforms.aspectRatio);
        float blendFactor = calculateTransitionBlend(0.0, uniforms.backgroundTransitionProgress,
                                                   TRANSITION_INDIVIDUAL_DURATION, TRANSITION_STAGGER_RANGE, transitionNoise);

        half4 sourceColor, targetColor;
        if (uniforms.oldGradientSeed > 0.0) {
            sourceColor = half4(generateBlobbyGradient(in.uv01, uniforms.oldGradientSeed, uniforms));
            targetColor = half4(generateBlobbyGradient(in.uv01, uniforms.gradientSeed, uniforms));
        } else if (uniforms.transitioningToGradient > 0.5) {
            sourceColor = half4(texture1.sample(s, (uniforms.uvTransformA * float3(in.uv01, 1.0)).xy));
            targetColor = half4(generateBlobbyGradient(in.uv01, uniforms.gradientSeed, uniforms));
        } else if (uniforms.currentlyOnGradient > 0.5) {
            sourceColor = half4(generateBlobbyGradient(in.uv01, uniforms.gradientSeed, uniforms));
            targetColor = texture2.get_width() > 0 ? half4(texture2.sample(s, (uniforms.uvTransformB * float3(in.uv01, 1.0)).xy)) : sourceColor;
        } else {
            sourceColor = half4(texture1.sample(s, (uniforms.uvTransformA * float3(in.uv01, 1.0)).xy));
            targetColor = half4(texture2.sample(s, (uniforms.uvTransformB * float3(in.uv01, 1.0)).xy));
        }
        finalColor = mix(sourceColor, targetColor, half(blendFactor));
    } else {
        finalColor = uniforms.useGradient > 0.5 ?
            half4(generateBlobbyGradient(in.uv01, uniforms.gradientSeed, uniforms)) :
            half4(texture1.sample(s, (uniforms.uvTransformA * float3(in.uv01, 1.0)).xy));
    }

    if (BACKGROUND_DARKNESS_DEFAULT > 0.0) {
        finalColor.rgb = mix(finalColor.rgb, half3(0.0), half(BACKGROUND_DARKNESS_DEFAULT));
    }
    return finalColor;
}
