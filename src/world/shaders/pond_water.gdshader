shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_disabled;

uniform vec4 shallow_color : source_color = vec4(0.298, 0.651, 0.659, 0.88);
uniform vec4 deep_color : source_color = vec4(0.118, 0.306, 0.431, 0.96);
uniform vec4 foam_color : source_color = vec4(0.851, 0.957, 0.961, 1.0);
uniform float wave_speed : hint_range(0.0, 2.0) = 0.65;
uniform float foam_width : hint_range(0.01, 0.35) = 0.12;

void vertex() {
	float wave = sin(VERTEX.x * 1.4 + TIME * wave_speed) * cos(VERTEX.z * 1.3 - TIME * wave_speed * 0.8);
	VERTEX.y += wave * 0.025;
}

void fragment() {
	vec2 centered = UV * 2.0 - 1.0;
	float dist = length(centered);

	float ripple = sin(dist * 18.0 - TIME * wave_speed * 3.0) * 0.025;
	float depth_mask = clamp(1.0 - (dist + ripple) * 0.95, 0.0, 1.0);

	vec3 water_rgb = mix(shallow_color.rgb, deep_color.rgb, smoothstep(0.15, 0.72, depth_mask));

	float edge = clamp(dist + ripple * 1.5, 0.0, 1.0);
	float foam_mask = smoothstep(1.0 - foam_width, 1.0 - foam_width * 0.35, edge);
	float fall_foam = smoothstep(0.26, 0.04, length(UV - vec2(0.76, 0.22)));
	float total_foam = clamp(foam_mask * 0.85 + fall_foam * 0.9, 0.0, 1.0);

	ALBEDO = mix(water_rgb, foam_color.rgb, total_foam);
	ALPHA = mix(shallow_color.a, 1.0, max(depth_mask * 0.5, total_foam));
	ROUGHNESS = mix(0.22, 0.85, total_foam);
}
