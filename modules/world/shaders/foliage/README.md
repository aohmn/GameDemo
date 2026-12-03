# Foliage Shader Variants

Procedural foliage surface variants for tree canopies, bushes, grass, and bamboo leaves. Typical controls: wind sway, instance tint, translucency/toon response, and variation masks. Geometry must provide suitable vertex data for deformation.

## Implemented variants

- `foliage/foliage_tree`: double-sided low-poly leaf shading with upward-facing color bands, per-instance tint, and vertex sway. The mesh origin/pivot should be at the trunk base; vertex Y should increase toward the canopy. Set per-instance `wind_phase`, `sway_strength`, and `instance_tint` through WorldShaderLibrary.
- `foliage/foliage_bush`: rounded shrub shading with normal-based color bands, per-instance tint, and restrained wind sway. Use a base-origin pivot and positive local Y toward the top of the shrub.
- `foliage/foliage_grass`: blade-height color gradient, restrained dry tips, subtle blade streak variation, and height-weighted wind bending. UVs should run along each blade. Set `blade_height` to the blade's local height and use per-instance `wind_phase`, `bend_strength`, and `instance_tint`.

- Geometry hookup: `MapBuilderGrass` builds a seeded grass field of 360 clusters with twelve low-poly, UV-mapped blades each, combined into one mesh instance and applies the shared `foliage/foliage_grass` material. Novice Village scatters most clusters around the player spawn while keeping spawn, pond, portal, interactable, and fishing-spot clearances. The entire field is one mesh instance; the grass shader uses unshaded rendering for reliable visibility, and shadows are disabled for mobile.
