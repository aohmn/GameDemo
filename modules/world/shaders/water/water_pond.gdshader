shader_type spatial;
render_mode diffuse_lambert, specular_schlick_ggx;

uniform vec4 shallow_color : source_color = vec4(0.20, 0.66, 0.62, 1.0);
uniform vec4 deep_color : source_color = vec4(0.025, 0.20, 0.34, 1.0);
uniform vec4 reflection_color : source_color = vec4(0.55, 0.82, 0.86, 1.0);

uniform float wave_scale : hint_range(0.1, 8.0) = 1.4;
uniform float wave_speed : hint_range(0.0, 5.0) = 1.0;
uniform float wave_height : hint_range(0.0, 0.3) = 0.035;
uniform float wave_detail : hint_range(0.0, 4.0) = 1.8;
uniform float depth_fade : hint_range(0.1, 12.0) = 3.5;
uniform float fresnel_power : hint_range(0.5, 8.0) = 3.0;
uniform float fresnel_strength : hint_range(0.0, 1.0) = 0.45;

uniform sampler2D scene_depth_texture : hint_depth_texture, repeat_disable, filter_nearest;

instance uniform vec4 instance_tint : source_color = vec4(1.0);
instance uniform float wave_phase = 0.0;

varying float wave_height_value;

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
	wave_height_value = VERTEX.y;
}

void fragment() {
	float raw_depth = texture(scene_depth_texture, SCREEN_UV).r;
	vec4 scene_view = INV_PROJECTION_MATRIX * vec4(SCREEN_UV * 2.0 - 1.0, raw_depth, 1.0);
	scene_view.xyz /= max(scene_view.w, 0.0001);
	float scene_linear_depth = -scene_view.z;
	float water_linear_depth = -VERTEX.z;
	float water_thickness = max(scene_linear_depth - water_linear_depth, 0.0);
	float depth_factor = clamp(water_thickness / max(depth_fade, 0.001), 0.0, 1.0);

	vec3 view_normal = normalize(NORMAL);
	float fresnel = pow(1.0 - clamp(dot(view_normal, VIEW), 0.0, 1.0), fresnel_power);
	vec3 water_color = mix(shallow_color.rgb, deep_color.rgb, depth_factor);
	water_color = mix(water_color, reflection_color.rgb, fresnel * fresnel_strength);
	ALBEDO = water_color * instance_tint.rgb;
	ROUGHNESS = 0.12;
	METALLIC = 0.05;
}
