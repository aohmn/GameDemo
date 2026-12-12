shader_type spatial;
render_mode cull_disabled;

uniform float island_radius = 60.0;
uniform vec2 island_center = vec2(0.0, 0.0);
uniform vec2 lagoon_center = vec2(145.0, 0.0);
uniform vec2 abyss_center = vec2(-125.0, -125.0);
uniform vec2 boat_center = vec2(99999.0, 99999.0);
uniform vec2 boat_forward = vec2(0.0, 1.0);
uniform float boat_flat_radius = 12.0;
uniform float boat_swell_radius = 26.0;

varying vec3 world_position;
varying float slope_shade;

float hash21(vec2 point) {
    return fract(sin(dot(point, vec2(127.1, 311.7))) * 43758.5453);
}

float value_noise(vec2 point) {
    vec2 cell = floor(point);
    vec2 local = fract(point);
    local = local * local * (3.0 - 2.0 * local);
    float a = hash21(cell);
    float b = hash21(cell + vec2(1.0, 0.0));
    float c = hash21(cell + vec2(0.0, 1.0));
    float d = hash21(cell + vec2(1.0, 1.0));
    return mix(mix(a, b, local.x), mix(c, d, local.x), local.y);
}

float fbm(vec2 point) {
    float value = value_noise(point) * 0.57;
    value += value_noise(point * 2.03) * 0.29;
    value += value_noise(point * 4.11) * 0.14;
    return value;
}

float quantize_5(float t) {
    float scaled = clamp(t, 0.0, 1.0) * 4.0;
    float idx = floor(scaled);
    float frac = fract(scaled);
    return (idx + smoothstep(0.46, 0.54, frac)) / 4.0;
}

void vertex() {
    world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    float p1x = VERTEX.x * 0.08 + TIME * 0.24;
    float p1z = VERTEX.z * 0.08 + TIME * 0.21;
    float p2 = VERTEX.x * 0.45 + VERTEX.z * 0.22 + TIME * 0.35;
    float boat_wave_factor = smoothstep(boat_flat_radius, boat_swell_radius, distance(world_position.xz, boat_center));
    VERTEX.y += (sin(p1x) * cos(p1z) * 0.08 + sin(p2) * 0.12) * boat_wave_factor;
    float dx = cos(p1x) * cos(p1z) * 0.0064 + cos(p2) * 0.054;
    float dz = -sin(p1x) * sin(p1z) * 0.0064 + cos(p2) * 0.0264;
    vec3 wave_n = normalize(vec3(-dx, 1.0, -dz));
    slope_shade = clamp((dot(wave_n, normalize(vec3(0.6, 0.8, 0.4))) - 0.8) * 1.8, -0.10, 0.10);
}

