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
