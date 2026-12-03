shader_type spatial;
render_mode cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec4 tile_color : source_color = vec4(0.48, 0.19, 0.11, 1.0);
uniform vec4 tile_light_color : source_color = vec4(0.68, 0.34, 0.20, 1.0);
uniform vec4 mortar_color : source_color = vec4(0.16, 0.12, 0.10, 1.0);
uniform float tile_columns : hint_range(1.0, 64.0, 1.0) = 12.0;
uniform float tile_rows : hint_range(1.0, 64.0, 1.0) = 8.0;
uniform float gap_width : hint_range(0.0, 0.2, 0.005) = 0.035;
uniform float edge_bevel : hint_range(0.0, 0.2, 0.005) = 0.045;
uniform float wear_amount : hint_range(0.0, 1.0, 0.01) = 0.18;
uniform float color_variation : hint_range(0.0, 0.5, 0.01) = 0.12;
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
	vec2 cell = floor(scaled_uv);
	vec2 local_uv = fract(scaled_uv);
	float seed = hash_tile(cell);
	float edge_distance = min(min(local_uv.x, 1.0 - local_uv.x), min(local_uv.y, 1.0 - local_uv.y));
	float tile_mask = smoothstep(gap_width, gap_width + 0.018, edge_distance);
	float bevel = smoothstep(gap_width, gap_width + edge_bevel, edge_distance);
	float wear_noise = hash_tile(floor(roof_uv * grid * 5.0));
	float wear = smoothstep(1.0 - wear_amount, 1.0, wear_noise);
	vec3 base_color = mix(tile_color.rgb, tile_light_color.rgb, clamp(seed * color_variation + instance_variation, 0.0, 1.0));
	base_color = mix(base_color, mortar_color.rgb, wear * wear_amount * 0.35);
	base_color *= mix(0.78, 1.0, bevel);
	ALBEDO = mix(mortar_color.rgb, base_color, tile_mask) * instance_tint.rgb;
	ROUGHNESS = 0.88;
	METALLIC = 0.0;
}
