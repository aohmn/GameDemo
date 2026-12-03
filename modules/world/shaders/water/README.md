# Water Shader Variants

Procedural water variants such as pond, lake, stream, and waterfall. Variants may expose wave scale/speed, Fresnel strength, depth tint, and shoreline controls. Keep transparent/refraction features conservative for mobile.

## Implemented variants

- `water/water_pond`: vertex-displaced two-direction pond waves, analytic wave normals, Fresnel highlight, and shallow/deep color based on the scene depth texture. Use a sufficiently subdivided plane; enable a depth prepass/depth texture in the active camera environment. Instance parameters: `instance_tint`, `wave_phase`.
- Mobile note: the shader samples the scene depth texture once per fragment. Keep the water surface area and overdraw modest on Android; it intentionally avoids screen-space refraction.
