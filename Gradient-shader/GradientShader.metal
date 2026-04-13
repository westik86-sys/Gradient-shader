#include <metal_stdlib>
using namespace metal;

struct VertexOut {
    float4 position [[position]];
    float2 uv;
};

struct GradientUniforms {
    float2 resolution;
    float2 touchPosition;
    float time;
    float effectTime;
    float cycleProgress;
    float touchActive;

    float radiusMin;
    float radiusMax;
    float thicknessMin;
    float thicknessMax;

    float introStart;
    float introEnd;
    float expandStart;
    float expandEnd;
    float fadeStart;
    float fadeEnd;

    float stripeAngleDeg;
    float stripeWaveFrequency;
    float stripeDensity;
    float refractMain;
    float refractJitter;
    float microShift;

    float prismBase;
    float prismHighlight;
    float prismShadow;
    float shadowStripeFrequency;
    float shadowStripeStrength;
};

float hash21(float2 p) {
    p = fract(p * float2(123.34, 456.21));
    p += dot(p, p + 45.32);
    return fract(p.x * p.y);
}

float2 rotate2D(float2 p, float angle) {
    float s = sin(angle);
    float c = cos(angle);
    return float2(c * p.x - s * p.y, s * p.x + c * p.y);
}

float easeInOut(float x) {
    return x * x * (3.0 - 2.0 * x);
}

float ringBand(float2 p, float radius, float thickness) {
    float d = abs(length(p) - radius);
    return smoothstep(thickness, thickness * 0.20, d);
}

vertex VertexOut gradientVertex(uint vertexID [[vertex_id]]) {
    constexpr float2 positions[4] = {
        float2(-1.0, -1.0),
        float2( 1.0, -1.0),
        float2(-1.0,  1.0),
        float2( 1.0,  1.0)
    };

    constexpr float2 uvs[4] = {
        float2(0.0, 0.0),
        float2(1.0, 0.0),
        float2(0.0, 1.0),
        float2(1.0, 1.0)
    };

    VertexOut out;
    out.position = float4(positions[vertexID], 0.0, 1.0);
    out.uv = uvs[vertexID];
    return out;
}

fragment float4 gradientFragment(VertexOut in [[stage_in]],
                                 constant GradientUniforms& u [[buffer(0)]]) {
    float2 uv = in.uv;
    float aspect = u.resolution.x / max(u.resolution.y, 1.0);

    float2 centeredP = uv - 0.5;
    centeredP.x *= aspect;

    float2 p = uv - u.touchPosition;
    p.x *= aspect;

    float t = u.effectTime;
    float backgroundTime = u.time;
    float phase = u.cycleProgress;

    float intro = smoothstep(u.introStart, u.introEnd, phase);
    float expand = easeInOut(smoothstep(0.0, u.expandEnd, phase));
    float fadeOut = 1.0 - smoothstep(u.fadeStart, u.fadeEnd, phase);
    float pulse = 0.94 + 0.06 * sin(t * 1.7);

    float radius = mix(0.0, u.radiusMax, expand);
    float thickness = mix(0.012, u.thicknessMax, expand);

    float stripeAngle = u.stripeAngleDeg * 0.01745329251;
    float2 diagonal = rotate2D(p, stripeAngle);
    float2 backgroundDiagonal = rotate2D(centeredP, stripeAngle);
    float stripeWave = 0.5 + 0.5 * sin(diagonal.x * u.stripeWaveFrequency - t * 0.9);
    float stripeMask = 0.20 + 0.80 * pow(stripeWave, 4.0);

    float stripeCells = diagonal.x * u.stripeDensity;
    float stripeIndex = floor(stripeCells);
    float stripePhase = fract(stripeCells);
    float stripeCenter = 1.0 - abs(stripePhase * 2.0 - 1.0);

    float edgeFeather = pow(stripeCenter, 1.25);
    float prismHighlight = smoothstep(0.03, 0.20, stripePhase) * (1.0 - smoothstep(0.20, 0.38, stripePhase));
    float prismShadow = smoothstep(0.36, 0.84, stripePhase) * (1.0 - smoothstep(0.84, 0.98, stripePhase));
    float prismModulation = u.prismBase + prismHighlight * u.prismHighlight - prismShadow * u.prismShadow;

    float parity = fmod(stripeIndex, 2.0);
    float alternator = mix(-1.0, 1.0, parity);
    float jitter = (hash21(float2(stripeIndex, 6.17)) - 0.5) * 2.0;
    float refractAmount = (u.refractMain * alternator + u.refractJitter * jitter) * edgeFeather;

    float2 stripeNormal = normalize(float2(cos(stripeAngle), -sin(stripeAngle)));
    float2 stripeTangent = float2(stripeNormal.y, -stripeNormal.x);

    float3 ringAccum = float3(0.0);
    float bandAccum = 0.0;
    float2 flowDir = normalize(float2(0.80, -0.60));

    for (int i = 0; i < 7; ++i) {
        float shift = float(i) * 0.042;
        float microShift = sin(t * 0.7 + stripeIndex * 0.11 + float(i) * 0.6) * u.microShift;
        float2 refractedP = p + stripeNormal * (refractAmount * (1.0 + float(i) * 0.08));
        refractedP += stripeTangent * microShift * edgeFeather;
        float2 pp = refractedP + flowDir * shift;
        float band = ringBand(pp, radius, thickness);
        float attenuation = pow(0.83, float(i));
        float grad = clamp(0.5 + 0.5 * dot(normalize(pp + 1e-4), normalize(float2(-0.9, 0.7))), 0.0, 1.0);

        float3 warm = float3(1.20, 0.52, 0.24);
        float3 cool = float3(0.28, 0.66, 1.25);
        float3 ringColor = mix(warm, cool, grad);

        ringAccum += ringColor * band * attenuation;
        bandAccum += band * attenuation;
    }

    float2 scanOffset = float2(0.0, sin(diagonal.x * 8.0 + t * 0.6) * 0.018);
    float scan = ringBand(p + scanOffset, radius, thickness * 0.85) * 0.35;
    bandAccum += scan;
    ringAccum += float3(0.92, 0.95, 1.18) * scan;

    float centerDarkMask = smoothstep(0.03, 0.56, length(p));
    float ringIntensity = bandAccum * stripeMask * prismModulation * centerDarkMask * intro * fadeOut * pulse;

    float vignette = smoothstep(1.28, 0.10, length(centeredP));
    float3 background = float3(0.015, 0.020, 0.040) + float3(0.012, 0.018, 0.040) * vignette;

    float shadowStripes = 0.38 + u.shadowStripeStrength * pow(0.5 + 0.5 * sin(backgroundDiagonal.x * u.shadowStripeFrequency), 2.0);
    background *= shadowStripes;

    float grain = (hash21(uv * u.resolution.xy + backgroundTime * 60.0) - 0.5) * 0.018;
    background += grain;

    float3 color = background;
    color += ringAccum * ringIntensity * u.touchActive;

    float glow = pow(clamp(bandAccum, 0.0, 1.0), 1.35) * 0.26 * intro * fadeOut * u.touchActive;
    color += float3(0.20, 0.30, 0.60) * glow;

    return float4(saturate(color), 1.0);
}
