# Trunk Shader Variants

Procedural bark/wood variants for trunks and branches. May provide root-to-tip color gradients, stylized bark grain, and instance tint without image textures.

## Implemented variants

- `trunk/trunk_bark`: noisy vertical grooves and horizontal strata, root-to-tip color gradient, moss on upward-facing surfaces, and a wet-dark band near the trunk base. Mesh local Y runs from base to top; set `trunk_height` to its local height. Material parameters: `bark_root_color`, `bark_tip_color`, `moss_color`, `trunk_height`, `root_darkening`, `bark_frequency`, `bark_contrast`, `grain_scale`, `strata_frequency`, `moss_strength`, `moss_upward_threshold`, `wet_edge_height`, `wet_edge_strength`. Instance parameters: `instance_tint`, `bark_variation`. Mobile cost: two value-noise evaluations (eight hashes total), two sine-based groove/strata masks, and simple normal/height blends per fragment; no textures or loops.
