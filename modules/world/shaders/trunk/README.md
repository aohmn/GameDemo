# Trunk Shader Variants

Procedural bark/wood variants for trunks and branches. May provide root-to-tip color gradients, stylized bark grain, and instance tint without image textures.

## Implemented variants

- `trunk/trunk_bark`: procedural vertical bark grain, root-to-tip color gradient, and per-instance tint/variation. The mesh must use local Y from trunk base to top; set `trunk_height` to its local height. Instance parameters: `instance_tint`, `bark_variation`.
