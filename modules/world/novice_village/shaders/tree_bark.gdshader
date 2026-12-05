shader_type spatial;
render_mode diffuse_lambert, specular_disabled;

uniform vec4 bark_root_color : source_color = vec4(0.17, 0.085, 0.035, 1.0);
uniform vec4 bark_tip_color : source_color = vec4(0.42, 0.25, 0.12, 1.0);
uniform vec4 moss_color : source_color = vec4(0.16, 0.27, 0.09, 1.0);
uniform float groove_scale : hint_range(4.0, 32.0) = 15.0;
uniform float noise_scale : hint_range(0.5, 8.0) = 2.4;
uniform float moss_height : hint_range(0.2, 3.0) = 1.1;
varying vec3 bark_world_position;
varying vec3 bark_world_normal;
varying vec3 bark_instance_tint;
varying float bark_instance_variation;

float hash3(vec3 p) {
	p = fract(p * 0.3183099 + vec3(0.1, 0.2, 0.3));
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float noise3(vec3 p) {
	vec3 cell = floor(p);
	vec3 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = mix(hash3(cell), hash3(cell + vec3(1.0, 0.0, 0.0)), f.x);
	float b = mix(hash3(cell + vec3(0.0, 1.0, 0.0)), hash3(cell + vec3(1.0, 1.0, 0.0)), f.x);
	float c = mix(hash3(cell + vec3(0.0, 0.0, 1.0)), hash3(cell + vec3(1.0, 0.0, 1.0)), f.x);
	float d = mix(hash3(cell + vec3(0.0, 1.0, 1.0)), hash3(cell + vec3(1.0, 1.0, 1.0)), f.x);
	return mix(mix(a, b, f.y), mix(c, d, f.y), f.z);
}

void vertex() {
	bark_world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	bark_world_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	bark_instance_tint = INSTANCE_CUSTOM.yzw;
	bark_instance_variation = INSTANCE_CUSTOM.x;
}

void fragment() {
	vec3 p = bark_world_position * noise_scale;
	float broad = noise3(p * 0.35);
	float fine = noise3(p * 2.8);
	float vertical_groove = sin((bark_world_position.x + bark_world_position.z) * groove_scale + broad * 4.0);
	float groove = smoothstep(-0.42, 0.55, vertical_groove);
	float crevice = 1.0 - groove;
	float height_noise = clamp(bark_world_position.y / 6.0 + (broad - 0.5) * 0.12, 0.0, 1.0);
	vec3 bark = mix(bark_root_color.rgb, bark_tip_color.rgb, height_noise);
	bark *= 0.72 + broad * 0.28;
	bark *= 1.0 - crevice * 0.28;
	bark *= 0.92 + fine * 0.16 + bark_instance_variation * 0.04;
	float base_mask = 1.0 - smoothstep(0.0, moss_height, bark_world_position.y);
	float moss_mask = base_mask * smoothstep(0.08, 0.82, bark_world_normal.y + broad * 0.35);
	bark = mix(bark, moss_color.rgb * (0.82 + fine * 0.22), moss_mask * 0.82);
	float bump = (fine - 0.5) * 0.12 + crevice * 0.06;
	NORMAL = normalize(NORMAL + vec3(bump, -bump * 0.35, bump));
	ALBEDO = bark * bark_instance_tint;
	ROUGHNESS = 0.94;
}
