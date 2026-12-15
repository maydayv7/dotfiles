vec4 screen(vec2 uv) {
  vec4 color = umbriel_sample(uv);
  return vec4(color.rgb * 0.3, color.a);
}
