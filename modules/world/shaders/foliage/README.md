# Foliage Shader Variants

Procedural foliage surface variants for tree canopies, bushes, grass, and bamboo leaves. Typical controls: wind sway, instance tint, translucency/toon response, and variation masks. Geometry must provide suitable vertex data for deformation.

## Implemented variants

- `foliage/foliage_tree`: double-sided leaf color bands, height-weighted vertex wind sway, light-direction backlighting, bottom-height ambient occlusion, and per-instance tint variation. Geometry pivot: trunk base; local Y increases toward canopy. Material parameters: `leaf_color`, `leaf_highlight`, `leaf_shadow`, `backlight_color`, `color_band`, `translucency_strength`, `bottom_ao_strength`, `wind_direction`, `wind_speed`, `wind_frequency`, `sway_height`. Instance parameters: `instance_tint`, `wind_phase`, `sway_strength`, `tint_variation`. Mobile cost: two sine waves per vertex and one light-direction backlight dot/power per fragment; no texture reads or noise loops.
- `foliage/foliage_bush`: rounded shrub shading with normal-based color bands, per-instance tint, and restrained wind sway. Use a base-origin pivot and positive local Y toward the top of the shrub.
- `foliage/foliage_grass`: blade-height color gradient, restrained dry tips, subtle blade streak variation, and height-weighted wind bending. UVs should run along each blade. Set `blade_height` to the blade's local height and use per-instance `wind_phase`, `bend_strength`, and `instance_tint`.

- Geometry hookup: `MapBuilderGrass` builds a seeded grass field of 360 clusters with twelve low-poly, UV-mapped blades each, combined into one mesh instance and applies the shared `foliage/foliage_grass` material. Novice Village scatters most clusters around the player spawn while keeping spawn, pond, portal, interactable, and fishing-spot clearances. The entire field is one mesh instance; the grass shader uses unshaded rendering for reliable visibility, and shadows are disabled for mobile.
