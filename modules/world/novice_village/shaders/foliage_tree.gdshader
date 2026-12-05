shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;

uniform vec4 leaf_color : source_color = vec4(0.24, 0.48, 0.20, 1.0);
uniform vec4 leaf_highlight : source_color = vec4(0.42, 0.66, 0.28, 1.0);
uniform vec4 leaf_shadow : source_color = vec4(0.12, 0.30, 0.14, 1.0);
uniform vec4 backlight_color : source_color = vec4(0.62, 0.78, 0.38, 1.0);
uniform float color_band : hint_range(0.0, 1.0) = 0.35;
uniform float translucency_strength : hint_range(0.0, 1.0) = 0.28;
uniform float bottom_ao_strength : hint_range(0.0, 1.0) = 0.32;

uniform vec2 wind_direction = vec2(1.0, 0.25);
uniform float wind_speed : hint_range(0.0, 5.0) = 1.2;
uniform float wind_frequency : hint_range(0.0, 8.0) = 2.0;
uniform float sway_height : hint_range(0.1, 8.0) = 4.8;
uniform vec4 instance_tint : source_color = vec4(1.0);
uniform float wind_phase = 0.0;
uniform float sway_strength : hint_range(0.0, 0.5) = 0.08;
uniform float tint_variation : hint_range(-1.0, 1.0) = 0.0;

uniform vec4 bark_root_color : source_color = vec4(0.20, 0.10, 0.045, 1.0);
uniform vec4 bark_tip_color : source_color = vec4(0.48, 0.29, 0.12, 1.0);
uniform vec4 moss_color : source_color = vec4(0.13, 0.22, 0.075, 1.0);
uniform float trunk_height : hint_range(0.1, 20.0) = 2.5;
uniform float root_darkening : hint_range(0.0, 1.0) = 0.3;
uniform float bark_frequency : hint_range(1.0, 50.0) = 18.0;
uniform float bark_contrast : hint_range(0.0, 1.0) = 0.35;
uniform float grain_scale : hint_range(0.1, 10.0) = 2.0;
uniform float strata_frequency : hint_range(1.0, 24.0) = 8.0;
uniform float moss_strength : hint_range(0.0, 1.0) = 0.24;
uniform float moss_upward_threshold : hint_range(0.0, 1.0) = 0.45;
uniform float wet_edge_height : hint_range(0.05, 2.0) = 0.32;
uniform float wet_edge_strength : hint_range(0.0, 1.0) = 0.28;
uniform float bark_variation = 0.0;

varying vec3 tree_local_position;
varying vec3 tree_local_normal;
varying float foliage_height_factor;
varying vec3 instance_tree_tint;

float hash_2d(vec2 point) {
	return fract(sin(dot(point, vec2(127.1, 311.7))) * 43758.5453);
}

float value_noise(vec2 point) {
	vec2 cell = floor(point);
	vec2 blend = fract(point);
	blend = blend * blend * (3.0 - 2.0 * blend);
	float lower = mix(hash_2d(cell), hash_2d(cell + vec2(1.0, 0.0)), blend.x);
	float upper = mix(hash_2d(cell + vec2(0.0, 1.0)), hash_2d(cell + vec2(1.0, 1.0)), blend.x);
	return mix(lower, upper, blend.y);
}

void vertex() {
	tree_local_position = VERTEX;
	tree_local_normal = NORMAL;
	instance_tree_tint = INSTANCE_CUSTOM.yzw;
	if (dot(instance_tree_tint, instance_tree_tint) < 0.0001) {
		instance_tree_tint = vec3(1.0);
	}
	float foliage_mask = step(0.5, COLOR.a);
	foliage_height_factor = clamp(VERTEX.y / max(sway_height, 0.001), 0.0, 1.0) * foliage_mask;
	float phase = wind_phase + INSTANCE_CUSTOM.x * TAU;
	float wave = sin(TIME * wind_speed + VERTEX.x * wind_frequency + phase);
	float secondary_wave = sin(TIME * wind_speed * 0.63 + VERTEX.z * wind_frequency * 0.7 + phase);
	vec2 direction = wind_direction / max(length(wind_direction), 0.001);
	VERTEX.xz += direction * (wave + secondary_wave * 0.35) * sway_strength * foliage_height_factor * foliage_height_factor;
}

void fragment() {
	vec3 instance_tint_rgb = instance_tint.rgb * instance_tree_tint;
	if (COLOR.a < 0.5) {
		float height_factor = clamp(tree_local_position.y / max(trunk_height, 0.001), 0.0, 1.0);
		float vertical_noise = value_noise(vec2(tree_local_position.y * grain_scale, bark_variation + 4.0));
		float strata_noise = value_noise(vec2(tree_local_position.y * grain_scale * 0.42, bark_variation + 17.0));
		float gradient_factor = clamp(height_factor * (1.0 - root_darkening) + vertical_noise * 0.08, 0.0, 1.0);
		vec3 bark_color = mix(bark_root_color.rgb, bark_tip_color.rgb, gradient_factor);
		float around_trunk = atan(tree_local_position.z, tree_local_position.x);
		float groove_wave = sin(around_trunk * bark_frequency + (vertical_noise - 0.5) * 1.8);
		float groove_mask = smoothstep(-0.25, 0.62, groove_wave);
		float strata_wave = sin(tree_local_position.y * strata_frequency + (strata_noise - 0.5) * 2.2);
		float strata_mask = 0.92 + smoothstep(-0.7, 0.8, strata_wave) * 0.08;
		bark_color *= mix(1.0 - bark_contrast, 1.0, groove_mask * strata_mask);
		float upward = clamp(tree_local_normal.y, 0.0, 1.0);
		float moss_mask = smoothstep(moss_upward_threshold, 0.92, upward) * moss_strength;
		bark_color = mix(bark_color, moss_color.rgb, moss_mask);
		float wet_mask = 1.0 - smoothstep(0.0, wet_edge_height, tree_local_position.y);
		bark_color *= 1.0 - wet_mask * wet_edge_strength;
		ALBEDO = bark_color * instance_tint_rgb;
		ROUGHNESS = mix(0.92, 0.72, wet_mask * 0.45);
		BACKLIGHT = vec3(0.0);
	} else {
		float upward = clamp(dot(normalize(tree_local_normal), vec3(0.0, 1.0, 0.0)) * 0.5 + 0.5, 0.0, 1.0);
		float band = smoothstep(0.25 - color_band, 0.75 + color_band, upward);
		vec3 shaded_leaf = mix(leaf_shadow.rgb, leaf_color.rgb, band);
		shaded_leaf = mix(shaded_leaf, leaf_highlight.rgb, smoothstep(0.72, 1.0, upward) * 0.45);
		BACKLIGHT = backlight_color.rgb * translucency_strength;
		float bottom_ao = mix(1.0 - bottom_ao_strength, 1.0, smoothstep(0.0, 0.48, foliage_height_factor));
		float default_vertex_color = step(0.95, dot(COLOR.rgb, vec3(0.3333)));
		vec3 canopy_vertex_color = mix(COLOR.rgb, leaf_color.rgb, default_vertex_color);
		vec3 leaf_modulation = shaded_leaf / max(leaf_color.rgb, vec3(0.001));
		float tint_shift = 1.0 + tint_variation * 0.08;
		ALBEDO = canopy_vertex_color * leaf_modulation * instance_tint_rgb * tint_shift * bottom_ao;
		ROUGHNESS = 1.0;
	}
	METALLIC = 0.0;
}
