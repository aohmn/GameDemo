shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec4 tile_color : source_color = vec4(0.48, 0.19, 0.11, 1.0);
uniform vec4 tile_light_color : source_color = vec4(0.68, 0.34, 0.20, 1.0);
uniform vec4 mortar_color : source_color = vec4(0.16, 0.12, 0.10, 1.0);
uniform vec4 edge_wear_color : source_color = vec4(0.72, 0.48, 0.30, 1.0);
uniform vec4 bottom_grime_color : source_color = vec4(0.18, 0.15, 0.12, 1.0);
uniform float tile_columns : hint_range(1.0, 64.0, 1.0) = 12.0;
uniform float tile_rows : hint_range(1.0, 64.0, 1.0) = 8.0;
uniform float gap_width : hint_range(0.0, 0.2, 0.005) = 0.035;
uniform float edge_bevel : hint_range(0.0, 0.2, 0.005) = 0.045;
uniform float wear_amount : hint_range(0.0, 1.0, 0.01) = 0.18;
uniform float color_variation : hint_range(0.0, 0.5, 0.01) = 0.12;
uniform float tile_irregularity : hint_range(0.0, 0.12) = 0.025;
uniform float edge_wear_strength : hint_range(0.0, 1.0) = 0.18;
uniform float bottom_grime_height : hint_range(0.0, 0.5) = 0.12;
uniform float bottom_grime_strength : hint_range(0.0, 1.0) = 0.2;
instance uniform vec4 instance_tint : source_color = vec4(1.0);
instance uniform float instance_variation = 0.0;

varying vec2 roof_uv;

float hash_tile(vec2 cell) {
	return fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453);
}

void vertex() {
	roof_uv = UV;
}

void fragment() {
	vec2 grid = vec2(tile_columns, tile_rows);
	vec2 scaled_uv = roof_uv * grid;
	float row_index = floor(scaled_uv.y);
	scaled_uv.x += mod(row_index, 2.0) * 0.5;
	vec2 initial_cell = floor(scaled_uv);
	float seed = hash_tile(initial_cell + vec2(instance_variation * 19.7));
	float row_jitter = (hash_tile(initial_cell + 13.7) - 0.5) * tile_irregularity;
	float column_jitter = (seed - 0.5) * tile_irregularity;
	scaled_uv += vec2(column_jitter, row_jitter);
	vec2 cell = floor(scaled_uv);
	vec2 local_uv = fract(scaled_uv);
	float edge_distance = min(min(local_uv.x, 1.0 - local_uv.x), min(local_uv.y, 1.0 - local_uv.y));
	float tile_mask = smoothstep(gap_width, gap_width + 0.018, edge_distance);
	float bevel = smoothstep(gap_width, gap_width + edge_bevel, edge_distance);
	float wear_noise = hash_tile(cell + vec2(5.0, 17.0));
	float wear = smoothstep(1.0 - wear_amount, 1.0, wear_noise);
	vec3 base_color = mix(tile_color.rgb, tile_light_color.rgb, clamp(seed * color_variation + instance_variation, 0.0, 1.0));
	base_color = mix(base_color, mortar_color.rgb, wear * wear_amount * 0.35);
	float edge_wear = 1.0 - smoothstep(gap_width, gap_width + edge_bevel * 1.8, edge_distance);
	base_color = mix(base_color, edge_wear_color.rgb, edge_wear * edge_wear_strength);
	base_color *= mix(0.78, 1.0, bevel);
	vec3 roof_color = mix(mortar_color.rgb, base_color, tile_mask);
	float bottom_grime = 1.0 - smoothstep(0.0, max(bottom_grime_height, 0.001), roof_uv.y);
	roof_color = mix(roof_color, bottom_grime_color.rgb, bottom_grime * bottom_grime_strength);
	ALBEDO = roof_color * instance_tint.rgb;
	ROUGHNESS = 0.88;
	METALLIC = 0.0;
}
