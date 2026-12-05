#version 460 core
#include <flutter/runtime_effect.glsl>

precision mediump float;

uniform vec2 uSize;
uniform float uRadius;
uniform float uAngle;
uniform float uStrength;

out vec4 fragColor;

float box(vec2 p, vec2 b, float r) {
  vec2 q = abs(p) - b + r;
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

void main() {
  vec2 pos = FlutterFragCoord().xy;
  vec2 half_ = uSize * 0.5;
  vec2 p = pos - half_;
  float r = min(uRadius, min(half_.x, half_.y));
  float d = box(p, half_, r);
  if (d > 0.5) {
    fragColor = vec4(0.0);
    return;
  }
  vec2 n = normalize(vec2(
    box(p + vec2(1.0, 0.0), half_, r) - box(p - vec2(1.0, 0.0), half_, r),
    box(p + vec2(0.0, 1.0), half_, r) - box(p - vec2(0.0, 1.0), half_, r)) + 0.0001);
  vec2 light = vec2(cos(uAngle), sin(uAngle));
  float facing = dot(n, light);

  float rim = smoothstep(-2.2, -0.2, d);
  float bevel = smoothstep(-18.0, 0.0, d);
  float spec = rim * (pow(max(facing, 0.0), 3.0) + 0.55 * pow(max(-facing, 0.0), 3.0));
  float glow = bevel * bevel * (0.10 + 0.14 * abs(facing));
  float sheen = 0.07 * (1.0 - smoothstep(0.0, 0.75, pos.y / uSize.y));

  vec3 tint = mix(vec3(0.55, 0.85, 1.0), vec3(1.0, 0.72, 0.58), pos.x / uSize.x);
  float a = clamp((spec * 0.95 + glow + sheen + rim * 0.12) * uStrength, 0.0, 1.0);
  vec3 color = mix(tint, vec3(1.0), clamp(spec + sheen * 4.0, 0.0, 1.0));
  float aa = clamp(0.5 - d, 0.0, 1.0);
  fragColor = vec4(color * a, a) * aa;
}
