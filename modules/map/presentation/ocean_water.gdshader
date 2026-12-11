shader_type spatial;
render_mode cull_disabled;

uniform float island_radius = 60.0;
uniform vec2 lagoon_center = vec2(145.0, 0.0);
uniform vec2 abyss_center = vec2(-125.0, -125.0);

varying vec3 world_position;

void vertex() {
    world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
    VERTEX.y += sin(VERTEX.x * 0.08 + TIME * 0.8)
        * cos(VERTEX.z * 0.08 + TIME * 0.7) * 0.08;
}

void fragment() {
    float shore_distance = max(length(world_position.xz) - island_radius, 0.0);
    float shallow = 1.0 - smoothstep(0.0, 15.0, shore_distance);
    vec3 deep_color = vec3(0.012, 0.105, 0.22);
    vec3 shallow_color = vec3(0.035, 0.43, 0.48);
    vec3 water_color = mix(deep_color, shallow_color, shallow);
    float patches = sin(world_position.x * 0.018 + sin(world_position.z * 0.021))
        * cos(world_position.z * 0.016 - world_position.x * 0.008);
    patches = smoothstep(0.12, 0.92, patches * 0.5 + 0.5);
    water_color = mix(water_color, deep_color * 0.62, patches * 0.24);
    float lagoon_distance = distance(world_position.xz, lagoon_center);
    float lagoon_area = 1.0 - smoothstep(24.0, 42.0, lagoon_distance);
    water_color = mix(water_color, vec3(0.035, 0.36, 0.43), lagoon_area * 0.68);
    float abyss_distance = distance(world_position.xz, abyss_center);
    float abyss_area = 1.0 - smoothstep(28.0, 48.0, abyss_distance);
    water_color = mix(water_color, vec3(0.006, 0.035, 0.105), abyss_area * 0.86);
    vec2 grid = world_position.xz * 0.34;
    vec2 cell = floor(grid);
    vec2 local_cell = fract(grid);
    float random_cell = fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453);
    float square_glint = step(0.992, random_cell)
        * step(0.82, local_cell.x) * step(0.82, local_cell.y);
    float shimmer = 0.5 + 0.5 * sin(TIME * 2.0 + random_cell * 6.28);
    water_color += vec3(0.24, 0.34, 0.39) * square_glint * shimmer * 0.35;
    ALBEDO = water_color;
    ROUGHNESS = 0.28;
    SPECULAR = 0.45;
}
