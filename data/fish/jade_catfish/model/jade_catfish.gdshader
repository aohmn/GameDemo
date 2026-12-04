shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 base_color : source_color = vec4(0.11, 0.4, 0.25, 1.0);
uniform vec4 accent_color : source_color = vec4(0.34, 0.74, 0.46, 1.0);
uniform vec4 fin_color : source_color = vec4(0.07, 0.25, 0.16, 1.0);
uniform vec4 rim_color : source_color = vec4(0.34, 0.74, 0.46, 1.0);
uniform vec4 glow_color : source_color = vec4(0.34, 0.74, 0.46, 1.0);
uniform float rim_strength : hint_range(0.0, 1.0) = 0.3;
uniform float emission_strength : hint_range(0.0, 1.0) = 0.0;
uniform float boss_pulse : hint_range(0.0, 1.0) = 0.0;

varying float part_type;

void vertex() {
	float tail_weight: float = smoothstep(-0.12, 0.92, VERTEX.z);
	VERTEX.x += sin(TIME * 3.1 - VERTEX.z * 1.8) * 0.055 * tail_weight;
	part_type = COLOR.r;
}

void fragment() {
	vec3 fish_color: vec3 = base_color.rgb;
	if (part_type > 0.15 && part_type < 0.45) {
		fish_color = fin_color.rgb;
	} elif (part_type > 0.45 && part_type < 0.7) {
		fish_color = accent_color.rgb;
	} elif (part_type > 0.8) {
		fish_color = vec3(0.012, 0.025, 0.016);
	}
	float vein_wave: float = abs(sin(UV.x * 27.0 + sin(UV.y * 12.0) * 1.4));
	float vein_mask: float = smoothstep(0.94, 0.985, vein_wave) * (1.0 - step(0.15, part_type));
	fish_color = mix(fish_color, accent_color.rgb, vein_mask * 0.38);
	float rim: float = pow(1.0 - max(dot(normalize(NORMAL), normalize(VIEW)), 0.0), 2.4);
	fish_color += rim_color.rgb * rim * rim_strength;
	ALBEDO = fish_color;
	METALLIC = 0.12;
	ROUGHNESS = 0.32;
	float pulse: float = mix(1.0, 0.7 + 0.3 * (0.5 + 0.5 * sin(TIME * 2.8)), boss_pulse);
	EMISSION = glow_color.rgb * emission_strength * pulse;
}
