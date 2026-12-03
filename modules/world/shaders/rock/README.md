# Rock Shader Variants

Procedural stone/cliff surface variants using noise, slope response, and controlled color variation. The mesh silhouette remains the primary low-poly shape.

## Implemented: `rock/rock_stone`

- Texture-free 3D value noise creates broad stone regions, fine grain, and noise-driven horizontal strata; warm mineral seams remain subtle. Up-facing surfaces blend moss from local `normal.y`, and a local-height mask darkens the contact edge.
- Slope darkening responds to the absolute local normal Y component; tune `slope_darkening` for the mesh orientation.
- Controls: `stone_dark`, `stone_mid`, `stone_light`, `mineral_warm`, `moss_color`, `noise_scale`, `detail_scale`, `strata_frequency`, `slope_darkening`, `color_contrast`, `moss_strength`, `moss_upward_threshold`, `wet_edge_level`, and `wet_edge_height`, `wet_edge_strength`.
- Instance parameters: `instance_tint` and `instance_variation`.
- Noise is evaluated in mesh-local vertex coordinates; keep rock meshes consistently scaled or adjust the noise scales per material.
- The shader colors the existing low-poly silhouette; it does not displace vertices.
- Mobile cost: three 3D value-noise evaluations per fragment (24 hash evaluations), plus a few sine/smoothstep blends; no textures, loops, or screen/depth reads.
