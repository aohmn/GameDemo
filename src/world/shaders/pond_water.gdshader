shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_disabled;

uniform vec4 shallow_color : source_color = vec4(0.28, 0.62, 0.64, 0.94);
uniform vec4 mid_color : source_color = vec4(0.18, 0.45, 0.56, 0.96);
uniform vec4 deep_color : source_color = vec4(0.11, 0.28, 0.42, 0.99);
uniform vec4 foam_color : source_color = vec4(0.851, 0.957, 0.961, 1.0);
uniform float wave_speed : hint_range(0.0, 2.0) = 0.7;

float hash21(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void vertex() {
	float w = sin(VERTEX.x * 1.1 + TIME * wave_speed) * cos(VERTEX.z * 1.2 - TIME * wave_speed * 0.8);
	VERTEX.y += w * 0.02;
}

void fragment() {
	// Subtle pixel-grid quantization for crisp 2.5D style.
	vec2 puv = floor(UV * 160.0) / 160.0;
	vec2 c = (puv - vec2(0.52, 0.56)) * vec2(1.05, 1.12);
	float wobble = sin(puv.x * 22.0 + TIME * wave_speed * 2.0) * 0.015
		+ cos(puv.y * 18.0 - TIME * wave_speed * 1.6) * 0.015;
	float dist = length(c) + wobble;

	// Deep center -> mid teal -> shallow turquoise.
	vec3 water_rgb = mix(deep_color.rgb, mid_color.rgb, smoothstep(0.14, 0.30, dist));
	water_rgb = mix(water_rgb, shallow_color.rgb, smoothstep(0.28, 0.44, dist));

	// Drifting pixel shimmer & ripples.
	float ring = smoothstep(0.92, 0.99, sin(dist * 56.0 - TIME * wave_speed * 2.5));
	float speck = step(0.965, hash21(floor(puv * 80.0 + vec2(TIME * 0.35, -TIME * 0.2))));
	water_rgb = mix(water_rgb, foam_color.rgb, (ring * 0.14 + speck * 0.22));

	// Crisp white foam edge near pond rim.
	float shore_foam = smoothstep(0.42, 0.46, dist) * (1.0 - smoothstep(0.50, 0.55, dist));
	// Churning waterfall splash pool at upper right (UV ~ 0.68, 0.18).
	float fall_d = length((puv - vec2(0.68, 0.18)) * vec2(0.85, 1.35));
	float fall_pulse = sin(fall_d * 48.0 - TIME * 4.5) * 0.03;
	float fall_foam = smoothstep(0.20, 0.06, fall_d + fall_pulse);

	// Soft foam collar around dock pilings (UV ~ 0.28, 0.48 and 0.42, 0.48).
	float dock_f = smoothstep(0.065, 0.03, length(puv - vec2(0.24, 0.50)))
		+ smoothstep(0.065, 0.03, length(puv - vec2(0.38, 0.50)));

	float total_foam = clamp(max(shore_foam * 0.85, max(fall_foam * 0.95, dock_f * 0.55)), 0.0, 1.0);
	ALBEDO = mix(water_rgb, foam_color.rgb, total_foam);
	ALPHA = 1.0;
	ROUGHNESS = mix(0.28, 0.88, total_foam);
}
