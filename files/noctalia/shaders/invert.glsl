vec4 screen(vec2 uv) {
  vec4 color = umbriel_sample(uv);
  return vec4(1.0 - color.rgb, color.a);
}
