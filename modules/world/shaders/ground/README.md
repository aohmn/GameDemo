# Ground Shader Variants

Procedural ground variants blending grass, dirt, paths, and rock using surface slope and low-frequency noise. Terrain mesh normals/topology must support the intended blend; flat surfaces cannot provide meaningful slope variation.

## Implemented variants

- `ground/ground_grass_dirt_rock`: three-octave low-frequency noise blends broad grass/dirt patches and dry-grass variation; a procedural distance mask follows the Novice Village stone-path layout and blends worn dirt into the ground; rock blends by `normal.y`; analytic micro-grain and derivative-based fake-normal perturbation add close-range detail, fading with camera distance. Instance parameters: `instance_tint`, `terrain_variation`. Material parameters: `grass_color`, `dirt_color`, `path_color`, `rock_color`, `dry_grass_color`, `grass_dirt_noise_scale`, `rock_slope_start`, `rock_slope_end`, `detail_scale`, `detail_strength`, `path_width`, `path_softness`, `normal_detail_strength`, `distance_fade_start`, `distance_fade_end`. Mobile cost: three value-noise evaluations (four hashes each), one inexpensive path-distance mask, and derivative-based normal perturbation per fragment; no textures, loops, or screen/depth reads.
