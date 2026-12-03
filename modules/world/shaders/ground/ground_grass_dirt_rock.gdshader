shader_type spatial;
render_mode diffuse_lambert, specular_disabled;

uniform vec4 grass_color : source_color = vec4(0.24, 0.39, 0.16, 1.0);
uniform vec4 dirt_color : source_color = vec4(0.36, 0.25, 0.14, 1.0);
uniform vec4 rock_color : source_color = vec4(0.39, 0.39, 0.36, 1.0);

uniform float grass_dirt_noise_scale : hint_range(0.05, 8.0) = 1.2;
uniform float rock_slope_start : hint_range(0.0, 1.0) = 0.58;
uniform float rock_slope_end : hint_range(0.0, 1.0) = 0.82;
uniform float blend_softness : hint_range(0.01, 0.5) = 0.16;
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
	float upward = clamp(abs(normalize(ground_local_normal).y), 0.0, 1.0);
	float slope_rock = 1.0 - smoothstep(rock_slope_start, rock_slope_end, upward);

	float broad_noise = value_noise(ground_local_position.xz * grass_dirt_noise_scale);
	float grass_mask = smoothstep(0.28, 0.72, broad_noise);
	vec3 flat_ground = mix(dirt_color.rgb, grass_color.rgb, grass_mask);

	float detail_noise = value_noise(ground_local_position.xz * detail_scale);
	flat_ground *= 1.0 + (detail_noise - 0.5) * detail_strength;

	vec3 terrain_color = mix(flat_ground, rock_color.rgb, slope_rock);
	ALBEDO = terrain_color * instance_tint.rgb;
	ROUGHNESS = 1.0;
}
