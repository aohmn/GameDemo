shader_type spatial;
render_mode cull_disabled, blend_mix, depth_draw_never, diffuse_lambert, specular_schlick_ggx;

uniform vec4 shallow_color : source_color = vec4(0.29, 0.55, 0.43, 1.0);
uniform vec4 deep_color : source_color = vec4(0.10, 0.32, 0.43, 1.0);
uniform vec4 edge_color : source_color = vec4(0.43, 0.66, 0.48, 1.0);
uniform vec4 reflection_color : source_color = vec4(0.67, 0.83, 0.84, 1.0);
uniform vec4 foam_color : source_color = vec4(0.72, 0.81, 0.70, 1.0);
uniform float wave_scale : hint_range(0.1, 8.0) = 1.4;
uniform float wave_speed : hint_range(0.0, 5.0) = 0.8;
uniform float wave_height : hint_range(0.0, 0.3) = 0.018;
uniform float wave_detail : hint_range(0.0, 4.0) = 1.8;
uniform float fresnel_power : hint_range(0.5, 8.0) = 3.0;
uniform float fresnel_strength : hint_range(0.0, 1.0) = 0.38;
uniform float normal_scale : hint_range(1.0, 80.0) = 24.0;
uniform float normal_speed : hint_range(0.0, 4.0) = 0.55;
uniform float normal_strength : hint_range(0.0, 0.35) = 0.06;
uniform float foam_width : hint_range(0.0, 0.25) = 0.035;
uniform float foam_softness : hint_range(0.001, 0.2) = 0.045;
uniform float foam_strength : hint_range(0.0, 1.0) = 0.18;
uniform float sparkle_scale : hint_range(4.0, 120.0) = 48.0;
uniform float sparkle_speed : hint_range(0.0, 8.0) = 1.5;
uniform float sparkle_strength : hint_range(0.0, 1.0) = 0.075;
uniform vec4 instance_tint : source_color = vec4(1.0);
uniform float wave_phase = 0.0;

float fish_silhouette(vec2 uv, vec2 center, float angle, vec2 size) {
    vec2 local = (uv - center) / size;
    float c = cos(angle);
    float s = sin(angle);
    local = vec2(c * local.x - s * local.y, s * local.x + c * local.y);
    float body = 1.0 - smoothstep(0.58, 0.88, length(local * vec2(1.0, 1.65)));
    float tail = 1.0 - smoothstep(0.10, 0.27, length((local + vec2(0.72, 0.0)) * vec2(1.7, 2.2)));
    float fin = 1.0 - smoothstep(0.10, 0.22, length((local - vec2(0.0, 0.48)) * vec2(1.4, 2.0)));
    return max(body, max(tail * 0.52, fin * 0.24));
}

void vertex() {
    vec2 position = VERTEX.xz * wave_scale;
    float phase_a = dot(position, vec2(0.82, 0.57)) + TIME * wave_speed + wave_phase;
    float phase_b = dot(position, vec2(-0.38, 0.92)) * wave_detail + TIME * wave_speed * 0.73 + wave_phase * 1.37;
    float wave_a = sin(phase_a);
    float wave_b = sin(phase_b);
    float derivative_x = cos(phase_a) * 0.82 * wave_scale * wave_height;
    derivative_x += cos(phase_b) * -0.38 * wave_scale * wave_detail * wave_height * 0.55;
    float derivative_z = cos(phase_a) * 0.57 * wave_scale * wave_height;
    derivative_z += cos(phase_b) * 0.92 * wave_scale * wave_detail * wave_height * 0.55;
    VERTEX.y += (wave_a + wave_b * 0.55) * wave_height;
    NORMAL = normalize(vec3(-derivative_x, 1.0, -derivative_z));
}

void fragment() {
    float normal_a = sin(UV.x * normal_scale + TIME * normal_speed + wave_phase);
    float normal_b = cos(UV.y * normal_scale * 0.83 - TIME * normal_speed * 0.72 + wave_phase * 1.3);
    vec3 tangent_x = normalize(dFdx(VERTEX));
    vec3 tangent_y = normalize(dFdy(VERTEX));
    NORMAL = normalize(NORMAL + tangent_x * normal_a * normal_strength + tangent_y * normal_b * normal_strength);
    float fresnel = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), fresnel_power);
    float radius = length((UV - vec2(0.5)) * 2.0);
    float shallow_mask = smoothstep(0.54, 0.96, radius);
    float edge_mask = smoothstep(0.79, 0.99, radius);
    vec3 water_color = mix(deep_color.rgb, shallow_color.rgb, shallow_mask);
    water_color = mix(water_color, edge_color.rgb, edge_mask * 0.42);
    water_color = mix(water_color, reflection_color.rgb, fresnel * fresnel_strength);
    float foam_mask = 1.0 - smoothstep(foam_width, foam_width + foam_softness, 1.0 - radius);
    float foam_wave = 0.72 + 0.28 * sin((UV.x + UV.y) * normal_scale * 0.7 + TIME * normal_speed * 1.4);
    water_color = mix(water_color, foam_color.rgb, foam_mask * foam_wave * foam_strength);
    vec2 fish_a = vec2(fract(0.12 + TIME * 0.012), 0.34 + sin(TIME * 0.32) * 0.08);
    vec2 fish_b = vec2(fract(0.78 - TIME * 0.009), 0.66 + cos(TIME * 0.25) * 0.07);
    float fish_mask = max(fish_silhouette(UV, fish_a, 0.10 + sin(TIME * 0.18) * 0.12, vec2(0.052, 0.026)), fish_silhouette(UV, fish_b, 3.0 + cos(TIME * 0.16) * 0.10, vec2(0.043, 0.022)));
    fish_mask *= 1.0 - smoothstep(0.58, 0.90, radius);
    water_color = mix(water_color, vec3(0.055, 0.12, 0.13), fish_mask * 0.48);
    float sparkle_pattern = sin(UV.x * sparkle_scale + TIME * sparkle_speed) * cos(UV.y * sparkle_scale * 0.73 - TIME * sparkle_speed * 0.81);
    float sparkle = pow(max(sparkle_pattern, 0.0), 12.0) * sparkle_strength;
    ALBEDO = (water_color + reflection_color.rgb * sparkle) * instance_tint.rgb;
    ALPHA = 0.62;
    ROUGHNESS = 0.28;
    METALLIC = 0.02;
}
