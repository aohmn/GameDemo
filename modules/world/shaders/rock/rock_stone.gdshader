shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec4 stone_dark : source_color = vec4(0.20, 0.22, 0.23, 1.0);
uniform vec4 stone_mid : source_color = vec4(0.39, 0.40, 0.38, 1.0);
uniform vec4 stone_light : source_color = vec4(0.61, 0.59, 0.53, 1.0);
uniform vec4 mineral_warm : source_color = vec4(0.48, 0.39, 0.27, 1.0);
uniform vec4 moss_color : source_color = vec4(0.15, 0.24, 0.09, 1.0);
uniform float noise_scale : hint_range(1.0, 48.0, 1.0) = 12.0;
uniform float detail_scale : hint_range(1.0, 96.0, 1.0) = 31.0;
uniform float strata_frequency : hint_range(1.0, 40.0, 1.0) = 14.0;
uniform float slope_darkening : hint_range(0.0, 1.0, 0.01) = 0.28;
uniform float color_contrast : hint_range(0.1, 2.0, 0.01) = 1.0;
uniform float moss_strength : hint_range(0.0, 1.0) = 0.22;
uniform float moss_upward_threshold : hint_range(0.0, 1.0) = 0.55;
uniform float wet_edge_level : hint_range(-1.5, 0.5) = -0.65;
uniform float wet_edge_height : hint_range(0.05, 1.0) = 0.28;
uniform float wet_edge_strength : hint_range(0.0, 1.0) = 0.3;
instance uniform vec4 instance_tint : source_color = vec4(1.0);
instance uniform float instance_variation = 0.0;

varying vec3 rock_position;
varying vec3 rock_local_normal;

float hash_noise(vec3 p) {
	p = fract(p * 0.3183099 + vec3(0.1, 0.2, 0.3));
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float value_noise(vec3 p) {
	vec3 cell = floor(p);
	vec3 local = fract(p);
	local = local * local * (3.0 - 2.0 * local);
	float n000 = hash_noise(cell);
	float n100 = hash_noise(cell + vec3(1.0, 0.0, 0.0));
	float n010 = hash_noise(cell + vec3(0.0, 1.0, 0.0));
	float n110 = hash_noise(cell + vec3(1.0, 1.0, 0.0));
	float n001 = hash_noise(cell + vec3(0.0, 0.0, 1.0));
	float n101 = hash_noise(cell + vec3(1.0, 0.0, 1.0));
	float n011 = hash_noise(cell + vec3(0.0, 1.0, 1.0));
	float n111 = hash_noise(cell + vec3(1.0, 1.0, 1.0));
	float nx00 = mix(n000, n100, local.x);
	float nx10 = mix(n010, n110, local.x);
	float nx01 = mix(n001, n101, local.x);
	float nx11 = mix(n011, n111, local.x);
	return mix(mix(nx00, nx10, local.y), mix(nx01, nx11, local.y), local.z);
}

void vertex() {
	rock_position = VERTEX;
	rock_local_normal = NORMAL;
}

void fragment() {
	float broad_noise = value_noise(rock_position * noise_scale);
	float fine_noise = value_noise(rock_position * detail_scale);
	float strata_noise = value_noise(rock_position * vec3(noise_scale * 0.62, strata_frequency, noise_scale * 0.62));
	float strata_wave = sin(rock_position.y * strata_frequency + (strata_noise - 0.5) * 2.4);
	float strata_mask = smoothstep(-0.72, 0.78, strata_wave);
	float pattern = clamp((broad_noise * 0.52 + fine_noise * 0.25 + strata_mask * 0.23 - 0.5) * color_contrast + 0.5 + instance_variation, 0.0, 1.0);
	vec3 stone_color = mix(stone_dark.rgb, stone_mid.rgb, smoothstep(0.08, 0.68, pattern));
	stone_color = mix(stone_color, stone_light.rgb, smoothstep(0.58, 0.96, pattern) * 0.55);

	float mineral_band = 1.0 - smoothstep(0.025, 0.13, abs(fine_noise - broad_noise * 0.72 - 0.14));
	stone_color = mix(stone_color, mineral_warm.rgb, mineral_band * 0.12);
	stone_color *= 0.91 + broad_noise * 0.14;

	float slope = 1.0 - abs(normalize(rock_local_normal).y);
	stone_color *= 1.0 - slope * slope_darkening;
	float moss_mask = smoothstep(moss_upward_threshold, 0.96, rock_local_normal.y) * moss_strength;
	stone_color = mix(stone_color, moss_color.rgb, moss_mask);
	float wet_mask = 1.0 - smoothstep(wet_edge_level, wet_edge_level + wet_edge_height, rock_position.y);
	stone_color *= 1.0 - wet_mask * wet_edge_strength;

	ALBEDO = stone_color * instance_tint.rgb;
	ROUGHNESS = mix(0.98, 0.76, fine_noise * 0.32 + mineral_band * 0.16 + wet_mask * 0.18);
	METALLIC = 0.0;
}
