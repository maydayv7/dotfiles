vec4 screen(vec2 uv) {
  vec4 color = umbriel_sample(uv);
  float luma = dot(color.rgb, vec3(0.2126, 0.7152, 0.0722));
  vec3 ink = mix(vec3(luma), color.rgb, 0.18);
  return vec4(ink * vec3(1.0, 0.95, 0.85), color.a);
}
