shader_type canvas_item;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform float color_steps : hint_range(2.0, 32.0) = 8.0;
uniform float dither_strength : hint_range(0.0, 0.2) = 0.035;

void fragment() {
  vec4 source = texture(screen_texture, SCREEN_UV);
  float pattern = mod(floor(FRAGCOORD.x) + floor(FRAGCOORD.y) * 2.0, 4.0);
  float dither = (pattern - 1.5) * dither_strength;
  vec3 stepped = floor(clamp(source.rgb + dither, 0.0, 1.0) * color_steps) / color_steps;
  COLOR = vec4(stepped, source.a);
}