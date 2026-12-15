vec4 screen(vec2 uv) {
  vec4 color = umbriel_sample(uv);
  vec2 offset = uv * 2.0 - 1.0;
  float edge = smoothstep(0.45, 2.0, dot(offset, offset));
  return vec4(color.rgb * (1.0 - 0.16 * edge), color.a);
}
