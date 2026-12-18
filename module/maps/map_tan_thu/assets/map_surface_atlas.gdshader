shader_type spatial;
render_mode blend_mix, depth_draw_opaque;

uniform sampler2D surface_atlas : source_color, filter_nearest, repeat_disable;
uniform vec2 region_origin = vec2(0.0, 0.0);
uniform vec2 region_size = vec2(1.0, 1.0);
uniform vec2 tile_repeat = vec2(1.0, 1.0);
uniform float surface_alpha = 1.0;

void fragment() {
	vec2 local_uv = fract(UV * tile_repeat);
	vec2 atlas_uv = region_origin + local_uv * region_size;
	ALBEDO = texture(surface_atlas, atlas_uv).rgb;
	ALPHA = surface_alpha;
	ROUGHNESS = 1.0;
}
