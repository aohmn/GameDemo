shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 brick_color : source_color = vec4(0.48, 0.22, 0.13, 1.0);
uniform vec4 mortar_color : source_color = vec4(0.30, 0.28, 0.25, 1.0);
uniform float brick_columns : hint_range(1.0, 64.0, 1.0) = 8.0;
uniform float brick_rows : hint_range(1.0, 64.0, 1.0) = 12.0;
uniform float mortar_width : hint_range(0.01, 0.20, 0.005) = 0.055;
uniform float color_variation : hint_range(0.0, 0.5, 0.01) = 0.12;
uniform float surface_grain : hint_range(0.0, 0.2, 0.005) = 0.035;

instance uniform vec4 instance_tint = vec4(1.0);
instance uniform float instance_variation = 0.0;

float cell_hash(vec2 cell) {
	return fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 brick_uv = UV * vec2(brick_columns, brick_rows);
	float row_index = floor(brick_uv.y);
	brick_uv.x += mod(row_index, 2.0) * 0.5;

	vec2 cell_uv = fract(brick_uv);
	vec2 edge_distance = min(cell_uv, vec2(1.0) - cell_uv);
	float mortar_edge = min(edge_distance.x, edge_distance.y);
	float brick_mask = step(mortar_width, mortar_edge);

	vec2 cell_id = floor(brick_uv);
	float random_value = cell_hash(cell_id + vec2(instance_variation * 19.7));
	float brick_tone = 1.0 + (random_value - 0.5) * 2.0 * color_variation;
	float grain = sin(UV.x * 173.0 + UV.y * 91.0) * surface_grain;

	vec3 brick_albedo = brick_color.rgb * brick_tone + grain;
	vec3 wall_albedo = mix(mortar_color.rgb, brick_albedo, brick_mask);
	ALBEDO = wall_albedo * instance_tint.rgb;
	ROUGHNESS = 0.92;
}
