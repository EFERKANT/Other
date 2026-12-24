#version 460 core
#include <flutter/runtime_effect.glsl>

// Yükselen buhar (KB-047). Alan alttan (kaynak) yukarı incelerek dağılır;
// önceden çarpılmış alfa döner.
uniform vec2 uSize;
uniform float uTime;
uniform float uStrength;

out vec4 fragColor;

float hash(vec2 p) {
  p = fract(p * vec2(123.34, 345.45));
  p += dot(p, p + 34.345);
  return fract(p.x * p.y);
}

float noise(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  f = f * f * (3.0 - 2.0 * f);
  return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x),
             mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}

float fbm(vec2 p) {
  float v = 0.0;
  float a = 0.5;
  for (int i = 0; i < 4; i++) {
    v += a * noise(p);
    p = p * 2.03 + vec2(17.1, 9.2);
    a *= 0.5;
  }
  return v;
}

void main() {
  vec2 uv = FlutterFragCoord().xy / uSize;
  float h = 1.0 - uv.y;
  float t = mod(uTime, 600.0);
  float sway = (noise(vec2(h * 1.8 - t * 0.22, 3.1)) - 0.5) * 0.7 * h;
  float x = (uv.x - 0.5 - sway) / (0.12 + 0.26 * h);
  float column = exp(-x * x * 1.8);
  vec2 p = vec2(x * 0.9, h * 2.4 - t * 0.38);
  p += 0.9 * vec2(fbm(p + vec2(0.0, 4.7)), fbm(p + vec2(8.3, 1.3)));
  float d = smoothstep(0.38, 0.85, fbm(p * 1.6));
  float a = d * column * smoothstep(0.0, 0.16, h) * pow(1.0 - h, 1.2);
  a *= uStrength;
  fragColor = vec4(vec3(0.98, 0.97, 0.96) * a, a);
}
