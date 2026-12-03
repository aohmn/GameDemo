shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
uniform vec4 leaf_color : source_color = vec4(0.20, 0.40, 0.16, 1.0);
uniform vec4 leaf_highlight : source_color = vec4(0.38, 0.58, 0.22, 1.0);
uniform vec4 leaf_shadow : source_color = vec4(0.10, 0.25, 0.12, 1.0);
uniform vec4 backlight_color : source_color = vec4(0.55, 0.72, 0.34, 1.0);
uniform float color_band : hint_range(0.0, 1.0) = 0.4;
uniform float sway_speed : hint_range(0.0, 5.0) = 0.8;
uniform float sway_frequency : hint_range(0.0, 8.0) = 2.5;
uniform float sway_height : hint_range(0.1, 4.0) = 1.2;
uniform float translucency_strength : hint_range(0.0, 1.0) = 0.24;
uniform float bottom_ao_strength : hint_range(0.0, 1.0) = 0.3;
uniform vec2 wind_direction = vec2(1.0, 0.2);
uniform vec4 instance_tint : source_color = vec4(1.0);
uniform float wind_phase = 0.0;
uniform float sway_strength : hint_range(0.0, 0.35) = 0.035;
uniform float bob_amplitude : hint_range(0.0, 0.15) = 0.0;
uniform float bob_speed : hint_range(0.0, 2.0) = 0.62;
uniform float tint_variation : hint_range(-1.0, 1.0) = 0.0;
varying vec3 foliage_local_normal;
varying float foliage_height_factor;
void vertex() {
    foliage_local_normal = NORMAL;
    foliage_height_factor = clamp(VERTEX.y / max(sway_height, 0.001), 0.0, 1.0);
    float bob_phase = float(INSTANCE_ID) * 2.399963 + VERTEX.x * 1.7 + VERTEX.z * 1.3;
    VERTEX.y += sin(TIME * bob_speed + bob_phase) * bob_amplitude;
    float wave = sin(TIME * sway_speed + VERTEX.x * sway_frequency + wind_phase);
    float cross_wave = cos(TIME * sway_speed * 0.7 + VERTEX.z * sway_frequency + wind_phase);
    vec2 direction = wind_direction / max(length(wind_direction), 0.001);
    VERTEX.xz += direction * (wave + cross_wave * 0.25) * sway_strength * foliage_height_factor;
}
void fragment() {
    float upward = clamp(dot(normalize(foliage_local_normal), vec3(0.0, 1.0, 0.0)) * 0.5 + 0.5, 0.0, 1.0);
    float band = smoothstep(0.2 - color_band, 0.8 + color_band, upward);
    vec3 shaded_leaf = mix(leaf_shadow.rgb, leaf_color.rgb, band);
    shaded_leaf = mix(shaded_leaf, leaf_highlight.rgb, smoothstep(0.7, 1.0, upward) * 0.35);
    BACKLIGHT = backlight_color.rgb * translucency_strength;
    float bottom_ao = mix(1.0 - bottom_ao_strength, 1.0, smoothstep(0.0, 0.5, foliage_height_factor));
    ALBEDO = shaded_leaf * COLOR.rgb * instance_tint.rgb * (1.0 + tint_variation * 0.08) * bottom_ao;
    ROUGHNESS = 1.0;
}
