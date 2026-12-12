shader_type spatial;

uniform vec4 albedo : source_color = vec4(0.72, 0.72, 0.72, 1.0);
uniform vec2 internal_resolution = vec2(426.0, 240.0);
uniform sampler2D albedo_texture : source_color, filter_nearest, repeat_enable;
uniform bool use_albedo_texture = false;

void vertex() {
  vec4 clip_position = PROJECTION_MATRIX * MODELVIEW_MATRIX * vec4(VERTEX, 1.0);
  vec2 pixel_step = vec2(2.0) / internal_resolution;
  vec2 snapped = floor((clip_position.xy / clip_position.w) / pixel_step + 0.5) * pixel_step;
  POSITION = vec4(snapped * clip_position.w, clip_position.z, clip_position.w);
}

void fragment() {
	vec4 texel = vec4(1.0);
	if (use_albedo_texture) {
		texel = texture(albedo_texture, UV);
	}
	ALBEDO = albedo.rgb * texel.rgb;
	ALPHA = albedo.a * texel.a;
}