void fragment() {
    vec2 world_xz = world_position.xz;
    float broad_noise = fbm(world_xz * 0.075);
    float shore_distance = length(world_xz - island_center) - island_radius;
    shore_distance += (broad_noise - 0.5) * 4.8;
    float shallow = 1.0 - smoothstep(0.0, 25.0, shore_distance);

    vec3 deep_color = vec3(0.035, 0.215, 0.320);
    vec3 mid_color = vec3(0.0667, 0.5020, 0.5608);
    vec3 shallow_color = vec3(0.2471, 0.8196, 0.7686);
    float depth_blend = quantize_5(smoothstep(22.0, 112.0, shore_distance));
    float shallow_band = quantize_5(shallow);
    vec3 water_color = mix(mid_color, deep_color, depth_blend);
    water_color = mix(water_color, shallow_color, shallow_band);

    float patch_noise = value_noise(world_xz * 0.02);
    water_color *= 1.0 + (patch_noise - 0.5) * 0.16;

    float lagoon_distance = distance(world_xz, lagoon_center);
    float lagoon_area = 1.0 - smoothstep(24.0, 42.0, lagoon_distance);
    water_color = mix(water_color, shallow_color * 0.88, lagoon_area * 0.58);
    float abyss_distance = distance(world_xz, abyss_center);
    float abyss_area = 1.0 - smoothstep(28.0, 48.0, abyss_distance);
    water_color = mix(water_color, deep_color * 0.48, abyss_area * 0.86);

    if (shallow > 0.001) {
        float sand_noise = fbm(world_xz * 0.19);
        float sand_pattern = smoothstep(0.34, 0.72, sand_noise);
        vec3 sand_color = vec3(0.48, 0.57, 0.43);
        water_color = mix(water_color, sand_color, shallow * sand_pattern * 0.12);

        vec2 rock_cell = world_xz * 0.052;
        vec2 rock_id = floor(rock_cell);
        vec2 rock_local = fract(rock_cell);
        vec2 rock_center = vec2(hash21(rock_id), hash21(rock_id + 17.3));
        float rock_shape = length((rock_local - rock_center) * vec2(1.0, 0.72));
        float rock_mask = (1.0 - smoothstep(0.12, 0.24, rock_shape))
            * step(0.69, hash21(rock_id + 41.7));
        vec3 rock_color = vec3(0.20, 0.36, 0.34);
        water_color = mix(water_color, rock_color, rock_mask * shallow * 0.38);

        vec2 caustic_uv = world_xz * 0.115;
        caustic_uv += vec2(
            fbm(caustic_uv * 1.8 + TIME * 0.035),
            fbm(caustic_uv * 1.8 - TIME * 0.031 + 9.2)
        ) * 1.8;
        float caustic_a = abs(sin(caustic_uv.x * 4.2 + sin(caustic_uv.y * 3.1 + TIME * 0.11)));
        float caustic_b = abs(sin(caustic_uv.y * 4.0 + sin(caustic_uv.x * 3.0 - TIME * 0.09)));
        float caustics = pow(1.0 - max(caustic_a, caustic_b), 5.0);
        water_color += vec3(0.23, 0.42, 0.36) * caustics * shallow * 0.42;

        float foam_noise = value_noise(world_xz * 0.72);
        float foam_breakup = smoothstep(0.24, 0.78, foam_noise);
        float pulse_one = 1.2 + sin(TIME * 0.62) * 0.42;
        float pulse_two = 5.1 + sin(TIME * 0.43 + 1.4) * 0.62;
        float band_one = 1.0 - smoothstep(0.42, 1.12, abs(shore_distance - pulse_one));
        float band_two = 1.0 - smoothstep(0.58, 1.38, abs(shore_distance - pulse_two));
        float foam_cells = step(0.42, value_noise(floor(world_xz * 0.82) * 0.31));
        float foam = max(band_one, band_two) * foam_breakup * (0.48 + foam_cells * 0.52);
        water_color = mix(water_color, vec3(0.78, 0.94, 0.89), foam * shallow);
    }

    vec2 ripple_cell = floor(world_xz / 0.4);
    float cell_wave = sin(TIME * 0.65 + hash21(ripple_cell) * 6.2831);
    water_color *= 1.0 + cell_wave * 0.08;
    water_color *= 1.0 + slope_shade;

    vec2 boat_rel = world_xz - boat_center;
    if (dot(boat_rel, boat_rel) < 81.0) {
        vec2 fwd = normalize(boat_forward);
        vec2 right = vec2(-fwd.y, fwd.x);
        float lx = dot(boat_rel, right);
        float lz = dot(boat_rel, fwd);
        float bow_taper = mix(1.0, 0.35, smoothstep(2.0, 7.0, lz));
        vec2 q = abs(vec2(lx, lz)) - vec2(2.3 * bow_taper - 0.8, 7.0 - 0.8);
        float hull_dist = length(max(q, 0.0)) + min(max(q.x, q.y), 0.0) - 0.8;
        if (hull_dist < 0.9) {
            float shadow = (1.0 - smoothstep(0.0, 0.9, max(hull_dist, 0.0))) * 0.25;
            water_color *= 1.0 - shadow;
            float pulse = sin(TIME * 1.4) * 0.05 + 0.05;
            float foam_band = (1.0 - smoothstep(0.0, 0.5 + pulse, max(hull_dist, 0.0))) * step(-0.2, hull_dist);
            float grid_noise = hash21(floor(world_xz / 0.3));
            float bow_boost = mix(0.55, 1.0, smoothstep(-2.0, 6.0, lz));
            water_color = mix(water_color, vec3(0.88, 0.96, 0.98), foam_band * step(0.38, grid_noise) * bow_boost);
        }
    }

    vec2 glint_grid = world_xz * 0.34;
    vec2 glint_cell = floor(glint_grid);
    vec2 glint_local = fract(glint_grid);
    float random_cell = hash21(glint_cell);
    float square_glint = step(0.991, random_cell)
        * step(0.82, glint_local.x) * step(0.82, glint_local.y);
    float shimmer = 0.5 + 0.5 * sin(TIME * 1.15 + random_cell * 6.28);
    water_color += vec3(0.36, 0.48, 0.42) * square_glint * shimmer * 0.48;

    ALBEDO = water_color;
    ROUGHNESS = 0.75;
    SPECULAR = 0.10;
}
