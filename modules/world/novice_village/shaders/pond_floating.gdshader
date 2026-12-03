shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;
uniform float bob_amplitude : hint_range(0.0, 0.15) = 0.04;
uniform float bob_speed : hint_range(0.0, 2.0) = 0.62;
uniform float sway_strength : hint_range(0.0, 0.12) = 0.02;
uniform vec4 instance_tint : source_color = vec4(1.0);
void vertex() {
    float phase = float(INSTANCE_ID) * 2.399963 + VERTEX.x * 1.7 + VERTEX.z * 1.3;
    VERTEX.y += sin(TIME * bob_speed + phase) * bob_amplitude;
    VERTEX.xz += vec2(cos(TIME * 0.42 + phase), sin(TIME * 0.36 + phase)) * sway_strength * clamp(VERTEX.y + 0.25, 0.0, 1.0);
}
void fragment() {
    ALBEDO = COLOR.rgb * instance_tint.rgb;
    ROUGHNESS = 0.78;
}
