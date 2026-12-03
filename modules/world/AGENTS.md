# world — Data-driven maps, reusable world assets, shader library, portals, interactables, and map lifecycle.

## Map

| Logic | File/Directory | Entry (func/signal) |
|---|---|---|
| Flat map resource schema | `modules/world/map_data.gd` | exported fields |
| Primitive map geometry, 48×32 shared sphere meshes for terrain ridges and shoreline stones, seeded stone paths, pond banks, fishing spots, portals, interactables; Novice Village shader-material hookup | `modules/world/map_builder.gd` | `build, _add_*` |
| Detailed pavilion platforms, 24-segment round columns, column bases/caps, beams, and pitched layered roofs | `modules/world/map_builder_architecture.gd` | `build_pavilion, _add` |
| Seeded prop placement, shared meshes/materials, and procedural grass-scatter hookup | `modules/world/map_builder_props.gd` | `scatter, _is_blocked, _add_prop` |
| Seeded low-poly grass blade clusters with shared foliage shader material and reserved gameplay clearances | `modules/world/map_builder_grass.gd` | `scatter, _is_blocked, _build_cluster` |
| Reusable building, vegetation, water, terrain, rock, and prop scenes | `modules/world/assets/` | Asset library structure; scene API pending |
| Reusable procedural material shader variants | `modules/world/shaders/` | Variant files grouped by material purpose |
| Tree, bush, and grass foliage shader variants | `modules/world/shaders/foliage/foliage_tree.gdshader`, `foliage_bush.gdshader`, `foliage_grass.gdshader` | spatial shaders: instance tint, procedural color, wind deformation |
| Procedural trunk bark shader variant | `modules/world/shaders/trunk/trunk_bark.gdshader` | spatial shader: root-to-tip gradient, bark grain, instance tint |
| Procedural ground blend shader variant | `modules/world/shaders/ground/ground_grass_dirt_rock.gdshader` | spatial shader: layered grass/dirt patches, dry-grass areas, fine grain, pebble flecks, slope-based rock, instance tint |
| Procedural pond water shader variant | `modules/world/shaders/water/water_pond.gdshader` | spatial shader: vertex waves, depth tint, Fresnel highlight |
| Procedural brick wall shader variant | `modules/world/shaders/wall/wall_brick.gdshader` | spatial shader: staggered brick pattern, mortar, per-instance tint |
| Procedural ceramic roof shader variant | `modules/world/shaders/roof/roof_ceramic.gdshader` | spatial shader: staggered tile courses, mortar gaps, wear, per-instance tint |
| Procedural rock surface shader variant | `modules/world/shaders/rock/rock_stone.gdshader` | spatial shader: layered 3D stone grain, mineral seams, weathering, slope darkening, per-instance tint |
| Shader ID to shared ShaderMaterial lookup/cache and instance parameter application | `modules/world/world_shader_library.gd` | `get_material, apply_instance_parameters, clear_cache` |
| Novice Village device-clock sky, ambient color, fog tint, and sun direction/intensity | `modules/world/novice_village/day_night.gd` | `configure, update_time` |
| Novice Village map-specific environment, terrain, structures, scene, and water shader | `modules/world/novice_village/` | `environment.gd`, `terrain.gd`, `structures.gd`, `scene.tscn`, `shaders/spiritual_water.gdshader` |
| Active map replacement, environment, player spawn, and Map 1 day/night refresh | `modules/world/map_host.gd` | `_ready, _process, _on_map_changed, _apply_environment` |
| Portal proximity action and locked-map event | `modules/world/portal.gd` | `_ready, _on_body_entered, _on_body_exited, _on_context_action_pressed` |
| Interactable proximity action and request | `modules/world/interactable.gd` | `_ready, _on_body_entered, _on_body_exited, _on_context_action_pressed` |
| Map listing, rank unlocks, save restore, lock feedback, and spirit-density modifier | `modules/world/world_service.gd` | `initialize, list_maps, get_map, is_unlocked, _on_realm_changed, _on_map_locked, save_data, load_data` |
| Shared 3D gameplay composition | `scenes/world_3d.tscn` | `MapRoot, Player, UILayer, environment, light` |
| Initial map-change dispatch and persistent modules | `scenes/main_3d.gd` | `_ready` |

## Contract

