shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 base_color : source_color = vec4(0.72, 0.42, 0.16, 1.0);
uniform vec4 accent_color : source_color = vec4(0.92, 0.68, 0.32, 1.0);
uniform vec4 glow_color : source_color = vec4(0.3, 0.75, 1.0, 1.0);
uniform float glow_strength : hint_range(0.0, 2.0) = 0.0;
uniform float scale_frequency : hint_range(4.0, 40.0) = 18.0;

void fragment() {
	vec2 scale_uv = UV * vec2(scale_frequency, scale_frequency * 0.65);
	float row_shift = mod(floor(scale_uv.y), 2.0) * 0.5;
	vec2 cell_uv = fract(vec2(scale_uv.x + row_shift, scale_uv.y)) - vec2(0.5);
	float scale_edge = smoothstep(0.34, 0.46, length(cell_uv));
	float belly = smoothstep(0.18, 0.82, UV.y);
	vec3 fish_color = mix(base_color.rgb, accent_color.rgb, scale_edge * 0.22);
	fish_color = mix(fish_color, base_color.rgb * 0.58, belly * 0.42);
	ALBEDO = fish_color;
	METALLIC = 0.28;
	ROUGHNESS = 0.34;
	EMISSION = glow_color.rgb * glow_strength * 0.35;
}
