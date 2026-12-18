shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 base_color : source_color = vec4(0.31, 0.39, 0.26, 1.0);
uniform vec4 accent_color : source_color = vec4(0.48, 0.54, 0.34, 1.0);
uniform int surface_style = -1;
uniform vec2 pattern_scale = vec2(1.0, 1.0);

varying vec3 map_world_position;


float hash_cell(vec2 cell) {
	return fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453);
}


void vertex() {
	map_world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}


void fragment() {
	vec2 p = map_world_position.xz * pattern_scale;
	vec3 color = base_color.rgb;

	if (surface_style == 0) {
		float broad_noise = hash_cell(floor(p * 1.4));
		float fine_noise = hash_cell(floor(p * 8.0));
		float grass_variation = 0.10 + broad_noise * 0.22;
		float grass_specks = step(0.93, fine_noise) * 0.10;
		color = mix(base_color.rgb, accent_color.rgb, grass_variation) + grass_specks;
	} else if (surface_style == 1) {
		float long_wave = sin(p.x * 3.1 + sin(p.y * 1.7) * 0.8 + TIME * 0.38);
		float cross_wave = sin(p.y * 4.2 - p.x * 0.7 - TIME * 0.24);
		float glint = smoothstep(0.72, 0.94, long_wave * 0.5 + cross_wave * 0.18 + 0.5);
		color = mix(base_color.rgb, accent_color.rgb, 0.24 + long_wave * 0.10 + glint * 0.20);
	} else if (surface_style == 2) {
		vec2 tile_uv = p * vec2(2.2, 2.6);
		tile_uv.x += mod(floor(tile_uv.y), 2.0) * 0.5;
		vec2 tile_local = fract(tile_uv);
		float edge = min(min(tile_local.x, 1.0 - tile_local.x), min(tile_local.y, 1.0 - tile_local.y));
		float seam = 1.0 - smoothstep(0.025, 0.09, edge);
		float tile_tint = hash_cell(floor(tile_uv)) * 0.24;
		vec3 tile_color = mix(base_color.rgb, accent_color.rgb, tile_tint);
		color = mix(tile_color, base_color.rgb * 0.58, seam * 0.78);
	} else if (surface_style == 3) {
		float grain_wave = sin(p.y * 19.0 + sin(p.x * 2.1) * 1.4);
		float grain_noise = hash_cell(floor(p * vec2(2.0, 12.0)));
		color = mix(base_color.rgb, accent_color.rgb, 0.18 + grain_wave * 0.07 + grain_noise * 0.12);
	} else if (surface_style == 4) {
		float sediment = hash_cell(floor(p * 3.0));
		float pebble = step(0.965, hash_cell(floor(p * 13.0))) * 0.13;
		color = mix(base_color.rgb, accent_color.rgb, 0.12 + sediment * 0.28) + pebble;
	} else if (surface_style == 5) {
		float furrow = 1.0 - smoothstep(0.035, 0.13, abs(fract(p.y * 1.25) - 0.5));
		float crop_variation = hash_cell(floor(p * vec2(2.0, 5.0))) * 0.16;
		color = mix(base_color.rgb, accent_color.rgb, 0.16 + crop_variation + furrow * 0.22);
	}

	ALBEDO = color;
	ROUGHNESS = 0.92;
	SPECULAR = 0.12;
	if (surface_style == 1) {
		ROUGHNESS = 0.34;
		SPECULAR = 0.42;
	}
}
