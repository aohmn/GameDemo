shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx, cull_disabled, blend_mix;

uniform vec4 base_color : source_color = vec4(0.24, 0.42, 0.27, 1.0);
uniform float wind_speed = 1.5;
uniform float wind_amp = 0.06;
uniform float wind_frequency = 1.0;

varying vec3 bamboo_world_position;


void vertex() {
	bamboo_world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	// Gió căng cong thân tre: gốc đứng yên, đỉnh dao động nhiều nhất (dựa trên chiều cao).
	float height = (VERTEX.y + 0.5) * 0.5; // 0..1 theo chiều cao mesh
	float sway = sin(TIME * wind_speed * wind_frequency + bamboo_world_position.x * 0.7) * height;
	VERTEX.x += sway * wind_amp * height;
	VERTEX.z += sway * wind_amp * 0.5 * height;
}


void fragment() {
	ALBEDO = base_color.rgb;
	ALPHA = base_color.a;
	ROUGHNESS = 0.95;
	SPECULAR = 0.08;
}
