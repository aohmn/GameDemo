shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;

uniform vec4 leaf_color : source_color = vec4(0.24, 0.48, 0.20, 1.0);
uniform vec4 leaf_highlight : source_color = vec4(0.42, 0.66, 0.28, 1.0);
uniform vec4 leaf_shadow : source_color = vec4(0.12, 0.30, 0.14, 1.0);
uniform float color_band : hint_range(0.0, 1.0) = 0.35;

uniform vec2 wind_direction = vec2(1.0, 0.25);
uniform float wind_speed : hint_range(0.0, 5.0) = 1.2;
uniform float wind_frequency : hint_range(0.0, 8.0) = 2.0;
uniform float sway_height : hint_range(0.1, 8.0) = 2.5;

instance uniform vec4 instance_tint : source_color = vec4(1.0);
instance uniform float wind_phase = 0.0;
instance uniform float sway_strength : hint_range(0.0, 0.5) = 0.08;

varying vec3 foliage_local_normal;

void vertex() {
	foliage_local_normal = NORMAL;
	float height_weight = clamp(VERTEX.y / max(sway_height, 0.001), 0.0, 1.0);
	float wave = sin(TIME * wind_speed + VERTEX.x * wind_frequency + wind_phase);
	float secondary_wave = sin(TIME * wind_speed * 0.63 + VERTEX.z * wind_frequency * 0.7 + wind_phase);
	vec2 direction = wind_direction / max(length(wind_direction), 0.001);
	VERTEX.xz += direction * (wave + secondary_wave * 0.35) * sway_strength * height_weight * height_weight;
}

void fragment() {
	float upward = clamp(dot(normalize(foliage_local_normal), vec3(0.0, 1.0, 0.0)) * 0.5 + 0.5, 0.0, 1.0);
	float band = smoothstep(0.25 - color_band, 0.75 + color_band, upward);
	vec3 shaded_leaf = mix(leaf_shadow.rgb, leaf_color.rgb, band);
	shaded_leaf = mix(shaded_leaf, leaf_highlight.rgb, smoothstep(0.72, 1.0, upward) * 0.45);
	ALBEDO = shaded_leaf * instance_tint.rgb;
	ROUGHNESS = 1.0;
}