- Service: WorldService is registered as Registry service `world`; map resources are loaded from `data/maps/*.tres`.
- Public API: `list_maps, get_map, get_current_map_id, get_current_map, is_unlocked, request_map_change, get_fish_pool, save_data, load_data`.
- MapData is flat and typed. A map's geometry and gameplay placements come entirely from one `.tres`; MapBuilder creates primitives and FishingSpot instances without per-map scripts/scenes.
- MapBuilderArchitecture creates shared-mesh pavilion structures for interactable locations; it does not own interaction logic.
- MapData includes kind, rank, element, spirit density, environment colors, ground, XZ ponds, spawn, fishing spots, portal targets/positions, interactable IDs/positions/labels, seeded prop settings, fish pool, and optional scene override.
- Portals offer `enter_portal` at priority 20 when unlocked; locked entry emits `map_locked(map_id, required_rank)`. Interactables offer `interact` at priority 15 and emit `interact_requested(id)`. Both clear their offer on player exit.
- WorldService preserves `unlocked` and `current` save keys, defaults a fresh save to the first rank-0 hub, and updates `world.spirit_density` through `Stats.set_modifier(&"world:map", ...)` on activation.
- Rank changes unlock eligible maps, emit `map_unlocked`, and toast "Mở khóa: <map name>". Locked-map feedback uses the realm name for required_rank.
- MapHost replaces the active map, applies map environment/light values with shadows disabled, and calls the registered Player service's `teleport_to(spawn)`.
- Map changes are emitted by WorldService after accepted requests; main_3d emits the initial current map once after initialize.
- Asset library owns reusable visual scenes grouped by category. Each asset has a stable ID and owns only its geometry, local hierarchy, pivot, and asset-specific collision where gameplay requires it.
- Shader library owns shader implementations, variants, shared ShaderMaterial resources, defaults, and per-instance parameter application. Asset scenes request variants by ID; they must not preload shader internals or manage shader resources.
- Stable shader IDs use `<group>/<variant>`, e.g. `water/water_pond`, `foliage/foliage_tree`, and `roof/roof_ceramic`. A group may contain many variants; no category is limited to one shader.
- `WorldShaderLibrary.get_material(&"water/water_pond")` loads `res://modules/world/shaders/water/water_pond.gdshader` and caches one shared ShaderMaterial per ID. Missing variants return null with a warning.
- `WorldShaderLibrary.apply_instance_parameters(geometry_instance, parameters)` applies values declared as instance uniforms by the selected shader. The caller must use exact declared parameter names.
- `WorldShaderLibrary.clear_cache()` clears cached material references; it does not alter source shader files.
- Implemented `foliage/foliage_tree`, `foliage/foliage_bush`, and `foliage/foliage_grass`: double-sided low-poly foliage, per-instance tint, and wind deformation. Grass adds blade-height color gradients, restrained dry tips, and subtle UV-based streak variation; provide blade UVs and set `blade_height` for its local height. Novice Village now creates 360 seeded grass clusters (twelve UV-mapped blades per cluster) combined into one mesh instance, with 300 clusters distributed around the player spawn through `map_builder_grass.gd`, using the shared shader material and excluding spawn, ponds, portals, interactables, and fishing spots. Tree/bush geometry should use a base-origin pivot with positive local Y toward the canopy; grass uses `blade_height` for its height gradient and bend weighting. Instance parameters are documented in `shaders/foliage/README.md`.
- Implemented `trunk/trunk_bark`: procedural vertical grain, root-to-tip color gradient, and instance tint/variation. The mesh local Y runs from base to top; configure `trunk_height` to match the mesh. Instance parameters are documented in `shaders/trunk/README.md`.
- Implemented `ground/ground_grass_dirt_rock`: broad and patch-scale XZ noise blend grass/dirt, dry-grass patches, fine grain, sparse pebble flecks, and slope-based rock. Terrain normals must be meaningful; tune slope thresholds for mesh orientation. Instance parameters are documented in `shaders/ground/README.md`.
- Implemented `water/water_pond`: two-direction vertex waves with analytic normals, scene-depth shallow/deep tint, and Fresnel highlight. Use a subdivided water plane; the depth texture is sampled per fragment. Instance parameters are documented in `shaders/water/README.md`.
- Implemented `wall/wall_brick`: procedural staggered brick courses, mortar gaps, restrained per-brick tone variation, surface grain, and instance tint. Visible wall faces need normalized UVs with U horizontal and V vertical. Parameters are documented in `shaders/wall/README.md`.
- Implemented `roof/roof_ceramic`: procedural staggered ceramic tile pattern, mortar gaps, edge shading, wear variation, and instance tint. Use normalized roof UVs; the shader does not displace geometry or create raised tile silhouettes. Parameters are documented in `shaders/roof/README.md`.
- Implemented `rock/rock_stone`: layered 3D value noise adds broad stone regions, fine grain, restrained warm mineral seams, weathering, slope-based darkening, and instance tint/variation. Noise uses mesh-local vertex coordinates; keep mesh scale consistent or tune noise scales. The shader colors the existing silhouette and does not displace geometry. Parameters are documented in `shaders/rock/README.md`.
- Map composition selects asset IDs, transforms, and configuration only. Asset scenes and shader implementations remain independently reusable and replaceable.
- Novice Village high-detail geometry pass uses shared cached 32×24 sphere meshes for terrain ridges, shoreline stones, tree canopies, and rocks, plus 16/24-segment cylinders for vegetation and pavilion columns. Geometry remains shared across instances to control mobile draw and memory cost.
- Asset and shader categories are documented in their respective directory README files. README files are architecture placeholders, not implemented assets or shader variants.
- Map `novice_village` (Novice Village) alone currently opts into procedural ground, rock ridge, pond water, tree bark, foliage, and scattered rock materials. Other maps retain their existing StandardMaterial3D appearance. The pond plane is subdivided for the water shader's vertex waves.
- Novice Village's sky reads the device's local clock, refreshes every 10 seconds, and changes procedural sky/ground colors, ambient light, fog tint, and directional sun angle/energy. Other maps keep their map-defined static environment.
- The map registry resource remains `data/maps/novice_village.tres` because Registry indexes map definitions from `data/maps/*.tres`. Map-specific implementation files are grouped under `modules/world/novice_village/`; its stable ID and display name are `novice_village` and `Novice Village`.

