// TouchDesigner 2023.11880 (macOS Apple Silicon Metal)
// 2-Buffer GLSL Multi TOP Fragment Shader: /audio_visualizer/room_scan/room_pulse_shader
//
// Inputs:
//   sTD2DInputs[0] : room_fit (512x512 RGBA32F) — centered & upright room XYZ + active alpha (0/1)
//   sTD2DInputs[1] : room_col_mult (512x512 RGBA16F) — white grainy LiDAR base color & opacity
//
// Outputs:
//   location 0 (fragPos) -> room_pos_out (displaced 3D XYZ + active mask)
//   location 1 (fragCol) -> renderselectTOP(index=1) -> room_col_out (illuminated LiDAR color & alpha)

uniform vec4 uAudio1;     // x=bass, y=synth, z=synth_phase, w=sharp
uniform vec4 uAudio2;     // x=sharp_spike, y=pulse_radius, z=displace, w=time (me.time.seconds)
uniform vec4 uBlobCenter; // xyz=fluid blob wandering center, w=room_opacity

layout(location = 0) out vec4 fragPos;
layout(location = 1) out vec4 fragCol;

// Fast deterministic 3D hash & smooth value noise (100% Metal-safe)
float hash31(vec3 p) {
    p = fract(p * 0.1031);
    p += dot(p, p.yzx + 33.33);
    return fract((p.x + p.y) * p.z);
}

vec3 hash33(vec3 p) {
    p = fract(p * vec3(0.1031, 0.1030, 0.0973));
    p += dot(p, p.yxz + 33.33);
    return fract((p.xxy + p.yxx) * p.zyx) * 2.0 - 1.0;
}

float noise3d(vec3 p) {
    vec3 i = floor(p);
    vec3 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);

    float n000 = hash31(i + vec3(0.0, 0.0, 0.0));
    float n100 = hash31(i + vec3(1.0, 0.0, 0.0));
    float n010 = hash31(i + vec3(0.0, 1.0, 0.0));
    float n110 = hash31(i + vec3(1.0, 1.0, 0.0));
    float n001 = hash31(i + vec3(0.0, 0.0, 1.0));
    float n101 = hash31(i + vec3(1.0, 0.0, 1.0));
    float n011 = hash31(i + vec3(0.0, 1.0, 1.0));
    float n111 = hash31(i + vec3(1.0, 1.0, 1.0));

    float nx00 = mix(n000, n100, f.x);
    float nx10 = mix(n010, n110, f.x);
    float nx01 = mix(n001, n101, f.x);
    float nx11 = mix(n011, n111, f.x);
    float nxy0 = mix(nx00, nx10, f.y);
    float nxy1 = mix(nx01, nx11, f.y);
    return mix(nxy0, nxy1, f.z);
}

void main() {
    vec4 p = texture(sTD2DInputs[0], vUV.st);
    vec4 baseCol = texture(sTD2DInputs[1], vUV.st);

    if (p.a < 0.5) {
        fragPos = vec4(0.0);
        fragCol = vec4(0.0);
        return;
    }

    float bass = uAudio1.x;
    float synth = uAudio1.y;
    float phase = uAudio1.z;
    float sharp = uAudio1.w;
    float sharpSpike = uAudio2.x;
    float pulseRadius = max(uAudio2.y, 0.5);
    float displaceAmt = uAudio2.z;
    float t = uAudio2.w;

    // 3D radial vector & Euclidean distance from the live wandering central blob
    vec3 rel = p.xyz - uBlobCenter.xyz;
    float dist = length(rel);
    vec3 dir = rel / max(dist, 0.0001);

    // Cleanly fade extreme stray Kinect depth reflections beyond room perimeter
    float roomMask = smoothstep(5.8, 4.2, dist);

    // Non-uniform spatial + fine-grain reactivity mask so distant walls/pockets react unevenly
    float spatialPatch = noise3d(p.xyz * 0.72 + vec3(0.0, phase * 0.14, t * 0.05));
    float fineGrain = hash31(floor(p.xyz * 65.0));
    float nonUniform = mix(0.22, 1.55, clamp(spatialPatch * 0.72 + fineGrain * 0.45, 0.0, 1.0));

    // Organically warped radial coordinate (fluid wave front instead of rigid geometric ring)
    float warpN = noise3d(p.xyz * 0.95 + vec3(phase * 0.11, -phase * 0.08, t * 0.09));
    float rWarped = dist + (warpN - 0.5) * 0.95;

    // Primary & secondary expanding spherical shockwaves driven by synth flow phase
    float waveFront1 = fract(phase * 0.14) * pulseRadius;
    float waveFront2 = fract(phase * 0.14 + 0.52) * pulseRadius;
    float wWidth = 0.52 + synth * 0.35;

    float crest1 = exp(-pow((rWarped - waveFront1) / wWidth, 2.0));
    float crest2 = exp(-pow((rWarped - waveFront2) / (wWidth * 1.25), 2.0)) * 0.55;
    float coreGlow = exp(-dist * 0.55) * (0.28 + synth * 0.55 + bass * 0.45);

    float audioEnergy = clamp(0.22 + synth * 0.85 + bass * 0.65, 0.0, 1.8);
    float wave = clamp((crest1 + crest2) * audioEnergy * nonUniform, 0.0, 1.8);

    // Outward radial shockwave displacement + crisp localized sharp-tone micro-jitter
    vec3 radialPush = dir * wave * displaceAmt;

    float sharpPocket = smoothstep(0.38, 0.82, noise3d(p.xyz * 1.65 + vec3(t * 0.6, 0.0, -t * 0.4)));
    vec3 jitterDir = hash33(p.xyz * 19.0 + vec3(floor(t * 24.0)));
    vec3 sharpJitter = jitterDir * (sharpSpike * 0.11 + sharp * 0.018) * sharpPocket * (0.4 + wave * 0.9);

    vec3 outPos = p.xyz + radialPush + sharpJitter;

    // Crisp white LiDAR base + surging white luminance as the shockwave sweeps across the room
    float lumBoost = 0.85 + wave * 1.15 + coreGlow * 0.50 + sharpSpike * sharpPocket * 0.95;
    vec3 waveWhite = baseCol.rgb * lumBoost;
    vec3 sharpSheen = vec3(0.76, 0.90, 1.00) * (sharpSpike * sharpPocket * (0.35 + crest1 * 0.85));
    vec3 finalRgb = waveWhite + sharpSheen;

    float finalAlpha = clamp(baseCol.a * (0.60 + wave * 0.90 + coreGlow * 0.35 + sharpSpike * sharpPocket * 0.65), 0.0, 0.85) * roomMask;

    fragPos = TDOutputSwizzle(vec4(outPos, p.a * step(0.01, roomMask)));
    fragCol = TDOutputSwizzle(vec4(finalRgb, finalAlpha));
}
