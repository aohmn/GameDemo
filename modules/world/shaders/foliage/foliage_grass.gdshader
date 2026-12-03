shader_type spatial;
render_mode cull_disabled, diffuse_lambert, specular_disabled;

uniform vec4 grass_color : source_color = vec4(0.22, 0.43, 0.14, 1.0);
uniform vec4 grass_tip_color : source_color = vec4(0.48, 0.64, 0.24, 1.0);
uniform vec4 grass_base_color : source_color = vec4(0.10, 0.27, 0.10, 1.0);
uniform vec4 dry_tip_color : source_color = vec4(0.55, 0.48, 0.25, 1.0);
uniform float tip_gradient : hint_range(0.0, 1.0) = 0.65;
uniform float wind_speed : hint_range(0.0, 8.0) = 2.0;
uniform float wind_frequency : hint_range(0.0, 8.0) = 1.8;
uniform vec2 wind_direction = vec2(1.0, 0.3);

instance uniform vec4 instance_tint : source_color = vec4(1.0);
instance uniform float wind_phase = 0.0;
instance uniform float blade_height = 0.8;
instance uniform float bend_strength : hint_range(0.0, 0.8) = 0.22;

varying float grass_height_factor;
varying vec2 grass_uv;

void vertex() {
	grass_height_factor = clamp(VERTEX.y / max(blade_height, 0.001), 0.0, 1.0);
	grass_uv = UV;
	float spatial_phase = dot(VERTEX.xz, wind_direction) * wind_frequency;
	float gust = sin(TIME * wind_speed + spatial_phase + wind_phase);
	float direction_length = max(length(wind_direction), 0.001);
	vec2 direction = wind_direction / direction_length;
	VERTEX.xz += direction * gust * bend_strength * grass_height_factor * grass_height_factor;
}

void fragment() {
	float blade_variation = sin(grass_uv.x * 31.0 + grass_uv.y * 8.0) * 0.035;
	float blade_dryness = smoothstep(0.78, 1.0, grass_height_factor) * 0.24;
	vec3 grass_tone = mix(grass_base_color.rgb, grass_color.rgb, smoothstep(0.0, 0.45, grass_height_factor));
	grass_tone = mix(grass_tone, grass_tip_color.rgb, smoothstep(tip_gradient, 1.0, grass_height_factor));
	grass_tone = mix(grass_tone, dry_tip_color.rgb, blade_dryness);
	grass_tone *= 1.0 + blade_variation;
	ALBEDO = grass_tone * instance_tint.rgb;
	ROUGHNESS = 1.0;
}
