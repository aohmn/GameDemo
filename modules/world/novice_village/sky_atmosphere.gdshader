shader_type sky;

uniform vec4 sky_top : source_color = vec4(0.19, 0.48, 0.82, 1.0);
uniform vec4 sky_horizon : source_color = vec4(0.62, 0.78, 0.88, 1.0);
uniform vec4 sun_tint : source_color = vec4(1.0, 0.78, 0.52, 1.0);
uniform vec4 cloud_tint : source_color = vec4(0.88, 0.91, 0.94, 1.0);
uniform float cloud_amount = 0.35;
uniform float cloud_brightness = 0.8;
uniform float cloud_speed = 0.0035;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float value_noise(vec2 p) {
	vec2 cell = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(cell);
	float b = hash21(cell + vec2(1.0, 0.0));
	float c = hash21(cell + vec2(0.0, 1.0));
	float d = hash21(cell + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void sky() {
	vec3 direction = normalize(EYEDIR);
	float height = clamp(direction.y * 0.5 + 0.5, 0.0, 1.0);
	float horizon_blend = smoothstep(-0.18, 0.72, direction.y);
	vec3 sky_color = mix(sky_horizon.rgb, sky_top.rgb, horizon_blend);
	float sun_dot = max(dot(direction, normalize(LIGHT0_DIRECTION)), 0.0);
	float sun_disc = smoothstep(0.99915, 0.99972, sun_dot);
	float sun_halo = pow(sun_dot, 24.0) * 0.16 + pow(sun_dot, 180.0) * 0.24;
	float sun_visibility = float(LIGHT0_ENABLED);
	sky_color += sun_tint.rgb * (sun_disc * 2.1 + sun_halo) * sun_visibility;
	vec2 cloud_uv = direction.xz / max(0.18, direction.y + 0.42);
	cloud_uv = cloud_uv * 1.65 + vec2(TIME * cloud_speed, TIME * cloud_speed * 0.37);
	float cloud_noise = value_noise(cloud_uv * 2.0) * 0.62;
	cloud_noise += value_noise(cloud_uv * 4.1 + 17.0) * 0.26;
	cloud_noise += value_noise(cloud_uv * 8.3 - 9.0) * 0.12;
	float clouds = smoothstep(0.48, 0.76, cloud_noise) * cloud_amount;
	clouds *= smoothstep(-0.12, 0.24, direction.y);
	vec3 cloud_color = cloud_tint.rgb * cloud_brightness;
	sky_color = mix(sky_color, cloud_color, clamp(clouds, 0.0, 0.82));
	COLOR = sky_color;
}
