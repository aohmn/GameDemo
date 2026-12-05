shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, diffuse_lambert, specular_disabled;

uniform vec2 wind_direction = vec2(1.0, 0.25);
uniform float wind_speed : hint_range(0.0, 5.0) = 1.2;
uniform float wind_frequency : hint_range(0.0, 8.0) = 2.0;
uniform float sway_strength : hint_range(0.0, 0.5) = 0.075;
uniform vec4 backlight_color : source_color = vec4(0.72, 0.86, 0.48, 1.0);
uniform float translucency_strength : hint_range(0.0, 1.0) = 0.32;

varying vec3 leaf_volume_normal;
varying float leaf_height;
varying vec3 leaf_instance_tint;

void vertex() {
	leaf_volume_normal = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
	leaf_height = clamp(VERTEX.y / 6.0, 0.0, 1.0);
	leaf_instance_tint = INSTANCE_CUSTOM.yzw;
	float phase = INSTANCE_CUSTOM.x * TAU;
	float wave = sin(TIME * wind_speed + VERTEX.x * wind_frequency + phase);
	float secondary = sin(TIME * wind_speed * 0.63 + VERTEX.z * wind_frequency * 0.7 + phase);
	vec2 direction = wind_direction / max(length(wind_direction), 0.001);
	VERTEX.xz += direction * (wave + secondary * 0.35) * sway_strength * leaf_height * leaf_height;
}

void fragment() {
	float width = 0.5 * pow(max(sin(UV.y * PI), 0.0), 0.72);
	float distance_from_mid = abs(UV.x - 0.5);
	float leaf_shape = 1.0 - step(width, distance_from_mid);
	ALPHA = leaf_shape;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	float vein = 1.0 - smoothstep(0.012, 0.032, distance_from_mid);
	float fine_vein = 1.0 - smoothstep(0.004, 0.012, abs(UV.x - 0.5));
	float edge_shade = smoothstep(width - 0.07, width, distance_from_mid);
	vec3 leaf_color = COLOR.rgb * leaf_instance_tint * (0.82 + leaf_height * 0.18);
	leaf_color *= 0.86 + max(leaf_volume_normal.y, 0.0) * 0.14;
	leaf_color *= 1.0 - edge_shade * 0.16;
	leaf_color *= mix(0.82, 1.0, vein);
	leaf_color = mix(leaf_color, leaf_color * 1.22, fine_vein * 0.42);
	ALBEDO = leaf_color;
	BACKLIGHT = backlight_color.rgb * translucency_strength;
	ROUGHNESS = 0.92;
}
