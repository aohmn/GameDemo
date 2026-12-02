shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 shallow_color : source_color = vec4(0.08, 0.48, 0.45, 1.0);
uniform vec4 deep_color : source_color = vec4(0.015, 0.16, 0.25, 1.0);
uniform float wave_speed = 0.55;
uniform float wave_height = 0.035;

void vertex() {
    VERTEX.y += sin(VERTEX.x * 0.42 + TIME * wave_speed) * wave_height;
    VERTEX.y += cos(VERTEX.z * 0.36 + TIME * wave_speed * 0.72) * wave_height * 0.65;
}

void fragment() {
    vec2 centered_uv = UV - vec2(0.5);
    float radial_depth = length(centered_uv * vec2(1.0, 0.82));
    float edge_noise = sin(UV.x * 34.0) * sin(UV.y * 29.0) * 0.012;
    if (radial_depth > 0.49 + edge_noise) {
        discard;
    }
    float depth = smoothstep(0.06, 0.43, radial_depth);
    float ripple = sin(UV.x * 82.0 + TIME * 1.2) * cos(UV.y * 67.0 - TIME * 0.8);
    float fresnel = pow(1.0 - max(dot(normalize(NORMAL), normalize(VIEW)), 0.0), 2.0);
    vec3 water_color = mix(shallow_color.rgb, deep_color.rgb, depth);
    water_color += vec3(0.018, 0.055, 0.06) * (ripple * 0.18 + fresnel * 0.35);
    ALBEDO = water_color;
    METALLIC = 0.12;
    ROUGHNESS = 0.18;
    SPECULAR = 0.75;
}
