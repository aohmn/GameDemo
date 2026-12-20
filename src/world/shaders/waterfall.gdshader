shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, unshaded;

uniform sampler2D water_tex : source_color, filter_nearest, repeat_enable;
uniform float scroll_speed : hint_range(0.1, 3.0) = 0.9;
uniform vec4 foam_color : source_color = vec4(0.90, 0.98, 1.0, 1.0);

void fragment() {
	// Quantized pixel look matching 2.5D style.
	vec2 puv = floor(UV * vec2(48.0, 64.0)) / vec2(48.0, 64.0);
	vec2 uv = vec2(puv.x * 1.15, puv.y * 1.4 - TIME * scroll_speed);
	vec3 col = texture(water_tex, uv).rgb;

	// Soft frothy crest (top) and splash fade (bottom).
	float crest = smoothstep(0.18, 0.0, puv.y);
	float splash = smoothstep(0.72, 1.0, puv.y);
	float side_foam = smoothstep(0.16, 0.04, puv.x) + smoothstep(0.84, 0.96, puv.x);
	float edge_alpha = smoothstep(0.0, 0.14, puv.x) * smoothstep(1.0, 0.86, puv.x);
	float bot_alpha = 1.0 - smoothstep(0.88, 1.0, puv.y) * 0.45;

	float foam = clamp(crest * 0.9 + splash * 0.95 + side_foam * 0.45, 0.0, 1.0);
	ALBEDO = mix(col, foam_color.rgb, foam);
	ALPHA = edge_alpha * bot_alpha * 0.95;
}
