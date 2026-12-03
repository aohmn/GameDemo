# Novice Village Shader Set

Shaders in this directory belong only to the `novice_village` map.

## Naming
- Store each map shader directly in this folder.
- Name water shaders `water_<mapname>.gdshader`, for example `water_novice_village.gdshader`.
- Other shaders use descriptive names such as `foliage_tree.gdshader` and `ground_grass_dirt_rock.gdshader`.
- A map may omit any shader and use the builder's StandardMaterial fallback.

## Loading
- `WorldShaderLibrary.get_material(map_id, shader_name)` loads only from `modules/world/<map_id>/shaders/<shader_name>.gdshader`.
- Keep exposed uniform names aligned with the map builder's per-instance parameters.
- Keep shader cost appropriate for Android GL Compatibility; avoid unnecessary texture/depth reads and expensive loops.

## Pond presentation
- `water_pond.gdshader` shades the procedural oval from blue-green depth to a brighter green shallow rim, with restrained reflections, radial edge tint, and two faint moving fish silhouettes.
- Lily-pad and lotus MultiMeshes reuse `foliage_bush.gdshader`; lily pads use a notched low-poly silhouette, subtle raised surface, and visible radial veins. Optional bobbing remains low-amplitude. Instance colors supply natural variation while reduced bottom AO prevents flat pads from becoming excessively dark.
- Pond reeds/cattails and shoreline grass use the existing foliage shaders, with green/yellow-green variation and shader wind sway. The bank adds a narrow dark mud band between the water edge and stones. All pond meshes are generated procedurally; no textures or imported assets.
