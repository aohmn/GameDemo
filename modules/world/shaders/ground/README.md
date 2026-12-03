# Ground Shader Variants

Procedural ground variants blending grass, dirt, and rock using surface slope and noise. Terrain mesh normals/topology must support the intended blend; flat surfaces cannot provide meaningful slope variation.

## Implemented variants

- `ground/ground_grass_dirt_rock`: blends grass and dirt using broad and patch-scale XZ noise, adds dry-grass patches, fine grain, and sparse pebble flecks, then blends rock by surface slope. Includes per-instance tint/variation. Terrain normals must be meaningful; set slope thresholds for the terrain's normal orientation. Instance parameters: `instance_tint`, `terrain_variation`.
