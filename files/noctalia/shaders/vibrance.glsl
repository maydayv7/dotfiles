vec4 screen(vec2 uv) {
  vec4 color = umbriel_sample(uv);
  float luma = dot(color.rgb, vec3(0.2126, 0.7152, 0.0722));
  float low = min(color.r, min(color.g, color.b));
  float high = max(color.r, max(color.g, color.b));
  float chroma = high - low;

  // Boost muted colors while leaving neutrals and saturated highlights alone
  float headroom = min(low, color.a - high);
  float gain = min(0.24 * (1.0 - chroma), headroom / max(chroma, 0.001));
  return vec4(color.rgb + gain * (color.rgb - vec3(luma)), color.a);
}
