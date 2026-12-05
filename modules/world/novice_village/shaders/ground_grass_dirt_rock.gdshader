shader_type spatial;
render_mode diffuse_lambert, specular_disabled;

uniform vec4 grass_color : source_color = vec4(0.24, 0.39, 0.16, 1.0);
uniform vec4 dirt_color : source_color = vec4(0.36, 0.25, 0.14, 1.0);
uniform vec4 path_color : source_color = vec4(0.30, 0.22, 0.14, 1.0);
uniform vec4 rock_color : source_color = vec4(0.39, 0.39, 0.36, 1.0);
uniform vec4 dry_grass_color : source_color = vec4(0.43, 0.39, 0.20, 1.0);
uniform vec4 horizon_fade_color : source_color = vec4(0.55, 0.69, 0.72, 1.0);
uniform float horizon_fade_strength : hint_range(0.0, 1.0) = 0.0;
uniform float horizon_fade_start : hint_range(5.0, 160.0) = 42.0;
uniform float horizon_fade_end : hint_range(10.0, 240.0) = 108.0;
uniform vec2 pond_center = vec2(0.0, -11.5);
uniform vec2 pond_half_size = vec2(11.0, 8.0);

uniform float grass_dirt_noise_scale : hint_range(0.02, 2.0) = 0.16;
uniform float rock_slope_start : hint_range(0.0, 1.0) = 0.58;
uniform float rock_slope_end : hint_range(0.0, 1.0) = 0.82;
uniform float detail_scale : hint_range(0.1, 30.0) = 7.0;
uniform float detail_strength : hint_range(0.0, 0.3) = 0.06;
uniform float path_width : hint_range(0.5, 5.0) = 1.35;
uniform float path_softness : hint_range(0.1, 2.0) = 0.65;
uniform float normal_detail_strength : hint_range(0.0, 0.25) = 0.075;
uniform float distance_fade_start : hint_range(5.0, 100.0) = 28.0;
uniform float distance_fade_end : hint_range(10.0, 180.0) = 72.0;

uniform vec4 instance_tint : source_color = vec4(1.0);
uniform float terrain_variation = 0.0;

varying vec3 ground_local_position;
varying vec3 ground_local_normal;
varying vec3 ground_world_position;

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
	ground_world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 position = ground_world_position.xz;
	float upward = clamp(abs(normalize(ground_local_normal).y), 0.0, 1.0);
	float slope_rock = 1.0 - smoothstep(rock_slope_start, rock_slope_end, upward);

	float octave_large = value_noise(position * grass_dirt_noise_scale * 0.34);
	float octave_medium = value_noise(position * grass_dirt_noise_scale);
	float octave_small = value_noise(position * grass_dirt_noise_scale * 3.4);
	vec2 warp = vec2(octave_large, octave_medium) - vec2(0.5);
	float warped_patch = value_noise(position * grass_dirt_noise_scale + warp * 2.2);
	float patch_noise = octave_large * 0.42 + octave_medium * 0.25 + octave_small * 0.13 + warped_patch * 0.20;
	float boundary_warp = (octave_large - octave_small) * 0.10;
	float grass_mask = smoothstep(0.34 + boundary_warp, 0.68 + boundary_warp, patch_noise);
	float dry_mask = smoothstep(0.64, 0.86, patch_noise + (octave_small - 0.5) * 0.24);

	vec3 warm_soil = dirt_color.rgb * vec3(1.18, 1.08, 0.92);
	vec3 clay_soil = dirt_color.rgb * vec3(0.66, 0.72, 0.78);
	vec3 soil_tone = mix(warm_soil, clay_soil, smoothstep(0.22, 0.82, patch_noise));
	vec3 grass_tone = mix(grass_color.rgb, dry_grass_color.rgb, dry_mask * 0.38);
	vec3 flat_ground = mix(soil_tone, grass_tone, grass_mask);

	float path_distance = segment_distance(position, vec2(0.0, 8.0), vec2(0.0, 17.0));
	path_distance = min(path_distance, segment_distance(position, vec2(0.0, 17.0), vec2(-14.0, 18.0)));
	path_distance = min(path_distance, segment_distance(position, vec2(0.0, 17.0), vec2(14.0, 18.0)));
	path_distance = min(path_distance, segment_distance(position, vec2(0.0, 8.0), vec2(0.0, 3.0)));
	path_distance = min(path_distance, segment_distance(position, vec2(0.0, 3.0), vec2(-8.0, 2.2)));
	path_distance = min(path_distance, segment_distance(position, vec2(0.0, 3.0), vec2(8.0, 2.2)));
	float path_mask = 1.0 - smoothstep(path_width, path_width + path_softness, path_distance);
	float path_wear = 0.92 + octave_small * 0.12;
	flat_ground = mix(flat_ground, path_color.rgb * path_wear, path_mask * (1.0 - slope_rock));

	vec2 pond_delta = abs(position - pond_center) - pond_half_size;
	float pond_edge_distance = length(max(pond_delta, vec2(0.0))) + min(max(pond_delta.x, pond_delta.y), 0.0);
	float pond_damp = 1.0 - smoothstep(0.8, 4.2, abs(pond_edge_distance));
	float damp_mask = max(pond_damp * 0.72, path_mask * 0.42);
	flat_ground = mix(flat_ground, flat_ground * vec3(0.68, 0.72, 0.72), damp_mask);

	float fine_noise = hash_2d(floor(position * 22.0));
	float pebble_mask = smoothstep(0.80, 0.97, fine_noise) * (1.0 - grass_mask * 0.68);
	flat_ground = mix(flat_ground, rock_color.rgb * 0.88, pebble_mask * 0.34);

	vec3 terrain_color = mix(flat_ground, rock_color.rgb, slope_rock);
	float camera_distance = length(ground_world_position - CAMERA_POSITION_WORLD);
	float detail_fade = 1.0 - smoothstep(distance_fade_start, distance_fade_end, camera_distance);
	float grain = sin(position.x * detail_scale * 2.1) * cos(position.y * detail_scale * 1.7);
	terrain_color *= 1.0 + grain * detail_strength * detail_fade;

	float relief_height = (octave_small - 0.5) * 0.08 + (fine_noise - 0.5) * 0.018;
	vec3 tangent_x = normalize(dFdx(VERTEX));
	vec3 tangent_y = normalize(dFdy(VERTEX));
	float relief_x = dFdx(relief_height) * normal_detail_strength * 18.0;
	float relief_y = dFdy(relief_height) * normal_detail_strength * 18.0;
	NORMAL = normalize(NORMAL - tangent_x * relief_x - tangent_y * relief_y);

	float horizon_distance = length(ground_world_position.xz);
	float horizon_blend = horizon_fade_strength * smoothstep(horizon_fade_start, horizon_fade_end, horizon_distance);
	ALBEDO = mix(terrain_color, horizon_fade_color.rgb, horizon_blend) * instance_tint.rgb;
	ROUGHNESS = mix(0.96, 0.84, pebble_mask * (1.0 - slope_rock));
}
