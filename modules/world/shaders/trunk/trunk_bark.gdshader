shader_type spatial;
render_mode diffuse_lambert, specular_disabled;

uniform vec4 bark_root_color : source_color = vec4(0.20, 0.10, 0.045, 1.0);
uniform vec4 bark_tip_color : source_color = vec4(0.48, 0.29, 0.12, 1.0);
uniform vec4 moss_color : source_color = vec4(0.13, 0.22, 0.075, 1.0);
uniform float trunk_height : hint_range(0.1, 20.0) = 2.0;
uniform float root_darkening : hint_range(0.0, 1.0) = 0.3;
uniform float bark_frequency : hint_range(1.0, 50.0) = 18.0;
uniform float bark_contrast : hint_range(0.0, 1.0) = 0.35;
uniform float grain_scale : hint_range(0.1, 10.0) = 2.0;
uniform float strata_frequency : hint_range(1.0, 24.0) = 8.0;
uniform float moss_strength : hint_range(0.0, 1.0) = 0.24;
uniform float moss_upward_threshold : hint_range(0.0, 1.0) = 0.45;
uniform float wet_edge_height : hint_range(0.05, 2.0) = 0.32;
uniform float wet_edge_strength : hint_range(0.0, 1.0) = 0.28;

instance uniform vec4 instance_tint : source_color = vec4(1.0);
instance uniform float bark_variation = 0.0;

varying vec3 trunk_local_position;
varying vec3 trunk_local_normal;

float hash_2d(vec2 point) {
	return fract(sin(dot(point, vec2(127.1, 311.7))) * 43758.5453);
}

float value_noise(vec2 point) {
	vec2 cell = floor(point);
	vec2 blend = fract(point);
	blend = blend * blend * (3.0 - 2.0 * blend);
	float lower = mix(hash_2d(cell), hash_2d(cell + vec2(1.0, 0.0)), blend.x);
	float upper = mix(hash_2d(cell + vec2(0.0, 1.0)), hash_2d(cell + vec2(1.0, 1.0)), blend.x);
	return mix(lower, upper, blend.y);
}

void vertex() {
	trunk_local_position = VERTEX;
	trunk_local_normal = NORMAL;
}

void fragment() {
	float height_factor = clamp(trunk_local_position.y / max(trunk_height, 0.001), 0.0, 1.0);
	float vertical_noise = value_noise(vec2(trunk_local_position.y * grain_scale, bark_variation + 4.0));
	float strata_noise = value_noise(vec2(trunk_local_position.y * grain_scale * 0.42, bark_variation + 17.0));
	float gradient_factor = clamp(height_factor * (1.0 - root_darkening) + vertical_noise * 0.08, 0.0, 1.0);
	vec3 bark_color = mix(bark_root_color.rgb, bark_tip_color.rgb, gradient_factor);

	float around_trunk = atan(trunk_local_position.z, trunk_local_position.x);
	float groove_wave = sin(around_trunk * bark_frequency + (vertical_noise - 0.5) * 1.8);
	float groove_mask = smoothstep(-0.25, 0.62, groove_wave);
	float strata_wave = sin(trunk_local_position.y * strata_frequency + (strata_noise - 0.5) * 2.2);
	float strata_mask = 0.92 + smoothstep(-0.7, 0.8, strata_wave) * 0.08;
	float grain = groove_mask * strata_mask;
	bark_color *= mix(1.0 - bark_contrast, 1.0, grain);

	float upward = clamp(trunk_local_normal.y, 0.0, 1.0);
	float moss_mask = smoothstep(moss_upward_threshold, 0.92, upward) * moss_strength;
	bark_color = mix(bark_color, moss_color.rgb, moss_mask);

	float wet_mask = 1.0 - smoothstep(0.0, wet_edge_height, trunk_local_position.y);
	bark_color *= 1.0 - wet_mask * wet_edge_strength;
	ALBEDO = bark_color * instance_tint.rgb;
	ROUGHNESS = mix(0.92, 0.72, wet_mask * 0.45);
}
