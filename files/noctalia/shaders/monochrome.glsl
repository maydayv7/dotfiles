vec4 screen(vec2 uv) {
  vec4 color = umbriel_sample(uv);
  float luma = dot(color.rgb, vec3(0.299, 0.587, 0.114));
  return vec4(vec3(luma), color.a);
}