## Needs

- Core: EventBus map/context-action/interact/lock/realm/toast signals; Registry service/data lookup; Stats.set_modifier.
- Player: registered `player` service exposing `teleport_to(Vector3)`.
- Fishing: `modules/fishing/fishing_spot.tscn` is instantiated from MapData.fishing_spots.
- Data: map resources are owned by `data/maps/*.tres`; the `novice_village` resource is the stable ID and display name.

## Owner-authorized exceptions

- By explicit project-owner instruction, Map 1 visual polish may be prioritized ahead of the first unchecked roadmap milestone. This is a scoped exception, not a roadmap reorder: M3, M4, and other unchecked milestones remain pending and are resumed after the owner-directed Map 1 visual task is complete.
- Scope of this exception: improve Novice Village's visual quality and presentation only; do not silently add gameplay systems or mark unrelated milestones complete.
- Visual pass 1 complete: connect existing procedural ground, water, rock, bark, and foliage shader variants to Novice Village only.
- Visual pass 2 complete: add device-clock day/night sky and sun lighting to Novice Village only.
- Visual pass 3 complete: increase shared terrain, shoreline, foliage, rock, bamboo, and pavilion-column mesh resolution while retaining mesh reuse for Android.
- Visual pass 4 complete: improve ground material layering, natural stone surface variation, and grass blade color detail using texture-free procedural shader changes only.
- Visual work remains in progress; the map is not considered visually finished.

## Roadmap

[x] M1 Novice Village fishing loop and map metadata
[x] P2 data-driven hub, portals, interactables, seeded props, and rank-gated maps
[x] M2 realm progression and rank-based map unlocks
[ ] M3 per-map modifiers and map-specific encounters
[ ] M4 weather/time and scene overrides
[x] M5 reusable world asset and shader library folder structure + ownership contracts
[ ] M6 asset scene pipeline and stable asset-ID lookup API
[x] M7a shader ID lookup, shared material cache, and per-instance parameter API
[x] M7b procedural shader variants for foliage, trunk, ground, water, wall, roof, and rock
[x] M7b-1 foliage tree shader prototype
[x] M7b-2 foliage bush and grass variants
[x] M7b-3 procedural trunk bark variant
[x] M7b-4 procedural grass/dirt/rock ground variant
[x] M7b-5 procedural pond water variant
[x] M7b-6 procedural brick wall variant
[x] M7b-7 procedural ceramic roof variant
[x] M7b-8 procedural rock surface variant
[ ] M8 migrate map composition from inline primitives/props to reusable asset IDs
