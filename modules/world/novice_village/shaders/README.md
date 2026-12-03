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
- `water_pond.gdshader` shades the procedural oval from blue-grey depth to a soft green shallow rim, with radial edge tint and two faint moving fish silhouettes.
- `pond_floating.gdshader` drives low-amplitude bobbing and subtle wind drift for the lily-pad and lotus MultiMeshes using `INSTANCE_ID` and instance colors.
- Pond reeds/cattails and shoreline grass use the existing foliage shaders, with MultiMesh color variation and shader wind sway. All pond meshes are generated procedurally; no textures or imported assets.
