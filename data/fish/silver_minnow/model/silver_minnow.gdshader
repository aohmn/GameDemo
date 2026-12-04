shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 base_color : source_color = vec4(0.58, 0.68, 0.73, 1.0);
uniform vec4 accent_color : source_color = vec4(0.82, 0.9, 0.94, 1.0);
uniform vec4 fin_color : source_color = vec4(0.3, 0.5, 0.6, 1.0);
uniform vec4 glow_color : source_color = vec4(0.82, 0.9, 0.94, 1.0);
uniform float emission_strength : hint_range(0.0, 1.0) = 0.0;
uniform float boss_pulse : hint_range(0.0, 1.0) = 0.0;

varying float part_type;

void vertex() {
	float tail_weight: float = smoothstep(-0.08, 0.78, VERTEX.z);
	VERTEX.x += sin(TIME * 3.6 - VERTEX.z * 2.2) * 0.065 * tail_weight;
	part_type = COLOR.r;
}

void fragment() {
	vec3 fish_color: vec3 = base_color.rgb;
	if (part_type > 0.15 && part_type < 0.45) {
		fish_color = fin_color.rgb;
	} elif (part_type > 0.45 && part_type < 0.7) {
		fish_color = accent_color.rgb;
	} elif (part_type > 0.8) {
		fish_color = vec3(0.012, 0.018, 0.024);
	}
	float sheen: float = pow(1.0 - max(dot(normalize(NORMAL), normalize(VIEW)), 0.0), 3.0);
	fish_color += vec3(0.3, 0.38, 0.44) * sheen * 0.3;
	ALBEDO = fish_color;
	METALLIC = 0.78;
	ROUGHNESS = 0.2;
	float pulse: float = mix(1.0, 0.7 + 0.3 * (0.5 + 0.5 * sin(TIME * 3.2)), boss_pulse);
	EMISSION = glow_color.rgb * emission_strength * pulse;
}
