shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec4 stone_dark : source_color = vec4(0.20, 0.22, 0.23, 1.0);
uniform vec4 stone_mid : source_color = vec4(0.39, 0.40, 0.38, 1.0);
uniform vec4 stone_light : source_color = vec4(0.61, 0.59, 0.53, 1.0);
uniform float noise_scale : hint_range(1.0, 48.0, 1.0) = 12.0;
uniform float detail_scale : hint_range(1.0, 96.0, 1.0) = 31.0;
uniform float slope_darkening : hint_range(0.0, 1.0, 0.01) = 0.28;
uniform float color_contrast : hint_range(0.1, 2.0, 0.01) = 1.0;
instance uniform vec4 instance_tint : source_color = vec4(1.0);
instance uniform float instance_variation = 0.0;

varying vec3 rock_position;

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
}

void fragment() {
	vec3 sample_position = rock_position * noise_scale;
	float broad_noise = value_noise(sample_position);
	float fine_noise = value_noise(rock_position * detail_scale);
	float pattern = clamp((broad_noise * 0.72 + fine_noise * 0.28 - 0.5) * color_contrast + 0.5 + instance_variation, 0.0, 1.0);
	vec3 stone_color = mix(stone_dark.rgb, stone_mid.rgb, smoothstep(0.08, 0.68, pattern));
	stone_color = mix(stone_color, stone_light.rgb, smoothstep(0.58, 0.96, pattern) * 0.55);
	float slope = 1.0 - abs(normalize(NORMAL).y);
	stone_color *= 1.0 - slope * slope_darkening;
	ALBEDO = stone_color * instance_tint.rgb;
	ROUGHNESS = 0.94;
	METALLIC = 0.0;
}
