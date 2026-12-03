# Roof Shader Variants

Procedural roof variants for ceramic tiles, thatch, and other roof materials. Support tile pattern, color variation, and wear controls while preserving readable low-poly forms.

## Implemented: `roof/roof_ceramic`

- Texture-free staggered ceramic tile courses with mortar gaps and a simple edge bevel.
- Controls: `tile_columns`, `tile_rows`, `gap_width`, `edge_bevel`, `wear_amount`, and `color_variation`.
- Instance parameters: `instance_tint` and `instance_variation`.
- Use normalized UVs across the roof surface; U runs across the courses and V runs along them. Adjust row/column counts to the roof mesh proportions.
- The shader is a color/pattern treatment, not displaced geometry; it does not create raised tile silhouettes.
- Mobile note: procedural hash work is small and texture-free; keep tile counts reasonable on large roof surfaces.
