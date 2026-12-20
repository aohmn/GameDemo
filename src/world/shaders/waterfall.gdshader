shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, unshaded;

uniform sampler2D water_tex : source_color, filter_nearest, repeat_enable;
uniform float scroll_speed : hint_range(0.1, 3.0) = 0.85;
uniform vec4 foam_color : source_color = vec4(0.91, 0.98, 1.0, 1.0);

void fragment() {
	vec2 uv = vec2(UV.x * 1.2, UV.y * 1.6 - TIME * scroll_speed);
	vec3 col = texture(water_tex, uv).rgb;
	float crest = smoothstep(0.14, 0.0, UV.y) + smoothstep(0.84, 1.0, UV.y) * 0.85;
	ALBEDO = mix(col, foam_color.rgb, clamp(crest, 0.0, 1.0));
	ALPHA = 0.96;
}
