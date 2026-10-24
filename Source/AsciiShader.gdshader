shader_type canvas_item;

render_mode unshaded;

const vec3 MONOCHROME_SCALE = vec3(0.298912, 0.586611, 0.114478);

uniform sampler2D ascii_tex : source_color, filter_nearest;
uniform vec2 ascii_size = vec2(8.0, 16.0);
uniform vec2 rect_size = vec2(512.0, 512.0);
uniform int available_columns = 10;
uniform int max_columns = 16;
uniform float alpha_threshold : hint_range(0.0, 1.0) = 0.5;

void fragment() {
  vec2 tex_size = vec2(textureSize(TEXTURE, 0));
  vec2 pixel = UV * rect_size;
  vec2 cell = floor(pixel / ascii_size);
  vec2 diff = ascii_size / rect_size;
  vec2 base = cell * diff;

  float lum_sum = 0.0;
  float a_sum = 0.0;
  for (int i = 0; i < 2; i++) {
    for (int j = 0; j < 2; j++) {
      vec2 uv = base + diff * vec2(0.25 + 0.5 * float(i), 0.25 + 0.5 * float(j));
      ivec2 p = clamp(ivec2(uv * tex_size), ivec2(0), ivec2(tex_size) - 1);
      vec4 c = texelFetch(TEXTURE, p, 0);
      lum_sum += dot(c.rgb, MONOCHROME_SCALE) * c.a;
      a_sum += c.a;
    }
  }

  float alpha = a_sum / 4.0;
  if (alpha < alpha_threshold) {
    COLOR = vec4(0.0);
  } else {
    float lum = lum_sum / a_sum;
    int idx = min(int(floor(lum * float(available_columns))), available_columns - 1);

    ivec2 atlas_size = textureSize(ascii_tex, 0);
    vec2 glyph_px = vec2(float(atlas_size.x / max_columns), float(atlas_size.y));

    vec2 glyph = fract(pixel / ascii_size);
    glyph.x = 1.0 - glyph.x;

    ivec2 gp = ivec2(min(floor(glyph * glyph_px), glyph_px - 1.0));
    gp.x += idx * int(glyph_px.x);

    vec4 g = texelFetch(ascii_tex, gp, 0);
    COLOR = vec4(g.rgb, g.a);
  }
}