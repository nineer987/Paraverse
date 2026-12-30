shader_type sky;

uniform vec3 deep_space_color : source_color = vec3(0.012, 0.020, 0.048);
uniform vec3 nebula_primary : source_color = vec3(0.06, 0.28, 0.42);
uniform vec3 nebula_secondary : source_color = vec3(0.24, 0.09, 0.36);
uniform float nebula_intensity : hint_range(0.0, 2.0) = 0.72;
uniform float star_density : hint_range(0.5, 2.5) = 1.25;

float hash31(vec3 p) {
	p = fract(p * 0.1031);
	p += dot(p, p.yzx + 33.33);
	return fract((p.x + p.y) * p.z);
}

float noise3d(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);

	float n000 = hash31(i + vec3(0.0, 0.0, 0.0));
	float n100 = hash31(i + vec3(1.0, 0.0, 0.0));
	float n010 = hash31(i + vec3(0.0, 1.0, 0.0));
	float n110 = hash31(i + vec3(1.0, 1.0, 0.0));
	float n001 = hash31(i + vec3(0.0, 0.0, 1.0));
	float n101 = hash31(i + vec3(1.0, 0.0, 1.0));
	float n011 = hash31(i + vec3(0.0, 1.0, 1.0));
	float n111 = hash31(i + vec3(1.0, 1.0, 1.0));

	float nx00 = mix(n000, n100, f.x);
	float nx10 = mix(n010, n110, f.x);
	float nx01 = mix(n001, n101, f.x);
	float nx11 = mix(n011, n111, f.x);

	float nxy0 = mix(nx00, nx10, f.y);
	float nxy1 = mix(nx01, nx11, f.y);
	return mix(nxy0, nxy1, f.z);
}

float fbm(vec3 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * noise3d(p);
		p = p * 2.05 + vec3(11.3, 7.1, 19.7);
		a *= 0.5;
	}
	return v;
}

float star_layer(vec3 dir, float scale, float threshold) {
	vec3 grid = floor(dir * scale);
	vec3 local = fract(dir * scale) - 0.5;
	float rnd = hash31(grid);
	if (rnd < threshold) {
		return 0.0;
	}
	vec3 jitter = vec3(
		hash31(grid + 13.1) - 0.5,
		hash31(grid + 29.7) - 0.5,
		hash31(grid + 47.3) - 0.5
	) * 0.65;
	float dist = length(local - jitter);
	float core = smoothstep(0.16, 0.015, dist);
	float brightness = (rnd - threshold) / (1.0 - threshold);
	return core * (0.45 + 0.95 * brightness);
}

void sky() {
	vec3 dir = normalize(EYEDIR);

	// Subtle galactic band tilted relative to ecliptic
	vec3 band_axis = normalize(vec3(0.28, 0.88, -0.38));
	float band = exp(-pow(abs(dot(dir, band_axis)) * 3.2, 1.8));

	float n1 = fbm(dir * 3.2 + vec3(1.4, -2.1, 0.7));
	float n2 = fbm(dir * 5.8 + vec3(-3.3, 4.2, -1.9));

	vec3 col = deep_space_color;
	col += nebula_primary * smoothstep(0.36, 0.82, n1) * (0.35 + 0.85 * band) * nebula_intensity;
	col += nebula_secondary * smoothstep(0.42, 0.86, n2) * (0.25 + 0.65 * band) * nebula_intensity * 0.85;

	float s1 = star_layer(dir, 140.0 * star_density, 0.968);
	float s2 = star_layer(dir, 260.0 * star_density, 0.976);
	float s3 = star_layer(dir, 90.0 * star_density, 0.986);

	vec3 star_tint = mix(vec3(0.75, 0.88, 1.0), vec3(1.0, 0.92, 0.78), hash31(floor(dir * 140.0)));
	col += star_tint * (s1 * 1.1 + s2 * 0.75 + s3 * 1.5);

	COLOR = col;
}
