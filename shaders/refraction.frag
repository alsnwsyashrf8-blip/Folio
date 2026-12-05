#version 460 core
#include <flutter/runtime_effect.glsl>

precision highp float;

uniform vec2 uSize;     // set by the engine
uniform vec4 uRect;     // glass rectangle on screen, physical pixels
uniform float uRadius;
uniform sampler2D uTexture; // set by the engine

out vec4 fragColor;

float box(vec2 p, vec2 b, float r) {
  vec2 q = abs(p) - b + r;
  return length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - r;
}

vec4 backdrop(vec2 pos) {
  vec2 uv = clamp(pos / uSize, 0.0, 1.0);
#ifdef IMPELLER_TARGET_OPENGLES
  uv.y = 1.0 - uv.y;
#endif
  return texture(uTexture, uv);
}

void main() {
  vec2 pos = FlutterFragCoord().xy;
  vec2 half_ = uRect.zw * 0.5;
  vec2 p = pos - uRect.xy - half_;
  float r = min(uRadius, min(half_.x, half_.y));
  float d = box(p, half_, r);
  vec2 n = normalize(vec2(
    box(p + vec2(1.0, 0.0), half_, r) - box(p - vec2(1.0, 0.0), half_, r),
    box(p + vec2(0.0, 1.0), half_, r) - box(p - vec2(0.0, 1.0), half_, r)) + 0.0001);
  float band = max(min(r, min(half_.x, half_.y) * 0.8), 1.0);
  float t = clamp(1.0 + d / band, 0.0, 1.0);
  if (d > 0.0) t = 0.0;
  // The curved edge bends what is behind it, red and blue by different amounts.
  vec2 bend = -n * t * t * band * 0.9;
  vec4 mid = backdrop(pos + bend);
  float red = backdrop(pos + bend * 1.12).r;
  float blue = backdrop(pos + bend * 0.88).b;
  fragColor = vec4(red, mid.g, blue, mid.a);
}
