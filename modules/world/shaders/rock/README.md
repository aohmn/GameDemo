# Rock Shader Variants

Procedural stone/cliff surface variants using noise, slope response, and controlled color variation. The mesh silhouette remains the primary low-poly shape.

## Implemented: `rock/rock_stone`

- Texture-free layered 3D value noise combines broad stone regions, fine grain, subtle warm mineral seams, and weathering variation.
- Slope darkening responds to the absolute local normal Y component; tune `slope_darkening` for the mesh orientation.
- Controls: `stone_dark`, `stone_mid`, `stone_light`, `noise_scale`, `detail_scale`, `slope_darkening`, and `color_contrast`.
- Instance parameters: `instance_tint` and `instance_variation`.
- Noise is evaluated in mesh-local vertex coordinates; keep rock meshes consistently scaled or adjust the noise scales per material.
- The shader colors the existing low-poly silhouette; it does not displace vertices.
- Mobile note: two 3D value-noise evaluations per fragment; use modest mesh screen coverage and avoid excessive overlapping rock surfaces.
