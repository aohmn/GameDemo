shader_type spatial;
render_mode blend_mix, depth_draw_opaque, diffuse_lambert, specular_schlick_ggx;

uniform vec4 shallow_color : source_color = vec4(0.20, 0.66, 0.62, 1.0);
uniform vec4 deep_color : source_color = vec4(0.025, 0.20, 0.34, 1.0);
uniform vec4 reflection_color : source_color = vec4(0.55, 0.82, 0.86, 1.0);
uniform vec4 foam_color : source_color = vec4(0.68, 0.86, 0.79, 1.0);

uniform float wave_scale : hint_range(0.1, 8.0) = 1.4;
uniform float wave_speed : hint_range(0.0, 5.0) = 1.0;
uniform float wave_height : hint_range(0.0, 0.3) = 0.035;
uniform float wave_detail : hint_range(0.0, 4.0) = 1.8;
uniform float fresnel_power : hint_range(0.5, 8.0) = 3.0;
uniform float fresnel_strength : hint_range(0.0, 1.0) = 0.45;
uniform float normal_scale : hint_range(1.0, 80.0) = 24.0;
uniform float normal_speed : hint_range(0.0, 4.0) = 0.65;
uniform float normal_strength : hint_range(0.0, 0.35) = 0.08;
uniform float foam_width : hint_range(0.0, 0.25) = 0.055;
uniform float foam_softness : hint_range(0.001, 0.2) = 0.045;
uniform float foam_strength : hint_range(0.0, 1.0) = 0.38;
uniform float sparkle_scale : hint_range(4.0, 120.0) = 48.0;
uniform float sparkle_speed : hint_range(0.0, 8.0) = 2.0;
uniform float sparkle_strength : hint_range(0.0, 1.0) = 0.16;

uniform vec4 instance_tint : source_color = vec4(1.0);
uniform float wave_phase = 0.0;

void vertex() {
	vec2 position = VERTEX.xz * wave_scale;
	float phase_a = dot(position, vec2(0.82, 0.57)) + TIME * wave_speed + wave_phase;
	float phase_b = dot(position, vec2(-0.38, 0.92)) * wave_detail + TIME * wave_speed * 0.73 + wave_phase * 1.37;
	float wave_a = sin(phase_a);
	float wave_b = sin(phase_b);
	float derivative_x = cos(phase_a) * 0.82 * wave_scale * wave_height;
	derivative_x += cos(phase_b) * -0.38 * wave_scale * wave_detail * wave_height * 0.55;
	float derivative_z = cos(phase_a) * 0.57 * wave_scale * wave_height;
	derivative_z += cos(phase_b) * 0.92 * wave_scale * wave_detail * wave_height * 0.55;
	VERTEX.y += (wave_a + wave_b * 0.55) * wave_height;
	NORMAL = normalize(vec3(-derivative_x, 1.0, -derivative_z));
}

void fragment() {
	float normal_a = sin(UV.x * normal_scale + TIME * normal_speed + wave_phase);
	float normal_b = cos(UV.y * normal_scale * 0.83 - TIME * normal_speed * 0.72 + wave_phase * 1.3);
	vec3 tangent_x = normalize(dFdx(VERTEX));
	vec3 tangent_y = normalize(dFdy(VERTEX));
	NORMAL = normalize(NORMAL + tangent_x * normal_a * normal_strength + tangent_y * normal_b * normal_strength);

	float fresnel = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), fresnel_power);
	vec3 water_color = mix(deep_color.rgb, shallow_color.rgb, 0.38 + normal_a * 0.08);
	water_color = mix(water_color, reflection_color.rgb, fresnel * fresnel_strength);

	float edge_distance = min(min(UV.x, 1.0 - UV.x), min(UV.y, 1.0 - UV.y));
	float foam_mask = 1.0 - smoothstep(foam_width, foam_width + foam_softness, edge_distance);
	float foam_wave = 0.72 + 0.28 * sin((UV.x + UV.y) * normal_scale * 0.7 + TIME * normal_speed * 1.4);
	water_color = mix(water_color, foam_color.rgb, foam_mask * foam_wave * foam_strength);

	float sparkle_pattern = sin(UV.x * sparkle_scale + TIME * sparkle_speed) * cos(UV.y * sparkle_scale * 0.73 - TIME * sparkle_speed * 0.81);
	float sparkle = pow(max(sparkle_pattern, 0.0), 12.0) * sparkle_strength;
	ALBEDO = (water_color + reflection_color.rgb * sparkle) * instance_tint.rgb;
	ALPHA = 0.68;
	ROUGHNESS = 0.2;
	METALLIC = 0.05;
}
