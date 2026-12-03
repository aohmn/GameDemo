# Roof Shader Variants

Procedural roof variants for ceramic tiles, thatch, and other roof materials. Support tile pattern, color variation, and wear controls while preserving readable low-poly forms.

## Implemented: `roof/roof_ceramic`

- Texture-free staggered ceramic tile courses with mortar gaps and a simple edge bevel.
- Controls: `tile_color`, `tile_light_color`, `mortar_color`, `edge_wear_color`, `bottom_grime_color`, `tile_columns`, `tile_rows`, `gap_width`, `edge_bevel`, `wear_amount`, `color_variation`, `tile_irregularity`, `edge_wear_strength`, `bottom_grime_height`, and `bottom_grime_strength`.
- Instance parameters: `instance_tint` and `instance_variation`.
- Use normalized UVs across the roof surface; U runs across the courses and V runs along them. Adjust row/column counts to the roof mesh proportions.
- The shader is a color/pattern treatment, not displaced geometry; it does not create raised tile silhouettes.
- Mobile cost: two inexpensive cell-hash evaluations plus fixed UV, edge, and color blends per fragment; no textures, loops, or screen/depth reads. Keep tile counts reasonable on large roof surfaces.
