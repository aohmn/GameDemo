# Water Shader Variants

Procedural water variants such as pond, lake, stream, and waterfall. Variants may expose wave scale/speed, Fresnel strength, depth tint, and shoreline controls. Keep transparent/refraction features conservative for mobile.

## Implemented variants

- `water/water_pond`: two-direction vertex waves with analytic normals, two scrolling sine-based fake-normal layers, Fresnel reflection, UV-edge shoreline foam, and procedural sparkle highlights. The shoreline foam assumes normalized plane UVs with edges at 0/1. Instance parameters: `instance_tint`, `wave_phase`. Material parameters: `shallow_color`, `deep_color`, `reflection_color`, `foam_color`, `wave_scale`, `wave_speed`, `wave_height`, `wave_detail`, `fresnel_power`, `fresnel_strength`, `normal_scale`, `normal_speed`, `normal_strength`, `foam_width`, `foam_softness`, `foam_strength`, `sparkle_scale`, `sparkle_speed`, `sparkle_strength`.
- Mobile cost: two vertex sine waves and four inexpensive fragment sine/cosine operations plus fixed Fresnel/UV blends; no textures, depth reads, screen reads, or loops. Use a subdivided plane only as needed for vertex waves.


- `water/spiritual_water` (Novice Village local shader, file `modules/world/novice_village/shaders/spiritual_water.gdshader`): radial pond mask, two scrolling fake-normal layers, Fresnel, radial shoreline foam, sparkle highlights, and emissive spirit tint. Material parameters: `shallow_color`, `deep_color`, `foam_color`, `spirit_glow_color`, `wave_speed`, `wave_height`, `normal_scale`, `normal_strength`, `fresnel_power`, `fresnel_strength`, `foam_width`, `foam_strength`, `sparkle_strength`, `spirit_glow_strength`. Mobile cost: three vertex sine/cosine waves and a fixed set of fragment sine/cosine operations with derivatives; no textures, depth reads, screen reads, or loops.