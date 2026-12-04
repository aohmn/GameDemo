shader_type spatial;
render_mode diffuse_lambert, specular_disabled;

uniform vec4 grass_color : source_color = vec4(0.24, 0.39, 0.16, 1.0);
uniform vec4 dirt_color : source_color = vec4(0.36, 0.25, 0.14, 1.0);
uniform vec4 path_color : source_color = vec4(0.30, 0.22, 0.14, 1.0);
uniform vec4 rock_color : source_color = vec4(0.39, 0.39, 0.36, 1.0);
uniform vec4 dry_grass_color : source_color = vec4(0.43, 0.39, 0.20, 1.0);
uniform vec4 horizon_fade_color : source_color = vec4(0.55, 0.69, 0.72, 1.0);
uniform float horizon_fade_strength : hint_range(0.0, 1.0) = 0.0;

uniform float grass_dirt_noise_scale : hint_range(0.02, 2.0) = 0.16;
uniform float rock_slope_start : hint_range(0.0, 1.0) = 0.58;
uniform float rock_slope_end : hint_range(0.0, 1.0) = 0.82;
uniform float detail_scale : hint_range(0.1, 30.0) = 7.0;
uniform float detail_strength : hint_range(0.0, 0.3) = 0.06;
uniform float path_width : hint_range(0.5, 5.0) = 1.35;
uniform float path_softness : hint_range(0.1, 2.0) = 0.65;
uniform float normal_detail_strength : hint_range(0.0, 0.25) = 0.055;
uniform float distance_fade_start : hint_range(5.0, 100.0) = 28.0;
uniform float distance_fade_end : hint_range(10.0, 180.0) = 72.0;

uniform vec4 instance_tint : source_color = vec4(1.0);
uniform float terrain_variation = 0.0;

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

float segment_distance(vec2 point, vec2 start_point, vec2 end_point) {
	vec2 segment = end_point - start_point;
	float segment_length_squared = max(dot(segment, segment), 0.001);
	float along = clamp(dot(point - start_point, segment) / segment_length_squared, 0.0, 1.0);
	return length(point - (start_point + segment * along));
}

void vertex() {
	ground_local_position = VERTEX;
	ground_local_normal = NORMAL;
}

void fragment() {
	vec2 position = ground_local_position.xz;
	float upward = clamp(abs(normalize(ground_local_normal).y), 0.0, 1.0);
	float slope_rock = 1.0 - smoothstep(rock_slope_start, rock_slope_end, upward);

	float octave_large = value_noise(position * grass_dirt_noise_scale * 0.45);
	float octave_medium = value_noise(position * grass_dirt_noise_scale * 1.0);
	float octave_small = value_noise(position * grass_dirt_noise_scale * 2.2);
	float patch_noise = octave_large * 0.52 + octave_medium * 0.31 + octave_small * 0.17;
	float grass_mask = smoothstep(0.34, 0.68, patch_noise);
	float dry_mask = smoothstep(0.64, 0.86, patch_noise + (octave_small - 0.5) * 0.24);
	vec3 grass_tone = mix(grass_color.rgb, dry_grass_color.rgb, dry_mask * 0.38);
	vec3 flat_ground = mix(dirt_color.rgb, grass_tone, grass_mask);

	float path_distance = segment_distance(position, vec2(0.0, 8.0), vec2(0.0, 17.0));
	path_distance = min(path_distance, segment_distance(position, vec2(0.0, 17.0), vec2(-14.0, 18.0)));
	path_distance = min(path_distance, segment_distance(position, vec2(0.0, 17.0), vec2(14.0, 18.0)));
	path_distance = min(path_distance, segment_distance(position, vec2(0.0, 8.0), vec2(0.0, 3.0)));
	path_distance = min(path_distance, segment_distance(position, vec2(0.0, 3.0), vec2(-8.0, 2.2)));
	path_distance = min(path_distance, segment_distance(position, vec2(0.0, 3.0), vec2(8.0, 2.2)));
	float path_mask = 1.0 - smoothstep(path_width, path_width + path_softness, path_distance);
	float path_wear = 0.92 + octave_small * 0.12;
	flat_ground = mix(flat_ground, path_color.rgb * path_wear, path_mask * (1.0 - slope_rock));

	float pebble_cells = hash_2d(floor(position * 5.5));
	float pebble_mask = smoothstep(0.82, 0.97, pebble_cells) * (1.0 - grass_mask * 0.72);
	flat_ground = mix(flat_ground, rock_color.rgb * 0.88, pebble_mask * 0.28);

	vec3 terrain_color = mix(flat_ground, rock_color.rgb, slope_rock);
	float camera_distance = length(VERTEX);
	float detail_fade = 1.0 - smoothstep(distance_fade_start, distance_fade_end, camera_distance);
	float grain = sin(position.x * detail_scale * 2.1) * cos(position.y * detail_scale * 1.7);
	terrain_color *= 1.0 + grain * detail_strength * detail_fade;

	vec3 tangent_x = normalize(dFdx(VERTEX));
	vec3 tangent_y = normalize(dFdy(VERTEX));
	float normal_x = sin(position.x * detail_scale * 1.9) * normal_detail_strength * detail_fade;
	float normal_y = cos(position.y * detail_scale * 1.6) * normal_detail_strength * detail_fade;
	NORMAL = normalize(NORMAL + tangent_x * normal_x + tangent_y * normal_y);

	float horizon_blend = horizon_fade_strength * smoothstep(-0.25, 0.85, ground_local_position.y);
	ALBEDO = mix(terrain_color, horizon_fade_color.rgb, horizon_blend) * instance_tint.rgb;
	ROUGHNESS = mix(0.96, 0.84, pebble_mask * (1.0 - slope_rock));
}
