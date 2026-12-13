shader_type spatial;
render_mode cull_disabled, depth_draw_opaque;

uniform vec4 leaf_shadow : source_color = vec4(0.09, 0.19, 0.11, 1.0);
uniform vec4 leaf_lit : source_color = vec4(0.22, 0.34, 0.18, 1.0);
uniform float variation_seed = 0.0;

float hash_value(vec2 value) {
	return fract(sin(dot(value, vec2(127.1, 311.7)) + variation_seed * 19.19) * 43758.5453);
}

void fragment() {
	float stem_x = 0.5 + 0.12 * sin(UV.y * 9.0 + variation_seed);
	float stem = 1.0 - smoothstep(0.012, 0.027, abs(UV.x - stem_x));
	float leaf_mask = 0.0;
	float leaf_tone = 0.0;
	for (int leaf_index = 0; leaf_index < 8; leaf_index++) {
		float row = float(leaf_index);
		float center_y = (row + 0.5) / 8.0;
		float center_stem_x = 0.5 + 0.12 * sin(center_y * 9.0 + variation_seed);
		float side = mod(row, 2.0) * 2.0 - 1.0;
		vec2 leaf_delta = UV - vec2(center_stem_x + side * 0.15, center_y);
		leaf_delta *= vec2(2.5, 8.8);
		float leaf_shape = 1.0 - smoothstep(0.52, 0.82, length(leaf_delta));
		float leaf_hash = hash_value(vec2(row, floor(variation_seed * 13.0)));
		if (leaf_hash > 0.16) {
			leaf_mask = max(leaf_mask, leaf_shape);
			leaf_tone = max(leaf_tone, leaf_shape * step(0.52, leaf_hash));
		}
	}
	float cutout = max(stem, leaf_mask);
	if (cutout < 0.48) {
		discard;
	}
	float variation = step(0.5, leaf_tone / max(leaf_mask, 0.001));
	ALBEDO = mix(leaf_shadow.rgb, leaf_lit.rgb, variation);
	ROUGHNESS = 1.0;
}
