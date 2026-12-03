shader_type spatial;
render_mode diffuse_lambert, specular_disabled;

uniform vec4 grass_color : source_color = vec4(0.24, 0.39, 0.16, 1.0);
uniform vec4 dirt_color : source_color = vec4(0.36, 0.25, 0.14, 1.0);
uniform vec4 rock_color : source_color = vec4(0.39, 0.39, 0.36, 1.0);
uniform vec4 dry_grass_color : source_color = vec4(0.43, 0.39, 0.20, 1.0);

uniform float grass_dirt_noise_scale : hint_range(0.05, 8.0) = 1.2;
uniform float rock_slope_start : hint_range(0.0, 1.0) = 0.58;
uniform float rock_slope_end : hint_range(0.0, 1.0) = 0.82;
uniform float detail_scale : hint_range(0.1, 30.0) = 7.0;
uniform float detail_strength : hint_range(0.0, 0.3) = 0.06;

instance uniform vec4 instance_tint : source_color = vec4(1.0);
instance uniform float terrain_variation = 0.0;

varying vec3 ground_local_position;
varying vec3 ground_local_normal;

float hash_2d(vec2 point) {
	return fract(sin(dot(point, vec2(127.1, 311.7)) + terrain_variation) * 43758.5453);
}

float value_noise(vec2 point) {
	vec2 cell = floor(point);
	vec2 blend = fract(point);
	blend = blend * blend * (3.0 - 2.0 * blend);
	float bottom = mix(hash_2d(cell), hash_2d(cell + vec2(1.0, 0.0)), blend.x);
	float top = mix(hash_2d(cell + vec2(0.0, 1.0)), hash_2d(cell + vec2(1.0, 1.0)), blend.x);
	return mix(bottom, top, blend.y);
}

void vertex() {
	ground_local_position = VERTEX;
	ground_local_normal = NORMAL;
}

void fragment() {
	vec2 position = ground_local_position.xz;
	float upward = clamp(abs(normalize(ground_local_normal).y), 0.0, 1.0);
	float slope_rock = 1.0 - smoothstep(rock_slope_start, rock_slope_end, upward);

	float broad_noise = value_noise(position * grass_dirt_noise_scale);
	float patch_noise = value_noise(position * grass_dirt_noise_scale * 3.7);
	float grass_mask = smoothstep(0.30, 0.72, broad_noise * 0.72 + patch_noise * 0.28);
	float dry_mask = smoothstep(0.62, 0.86, value_noise(position * 2.9 + vec2(19.4, 7.2)));
	vec3 grass_tone = mix(grass_color.rgb, dry_grass_color.rgb, dry_mask * 0.42);
	vec3 flat_ground = mix(dirt_color.rgb, grass_tone, grass_mask);

	float fine_grain = value_noise(position * detail_scale);
	float micro_grain = value_noise(position * detail_scale * 2.8);
	float grain = (fine_grain - 0.5) * 0.7 + (micro_grain - 0.5) * 0.3;
	flat_ground *= 1.0 + grain * detail_strength;

	float pebble_cells = hash_2d(floor(position * 5.5));
	float pebble_mask = smoothstep(0.78, 0.96, pebble_cells) * (1.0 - grass_mask * 0.72);
	flat_ground = mix(flat_ground, rock_color.rgb * 0.88, pebble_mask * 0.32);

	vec3 terrain_color = mix(flat_ground, rock_color.rgb, slope_rock);
	ALBEDO = terrain_color * instance_tint.rgb;
	ROUGHNESS = mix(0.96, 0.84, pebble_mask * (1.0 - slope_rock));
}
