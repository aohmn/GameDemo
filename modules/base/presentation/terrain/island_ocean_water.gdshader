shader_type spatial;\nrender_mode blend_mix;

varying vec3 world_pos;

float hash21(vec2 p) {
    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float value_noise(vec2 p) {
    vec2 i = floor(p);
    vec2 f = fract(p);
    f = f * f * (3.0 - 2.0 * f);
    float a = hash21(i);
    float b = hash21(i + vec2(1.0, 0.0));
    float c = hash21(i + vec2(0.0, 1.0));
    float d = hash21(i + vec2(1.0, 1.0));
    return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void vertex() {
    world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    float w1 = sin(VERTEX.x * 0.14 + TIME * 0.45) * cos(VERTEX.z * 0.12 + TIME * 0.38) * 0.06;
    float w2 = sin(VERTEX.x * 0.32 - VERTEX.z * 0.24 + TIME * 0.65) * 0.035;
    VERTEX.y += w1 + w2;
}

void fragment() {
    vec2 xz = world_pos.xz;
    float dist = length(xz);
    float n1 = value_noise(xz * 0.08 + vec2(TIME * 0.04, -TIME * 0.03));
    float n2 = value_noise(xz * 0.22 - vec2(TIME * 0.05, TIME * 0.04));

    vec3 deep_col = vec3(0.018, 0.105, 0.165);
    vec3 mid_col = vec3(0.025, 0.345, 0.385);
    vec3 shallow_col = vec3(0.12, 0.62, 0.57);

    float shallow_t = 1.0 - smoothstep(14.0, 34.0, dist + (n1 - 0.5) * 4.0);
    float mid_t = 1.0 - smoothstep(32.0, 85.0, dist);
    vec3 col = mix(deep_col, mid_col, mid_t);
    col = mix(col, shallow_col, shallow_t * 0.78);
    col *= 0.94 + n2 * 0.12;

    float shore_band = smoothstep(16.5, 22.5, dist) * (1.0 - smoothstep(22.5, 29.0, dist));\n    float foam_band = smoothstep(0.62, 0.78, n1 * 0.55 + n2 * 0.45) * shore_band;
    col = mix(col, vec3(0.78, 0.91, 0.93), foam_band * 0.32);

    ALBEDO = col;\n    ALPHA = mix(0.54, 0.91, smoothstep(18.0, 68.0, dist));
    METALLIC = 0.10;
    ROUGHNESS = 0.28;
    SPECULAR = 0.45;
}
