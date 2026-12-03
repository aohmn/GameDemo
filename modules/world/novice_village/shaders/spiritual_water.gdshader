shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 shallow_color : source_color = vec4(0.12, 0.58, 0.52, 1.0);
uniform vec4 deep_color : source_color = vec4(0.012, 0.13, 0.23, 1.0);
uniform vec4 foam_color : source_color = vec4(0.55, 0.82, 0.74, 1.0);
uniform vec4 spirit_glow_color : source_color = vec4(0.12, 0.72, 0.68, 1.0);
uniform float wave_speed = 0.48;
uniform float wave_height = 0.045;
uniform float normal_scale : hint_range(8.0, 120.0) = 52.0;
uniform float normal_strength : hint_range(0.0, 0.3) = 0.09;
uniform float fresnel_power : hint_range(0.5, 8.0) = 2.4;
uniform float fresnel_strength : hint_range(0.0, 1.0) = 0.42;
uniform float foam_width : hint_range(0.0, 0.08) = 0.025;
uniform float foam_strength : hint_range(0.0, 1.0) = 0.48;
uniform float sparkle_strength : hint_range(0.0, 1.0) = 0.22;
uniform float spirit_glow_strength : hint_range(0.0, 2.0) = 0.42;

varying float radial_depth;

void vertex() {
	float first_wave = sin(VERTEX.x * 0.34 + TIME * wave_speed);
	float second_wave = cos(VERTEX.z * 0.41 - TIME * wave_speed * 0.73);
	float crossing_wave = sin((VERTEX.x + VERTEX.z) * 0.22 + TIME * 0.31);
	VERTEX.y += first_wave * wave_height;
	VERTEX.y += second_wave * wave_height * 0.62;
	VERTEX.y += crossing_wave * wave_height * 0.28;
}

void fragment() {
	vec2 centered_uv = UV - vec2(0.5);
	radial_depth = length(centered_uv * vec2(1.0, 0.82));
	float edge_noise = sin(UV.x * 25.0 + UV.y * 9.0) * 0.009;
	edge_noise += cos(UV.y * 31.0 - UV.x * 7.0) * 0.006;
	if (radial_depth > 0.49 + edge_noise) {
		discard;
	}
	float depth = smoothstep(0.07, 0.43, radial_depth);
	float normal_a = sin(UV.x * normal_scale + TIME * 0.7);
	float normal_b = cos(UV.y * normal_scale * 0.83 - TIME * 0.58);
	vec3 tangent_x = normalize(dFdx(VERTEX));
	vec3 tangent_y = normalize(dFdy(VERTEX));
	NORMAL = normalize(NORMAL + tangent_x * normal_a * normal_strength + tangent_y * normal_b * normal_strength);

	float ripple = sin(UV.x * 96.0 + TIME * 1.25) * cos(UV.y * 78.0 - TIME * 0.92);
	float sparkle = pow(max(0.0, sin(UV.x * 38.0 + UV.y * 21.0 + TIME * 0.35)), 12.0);
	float fresnel = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), fresnel_power);
	vec3 water_color = mix(shallow_color.rgb, deep_color.rgb, depth);
	water_color += vec3(0.025, 0.075, 0.07) * ripple * 0.12;
	water_color += vec3(0.22, 0.31, 0.29) * sparkle * sparkle_strength;
	water_color += vec3(0.06, 0.13, 0.15) * fresnel * fresnel_strength;

	float shoreline = 1.0 - smoothstep(0.49 - foam_width, 0.49, radial_depth + edge_noise);
	float foam_wave = 0.78 + 0.22 * sin((UV.x + UV.y) * normal_scale * 0.45 + TIME * 0.9);
	water_color = mix(water_color, foam_color.rgb, shoreline * foam_wave * foam_strength);
	water_color += spirit_glow_color.rgb * spirit_glow_strength * (0.18 + fresnel * 0.5);
	ALBEDO = water_color;
	EMISSION = spirit_glow_color.rgb * spirit_glow_strength * 0.22;
	METALLIC = 0.12;
	ROUGHNESS = 0.14;
	SPECULAR = 0.82;
}
