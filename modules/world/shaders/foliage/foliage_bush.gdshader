shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;

uniform vec4 leaf_color : source_color = vec4(0.20, 0.40, 0.16, 1.0);
uniform vec4 leaf_highlight : source_color = vec4(0.38, 0.58, 0.22, 1.0);
uniform vec4 leaf_shadow : source_color = vec4(0.10, 0.25, 0.12, 1.0);
uniform float color_band : hint_range(0.0, 1.0) = 0.4;
uniform float sway_speed : hint_range(0.0, 5.0) = 0.8;
uniform float sway_frequency : hint_range(0.0, 8.0) = 2.5;
uniform float sway_height : hint_range(0.1, 4.0) = 1.2;
uniform vec2 wind_direction = vec2(1.0, 0.2);

instance uniform vec4 instance_tint : source_color = vec4(1.0);
instance uniform float wind_phase = 0.0;
instance uniform float sway_strength : hint_range(0.0, 0.35) = 0.035;

varying vec3 foliage_local_normal;

void vertex() {
	foliage_local_normal = NORMAL;
	float height_weight = clamp(VERTEX.y / max(sway_height, 0.001), 0.0, 1.0);
	float wave = sin(TIME * sway_speed + VERTEX.x * sway_frequency + wind_phase);
	float cross_wave = cos(TIME * sway_speed * 0.7 + VERTEX.z * sway_frequency + wind_phase);
	vec2 direction = wind_direction / max(length(wind_direction), 0.001);
	VERTEX.xz += direction * (wave + cross_wave * 0.25) * sway_strength * height_weight;
}

void fragment() {
	float upward = clamp(dot(normalize(foliage_local_normal), vec3(0.0, 1.0, 0.0)) * 0.5 + 0.5, 0.0, 1.0);
	float band = smoothstep(0.2 - color_band, 0.8 + color_band, upward);
	vec3 shaded_leaf = mix(leaf_shadow.rgb, leaf_color.rgb, band);
	shaded_leaf = mix(shaded_leaf, leaf_highlight.rgb, smoothstep(0.7, 1.0, upward) * 0.35);
	ALBEDO = shaded_leaf * instance_tint.rgb;
	ROUGHNESS = 1.0;
}
