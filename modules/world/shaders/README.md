# World Shader Library

Map shader source files are owned by each map under `modules/world/<map_id>/shaders/`. The `modules/world/shaders/` directory contains category documentation only; it does not contain shared shader source files.

## Novice Village
- Active pond surface: `modules/world/novice_village/shaders/water_pond.gdshader` — irregular oval UV depth tint, green shallow edge, animated fish silhouettes, waves, Fresnel, foam, and sparkle.
- Floating lotus pads/flowers reuse `foliage_bush.gdshader` with optional `bob_amplitude` and `bob_speed` uniforms; no additional shader ID is introduced.
- Shoreline reeds/cattails and grass tufts reuse `foliage_bush.gdshader` and `foliage_grass.gdshader` with MultiMesh instance tint and shader wind sway.

## Mobile constraints
- Target Godot 4.7 with GL Compatibility on Android.
- Prefer procedural math and vertex colors; no textures, depth reads, screen reads, or external assets for the pond pass.
- Keep water fragment work fixed-cost and avoid loops; use MultiMesh for repeated rocks and vegetation.
- Preserve map-local shader IDs and load through `WorldShaderLibrary.get_material(map_id, shader_name)`.
