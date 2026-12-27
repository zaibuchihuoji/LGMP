(function () {
  "use strict";

  // ==================== Full-Screen Triangle Vertex Shader (GLSL ES 3.00) ====================
  var VS_FULLSCREEN = [
    "#version 300 es",
    "precision highp float;",
    "out vec2 vUv;",
    "void main() {",
    "  float x = float((gl_VertexID & 1) << 2) - 1.0;",
    "  float y = float((gl_VertexID & 2) << 1) - 1.0;",
    "  vUv = vec2(x, y) * 0.5 + 0.5;",
    "  gl_Position = vec4(x, y, 0.0, 1.0);",
    "}"
  ].join("\n");

  // ==================== PASS 1: Apple Music Full-Screen 3-Layer Domain-Warped Fluid Curl Cover-Ink Mesh ====================
  // 100% ZERO glass/plastic reflections, ZERO shadow triangles, ZERO text corona ghosts, ZERO particles (dustCount = 0), ZERO circles!
  // Full-Canvas (100vw x 100vh) Pure Matte Velvet Colored-Ink Fluid Swirl faithful to the album cover's multi-zone palette:
  //   - Verse (uClimax < 0.28): Rich cinema twilight across the full screen (bright ink streams luma ~0.13..0.19, velvet dark valleys ~0.025..0.05,
  //     eliminating any 75% dead-black void!).
  //   - Groove (uKick / uSnare / uFFT): Monotonic uFluidPhase vortex acceleration + warm cover pigment bloom on uKick; upper oblique aurora
  //     diffused ribbon awakened by uSnare & vocal harmonics.
  //   - Chorus (uClimax > 0.45): Full 100vw x 100vh multi-zone cover fluid canopy blossoms (bright plumes luma ~0.30..0.43, dark cover valleys
  //     ~0.065..0.105 preserving > 6:1 crisp contrast for white, tint & stamp typography!).
  var FS_MV_CINEMA = [
    "#version 300 es",
    "precision highp float;",
    "in vec2 vUv;",
    "out vec4 fragColor;",
    "uniform vec2 uRes;",
    "uniform float uTime;",
    "uniform float uPhase;",
    "uniform float uFluidPhase;", // Monotonic audio-accelerated fluid vortex phase (surges forward on uKick & chorus!)
    "uniform float uCamZ;",
    "uniform float uCamVelZ;",
    "uniform vec4 uCamPose;", // (camX, camY, camZ, rollRad) unbounded AE infinite-canvas pose & 90-deg pivot roll
    "uniform vec3 uCamVel;",
    "uniform float uBass;",
    "uniform float uMid;",
    "uniform float uHigh;",
    "uniform float uRms;",
    "uniform float uBeat;",
    "uniform float uKick;",
    "uniform float uSnare;",
    "uniform float uClimax;",
    "uniform float uLineFlash;",
    "uniform vec4 uWaves;", // (tidePos, leftWavePos, rightWavePos, sloshPos)
    "uniform vec2 uMouse;",
    "uniform vec2 uFocusUv;",
    "uniform float uPlay;",
    "uniform float uVocalEnv;",
    "uniform vec4 uWakeTrail;",
    "uniform vec4 uRipple;",
    "uniform float uHasCover;",
    "uniform vec4 uSceneWeights;", // 4-Act director weights: x=eclipse/intimate, y=portal/bridge, z=shutter/groove, w=supernova/chorus
    "uniform vec3 uCol0;",     // Primary dominant cover pigment
    "uniform vec3 uCol1;",     // Secondary polychromatic cover pigment (or analogous nuance on single-hue covers)
    "uniform vec3 uCol2;",     // Luminous highlight pigment from cover
    "uniform vec3 uColDeep;",  // Deep shadow pigment from cover
    "uniform sampler2D uBlurCoverTex;",
    "uniform sampler2D uFFT;",
    "",
    "struct SpectralEnergy {",
    "  float subBass;",
    "  float punchBass;",
    "  float warmMid;",
    "  float vocalCore;",
    "  float airHigh;",
    "};",
    "",
    "float hash12(vec2 p) {",
    "  vec3 p3 = fract(vec3(p.xyx) * 0.1031);",
    "  p3 += dot(p3, p3.yzx + 33.33);",
    "  return fract((p3.x + p3.y) * p3.z);",
    "}",
    "",
    "mat2 rot2(float a) {",
    "  float c = cos(a), s = sin(a);",
    "  return mat2(c, -s, s, c);",
    "}",
    "",
    "float sqr(float v) {",
    "  return v * v;",
    "}",
    "",
    "// C2-quintic smooth 2D gradient noise -> silky organic fluid turbulence with ZERO grid lines or plastic creases",
    "vec2 hash22(vec2 p) {",
    "  vec3 p3 = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));",
    "  p3 += dot(p3, p3.yzx + 33.33);",
    "  return fract((p3.xx + p3.yz) * p3.zy) * 2.0 - 1.0;",
    "}",
    "",
    "float gradNoise2(vec2 p) {",
    "  vec2 i = floor(p);",
    "  vec2 f = fract(p);",
    "  vec2 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);",
    "  float n00 = dot(hash22(i + vec2(0.0, 0.0)), f - vec2(0.0, 0.0));",
    "  float n10 = dot(hash22(i + vec2(1.0, 0.0)), f - vec2(1.0, 0.0));",
    "  float n01 = dot(hash22(i + vec2(0.0, 1.0)), f - vec2(0.0, 1.0));",
    "  float n11 = dot(hash22(i + vec2(1.0, 1.0)), f - vec2(1.0, 1.0));",
    "  return mix(mix(n00, n10, u.x), mix(n01, n11, u.x), u.y);",
    "}",
    "",
    "float fbmVelvet2(vec2 p) {",
    "  float v = 0.64 * gradNoise2(p);",
    "  v += 0.36 * gradNoise2(rot2(0.62) * p * 1.92 + vec2(2.7, -1.9));",
    "  return v;",
    "}",
    "",
    "// C-Infinity seamless mirror-fold mapping R^2 -> [0.07, 0.93]^2: zero texture edge clamping under infinite AE canvas travel!",
    "vec2 seamlessCoverUv(vec2 phaseCoord) {",
    "  return vec2(0.50) + vec2(0.43) * sin(phaseCoord);",
    "}",
    "",
    "// Smooth 3-tap octave energy sampler from real-time 256-bin uFFT (TEXTURE2, y=0.25)",
    "float sampleFftSubBand(float uCenter, float uSpan, float peakMix) {",
    "  vec2 s0 = textureLod(uFFT, vec2(clamp(uCenter - uSpan, 0.004, 0.996), 0.25), 0.0).rg;",
    "  vec2 s1 = textureLod(uFFT, vec2(clamp(uCenter,         0.004, 0.996), 0.25), 0.0).rg;",
    "  vec2 s2 = textureLod(uFFT, vec2(clamp(uCenter + uSpan, 0.004, 0.996), 0.25), 0.0).rg;",
    "  vec2 avg = s0 * 0.25 + s1 * 0.50 + s2 * 0.25;",
    "  return clamp(mix(avg.x, avg.y, peakMix), 0.0, 1.0);",
    "}",
    "",
    "SpectralEnergy evalSpectralEnergy() {",
    "  SpectralEnergy se;",
    "  float bSub   = sampleFftSubBand(0.022, 0.012, 0.24);",
    "  float bPunch = sampleFftSubBand(0.068, 0.022, 0.28);",
    "  float bWarm  = sampleFftSubBand(0.155, 0.036, 0.24);",
    "  float bVocal = sampleFftSubBand(0.285, 0.052, 0.26);",
    "  float bAir   = sampleFftSubBand(0.520, 0.080, 0.30);",
    "  se.subBass   = max(bSub, uBass * 0.74);",
    "  se.punchBass = max(bPunch, (uBass * 0.75 + uKick * 0.25) * 0.76);",
    "  se.warmMid   = max(bWarm, mix(uBass, uMid, 0.52) * 0.72);",
    "  se.vocalCore = max(bVocal, (uMid * 0.72 + clamp(uVocalEnv, 0.0, 1.2) * 0.28) * 0.74);",
    "  se.airHigh   = max(bAir, (uHigh * 0.78 + uSnare * 0.22) * 0.70);",
    "  return se;",
    "}",
    "",
    "// Screen-proportioned parallax space (keeps 16:10 stage balance invariant under 90/180/270-deg pivots)",
    "vec2 projectScreenSpace(vec2 uv, float aspect, float depthWeight, float kickZoom) {",
    "  float zoom = clamp(1.0 - uCamPose.z * (depthWeight * 0.40) - kickZoom, 0.78, 1.28);",
    "  vec2 orbitalShift = vec2(",
    "    -sin(uCamPose.x * 0.80 + uCamPose.w * 0.45) * (0.15 * depthWeight) - uMouse.x * (0.022 * depthWeight),",
    "    -sin(uCamPose.y * 0.80 - uCamPose.w * 0.45) * (0.12 * depthWeight) + uMouse.y * (0.018 * depthWeight)",
    "  );",
    "  return (uv - 0.5 + orbitalShift) * vec2(aspect, 1.0) * zoom;",
    "}",
    "",
    "// Deep-space rotational & translational parallax frame for fluid ink curl currents",
    "vec2 projectFluidParallax(vec2 uv, float aspect, float depthWeight, float kickZoom) {",
    "  vec2 scr = projectScreenSpace(uv, aspect, depthWeight, kickZoom);",
    "  return rot2(-uCamPose.w * (0.30 + depthWeight * 0.34)) * scr;",
    "}",
    "",
    "// Normalize cover pigment into high-purity matte velvet cinema ink (preserves hue purity, zero gray/muddy wash)",
    "vec3 normalizeVelvetInk(vec3 rawCov, float chromaFactor, float satPulse, vec3 anchorCol) {",
    "  vec3 baseMix = mix(anchorCol, rawCov, 0.28);",
    "  float cLum = dot(baseMix, vec3(0.299, 0.587, 0.114));",
    "  float targetCap = mix(0.22, 0.68, chromaFactor);",
    "  vec3 scaled = baseMix * (min(max(cLum, 0.10), targetCap) / max(0.045, cLum));",
    "  vec3 monoVelvet = pow(clamp(scaled / max(0.02, targetCap), vec3(0.0001), vec3(1.0)), vec3(1.22)) * targetCap;",
    "  float boostSat = 1.42 + satPulse * 0.30;",
    "  vec3 chromaVelvet = clamp(mix(vec3(dot(scaled, vec3(0.299, 0.587, 0.114))), scaled, boostSat), vec3(0.0), vec3(1.0));",
    "  return mix(monoVelvet, chromaVelvet, chromaFactor);",
    "}",
    "",
    "vec3 acesFilm(vec3 x) {",
    "  return clamp((x * (2.51 * x + 0.03)) / (x * (2.43 * x + 0.59) + 0.14), 0.0, 1.0);",
    "}",
    "",
    "vec3 evalStageBackground(vec2 uv, float aspect) {",
    "  // ==================== APPLE MUSIC SING STYLE ULTRA-SMOOTH COVER ATMOSPHERE ====================",
    "  // 100% ZERO writhing shapes, ZERO fbm/curl blobs, ZERO abs(sin) worms, ZERO radial tentacles, ZERO audio UV warping!",
    "  // Spatial drift runs ONLY on ultra-calm constant time (slowT ~ 0.065 rad/s); rhythm & chorus drive ONLY cinema light intensity & bloom!",
    "  float chorusDrive = smoothstep(0.18, 0.68, uClimax);",
    "  float actAurora   = clamp(max(uSceneWeights.w * 0.85, chorusDrive), 0.0, 1.0);",
    "",
    "  vec3 palMixCheck = max(uCol0, uCol1);",
    "  float palMax = max(palMixCheck.r, max(palMixCheck.g, palMixCheck.b));",
    "  float palMin = min(min(uCol0.r, uCol1.r), min(min(uCol0.g, uCol1.g), min(uCol0.b, uCol1.b)));",
    "  float palSat = (palMax - palMin) / max(0.04, palMax);",
    "  float chromaFactor = smoothstep(0.14, 0.44, palSat);",
    "  float monoGain = mix(0.50, 1.0, chromaFactor);",
    "",
    "  SpectralEnergy se = evalSpectralEnergy();",
    "  // Pure lighting breath (NEVER moves or warps coordinates!)",
    "  float rhythmGlow = uKick * 0.24 + se.subBass * 0.12 + se.warmMid * 0.08;",
    "  float satPulse   = clamp(uKick * 0.35 + actAurora * 0.35, 0.0, 0.85);",
    "",
    "  // Ultra-slow, silky-calm orbital clock (~95 seconds per full cycle — zero twitching or squirming!)",
    "  float slowT = uTime * (0.038 + 0.026 * clamp(uPlay, 0.0, 1.0));",
    "  vec2 camShift = vec2(-uCamPose.x * 0.045 - uMouse.x * 0.014, -uCamPose.y * 0.040 + uMouse.y * 0.012);",
    "  vec2 p = (uv - 0.5 + camShift) * vec2(aspect, 1.0);",
    "",
    "  // Deep Velvet Cinema Base (~0.014..0.030 post-ACES -> clean luxury dark contrast)",
    "  vec3 deepBase = vec3(0.007, 0.009, 0.015)",
    "                + mix(uColDeep, uCol1 * 0.24, 0.28 * chromaFactor) * mix(0.030, 0.055 + actAurora * 0.035, chromaFactor);",
    "  vec3 col = deepBase;",
    "",
    "  // Sample ultra-blurred cover quadrants along slow circular macro orbits (broad 1000px+ gradients, zero recognizable shapes)",
    "  vec3 covNW = uCol0;",
    "  vec3 covSE = uCol1;",
    "  vec3 covNE = mix(uCol0, uCol2, 0.45);",
    "  if (uHasCover > 0.5) {",
    "    vec2 baseUv = clamp(uv + camShift * 0.6, vec2(0.06), vec2(0.94));",
    "    vec2 uv1 = seamlessCoverUv((baseUv - 0.5) * 1.15 + vec2(cos(slowT) * 0.42 - 0.45, sin(slowT * 0.85) * 0.42 + 0.35));",
    "    vec2 uv2 = seamlessCoverUv((baseUv - 0.5) * 1.10 + vec2(sin(-slowT * 0.78) * 0.44 + 0.48, cos(-slowT * 0.92) * 0.40 - 0.38));",
    "    vec2 uv3 = seamlessCoverUv((baseUv - 0.5) * 0.95 + vec2(cos(slowT * 0.64 + 1.7) * 0.36 + 0.25, sin(slowT * 0.72 + 1.1) * 0.36 + 0.42));",
    "    covNW = textureLod(uBlurCoverTex, uv1, 0.0).rgb;",
    "    covSE = textureLod(uBlurCoverTex, uv2, 0.0).rgb;",
    "    covNE = textureLod(uBlurCoverTex, uv3, 0.0).rgb;",
    "  }",
    "  vec3 toneA = normalizeVelvetInk(covNW, chromaFactor, satPulse, uCol0);",
    "  vec3 toneB = normalizeVelvetInk(covSE, chromaFactor, satPulse, uCol1);",
    "  vec3 toneHi = normalizeVelvetInk(covNE, chromaFactor, satPulse, mix(mix(uCol0, uCol1, 0.38), uCol2, 0.52));",
    "",
    "  // 3 Huge, Soft, Non-Overlapping Macro Light Fields (Gaussian radius ~ 0.95..1.25 of screen height -> buttery gradient wash!)",
    "  vec2 cA = vec2(-0.46 * aspect + cos(slowT * 0.90) * 0.22 * aspect,  0.26 + sin(slowT * 0.76) * 0.16);",
    "  vec2 cB = vec2( 0.48 * aspect + sin(slowT * 0.82) * 0.22 * aspect, -0.24 + cos(slowT * 0.70) * 0.16);",
    "  vec2 cH = vec2( sin(slowT * 0.58 + 0.9) * 0.34 * aspect,            0.34 + cos(slowT * 0.52) * 0.12);",
    "",
    "  float fieldA = exp(-dot(p - cA, p - cA) * (1.05 - actAurora * 0.18));",
    "  float fieldB = exp(-dot(p - cB, p - cB) * (1.05 - actAurora * 0.18));",
    "  float fieldH = exp(-dot(p - cH, p - cH) * (1.35 - actAurora * 0.28));",
    "",
    "  // Pure Cinema Exposure & Chorus Bloom (intensity breathes smoothly with rhythm & chorus; geometry stays serenely still!)",
    "  float gainA = (0.24 + rhythmGlow * 0.38 + actAurora * 0.16) * monoGain;",
    "  float gainB = (0.23 + rhythmGlow * 0.34 + se.vocalCore * 0.08 + actAurora * 0.16) * monoGain;",
    "  float gainH = (0.07 + uSnare * 0.12 + se.vocalCore * 0.09 + actAurora * 0.22) * monoGain;",
    "",
    "  col += toneA * (fieldA * gainA);",
    "  col += toneB * (fieldB * gainB);",
    "  col += toneHi * (fieldH * gainH);",
    "",
    "  // Center Typography Contrast Cushion",
    "  vec2 moatVec = (uv - vec2(0.50, 0.50)) * vec2(0.88, 1.20);",
    "  float centerPocket = smoothstep(0.05, 0.58, length(moatVec));",
    "  col = deepBase + (col - deepBase) * mix(0.74, 1.0, centerPocket);",
    "",
    "  // C1-Continuous Matte Velvet Highlight Roll-Off (rich saturation, never harsh or washed out)",
    "  float shoulderKnee = mix(0.105, 0.255, chromaFactor);",
    "  float shoulderHeadroom = mix(0.042, 0.108, chromaFactor);",
    "  float peakLum = dot(col, vec3(0.299, 0.587, 0.114));",
    "  if (peakLum > shoulderKnee) {",
    "    float excess = peakLum - shoulderKnee;",
    "    float targetLum = shoulderKnee + shoulderHeadroom * (1.0 - exp(-excess / max(0.02, shoulderHeadroom)));",
    "    col *= (targetLum / peakLum);",
    "  }",
    "",
    "  // Soft Cinema Edge Vignette (opens gently on chorus & bass hits)",
    "  float vigInner = mix(0.50, 0.78, clamp(actAurora + uKick * 0.18, 0.0, 1.0));",
    "  float vigFloor = mix(0.46, 0.72, actAurora);",
    "  float vig = 1.0 - smoothstep(vigInner, 1.52, length((uv - 0.5) * vec2(1.04, 1.14)));",
    "  col = mix(deepBase * 0.76, col, mix(vigFloor, 1.0, vig));",
    "  return col;",
    "}",
    "",
    "void main() {",
    "  vec2 stageUv = vUv;",
    "  float aspect = uRes.x / max(1.0, uRes.y);",
    "",
    "  // Pure Seamless Apple Music 4-Quadrant Blurred-Cover Velvet Stage (ZERO bitmap text ghosts, ZERO shadow triangles!)",
    "  vec3 bgLinear = evalStageBackground(stageUv, aspect);",
    "  vec3 mapped = acesFilm(bgLinear);",
    "",
    "  // Subtle full-screen cover-hue breath on major beat transition (ZERO localized circles or streaks)",
    "  if (uRipple.w > 0.005 && uRipple.z < 0.62) {",
    "    float tBreath = clamp(uRipple.z / 0.60, 0.0, 1.0);",
    "    float breathEnv = smoothstep(0.0, 0.08, tBreath) * pow(max(0.0001, 1.0 - tBreath), 1.85) * uRipple.w;",
    "    vec3 ambientWash = mix(uColDeep, uCol0, 0.55) * (breathEnv * 0.020 * (1.0 - vUv.y * 0.50));",
    "    mapped = 1.0 - (1.0 - mapped) * exp(-ambientWash);",
    "  }",
    "",
    "  float dither = (hash12(gl_FragCoord.xy + fract(uTime * 0.73)) + hash12(gl_FragCoord.yx + fract(uTime * 1.31)) - 1.0) / 160.0;",
    "  fragColor = vec4(max(vec3(0.0), mapped + dither), 1.0);",
    "}"
  ].join("\n");

  // ==================== PASS 2: 16 Ultra-Soft Borderless Cinema Air Bokeh Wash (ZERO small white dots/grain!) ====================
  var VS_MV_DUST = [
    "#version 300 es",
    "precision highp float;",
    "uniform vec2 uRes;",
    "uniform float uPhase;",
    "uniform float uCamZ;",
    "uniform vec4 uCamPose;",
    "uniform vec3 uCamVel;",
    "uniform float uPlay;",
    "uniform float uHigh;",
    "uniform float uKick;",
    "uniform float uClimax;",
    "uniform vec4 uWaves;",
    "uniform vec2 uMouse;",
    "uniform vec2 uFocusUv;",
    "uniform vec3 uCol0;",
    "uniform vec3 uCol1;",
    "uniform vec3 uCol2;",
    "out vec3 vColor;",
    "out float vAlpha;",
    "",
    "vec3 hash31(float p) {",
    "  vec3 p3 = fract(vec3(p) * vec3(0.1031, 0.1030, 0.0973));",
    "  p3 += dot(p3, p3.yzx + 33.33);",
    "  return fract((p3.xxy + p3.yzz) * p3.zyx);",
    "}",
    "",
    "void main() {",
    "  float fid = float(gl_VertexID);",
    "  vec3 h0 = hash31(fid * 2.17 + 11.3);",
    "  vec3 h1 = hash31(fid * 3.71 + 29.7);",
    "",
    "  float aspect = uRes.x / max(1.0, uRes.y);",
    "  float dpr = clamp(uRes.y / 900.0, 0.9, 2.0);",
    "  const float FOV = 2.0;",
    "",
    "  // 16 large-aperture ambient air wash orbs stratified gently in 3D space (ZERO 1..6px small particle dots!)",
    "  float zRel = fract(h0.z - uCamZ * (0.020 + h1.z * 0.016) - uCamPose.z * 0.42);",
    "  float zCam = 0.78 + zRel * 1.72;",
    "  float spanX = 2.9 * aspect;",
    "  float spanY = 2.4;",
    "  float riseSpeed = 0.008 + h1.y * 0.012;",
    "",
    "  float baseX = (h0.x - 0.5) * spanX + sin(uPhase * (0.12 + h1.x * 0.08) + fid * 0.63) * 0.16 + uWaves.w * 0.10;",
    "  float baseY = (fract(h0.y + uPhase * riseSpeed) - 0.5) * spanY;",
    "",
    "  vec2 camWorldShift = vec2(uCamPose.x * 2.0 * aspect - uMouse.x * 0.12, uCamPose.y * 2.0 + uMouse.y * 0.09);",
    "  vec2 period = vec2(spanX, spanY);",
    "  vec2 wrappedXY = mod(vec2(baseX, baseY) + camWorldShift + 0.5 * period, period) - 0.5 * period;",
    "  vec2 edgeNorm = abs(wrappedXY) / (0.5 * period);",
    "  float wrapFade = (1.0 - smoothstep(0.78, 0.98, edgeNorm.x)) * (1.0 - smoothstep(0.78, 0.98, edgeNorm.y));",
    "",
    "  float cR = cos(uCamPose.w);",
    "  float sR = sin(uCamPose.w);",
    "  vec2 viewXY = vec2(wrappedXY.x * cR + wrappedXY.y * sR, -wrappedXY.x * sR + wrappedXY.y * cR);",
    "  vec2 proj = viewXY * (FOV / zCam);",
    "  vec2 ndc = vec2(proj.x / aspect, proj.y);",
    "  gl_Position = vec4(ndc, 0.0, 1.0);",
    "",
    "  float yFade = smoothstep(-1.05, -0.60, ndc.y) * (1.0 - smoothstep(0.60, 1.05, ndc.y));",
    "  float fadeNear = smoothstep(0.0, 0.22, zRel);",
    "  float fadeFar  = 1.0 - smoothstep(0.74, 1.0, zRel);",
    "  float envMask  = wrapFade * yFade * fadeNear * fadeFar;",
    "",
    "  float perspWash = clamp(1.35 / zCam, 0.82, 1.65);",
    "  gl_PointSize = clamp((48.0 + h1.y * 38.0 + uClimax * 10.0) * perspWash * dpr, 44.0 * dpr, 98.0 * dpr);",
    "",
    "  // Pure cover-tonal air bokeh wash (ZERO white tint, ultra-low opacity 0.015..0.042)",
    "  vColor = mix(uCol0, mix(uCol1, uCol2, 0.56), h1.x);",
    "  float slowBreath = 0.80 + 0.20 * sin(uPhase * (0.32 + h1.z * 0.36) + fid * 2.1);",
    "  float rawWashAlpha = (0.015 + h1.x * 0.017 + uClimax * 0.008 + uKick * 0.002) * envMask * slowBreath;",
    "  vAlpha = clamp(rawWashAlpha, 0.0, 0.042);",
    "}"
  ].join("\n");

  var FS_MV_DUST = [
    "#version 300 es",
    "precision highp float;",
    "in vec3 vColor;",
    "in float vAlpha;",
    "out vec4 fragColor;",
    "void main() {",
    "  vec2 ca = (gl_PointCoord - 0.5) * vec2(1.06, 0.94);",
    "  float ra2 = dot(ca, ca) * 4.0;",
    "  if (ra2 >= 1.0) discard;",
    "  float softEdge = 1.0 - ra2;",
    "  float softEdge2 = softEdge * softEdge;",
    "  float washMask = softEdge2 * softEdge2 * exp(-ra2 * 2.10);",
    "  if (washMask < 0.001) discard;",
    "  fragColor = vec4(vColor, washMask * vAlpha);",
    "}"
  ].join("\n");

  // ==================== PASS 3A: 24,000 Transform-Feedback 3D Curl-Swirl & +Z Camera Fly-Past Ember Physics ====================
  var VS_GLYPH_STEP = [
    "#version 300 es",
    "precision highp float;",
    "layout(location = 0) in vec4 aPosLife;", // xyz = 3D world pos (z=0 is lyric plane), w = remaining life [0..1]
    "layout(location = 1) in vec4 aVelSeed;", // xyz = 3D velocity, w = color/sparkle seed [0..1]
    "out vec4 vOutPosLife;",
    "out vec4 vOutVelSeed;",
    "uniform float uDt;",
    "uniform float uPhase;",
    "uniform float uBass;",
    "uniform float uMid;",
    "uniform float uBeat;",
    "uniform float uKick;",
    "uniform float uSnare;",
    "uniform float uClimax;",
    "uniform float uCamVelZ;",
    "uniform vec4 uCamPose;",
    "uniform vec3 uCamVel;",
    "uniform vec3 uCursorWorld;", // (worldX, worldY, activeStrength)
    "uniform vec3 uSwirlFocus;",  // (focusWorldX, focusWorldY, swirlStrength)
    "",
    "// Multi-scale 3D divergence-free curl-noise currents",
    "vec3 curlNoiseSwirl(vec3 p, float t) {",
    "  float a1 = p.y * 1.35 + p.z * 0.78 + t * 0.58;",
    "  float a2 = p.z * 1.28 - p.x * 0.84 - t * 0.48;",
    "  float a3 = p.x * 1.38 + p.y * 0.74 + t * 0.62;",
    "  float c1 = cos(a1), c2 = cos(a2), c3 = cos(a3);",
    "  vec3 base = vec3(",
    "    0.74 * c3 - 1.28 * c2,",
    "    0.78 * c1 - 1.38 * c3,",
    "   -0.84 * c2 - 1.35 * c1",
    "  ) * 0.48;",
    "",
    "  vec3 q = p * 2.20;",
    "  float b1 = q.y * 1.42 - q.z * 0.90 - t * 0.92;",
    "  float b2 = q.z * 1.36 + q.x * 0.95 + t * 0.82;",
    "  float b3 = q.x * 1.48 - q.y * 0.86 + t * 0.96;",
    "  vec3 detail = vec3(",
    "   -0.86 * cos(b3) - 1.36 * cos(b2),",
    "   -0.90 * cos(b1) - 1.48 * cos(b3),",
    "    0.95 * cos(b2) - 1.42 * cos(b1)",
    "  ) * 0.20;",
    "",
    "  return base + detail;",
    "}",
    "",
    "void main() {",
    "  float life = aPosLife.w;",
    "  if (life <= 0.001) {",
    "    vOutPosLife = vec4(0.0, 0.0, -10.0, 0.0);",
    "    vOutVelSeed = aVelSeed;",
    "    gl_Position = vec4(0.0, 0.0, 0.0, 1.0);",
    "    return;",
    "  }",
    "",
    "  vec3 pos = aPosLife.xyz;",
    "  vec3 vel = aVelSeed.xyz;",
    "  float seed = aVelSeed.w;",
    "",
    "  // Magnetic Ferrofluid / Starlight Coalescence Mode (seed < 0): vel stores exact target stroke world (tx, ty, 0)",
    "  if (seed < -0.0005) {",
    "    float absSeed = -seed;",
    "    vec3 target = vel;",
    "    vec3 toTarget = target - pos;",
    "    float normRem = clamp(life / 0.45, 0.0, 1.0);",
    "    float pullRate = 8.4 + (1.0 - normRem) * 22.0;",
    "    vec2 tang = vec2(-toTarget.y, toTarget.x);",
    "    float spinDir = (fract(absSeed * 13.7) > 0.45) ? 1.0 : -0.85;",
    "    vec3 swirlVel = vec3(tang * (spinDir * 4.8 * normRem), -toTarget.z * 2.6 * normRem);",
    "    if (pullRate * uDt > 0.92) {",
    "      pos = mix(pos, target, 0.92);",
    "    } else {",
    "      pos += (toTarget * pullRate + swirlVel) * uDt;",
    "    }",
    "    float nextMagLife = max(0.0, life - uDt);",
    "    vOutPosLife = vec4(pos, nextMagLife);",
    "    vOutVelSeed = aVelSeed;",
    "    gl_Position = vec4(0.0, 0.0, 0.0, 1.0);",
    "    return;",
    "  }",
    "",
    "  // Per-particle 3D curl swirl variance, buoyant thermal lift (+Y) & +Z spatial camera fly-past depth stream",
    "  float speedVar = 0.52 + 1.28 * fract(seed * 71.3);",
    "  float vertBuoy = 0.03 + 0.29 * fract(seed * 19.7);",
    "  float sDepth = fract(seed * 53.1);",
    "  float forwardFlow = (sDepth < 0.22)",
    "    ? (-0.05 + sDepth * 0.42)",
    "    : (0.16 + pow((sDepth - 0.22) / 0.78, 1.25) * 0.56);",
    "",
    "  float s1 = fract(seed * 43.7);",
    "  float orbScaleCalm = (s1 >= 0.80) ? 0.78 : 1.0;",
    "",
    "  float camWhip = min(0.55, length(uCamVel.xy) * 0.42);",
    "  vec3 curl = curlNoiseSwirl(pos * 1.15 + vec3(seed * 4.3, seed * 2.7, seed * 3.5), uPhase * (0.60 + uClimax * 0.36));",
    "  float turb = (0.60 + uBass * 0.28 + uMid * 0.22 + uKick * 0.52 + uClimax * 0.46) * (1.0 + camWhip) * speedVar * orbScaleCalm;",
    "  vel += curl * (turb * uDt);",
    "  vel.y += (vertBuoy + (uMid * 0.08 + uClimax * 0.20 + uKick * 0.16) * speedVar) * orbScaleCalm * uDt;",
    "  vel.z += (forwardFlow + uKick * 0.28 + uSnare * 0.14 + uClimax * 0.26 + max(0.0, uCamVel.z) * 0.45) * orbScaleCalm * uDt;",
    "",
    "  // Helical 3D rising swirl around the active vocal wavefront",
    "  if (uSwirlFocus.z > 0.01) {",
    "    vec2 dF = pos.xy - uSwirlFocus.xy;",
    "    float distF = length(dF);",
    "    if (distF < 0.76 && distF > 0.004) {",
    "      float fallF = 1.0 - distF / 0.76;",
    "      vec2 tangF = vec2(-dF.y, dF.x) / distF;",
    "      float spinSign = (fract(seed * 13.7) > 0.30) ? 1.0 : -0.68;",
    "      vel.xy += tangF * (spinSign * 0.42 * fallF * uSwirlFocus.z * orbScaleCalm * uDt);",
    "      vel.y += 0.10 * fallF * uSwirlFocus.z * uDt;",
    "      vel.z += 0.15 * fallF * uSwirlFocus.z * uDt;",
    "    }",
    "  }",
    "",
    "  // Gentle interactive cursor swirl",
    "  if (uCursorWorld.z > 0.01) {",
    "    vec2 dM = pos.xy - uCursorWorld.xy;",
    "    float distM = length(dM);",
    "    if (distM < 0.40 && distM > 0.002) {",
    "      float push = (1.0 - distM / 0.40);",
    "      vec2 tang = vec2(-dM.y, dM.x) / distM;",
    "      vel.xy += (dM / distM * 0.52 + tang * 0.78) * push * push * uCursorWorld.z * uDt * 1.6;",
    "      vel.z += 0.26 * push * uCursorWorld.z * uDt;",
    "    }",
    "  }",
    "",
    "  float drag = (0.82 + 0.42 * fract(seed * 37.9));",
    "  vel *= exp(-uDt * drag);",
    "  pos += vel * (uDt * speedVar * 0.84);",
    "  pos.z += (uCamVelZ * 0.28 + max(0.0, uCamVel.z) * 0.38 + 0.07 + uClimax * 0.18 + uKick * 0.12) * uDt * orbScaleCalm;",
    "",
    "  float decay = (0.48 + fract(seed * 17.3) * 0.30) * uDt;",
    "  float nextLife = max(0.0, life - decay);",
    "",
    "  vOutPosLife = vec4(pos, nextLife);",
    "  vOutVelSeed = vec4(vel, seed);",
    "  gl_Position = vec4(0.0, 0.0, 0.0, 1.0);",
    "}"
  ].join("\n");

  var FS_DUMMY = [
    "#version 300 es",
    "precision lowp float;",
    "out vec4 fragColor;",
    "void main() { fragColor = vec4(0.0); }"
  ].join("\n");

  // ==================== PASS 3B: 3D Depth-of-Field Gaussian Glow Micro-Embers (Zero Hard Circles, Zero Cross-Stars) ====================
  var VS_GLYPH_DRAW = [
    "#version 300 es",
    "precision highp float;",
    "layout(location = 0) in vec4 aPosLife;",
    "layout(location = 1) in vec4 aVelSeed;",
    "uniform vec2 uRes;",
    "uniform float uPhase;",
    "uniform float uBeat;",
    "uniform float uHigh;",
    "uniform float uClimax;",
    "uniform vec4 uCamPose;",
    "uniform vec3 uCamVel;",
    "out vec2 vLocal;",
    "out float vTier;",
    "out float vLife;",
    "out float vSeed;",
    "out float vAlpha;",
    "out float vDefocus;",
    "",
    "void main() {",
    "  float life = aPosLife.w;",
    "  if (life <= 0.002) {",
    "    gl_Position = vec4(2.0, 2.0, 2.0, 1.0);",
    "    vLocal = vec2(0.0); vTier = 0.0; vLife = 0.0; vSeed = 0.0; vAlpha = 0.0; vDefocus = 0.0;",
    "    return;",
    "  }",
    "",
    "  float aspect = uRes.x / max(1.0, uRes.y);",
    "  // Exact Z_CAM = 2.0, FOV = 2.0 -> 1:1 DOM glyph & 3D Steadicam world-space parallax lock",
    "  const float Z_CAM = 2.0;",
    "  const float FOV = 2.0;",
    "  float cR = cos(uCamPose.w);",
    "  float sR = sin(uCamPose.w);",
    "  vec2 camRotXY = vec2(",
    "    aPosLife.x * cR + aPosLife.y * sR,",
    "   -aPosLife.x * sR + aPosLife.y * cR",
    "  );",
    "  vec3 pos = vec3(",
    "    camRotXY.x + uCamPose.x * 2.0 * aspect,",
    "    camRotXY.y + uCamPose.y * 2.0,",
    "    aPosLife.z + uCamPose.z * 1.15",
    "  );",
    "  float zCam = Z_CAM - pos.z;",
    "  if (zCam < 0.26) {",
    "    gl_Position = vec4(2.0, 2.0, 2.0, 1.0);",
    "    vLocal = vec2(0.0); vTier = 0.0; vLife = 0.0; vSeed = 0.0; vAlpha = 0.0; vDefocus = 0.0;",
    "    return;",
    "  }",
    "",
    "  float rawSeed = aVelSeed.w;",
    "  bool isMagnetic = (rawSeed < -0.0005);",
    "  float seed = abs(rawSeed);",
    "  float dpr = clamp(uRes.y / 900.0, 0.9, 2.0);",
    "  // Far particles stay crisp & fine; near-camera (+Z) particles gently expand into soft Gaussian bokeh mist",
    "  float perspScale = clamp(2.0 / max(0.44, zCam), 0.60, 2.55);",
    "  float defocus = smoothstep(1.68, 0.42, zCam);",
    "",
    "  float s1 = fract(seed * 43.7);",
    "  float s2 = fract(seed * 19.3);",
    "  float orbRadius = 1.6;",
    "  float baseAlpha = 0.16;",
    "  float tier = 0.0;",
    "",
    "  if (isMagnetic) {",
    "    float magTight = clamp(life / 0.45, 0.0, 1.0);",
    "    orbRadius = mix(1.85, 4.55, magTight) * clamp(perspScale, 0.78, 1.85);",
    "    baseAlpha = mix(0.36, 0.64, s2);",
    "    tier = (s1 > 0.62) ? 1.0 : 0.0;",
    "  } else if (s1 < 0.80) {",
    "    // 80% clear luminous stroke flame micro-embers (+45% size & brightness)",
    "    float t0 = s1 / 0.80;",
    "    orbRadius = mix(1.65, 3.20, t0) * perspScale;",
    "    baseAlpha = mix(0.20, 0.38, s2);",
    "    tier = 0.0;",
    "  } else {",
    "    // 20% soft Gaussian velvet embers (+45% size & brightness, softly blooming near lens)",
    "    float t1 = (s1 - 0.80) / 0.20;",
    "    orbRadius = mix(3.40, 6.40, t1) * perspScale;",
    "    baseAlpha = mix(0.15, 0.28, s2);",
    "    tier = 1.0;",
    "  }",
    "",
    "  // Perfectly round screen-space quad (zero velocity stretching, zero cross-star spikes)",
    "  vec2 quadUv = vec2(float(gl_VertexID & 1) * 2.0 - 1.0, float((gl_VertexID >> 1) & 1) * 2.0 - 1.0);",
    "  vec2 proj = pos.xy * (FOV / zCam);",
    "  vec2 centerNdc = vec2(proj.x / aspect, proj.y);",
    "  vec2 offsetPhys = quadUv * (orbRadius * dpr);",
    "  gl_Position = vec4(centerNdc + offsetPhys * (2.0 / uRes), 0.0, 1.0);",
    "",
    "  // Energy-conserving DOF attenuation as embers glide past camera lens",
    "  float lifeFade = isMagnetic",
    "    ? (smoothstep(0.0, 0.08, life) * (0.55 + 0.45 * smoothstep(0.46, 0.18, life)))",
    "    : (smoothstep(0.0, 0.20, life) * (0.48 + 0.52 * smoothstep(0.0, 0.72, life)));",
    "  float nearFade = smoothstep(0.28, 0.76, zCam) * mix(1.0, 0.38, defocus);",
    "  float farFade  = 1.0 - smoothstep(2.6, 3.6, zCam);",
    "  float twinkle  = 0.78 + 0.22 * sin(uPhase * (1.7 + s2 * 2.1) + seed * 37.0);",
    "",
    "  vLocal = quadUv;",
    "  vTier = tier;",
    "  vLife = isMagnetic ? clamp(0.45 + (1.0 - clamp(life / 0.45, 0.0, 1.0)) * 0.55, 0.0, 1.0) : life;",
    "  vSeed = seed;",
    "  vDefocus = isMagnetic ? (defocus * 0.45) : defocus;",
    "  vAlpha = baseAlpha * lifeFade * nearFade * farFade * twinkle * (1.0 + uClimax * 0.18 + uBeat * 0.12 + uHigh * 0.06);",
    "}"
  ].join("\n");

  var FS_GLYPH_DRAW = [
    "#version 300 es",
    "precision highp float;",
    "in vec2 vLocal;",
    "in float vTier;",
    "in float vLife;",
    "in float vSeed;",
    "in float vAlpha;",
    "in float vDefocus;",
    "uniform float uBeat;",
    "uniform float uHigh;",
    "uniform float uClimax;",
    "uniform vec3 uCol0;",
    "uniform vec3 uCol1;",
    "uniform vec3 uCol2;",
    "out vec4 fragColor;",
    "",
    "void main() {",
    "  float r2 = dot(vLocal, vLocal);",
    "  if (r2 >= 1.0) discard;",
    "",
    "  // C1-smooth zero-derivative Gaussian envelope (mathematically eliminates hard circle edges at every scale)",
    "  float edgeEnv = 1.0 - r2;",
    "  edgeEnv *= edgeEnv;",
    "",
    "  float psf = 0.0;",
    "  if (vTier < 0.5) {",
    "    float k0 = mix(4.2, 2.15, vDefocus);",
    "    psf = exp(-r2 * k0) * edgeEnv;",
    "  } else {",
    "    float kCore = mix(5.2, 2.35, vDefocus);",
    "    float kHalo = mix(1.75, 1.05, vDefocus);",
    "    float wCore = mix(0.58, 0.28, vDefocus);",
    "    psf = (exp(-r2 * kCore) * wCore + exp(-r2 * kHalo) * (1.0 - wCore)) * edgeEnv;",
    "  }",
    "",
    "  if (psf < 0.003) discard;",
    "",
    "  // Cover-authentic pearlescent ember tint harmonized strictly with extracted album palette",
    "  vec3 purePearl = vec3(1.0, 0.994, 0.984);",
    "  vec3 pastelHi  = mix(vec3(1.0), uCol2, 0.44 + uClimax * 0.12);",
    "  vec3 softPri   = mix(vec3(1.0), mix(uCol0, uCol1, fract(vSeed * 7.3) * 0.46), 0.52);",
    "",
    "  float coreLift = exp(-r2 * mix(4.2, 2.2, vDefocus)) * mix(0.32, 0.16, vDefocus);",
    "  float warmth = clamp(vLife * 0.85 + coreLift, 0.0, 1.0);",
    "  vec3 tint = mix(softPri, pastelHi, smoothstep(0.14, 0.64, warmth));",
    "  vec3 finalCol = mix(tint, purePearl, smoothstep(0.56, 0.98, warmth));",
    "  finalCol *= (1.08 + uBeat * 0.14 + uHigh * 0.08 + uClimax * 0.14);",
    "",
    "  fragColor = vec4(finalCol, clamp(psf * vAlpha, 0.0, 0.88));",
    "}"
  ].join("\n");

  // ==================== Helpers ====================
  function compileShader(gl, type, src, label) {
    var sh = gl.createShader(type);
    gl.shaderSource(sh, src);
    gl.compileShader(sh);
    if (!gl.getShaderParameter(sh, gl.COMPILE_STATUS)) {
      console.warn("[LGMP ImmersiveGL] Shader compile failed (" + label + "):", gl.getShaderInfoLog(sh));
      gl.deleteShader(sh);
      return null;
    }
    return sh;
  }

  function linkProgram(gl, vsSrc, fsSrc, tfVaryings, label) {
    var vs = compileShader(gl, gl.VERTEX_SHADER, vsSrc, label + ":vs");
    var fs = compileShader(gl, gl.FRAGMENT_SHADER, fsSrc, label + ":fs");
    if (!vs || !fs) return null;
    var prog = gl.createProgram();
    gl.attachShader(prog, vs);
    gl.attachShader(prog, fs);
    if (tfVaryings && tfVaryings.length) {
      gl.transformFeedbackVaryings(prog, tfVaryings, gl.INTERLEAVED_ATTRIBS);
    }
    gl.linkProgram(prog);
    gl.deleteShader(vs);
    gl.deleteShader(fs);
    if (!gl.getProgramParameter(prog, gl.LINK_STATUS)) {
      console.warn("[LGMP ImmersiveGL] Program link failed (" + label + "):", gl.getProgramInfoLog(prog));
      gl.deleteProgram(prog);
      return null;
    }
    var uNames = [
      "uRes", "uTime", "uPhase", "uFluidPhase", "uCamZ", "uCamVelZ", "uCamPose", "uCamVel", "uDt",
      "uBass", "uMid", "uHigh", "uRms", "uBeat", "uKick", "uSnare", "uClimax", "uLineFlash",
      "uWaves", "uMouse", "uFocusUv", "uPlay", "uVocalEnv", "uWakeTrail",
      "uRipple", "uCursorWorld", "uSwirlFocus", "uHasCover",
      "uCol0", "uCol1", "uCol2", "uColDeep",
      "uBlurCoverTex", "uLyricTex", "uFFT", "uOccluderTex", "uSharpCoverTex",
      "uOccluderActive", "uSceneWeights", "uLightPos", "uPortalZoom", "uShutterPose",
      "uLyricActive", "uLyricBox", "uLyricMeta", "uCharProg", "uCharSpring", "uCharCenterX", "uCharCenterY"
    ];
    var locs = {};
    for (var i = 0; i < uNames.length; i++) {
      var nm = uNames[i];
      locs[nm] = gl.getUniformLocation(prog, nm) || gl.getUniformLocation(prog, nm + "[0]");
    }
    return { prog: prog, locs: locs };
  }

  function createTexture(gl, filter, wrap) {
    var tex = gl.createTexture();
    gl.bindTexture(gl.TEXTURE_2D, tex);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, filter);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, filter);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, wrap);
    gl.texParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, wrap);
    return tex;
  }

  function rgbToHsl(r, g, b) {
    r /= 255; g /= 255; b /= 255;
    var max = Math.max(r, g, b), min = Math.min(r, g, b);
    var h = 0, s = 0, l = (max + min) * 0.5;
    if (max !== min) {
      var d = max - min;
      s = l > 0.5 ? d / (2 - max - min) : d / (max + min);
      if (max === r) h = ((g - b) / d + (g < b ? 6 : 0)) * 60;
      else if (max === g) h = ((b - r) / d + 2) * 60;
      else h = ((r - g) / d + 4) * 60;
    }
    return [h, s, l];
  }

  function hslToRgb(h, s, l) {
    h = ((h % 360) + 360) % 360;
    var c = (1 - Math.abs(2 * l - 1)) * s;
    var x = c * (1 - Math.abs(((h / 60) % 2) - 1));
    var m = l - c * 0.5;
    var r = 0, g = 0, b = 0;
    if (h < 60) { r = c; g = x; }
    else if (h < 120) { r = x; g = c; }
    else if (h < 180) { g = c; b = x; }
    else if (h < 240) { g = x; b = c; }
    else if (h < 300) { r = x; b = x; }
    else { r = c; b = x; }
    return [Math.round((r + m) * 255), Math.round((g + m) * 255), Math.round((b + m) * 255)];
  }

  // Multi-Pigment Cover Tonal Extractor (v1.4 Polychromatic Edition):
  // - Preserves genuine secondary cover pigment clusters (>= 28 deg from hDom when >= 11% chromatic weight exists on the cover),
  //   so multi-color covers (sunset crimson + midnight blue, warm gold + teal, neon magenta + cyan) bloom with rich multi-zone depth!
  // - Keeps truly single-hue covers strictly analogous (+-14 deg) and B&W covers obsidian-silver — NEVER invents absent rainbow hues.
  function extractVibrantPaletteFromCanvas(ctx2d) {
    try {
      var data = ctx2d.getImageData(0, 0, 64, 64).data;
      var bins = new Float32Array(36);
      var binSat = new Float32Array(36);
      var binLum = new Float32Array(36);
      var validPx = 0, chromPx = 0, totalW = 0;
      var hiSin = 0, hiCos = 0, hiSat = 0, hiW = 0;
      for (var i = 0; i < data.length; i += 16) {
        if (data[i + 3] < 150) continue;
        validPx++;
        var hsl = rgbToHsl(data[i], data[i + 1], data[i + 2]);
        var h = hsl[0], s = hsl[1], l = hsl[2];
        if (s < 0.15 || l < 0.09 || l > 0.93) continue;
        chromPx++;
        var w = Math.pow(s, 1.40) * Math.max(0.20, 1.0 - Math.abs(l - 0.50) * 1.28);
        var bi = Math.floor(((h % 360) + 360) % 360 / 10) % 36;
        bins[bi] += w;
        binSat[bi] += s * w;
        binLum[bi] += l * w;
        totalW += w;
        if (l >= 0.46 && l <= 0.86 && s >= 0.24) {
          var hRad = h * Math.PI / 180;
          var hw = w * (0.55 + (l - 0.46) * 1.35);
          hiSin += Math.sin(hRad) * hw;
          hiCos += Math.cos(hRad) * hw;
          hiSat += s * hw;
          hiW += hw;
        }
      }
      if (validPx === 0 || (chromPx / validPx) < 0.06 || totalW <= 1e-5) {
        // Pure monochrome / B&W / gray cover -> deep obsidian-silver cinema family (high contrast for white & hollow lyrics)
        return {
          c0: [82, 90, 104],
          c1: [98, 106, 122],
          c2: [152, 162, 180],
          deep: [20, 23, 31]
        };
      }
      var kernel = [0.15, 0.55, 1.0, 0.55, 0.15];
      var bestBin = 0, bestScore = -1;
      for (var b = 0; b < 36; b++) {
        var sc = 0;
        for (var k = -2; k <= 2; k++) sc += bins[(b + k + 36) % 36] * kernel[k + 2];
        if (sc > bestScore) { bestScore = sc; bestBin = b; }
      }
      var sinS = 0, cosS = 0, wS = 0, satS = 0, lumS = 0;
      for (var m = -2; m <= 2; m++) {
        var idx = (bestBin + m + 36) % 36;
        var ww = bins[idx];
        if (ww <= 0) continue;
        var rad = (idx * 10 + 5) * Math.PI / 180;
        sinS += Math.sin(rad) * ww;
        cosS += Math.cos(rad) * ww;
        wS += ww;
        satS += binSat[idx];
        lumS += binLum[idx];
      }
      var hDom = ((Math.atan2(sinS, cosS) * 180 / Math.PI) + 360) % 360;
      var meanSat = wS > 0 ? (satS / wS) : 0.56;
      var meanLum = wS > 0 ? (lumS / wS) : 0.48;
      var sCore = Math.max(0.46, Math.min(0.86, meanSat * 1.08));
      var lCore = Math.max(0.44, Math.min(0.54, meanLum * 0.45 + 0.26));

      // Search for a genuine secondary pigment cluster >= 28 deg away from hDom
      var secBestBin = -1, secBestScore = 0;
      for (var sb = 0; sb < 36; sb++) {
        var sDeg = sb * 10 + 5;
        var sDlt = Math.abs(((sDeg - hDom + 540) % 360) - 180);
        if (sDlt < 28) continue;
        var ssc = 0;
        for (var sk = -2; sk <= 2; sk++) {
          var nIdx = (sb + sk + 36) % 36;
          var nDeg = nIdx * 10 + 5;
          if (Math.abs(((nDeg - hDom + 540) % 360) - 180) < 24) continue;
          ssc += bins[nIdx] * kernel[sk + 2];
        }
        if (ssc > secBestScore) { secBestScore = ssc; secBestBin = sb; }
      }

      var sinSec = 0, cosSec = 0, wSec = 0, satSec = 0, lumSec = 0;
      if (secBestBin >= 0) {
        for (var sm = -2; sm <= 2; sm++) {
          var sIdx = (secBestBin + sm + 36) % 36;
          var sw = bins[sIdx];
          if (sw <= 0) continue;
          var binDeg = sIdx * 10 + 5;
          if (Math.abs(((binDeg - hDom + 540) % 360) - 180) < 24) continue;
          var sRad = binDeg * Math.PI / 180;
          sinSec += Math.sin(sRad) * sw;
          cosSec += Math.cos(sRad) * sw;
          wSec += sw;
          satSec += binSat[sIdx];
          lumSec += binLum[sIdx];
        }
      }

      if (wSec >= totalW * 0.11) {
        // Genuine Polychromatic Cover: c0 = dominant hue, c1 = true secondary pigment cluster, c2 = real luminous cover accent
        var hSecReal = ((Math.atan2(sinSec, cosSec) * 180 / Math.PI) + 360) % 360;
        var sSecReal = Math.max(0.44, Math.min(0.86, (satSec / wSec) * 1.08));
        var lSecReal = Math.max(0.46, Math.min(0.58, (lumSec / wSec) * 0.48 + 0.27));
        var hHiReal = hSecReal;
        var sHiReal = Math.max(0.42, Math.min(0.84, (sCore + sSecReal) * 0.48));
        if (hiW >= totalW * 0.06) {
          hHiReal = ((Math.atan2(hiSin, hiCos) * 180 / Math.PI) + 360) % 360;
          sHiReal = Math.max(0.42, Math.min(0.84, (hiSat / hiW) * 1.04));
        }
        return {
          c0: hslToRgb(hDom, sCore, lCore),
          c1: hslToRgb(hSecReal, sSecReal, lSecReal),
          c2: hslToRgb(hHiReal, sHiReal, 0.64),
          deep: hslToRgb(hDom, sCore * 0.88, 0.23)
        };
      }

      // Single-hue cover: measure real analogous nuance strictly within [-32, +32] deg of hDom, clamped to +-14 deg
      var analogDelta = 0, analogW = 0;
      for (var a = 0; a < 36; a++) {
        if (bins[a] <= 0) continue;
        var deg = a * 10 + 5;
        var dlt = ((deg - hDom + 540) % 360) - 180;
        if (Math.abs(dlt) >= 8 && Math.abs(dlt) <= 32) {
          analogDelta += dlt * bins[a];
          analogW += bins[a];
        }
      }
      var shift = analogW > wS * 0.10
        ? Math.max(-14, Math.min(14, (analogDelta / analogW) * 0.80))
        : ((hDom <= 24 || hDom >= 336) ? 6 : 9);

      var hSec = (hDom + shift + 360) % 360;
      var hHi  = (hDom + shift * 0.45 + 360) % 360;
      return {
        c0: hslToRgb(hDom, sCore, lCore),
        c1: hslToRgb(hSec, sCore * 0.92, 0.52),
        c2: hslToRgb(hHi,  sCore * 0.86, 0.62),
        deep: hslToRgb(hDom, sCore * 0.88, 0.24)
      };
    } catch (_) {
      return null;
    }
  }

  function LgmpImmersiveGL(canvas) {
    this.canvas = canvas;
    this.gl = null;
    this.ready = false;
    this.programs = {};
    this.vaoEmpty = null;

    this.texBlurCover = null;
    this.texSharpCover = null;
    this.hasCover = false;
    this.coverSig = "";
    this.extractedPalette = null;

    this.texFFT = null;
    this.fftPixels = new Uint8Array(256 * 2 * 4);

    // Real-time Lyric Occluder & Portal Knockout Mask Texture (TEXTURE3: R=active glyph silhouette, G=sung sweep mask)
    this.texOccluder = null;
    this.occluderActive = false;
    this._occluderW = 0;
    this._occluderH = 0;

    // WebGL2 Native RGBA Optical Lyric Field State (1600x480 crisp stroke + charIdx + layer + distance halo)
    this.lyricTex = null;
    this.lyricActive = false;
    this.lyricBoxLeft = 0.07;
    this.lyricBoxBottom = 0.33;
    this.lyricBoxWidth = 0.86;
    this.lyricBoxHeight = 0.36;
    this.lyricCharCount = 0;
    this._charProgBuf = new Float32Array(64);
    this._charSpringBuf = new Float32Array(64);
    this._charCenterXBuf = new Float32Array(64);
    this._charCenterYBuf = new Float32Array(64);
    for (var cxInit = 0; cxInit < 64; cxInit++) {
      this._charCenterXBuf[cxInit] = 0.5;
      this._charCenterYBuf[cxInit] = 0.5;
    }
    this._gpuLyricRenderActive = false;
    this._gpuEnterProg = 1.0;
    this._gpuVocalEnergy = 0.0;
    this._gpuHoldEnv = 0.0;

    // 100% ZERO particle dots/orbs (dust Pass completely disabled!)
    this.dustCount = 0;

    // 1:1 DOM 3D Steadicam Pose & Velocity state
    this._camPose = { x: 0.0, y: 0.0, z: 0.0, roll: 0.0 };
    this._camVel = { x: 0.0, y: 0.0, z: 0.0 };
    this._aspect = 16.0 / 9.0;

    // 24,000-Particle Ring-Buffer Transform-Feedback & Instanced Circular f/1.4 Bokeh Engine (8 floats / particle)
    this.maxGlyphParticles = 24000;
    this.glyphVbo = [null, null];
    this.glyphVao = [null, null];     // divisor = 0 for Transform Feedback gl.POINTS step pass
    this.glyphDrawVao = [null, null]; // divisor = 1 for Instanced Circular Optical Bokeh Quads draw pass
    this.glyphTf = null;
    this.glyphIdx = 0;
    this.writeCursor = 0;
    this.maxSpawnBatch = 8192;
    this.spawnScratch = new Float32Array(this.maxSpawnBatch * 8);
    this.spawnCount = 0;

    // Smoothed vocal acoustic caustic wake & monotonic drum-accelerated fluid vortex phase
    this._fluidSurgePhase = 0.0;
    this._playEnv = 0.0;
    this._vocalEnv = 0.0;
    this._headUvX = 0.5;
    this._headUvY = 0.54;
    this._wakeMidX = 0.5;
    this._wakeMidY = 0.54;
    this._wakeTailX = 0.5;
    this._wakeTailY = 0.54;
    this._wakeInit = false;

    // Direct 2.39:1 Anamorphic Horizontal Cinema Light Streak state
    this._streakX = 0.5;
    this._streakY = 0.52;
    this._streakAge = 2.0;
    this._streakStr = 0.0;

    this.probeCanvas = document.createElement("canvas");
    this.probeCanvas.width = 64;
    this.probeCanvas.height = 64;
    this.probeCtx = this.probeCanvas.getContext("2d", { willReadFrequently: true });

    // Preserve sculptural multi-patch cover color zones (64 -> 224) so distinct cover pigment fields swirl without muddy averaging!
    this.tinyCanvas = document.createElement("canvas");
    this.tinyCanvas.width = 64;
    this.tinyCanvas.height = 64;
    this.tinyCtx = this.tinyCanvas.getContext("2d");

    this.blurCanvas = document.createElement("canvas");
    this.blurCanvas.width = 224;
    this.blurCanvas.height = 224;
    this.blurCtx = this.blurCanvas.getContext("2d");

    this._init();
  }

  LgmpImmersiveGL.prototype._init = function () {
    var gl = null;
    try {
      gl = this.canvas.getContext("webgl2", {
        alpha: false,
        antialias: false,
        depth: false,
        stencil: false,
        powerPreference: "high-performance",
        preserveDrawingBuffer: false
      });
    } catch (_) {}
    if (!gl) return;
    this.gl = gl;

    this.programs.cinema = linkProgram(gl, VS_FULLSCREEN, FS_MV_CINEMA, null, "cinema");
    this.programs.dust = linkProgram(gl, VS_MV_DUST, FS_MV_DUST, null, "dust");
    this.programs.glyphStep = linkProgram(gl, VS_GLYPH_STEP, FS_DUMMY, ["vOutPosLife", "vOutVelSeed"], "glyphStep");
    this.programs.glyphDraw = linkProgram(gl, VS_GLYPH_DRAW, FS_GLYPH_DRAW, null, "glyphDraw");

    if (!this.programs.cinema || !this.programs.dust || !this.programs.glyphStep || !this.programs.glyphDraw) {
      return;
    }

    this.vaoEmpty = gl.createVertexArray();

    var placeholder = new Uint8Array(16 * 16 * 4);
    for (var i = 0; i < placeholder.length; i += 4) {
      placeholder[i] = 28; placeholder[i + 1] = 36; placeholder[i + 2] = 68; placeholder[i + 3] = 255;
    }
    this.texBlurCover = createTexture(gl, gl.LINEAR, gl.CLAMP_TO_EDGE);
    gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, 16, 16, 0, gl.RGBA, gl.UNSIGNED_BYTE, placeholder);

    var emptyLyric = new Uint8Array(4 * 4 * 4);
    this.lyricTex = createTexture(gl, gl.LINEAR, gl.CLAMP_TO_EDGE);
    gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, 4, 4, 0, gl.RGBA, gl.UNSIGNED_BYTE, emptyLyric);

    this.texFFT = createTexture(gl, gl.LINEAR, gl.CLAMP_TO_EDGE);
    gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, 256, 2, 0, gl.RGBA, gl.UNSIGNED_BYTE, this.fftPixels);

    var emptyOcc = new Uint8Array(4 * 4 * 4);
    this.texOccluder = createTexture(gl, gl.LINEAR, gl.CLAMP_TO_EDGE);
    gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, 4, 4, 0, gl.RGBA, gl.UNSIGNED_BYTE, emptyOcc);

    this.texSharpCover = createTexture(gl, gl.LINEAR, gl.CLAMP_TO_EDGE);
    gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, 16, 16, 0, gl.RGBA, gl.UNSIGNED_BYTE, placeholder);

    var zeroParticles = new Float32Array(this.maxGlyphParticles * 8);
    for (var k = 0; k < 2; k++) {
      this.glyphVbo[k] = gl.createBuffer();
      gl.bindBuffer(gl.ARRAY_BUFFER, this.glyphVbo[k]);
      gl.bufferData(gl.ARRAY_BUFFER, zeroParticles, gl.DYNAMIC_COPY);

      // Transform Feedback Step VAO (per-vertex divisor = 0)
      this.glyphVao[k] = gl.createVertexArray();
      gl.bindVertexArray(this.glyphVao[k]);
      gl.enableVertexAttribArray(0);
      gl.vertexAttribPointer(0, 4, gl.FLOAT, false, 32, 0);
      gl.vertexAttribDivisor(0, 0);
      gl.enableVertexAttribArray(1);
      gl.vertexAttribPointer(1, 4, gl.FLOAT, false, 32, 16);
      gl.vertexAttribDivisor(1, 0);

      // Instanced Pure Circular Optical Bokeh Draw VAO (per-instance divisor = 1)
      this.glyphDrawVao[k] = gl.createVertexArray();
      gl.bindVertexArray(this.glyphDrawVao[k]);
      gl.enableVertexAttribArray(0);
      gl.vertexAttribPointer(0, 4, gl.FLOAT, false, 32, 0);
      gl.vertexAttribDivisor(0, 1);
      gl.enableVertexAttribArray(1);
      gl.vertexAttribPointer(1, 4, gl.FLOAT, false, 32, 16);
      gl.vertexAttribDivisor(1, 1);
    }
    gl.bindVertexArray(null);
    gl.bindBuffer(gl.ARRAY_BUFFER, null);
    this.glyphTf = gl.createTransformFeedback();

    this.ready = true;
  };

  LgmpImmersiveGL.prototype.uploadCoverImage = function (imgEl, sig) {
    var gl = this.gl;
    if (!this.ready || !gl) return false;
    if (!imgEl) {
      this.hasCover = false;
      this.coverSig = sig || "";
      return false;
    }
    if (sig === this.coverSig && this.hasCover) return false;
    if (imgEl.complete && imgEl.naturalWidth > 0) {
      try {
        if (this.probeCtx) {
          this.probeCtx.clearRect(0, 0, 64, 64);
          this.probeCtx.drawImage(imgEl, 0, 0, 64, 64);
          var pal = extractVibrantPaletteFromCanvas(this.probeCtx);
          if (pal) this.extractedPalette = pal;
        }
        if (this.tinyCtx && this.blurCtx) {
          this.tinyCtx.clearRect(0, 0, 64, 64);
          this.tinyCtx.drawImage(imgEl, 0, 0, 64, 64);
          this.blurCtx.clearRect(0, 0, 224, 224);
          try { this.blurCtx.filter = "blur(26px) saturate(130%)"; } catch (_) {}
          this.blurCtx.drawImage(this.tinyCanvas, -28, -28, 280, 280);
          try { this.blurCtx.filter = "none"; } catch (_) {}

          gl.activeTexture(gl.TEXTURE0);
          gl.bindTexture(gl.TEXTURE_2D, this.texBlurCover);
          gl.pixelStorei(gl.UNPACK_FLIP_Y_WEBGL, false);
          gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, gl.RGBA, gl.UNSIGNED_BYTE, this.blurCanvas);

          if (this.texSharpCover) {
            try {
              gl.activeTexture(gl.TEXTURE4);
              gl.bindTexture(gl.TEXTURE_2D, this.texSharpCover);
              // Flip Y so upright HTML image top maps directly to WebGL vUv.y = 1.0 inside Colossal Portal glyphs
              gl.pixelStorei(gl.UNPACK_FLIP_Y_WEBGL, true);
              gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, gl.RGBA, gl.UNSIGNED_BYTE, imgEl);
            } catch (_) {
            } finally {
              gl.pixelStorei(gl.UNPACK_FLIP_Y_WEBGL, false);
            }
          }

          this.hasCover = true;
          this.coverSig = sig;
          return true;
        }
      } catch (_) {}
    }
    return false;
  };

  // Safe no-op: eliminates all bitmap occluder shadow triangles & 14px misaligned gray corona ghosts!
  LgmpImmersiveGL.prototype.updateOccluderMask = function () {
    this.occluderActive = false;
    return false;
  };

  // Upload offscreen 1600x480 RGBA optical lyric field canvas (R=crisp stroke, G=(cIdx+1)/255, B=layer, A=distance halo)
  LgmpImmersiveGL.prototype.updateLyricField = function (fieldCanvas, meta) {
    var gl = this.gl;
    if (!this.ready || !gl || !this.lyricTex) return false;
    var m = meta || {};
    if (!fieldCanvas || m.active === false) {
      this.lyricActive = false;
      return false;
    }
    var boxCenterX = (typeof m.boxCenterUvX === "number" && isFinite(m.boxCenterUvX)) ? m.boxCenterUvX : 0.50;
    var boxCenterY = (typeof m.boxCenterUvY === "number" && isFinite(m.boxCenterUvY)) ? m.boxCenterUvY : 0.51;
    var boxHeight  = (typeof m.boxHeightUv === "number" && isFinite(m.boxHeightUv) && m.boxHeightUv > 0.02) ? m.boxHeightUv : 0.36;
    var boxWidth   = (typeof m.boxWidthUv === "number" && isFinite(m.boxWidthUv) && m.boxWidthUv > 0.05) ? m.boxWidthUv : 0.86;

    this.lyricBoxLeft = boxCenterX - boxWidth * 0.5;
    this.lyricBoxBottom = boxCenterY - boxHeight * 0.5;
    this.lyricBoxWidth = boxWidth;
    this.lyricBoxHeight = boxHeight;
    this.lyricCharCount = Math.max(0, Math.min(64, Math.round(m.charCount || 0)));

    try {
      var uploadSrc = (fieldCanvas._imageData && typeof ImageData !== "undefined" && fieldCanvas._imageData instanceof ImageData)
        ? fieldCanvas._imageData
        : fieldCanvas;
      gl.activeTexture(gl.TEXTURE1);
      gl.bindTexture(gl.TEXTURE_2D, this.lyricTex);
      // Flip Y on upload so Canvas top (y=0) maps cleanly to higher WebGL screen vUv.y (upright text!)
      gl.pixelStorei(gl.UNPACK_FLIP_Y_WEBGL, true);
      gl.pixelStorei(gl.UNPACK_PREMULTIPLY_ALPHA_WEBGL, false);
      gl.texImage2D(gl.TEXTURE_2D, 0, gl.RGBA, gl.RGBA, gl.UNSIGNED_BYTE, uploadSrc);
      this.lyricActive = true;
      return true;
    } catch (_) {
      this.lyricActive = false;
      return false;
    } finally {
      gl.pixelStorei(gl.UNPACK_FLIP_Y_WEBGL, false);
    }
  };

  // Disabled no-op: eliminates all small dot/spark particle noise around typography
  LgmpImmersiveGL.prototype.queueParticle = function () {
    this.spawnCount = 0;
  };

  LgmpImmersiveGL.prototype.morphGlyphParticles = function () {
    this.spawnCount = 0;
  };

  LgmpImmersiveGL.prototype.triggerRipple = function (uvX, uvY, strength) {
    this._streakX = 0.5;
    this._streakY = 0.5;
    this._streakAge = 0.0;
    this._streakStr = (typeof strength === "number" && isFinite(strength)) ? Math.max(0.0, Math.min(0.6, strength * 0.5)) : 0.0;
  };

  LgmpImmersiveGL.prototype.emitBeatSwarm = function () {
    this.spawnCount = 0;
  };

  LgmpImmersiveGL.prototype.emitStrokeParticles = function () {
    this.spawnCount = 0;
  };

  // Inverse of VS_GLYPH_DRAW camera rig transform: un-projects view-space (vx, vy, vz) into rig-invariant 3D World Space
  LgmpImmersiveGL.prototype._viewToWorld = function (vx, vy, vz) {
    var cp = this._camPose;
    var aspect = this._aspect || (16.0 / 9.0);
    var dx = vx - cp.x * 2.0 * aspect;
    var dy = vy - cp.y * 2.0;
    var dz = vz - cp.z * 1.15;
    var cR = Math.cos(cp.roll);
    var sR = Math.sin(cp.roll);
    return [
      dx * cR - dy * sR,
      dx * sR + dy * cR,
      dz
    ];
  };

  LgmpImmersiveGL.prototype._flushSpawnQueue = function () {
    if (this.spawnCount <= 0) return;
    var gl = this.gl;
    var total = this.spawnCount;
    var maxP = this.maxGlyphParticles;

    // Convert queued view-space spawn coordinates into rig-invariant 3D World Space using current frame's uCamPose
    var cp = this._camPose;
    var aspect = this._aspect || (16.0 / 9.0);
    var shiftX = cp.x * 2.0 * aspect;
    var shiftY = cp.y * 2.0;
    var shiftZ = cp.z * 1.15;
    var cR = Math.cos(cp.roll);
    var sR = Math.sin(cp.roll);
    var b = this.spawnScratch;
    for (var i = 0; i < total; i++) {
      var o = i * 8;
      var dx = b[o + 0] - shiftX;
      var dy = b[o + 1] - shiftY;
      b[o + 0] = dx * cR - dy * sR;
      b[o + 1] = dx * sR + dy * cR;
      b[o + 2] = b[o + 2] - shiftZ;

      var seed = b[o + 7];
      if (seed < -0.0005) {
        // Magnetic coalescence target stroke coordinate is also a 3D position -> transform to World Space
        var tdx = b[o + 4] - shiftX;
        var tdy = b[o + 5] - shiftY;
        b[o + 4] = tdx * cR - tdy * sR;
        b[o + 5] = tdx * sR + tdy * cR;
        b[o + 6] = b[o + 6] - shiftZ;
      } else {
        // Free-flight velocity vector -> rotate by +roll into World orientation
        var vvx = b[o + 4];
        var vvy = b[o + 5];
        b[o + 4] = vvx * cR - vvy * sR;
        b[o + 5] = vvx * sR + vvy * cR;
      }
    }

    gl.bindBuffer(gl.ARRAY_BUFFER, this.glyphVbo[this.glyphIdx]);

    var firstChunk = Math.min(total, maxP - this.writeCursor);
    gl.bufferSubData(
      gl.ARRAY_BUFFER,
      this.writeCursor * 32,
      this.spawnScratch.subarray(0, firstChunk * 8)
    );
    var remain = total - firstChunk;
    if (remain > 0) {
      gl.bufferSubData(
        gl.ARRAY_BUFFER,
        0,
        this.spawnScratch.subarray(firstChunk * 8, total * 8)
      );
    }
    this.writeCursor = (this.writeCursor + total) % maxP;
    this.spawnCount = 0;
    gl.bindBuffer(gl.ARRAY_BUFFER, null);
  };

  LgmpImmersiveGL.prototype.uploadAudioData = function (fftSmooth256, fftPeak256, timeSmooth256) {
    var gl = this.gl;
    if (!this.ready || !gl) return;
    var px = this.fftPixels;
    for (var i = 0; i < 256; i++) {
      var o0 = i * 4;
      px[o0 + 0] = Math.max(0, Math.min(255, Math.round((fftSmooth256[i] || 0) * 255)));
      px[o0 + 1] = Math.max(0, Math.min(255, Math.round((fftPeak256[i] || 0) * 255)));
      px[o0 + 2] = 0;
      px[o0 + 3] = 255;

      var o1 = (256 + i) * 4;
      px[o1 + 0] = Math.max(0, Math.min(255, Math.round(timeSmooth256[i] || 128)));
      px[o1 + 1] = 128;
      px[o1 + 2] = 0;
      px[o1 + 3] = 255;
    }
    gl.activeTexture(gl.TEXTURE2);
    gl.bindTexture(gl.TEXTURE_2D, this.texFFT);
    gl.pixelStorei(gl.UNPACK_FLIP_Y_WEBGL, false);
    gl.texSubImage2D(gl.TEXTURE_2D, 0, 0, 0, 256, 2, gl.RGBA, gl.UNSIGNED_BYTE, px);
  };

  LgmpImmersiveGL.prototype._bindCommon = function (entry, params) {
    var gl = this.gl;
    var u = entry.locs;
    gl.useProgram(entry.prog);

    gl.activeTexture(gl.TEXTURE0);
    gl.bindTexture(gl.TEXTURE_2D, this.texBlurCover);
    if (u.uBlurCoverTex) gl.uniform1i(u.uBlurCoverTex, 0);

    gl.activeTexture(gl.TEXTURE1);
    gl.bindTexture(gl.TEXTURE_2D, this.lyricTex);
    if (u.uLyricTex) gl.uniform1i(u.uLyricTex, 1);

    gl.activeTexture(gl.TEXTURE2);
    gl.bindTexture(gl.TEXTURE_2D, this.texFFT);
    if (u.uFFT) gl.uniform1i(u.uFFT, 2);

    gl.activeTexture(gl.TEXTURE3);
    gl.bindTexture(gl.TEXTURE_2D, this.texOccluder);
    if (u.uOccluderTex) gl.uniform1i(u.uOccluderTex, 3);

    gl.activeTexture(gl.TEXTURE4);
    gl.bindTexture(gl.TEXTURE_2D, this.texSharpCover);
    if (u.uSharpCoverTex) gl.uniform1i(u.uSharpCoverTex, 4);

    if (u.uOccluderActive) {
      var occOn = (params.occluderActive !== undefined) ? Boolean(params.occluderActive && this.occluderActive) : Boolean(this.occluderActive);
      gl.uniform1f(u.uOccluderActive, occOn ? 1.0 : 0.0);
    }
    if (u.uSceneWeights) {
      var sw = params.sceneWeights || params.uSceneWeights;
      var w0 = 0.0, w1 = 0.0, w2 = 0.0, w3 = 0.0;
      if (sw) {
        if (typeof sw.length === "number") {
          w0 = Number(sw[0]) || 0.0;
          w1 = Number(sw[1]) || 0.0;
          w2 = Number(sw[2]) || 0.0;
          w3 = Number(sw[3]) || 0.0;
        } else {
          w0 = Number(sw.x !== undefined ? sw.x : sw.eclipse) || 0.0;
          w1 = Number(sw.y !== undefined ? sw.y : sw.portal) || 0.0;
          w2 = Number(sw.z !== undefined ? sw.z : sw.shutter) || 0.0;
          w3 = Number(sw.w !== undefined ? sw.w : sw.supernova) || 0.0;
        }
      } else {
        var defCh = Math.max(0.0, Math.min(1.0, ((params.climax || 0.0) - 0.35) / 0.40));
        w0 = 1.0 - defCh;
        w3 = defCh;
      }
      gl.uniform4f(u.uSceneWeights, w0, w1, w2, w3);
    }
    if (u.uLightPos) {
      var lp = params.lightPos || params.uLightPos;
      var lx = 0.50 + Math.sin((params.phase || 0.0) * 0.32) * 0.22;
      var ly = 0.56 + Math.cos((params.phase || 0.0) * 0.24) * 0.08;
      if (lp) {
        if (typeof lp.length === "number") {
          if (isFinite(lp[0])) lx = lp[0];
          if (isFinite(lp[1])) ly = lp[1];
        } else {
          if (typeof lp.x === "number" && isFinite(lp.x)) lx = lp.x;
          if (typeof lp.y === "number" && isFinite(lp.y)) ly = lp.y;
        }
      } else if (typeof params.lightPosX === "number" && isFinite(params.lightPosX)) {
        lx = params.lightPosX;
        if (typeof params.lightPosY === "number" && isFinite(params.lightPosY)) ly = params.lightPosY;
      }
      gl.uniform2f(u.uLightPos, lx, ly);
    }
    if (u.uPortalZoom) {
      var pz = (typeof params.portalZoom === "number" && isFinite(params.portalZoom))
        ? params.portalZoom
        : ((typeof params.uPortalZoom === "number" && isFinite(params.uPortalZoom)) ? params.uPortalZoom : 1.0);
      gl.uniform1f(u.uPortalZoom, Math.max(0.5, Math.min(6.0, pz)));
    }
    if (u.uShutterPose) {
      var sp = params.shutterPose || params.uShutterPose;
      var sx = 0.32, sy = 0.50;
      if (sp) {
        if (typeof sp.length === "number") {
          if (isFinite(sp[0])) sx = sp[0];
          if (isFinite(sp[1])) sy = sp[1];
        } else {
          if (typeof sp.x === "number" && isFinite(sp.x)) sx = sp.x;
          else if (typeof sp.dir === "number" && isFinite(sp.dir)) sx = sp.dir;
          if (typeof sp.y === "number" && isFinite(sp.y)) sy = sp.y;
          else if (typeof sp.open === "number" && isFinite(sp.open)) sy = sp.open;
        }
      }
      gl.uniform2f(u.uShutterPose, sx, sy);
    }

    if (u.uRes) gl.uniform2f(u.uRes, params.width, params.height);
    if (u.uTime) gl.uniform1f(u.uTime, params.timeSec);
    if (u.uPhase) gl.uniform1f(u.uPhase, params.phase);
    if (u.uFluidPhase) gl.uniform1f(u.uFluidPhase, this._fluidSurgePhase);
    if (u.uCamZ) gl.uniform1f(u.uCamZ, params.camZ || 0);
    if (u.uCamVelZ) gl.uniform1f(u.uCamVelZ, params.camVelZ || 0);
    if (u.uCamPose) gl.uniform4f(u.uCamPose, this._camPose.x, this._camPose.y, this._camPose.z, this._camPose.roll);
    if (u.uCamVel) gl.uniform3f(u.uCamVel, this._camVel.x, this._camVel.y, this._camVel.z);
    if (u.uBass) gl.uniform1f(u.uBass, params.bass);
    if (u.uMid) gl.uniform1f(u.uMid, params.mid);
    if (u.uHigh) gl.uniform1f(u.uHigh, params.high);
    if (u.uRms) gl.uniform1f(u.uRms, params.rms);
    if (u.uBeat) gl.uniform1f(u.uBeat, params.beat);
    if (u.uKick) gl.uniform1f(u.uKick, params.kick || 0);
    if (u.uSnare) gl.uniform1f(u.uSnare, params.snare || 0);
    if (u.uClimax) gl.uniform1f(u.uClimax, params.climax || 0);
    if (u.uLineFlash) gl.uniform1f(u.uLineFlash, params.lineFlash || 0);
    if (u.uWaves) gl.uniform4f(u.uWaves, params.tidePos || 0.16, params.leftWavePos || 0.16, params.rightWavePos || 0.16, params.sloshPos || 0.0);
    if (u.uMouse) gl.uniform2f(u.uMouse, params.mouseX, params.mouseY);
    if (u.uFocusUv) gl.uniform2f(u.uFocusUv, this._headUvX, this._headUvY);
    if (u.uPlay) gl.uniform1f(u.uPlay, this._playEnv);
    if (u.uVocalEnv) gl.uniform1f(u.uVocalEnv, this._vocalEnv);
    if (u.uWakeTrail) gl.uniform4f(u.uWakeTrail, this._wakeMidX, this._wakeMidY, this._wakeTailX, this._wakeTailY);
    if (u.uRipple) {
      var useOwnStreak = (this._streakStr > 0.005 && this._streakAge < 0.62 && (this._streakStr * (1.0 - this._streakAge)) > ((params.rippleStr || 0) * (1.0 - Math.min(1.0, params.rippleAge || 1.0))));
      if (useOwnStreak) {
        gl.uniform4f(u.uRipple, this._streakX, this._streakY, this._streakAge, this._streakStr);
      } else {
        gl.uniform4f(u.uRipple, params.rippleX || 0.5, params.rippleY || 0.5, params.rippleAge || 1.0, params.rippleStr || 0.0);
      }
    }
    if (u.uHasCover) gl.uniform1f(u.uHasCover, this.hasCover ? 1.0 : 0.0);
    if (u.uCol0) gl.uniform3f(u.uCol0, params.c0[0] / 255, params.c0[1] / 255, params.c0[2] / 255);
    if (u.uCol1) gl.uniform3f(u.uCol1, params.c1[0] / 255, params.c1[1] / 255, params.c1[2] / 255);
    if (u.uCol2) gl.uniform3f(u.uCol2, params.c2[0] / 255, params.c2[1] / 255, params.c2[2] / 255);
    if (u.uColDeep) gl.uniform3f(u.uColDeep, params.cDeep[0] / 255, params.cDeep[1] / 255, params.cDeep[2] / 255);

    if (u.uLyricActive) gl.uniform1f(u.uLyricActive, this._gpuLyricRenderActive ? 1.0 : 0.0);
    if (u.uLyricBox) gl.uniform4f(u.uLyricBox, this.lyricBoxLeft, this.lyricBoxBottom, this.lyricBoxWidth, this.lyricBoxHeight);
    if (u.uLyricMeta) gl.uniform4f(u.uLyricMeta, this._gpuEnterProg, this._gpuVocalEnergy, this._gpuHoldEnv, this.lyricCharCount);
    if (u.uCharProg) gl.uniform1fv(u.uCharProg, this._charProgBuf);
    if (u.uCharSpring) gl.uniform1fv(u.uCharSpring, this._charSpringBuf);
    if (u.uCharCenterX) gl.uniform1fv(u.uCharCenterX, this._charCenterXBuf);
    if (u.uCharCenterY) gl.uniform1fv(u.uCharCenterY, this._charCenterYBuf);
  };

  LgmpImmersiveGL.prototype.render = function (params) {
    var gl = this.gl;
    if (!this.ready || !gl) return;

    var dt = Math.min(0.05, Math.max(0.001, params.dt || 0.016));
    this._aspect = (params.width || 1440) / Math.max(1, params.height || 900);

    // Unpack AE Infinite-Canvas Camera Pose & Unbounded 90-deg Perpendicular Pivot Roll (zero modulo wrap discontinuities!)
    var rawCp = params.camPose;
    this._camPose.x = (rawCp && typeof rawCp.x === "number" && isFinite(rawCp.x)) ? Math.max(-1e5, Math.min(1e5, rawCp.x)) : 0.0;
    this._camPose.y = (rawCp && typeof rawCp.y === "number" && isFinite(rawCp.y)) ? Math.max(-1e5, Math.min(1e5, rawCp.y)) : 0.0;
    this._camPose.z = (rawCp && typeof rawCp.z === "number" && isFinite(rawCp.z)) ? Math.max(-1.8, Math.min(1.8, rawCp.z)) : 0.0;
    this._camPose.roll = (rawCp && typeof rawCp.roll === "number" && isFinite(rawCp.roll)) ? Math.max(-1e5, Math.min(1e5, rawCp.roll)) : 0.0;
    this._camVel.x = (rawCp && typeof rawCp.vx === "number" && isFinite(rawCp.vx)) ? Math.max(-4.5, Math.min(4.5, rawCp.vx)) : 0.0;
    this._camVel.y = (rawCp && typeof rawCp.vy === "number" && isFinite(rawCp.vy)) ? Math.max(-4.5, Math.min(4.5, rawCp.vy)) : 0.0;
    this._camVel.z = (rawCp && typeof rawCp.vz === "number" && isFinite(rawCp.vz)) ? Math.max(-4.5, Math.min(4.5, rawCp.vz)) : (params.camVelZ || 0.0);

    var fx = (typeof params.focusUvX === "number" && isFinite(params.focusUvX)) ? params.focusUvX : 0.5;
    var fy = (typeof params.focusUvY === "number" && isFinite(params.focusUvY)) ? params.focusUvY : 0.54;
    if (!this._wakeInit) {
      this._headUvX = this._wakeMidX = this._wakeTailX = fx;
      this._headUvY = this._wakeMidY = this._wakeTailY = fy;
      this._wakeInit = true;
    }

    var rawPlay = 0.0;
    if (!params.motionPaused) {
      if (typeof params.playing === "boolean") {
        rawPlay = params.playing ? 1.0 : 0.0;
      } else {
        rawPlay = Math.max(0.0, Math.min(1.0, (params.swirlStr || 0) / 0.52));
      }
    }
    this._playEnv += (rawPlay - this._playEnv) * (1.0 - Math.exp(-dt * 4.2));

    var vocalTarget = rawPlay * Math.min(1.25, 0.22 + (params.mid || 0) * 0.64 + (params.rms || 0) * 0.28 + (params.climax || 0) * 0.34);
    var vRate = vocalTarget > this._vocalEnv ? 7.5 : 2.8;
    this._vocalEnv += (vocalTarget - this._vocalEnv) * (1.0 - Math.exp(-dt * vRate));

    if (!params.motionPaused) {
      var kickFlowBoost = (params.kick || 0) * 1.45 + (params.bass || 0) * 0.42 + (params.snare || 0) * 0.35 + (params.climax || 0) * 0.62;
      this._fluidSurgePhase += dt * (0.28 + rawPlay * 0.14 + kickFlowBoost * 1.55);
      if (this._streakAge < 1.0) {
        this._streakAge += dt;
      } else {
        this._streakStr = 0.0;
      }
      var hAlpha = 1.0 - Math.exp(-dt * 18.0);
      var dxH = fx - this._headUvX;
      var dyH = fy - this._headUvY;
      var maxStepH = dt * 3.6;
      var distH = Math.hypot(dxH, dyH);
      if (distH > maxStepH && distH > 0.0001) {
        var invDist = maxStepH / distH;
        this._headUvX += dxH * invDist;
        this._headUvY += dyH * invDist;
      } else {
        this._headUvX += dxH * hAlpha;
        this._headUvY += dyH * hAlpha;
      }

      var mAlpha = 1.0 - Math.exp(-dt * 3.6);
      this._wakeMidX += (this._headUvX - this._wakeMidX) * mAlpha;
      this._wakeMidY += (this._headUvY - this._wakeMidY) * mAlpha;

      var tAlpha = 1.0 - Math.exp(-dt * 1.65);
      this._wakeTailX += (this._wakeMidX - this._wakeTailX) * tAlpha;
      this._wakeTailY += (this._wakeMidY - this._wakeTailY) * tAlpha;
    }

    // Unpack 120fps GPU Optical Lyrics state
    var glLyr = params.gpuLyrics;
    var gpuLyrOn = Boolean(this.lyricActive && glLyr && glLyr.enabled);
    this._gpuLyricRenderActive = gpuLyrOn;
    if (gpuLyrOn) {
      this._gpuEnterProg = (typeof glLyr.enterProg === "number" && isFinite(glLyr.enterProg)) ? glLyr.enterProg : 1.0;
      this._gpuVocalEnergy = (typeof glLyr.vocalEnergy === "number" && isFinite(glLyr.vocalEnergy)) ? glLyr.vocalEnergy : this._vocalEnv;
      this._gpuHoldEnv = (typeof glLyr.holdEnv === "number" && isFinite(glLyr.holdEnv)) ? glLyr.holdEnv : 0.0;

      var srcProg = glLyr.charProg;
      var srcSp = glLyr.charSpring;
      var srcCx = glLyr.charCenterX;
      var srcCy = glLyr.charCenterY;
      var dstProg = this._charProgBuf;
      var dstSp = this._charSpringBuf;
      var dstCx = this._charCenterXBuf;
      var dstCy = this._charCenterYBuf;
      for (var ci = 0; ci < 64; ci++) {
        dstProg[ci] = (srcProg && ci < srcProg.length) ? (srcProg[ci] || 0) : 0;
        dstSp[ci] = (srcSp && ci < srcSp.length) ? (srcSp[ci] || 0) : 0;
        dstCx[ci] = (srcCx && ci < srcCx.length && srcCx[ci] > 0) ? srcCx[ci] : 0.5;
        dstCy[ci] = (srcCy && ci < srcCy.length && srcCy[ci] > 0) ? srcCy[ci] : 0.5;
      }
    }

    this.spawnCount = 0;
    gl.viewport(0, 0, params.width, params.height);

    // Single Fullscreen 4-Act Cinematic Eclipse Shadow & Colossal Portal Knockout Pass (100% ZERO gl.POINTS particle dots!)
    gl.disable(gl.BLEND);
    gl.bindVertexArray(this.vaoEmpty);
    this._bindCommon(this.programs.cinema, params);
    gl.drawArrays(gl.TRIANGLES, 0, 3);
    gl.bindVertexArray(null);
  };

  window.LgmpImmersiveGL = LgmpImmersiveGL;
})();
