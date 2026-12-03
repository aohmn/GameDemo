# Wall Shader Variants

## `wall/wall_brick`

Procedural staggered brick courses with a mortar gap, restrained per-brick tone variation, subtle surface grain, and per-instance tint. No image textures are required.

### Mesh and UV requirements

- Use a wall mesh with non-overlapping, normalized UVs across each visible wall face.
- Set UV orientation so U runs horizontally and V vertically; adjust `brick_columns` and `brick_rows` for wall proportions.
- Keep UV scale consistent between wall pieces that should share the same brick size.

### Parameters

| Parameter | Type | Purpose |
|---|---|---|
| `brick_color` | vec4 | Base brick color |
| `mortar_color` | vec4 | Mortar color |
| `brick_columns` / `brick_rows` | float | Brick repeat count across U/V |
| `mortar_width` | float | Mortar gap width in each UV cell |
| `color_variation` | float | Procedural per-brick tone range |
| `surface_grain` | float | Subtle procedural surface grain |
| `edge_wear_color` | vec4 | Lighter exposed brick-edge tone |
| `edge_wear_width` / `edge_wear_strength` | float | Width and intensity of edge wear |
| `bottom_grime_color` | vec4 | Damp/dirt tone at the wall base |
| `bottom_grime_height` / `bottom_grime_strength` | float | Vertical fade range and intensity of bottom grime |
| `instance_tint` | vec4 | Per-instance RGB tint |
| `instance_variation` | float | Per-instance variation seed |

The shader uses one cell hash, fixed UV math, and smooth blends per fragment; no noise loops or texture samples. Keep wall UVs normalized and avoid excessive repeat counts on mobile.
