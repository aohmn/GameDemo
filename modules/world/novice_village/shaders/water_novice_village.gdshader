shader_type spatial;
render_mode blend_mix, depth_draw_opaque, diffuse_lambert, specular_schlick_ggx;

uniform vec4 shallow_color : source_color = vec4(0.35, 0.62, 0.55, 1.0);
uniform vec4 deep_color : source_color = vec4(0.08, 0.28, 0.29, 1.0);
uniform vec4 reflection_color : source_color = vec4(0.48, 0.58, 0.52, 1.0);
uniform vec4 foam_color : source_color = vec4(0.55, 0.61, 0.52, 1.0);
uniform float wave_scale : hint_range(0.1, 5.0) = 1.15;
uniform float wave_speed : hint_range(0.0, 3.0) = 0.42;
uniform float wave_height : hint_range(0.0, 0.12) = 0.018;
uniform float wave_phase = 0.0;
uniform float normal_scale : hint_range(2.0, 48.0) = 13.0;
uniform float normal_speed : hint_range(0.0, 2.0) = 0.28;
uniform float normal_strength : hint_range(0.0, 0.25) = 0.055;
uniform float fresnel_power : hint_range(0.5, 8.0) = 3.8;
uniform float fresnel_strength : hint_range(0.0, 0.5) = 0.12;
uniform float foam_width : hint_range(0.0, 0.2) = 0.035;
uniform float foam_strength : hint_range(0.0, 0.5) = 0.16;

float hash21(vec2 point) {
	vec2 p = fract(point * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float value_noise(vec2 point) {
	vec2 cell = floor(point);
	vec2 local = fract(point);
	local = local * local * (3.0 - 2.0 * local);
	float a = hash21(cell);
	float b = hash21(cell + vec2(1.0, 0.0));
	float c = hash21(cell + vec2(0.0, 1.0));
	float d = hash21(cell + vec2(1.0, 1.0));
	return mix(mix(a, b, local.x), mix(c, d, local.x), local.y);
}

void vertex() {
	vec2 point = VERTEX.xz * wave_scale;
	float wave_a = sin(dot(point, vec2(0.78, 0.62)) + TIME * wave_speed + wave_phase);
	float wave_b = cos(dot(point, vec2(-0.48, 0.88)) * 1.37 - TIME * wave_speed * 0.73 + wave_phase * 1.31);
	VERTEX.y += (wave_a + wave_b * 0.42) * wave_height;
}

void fragment() {
	float ripple_a = sin(UV.x * normal_scale + UV.y * 4.0 + TIME * normal_speed);
	float ripple_b = cos(UV.y * normal_scale * 0.82 - UV.x * 3.0 - TIME * normal_speed * 0.76);
	vec3 tangent_x = normalize(dFdx(VERTEX));
	vec3 tangent_y = normalize(dFdy(VERTEX));
	NORMAL = normalize(NORMAL + tangent_x * ripple_a * normal_strength + tangent_y * ripple_b * normal_strength);

	float broad_noise = value_noise(UV * 7.0 + vec2(TIME * 0.012, -TIME * 0.009));
	float fine_noise = value_noise(UV * 31.0 - vec2(TIME * 0.025, TIME * 0.018));
	float depth_tone = clamp(0.28 + broad_noise * 0.38 + fine_noise * 0.12, 0.0, 1.0);
	vec3 water_color = mix(deep_color.rgb, shallow_color.rgb, depth_tone);
	float ripple_light = max(0.0, ripple_a * ripple_b) * 0.035;
	water_color += reflection_color.rgb * ripple_light;

	float fresnel = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), fresnel_power);
	water_color = mix(water_color, reflection_color.rgb, fresnel * fresnel_strength);

	float edge_distance = min(min(UV.x, 1.0 - UV.x), min(UV.y, 1.0 - UV.y));
	float edge_noise = value_noise(UV * 24.0) * 0.012;
	float shore = 1.0 - smoothstep(foam_width, foam_width + 0.035, edge_distance + edge_noise);
	float shore_ripple = 0.78 + 0.22 * sin((UV.x + UV.y) * 42.0 + TIME * 0.65);
	water_color = mix(water_color, foam_color.rgb, shore * shore_ripple * foam_strength);

	ALBEDO = water_color;
	ALPHA = 0.62;
	ROUGHNESS = 0.2;
	METALLIC = 0.0;
	SPECULAR = 0.28;
}
