shader_type sky;

uniform vec3 sky_top_color : source_color = vec3(0.02, 0.03, 0.08);
uniform vec3 sky_horizon_color : source_color = vec3(0.07, 0.09, 0.15);
uniform vec3 moon_color : source_color = vec3(0.96, 0.93, 0.82);
uniform vec3 moon_direction = vec3(-0.32, 0.38, -0.86);
uniform float moon_size : hint_range(0.01, 0.15) = 0.042;
uniform float star_density : hint_range(60.0, 300.0) = 170.0;


float hash(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}


void sky() {
	vec3 dir = normalize(EYEDIR);
	float horizon_factor = clamp(dir.y * 2.4, 0.0, 1.0);
	vec3 col = mix(sky_horizon_color, sky_top_color, horizon_factor);

	// Bintang berkelip di atas cakrawala.
	if (dir.y > 0.04) {
		vec3 star_grid = floor(dir * star_density);
		float h = hash(star_grid);
		if (h > 0.991) {
			float twinkle = 0.65 + 0.35 * sin(TIME * 2.2 + h * 100.0);
			float fade_horizon = smoothstep(0.04, 0.22, dir.y);
			col += vec3(0.85, 0.92, 1.0) * twinkle * fade_horizon;
		}
	}

	// Bulan purnama dengan pendar lembut.
	vec3 m_dir = normalize(moon_direction);
	float moon_dist = distance(dir, m_dir);
	if (moon_dist < moon_size) {
		col = moon_color * 1.45;
	} else if (moon_dist < moon_size * 3.8) {
		float glow = 1.0 - ((moon_dist - moon_size) / (moon_size * 2.8));
		col += moon_color * pow(glow, 2.4) * 0.3;
	}

	COLOR = col;
}
