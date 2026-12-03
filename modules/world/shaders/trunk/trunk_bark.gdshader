shader_type spatial;
render_mode diffuse_lambert, specular_disabled;

uniform vec4 bark_root_color : source_color = vec4(0.20, 0.10, 0.045, 1.0);
uniform vec4 bark_tip_color : source_color = vec4(0.48, 0.29, 0.12, 1.0);
uniform float trunk_height : hint_range(0.1, 20.0) = 3.0;
uniform float root_darkening : hint_range(0.0, 1.0) = 0.3;
uniform float bark_frequency : hint_range(1.0, 50.0) = 18.0;
uniform float bark_contrast : hint_range(0.0, 1.0) = 0.35;
uniform float grain_scale : hint_range(0.1, 10.0) = 2.0;

instance uniform vec4 instance_tint : source_color = vec4(1.0);
instance uniform float bark_variation = 0.0;

varying vec3 trunk_local_position;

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
}

void fragment() {
	float height_factor = clamp(trunk_local_position.y / max(trunk_height, 0.001), 0.0, 1.0);
	float vertical_noise = value_noise(vec2(trunk_local_position.y * grain_scale, bark_variation + 4.0));
	float gradient_factor = clamp(height_factor * (1.0 - root_darkening) + vertical_noise * 0.08, 0.0, 1.0);
	vec3 bark_color = mix(bark_root_color.rgb, bark_tip_color.rgb, gradient_factor);

	float grain_wave = sin(trunk_local_position.x * bark_frequency + sin(trunk_local_position.y * 3.0 + bark_variation) * 1.8);
	float grain_noise = value_noise(vec2(trunk_local_position.x * bark_frequency * 0.12, trunk_local_position.y * grain_scale * 2.0 + bark_variation));
	float grain = smoothstep(-0.35, 0.75, grain_wave + (grain_noise - 0.5) * 0.8);
	float bark_mask = mix(1.0 - bark_contrast, 1.0, grain);
	bark_color *= bark_mask;
	ALBEDO = bark_color * instance_tint.rgb;
	ROUGHNESS = 1.0;
}
