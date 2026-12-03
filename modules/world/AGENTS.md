# world — Data-driven maps, reusable world assets, shader library, portals, interactables, and map lifecycle.

## Map

| Logic | File/Directory | Entry (func/signal) |
|---|---|---|
| Flat map resource schema | `modules/world/map_data.gd` | exported fields |
| Per-map pond and fishing-zone placement, fish pools, portals, and spawn data | `data/maps/*.tres` | `MapData` resources; hub pond has a center fishing spot; Novice Village zones sit at the near and far pond ends within 3.5-unit reach |
| Public MapBuilder entry point, map build orchestration, fishing spots, portals, and interactables | `modules/world/map_builder.gd` | `build, _add_fishing_spots, _add_portals, _add_interactables` |
| Ground and ridge geometry, shared mesh/material/shader helper API | `modules/world/map_builder_terrain.gd` | `build, _add_ground, _add_terrain_ridges, _mesh_node, _box_mesh, _sphere_mesh, _material, _add_shader_mesh` |
| Seeded stone paths, ponds, pond banks, and shared water/shore geometry | `modules/world/map_builder_water.gd` | `build, _add_stone_paths, _add_ponds` |
| Detailed pavilion platforms, 24-segment round columns, column bases/caps, beams, pitched layered roofs with the ceramic roof shader | `modules/world/map_builder_architecture.gd` | `build_pavilion, _add` |
| Seeded prop placement, shared meshes/materials, and procedural grass-scatter hookup | `modules/world/map_builder_props.gd` | `scatter, _is_blocked, _add_prop` |
| Seeded low-poly grass blade clusters with shared foliage shader material and reserved gameplay clearances | `modules/world/map_builder_grass.gd` | `scatter, _is_blocked, _build_cluster` |
| Reusable building, vegetation, water, terrain, rock, and prop scenes | `modules/world/assets/` | Asset library structure; scene API pending |
| Reusable procedural material shader variants | `modules/world/shaders/` | Variant files grouped by material purpose |
| Tree, bush, and grass foliage shader variants | `modules/world/shaders/foliage/foliage_tree.gdshader`, `foliage_bush.gdshader`, `foliage_grass.gdshader` | spatial shaders: instance tint variation, wind deformation, backlighting, bottom AO |
| Procedural trunk bark shader variant | `modules/world/shaders/trunk/trunk_bark.gdshader` | spatial shader: vertical grooves/strata, moss, wet base edge, instance tint |
| Procedural ground blend shader variant | `modules/world/shaders/ground/ground_grass_dirt_rock.gdshader` | spatial shader: three-octave patches, dirt path mask, slope rock, fake normal, distance fade |
| Procedural pond water shader variant | `modules/world/shaders/water/water_pond.gdshader` | spatial shader: vertex waves, scrolling fake normals, Fresnel, UV foam, sparkles; no depth texture |
| Procedural brick wall shader variant | `modules/world/shaders/wall/wall_brick.gdshader` | spatial shader: irregular staggered bricks, edge wear, bottom grime, instance variation |
| Procedural ceramic roof shader variant | `modules/world/shaders/roof/roof_ceramic.gdshader` | spatial shader: irregular ceramic tiles, edge wear, bottom grime, instance variation |
| Procedural rock surface shader variant | `modules/world/shaders/rock/rock_stone.gdshader` | spatial shader: noise strata, moss, wet base edge, slope shading, instance variation |
| Shader ID to shared ShaderMaterial lookup/cache and per-mesh material parameter isolation | `modules/world/world_shader_library.gd` | `get_material, apply_instance_parameters, clear_cache` |
| Novice Village simulated-time sky, ambient color, fog tint, and sun direction/intensity | `modules/world/novice_village/day_night.gd` | `configure(environment, sun, game_hour), update_time(game_hour)` |
| Novice Village map-specific environment, terrain, structures, scene, and water shaders | `modules/world/novice_village/` | `environment.gd`, `terrain.gd`, `structures.gd`, `scene.tscn`, `shaders/spiritual_water.gdshader`, `shaders/water_novice_village.gdshader` |
| Active map replacement, environment, player spawn, shared game clock tick, and Novice Village day/night refresh | `modules/world/map_host.gd` | `_ready, _process, _on_map_changed, _apply_environment` |
| World map registry, progression, persistent simulated clock/weather state | `modules/world/world_service.gd` | `initialize, list_maps, get_map, get_game_state, advance_game_time, get_weather_id, save_data, load_data` |
| Portal proximity action and locked-map event | `modules/world/portal.gd` | `_ready, _on_body_entered, _on_body_exited, _on_context_action_pressed` |
| Interactable proximity action and request | `modules/world/interactable.gd` | `_ready, _on_body_entered, _on_body_exited, _on_context_action_pressed` |
| Shared 3D gameplay composition | `scenes/world_3d.tscn` | `MapRoot, Player, UILayer, environment, light` |
| Initial map-change dispatch and persistent modules | `scenes/main_3d.gd` | `_ready` |

## Contract

- Service: WorldService is registered as Registry service `world`; map resources are loaded from `data/maps/*.tres`.
- Public API: `list_maps, get_map, get_current_map_id, get_current_map, is_unlocked, request_map_change, get_fish_pool, get_game_state, advance_game_time, get_weather_id, save_data, load_data`.
- The world clock is simulated independently of device wall-clock time. A fresh save starts at game day 1, 08:00; time advances at 60 in-game seconds per real second, continues across map changes, and is saved when the in-game hour changes.
- Weather is a deterministic game-world cycle, shared across maps and stable for each in-game day: sunny, cloudy, rainy, windy, repeating every four days. It does not query real-world weather.
- MapHost advances the shared clock regardless of the active map. Novice Village's existing sky/ambient/fog/sun presentation reads the simulated game hour rather than the phone clock.
- WorldService preserves the `unlocked` and `current` save keys and adds `game_day` and `game_time_seconds`.
- MapBuilder creates the map's base ground and ridges through MapBuilderTerrain, then builds stone paths and pond banks/water through MapBuilderWater before adding gameplay placements; the public MapBuilder.build(MapData) entry point and creation order remain unchanged.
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
- Stable shader IDs use `<group>/<variant>`, e.g. `water/water_pond`, `water/spiritual_water`, `water/water_novice_village`, `foliage/foliage_tree`, and `roof/roof_ceramic`. Map-specific water shaders use the `water_<mapname>.gdshader` naming convention and resolve to their owning map folder through WorldShaderLibrary; do not route a map through the generic `water/water_pond` shader.
- `WorldShaderLibrary.get_material(&"water/water_pond")` loads `res://modules/world/shaders/water/water_pond.gdshader` and caches one shared ShaderMaterial per ID. Missing variants return null with a warning.
- `WorldShaderLibrary.apply_instance_parameters(geometry_instance, parameters)` duplicates the cached ShaderMaterial for that mesh and applies values to regular shader uniforms. Parameter names must match the selected shader; this keeps per-mesh variation isolated without relying on renderer-specific instance uniforms.
- `WorldShaderLibrary.clear_cache()` clears cached material references; it does not alter source shader files.
- Implemented `foliage/foliage_tree`, `foliage/foliage_bush`, and `foliage/foliage_grass`: double-sided foliage with height-weighted vertex wind, light-direction backlighting, darker bottom ambient occlusion, and per-instance tint variation. Tree/bush expose wind phase, sway strength, tint variation, and instance tint; grass also uses blade UVs and `blade_height`. Novice Village creates 360 seeded grass clusters (twelve UV-mapped blades each) in one mesh instance, with 300 clusters distributed around spawn and gameplay clearances preserved. Tree crowns receive deterministic per-instance tint/wind parameters; the grass field receives a seeded tint variation.
- Implemented `trunk/trunk_bark`: two-noise vertical bark grooves and strata, root-to-tip color gradient, moss on upward-facing local normals, and a wet-dark base edge. The mesh local Y runs from base to top; configure `trunk_height` to match the mesh. Instance parameters: `instance_tint`, `bark_variation`.
- Implemented `ground/ground_grass_dirt_rock`: three-octave large/medium/small ground patches, procedural dirt paths matching the Novice Village path layout, slope-based rock blend, analytic micro detail and derivative-based fake normals with distance fade. No textures or screen/depth reads.
- Implemented `water/water_pond`: generic two-direction vertex waves, scrolling fake normals, Fresnel, UV-edge shoreline foam, and sparkle highlights. No depth or screen texture reads. Novice Village uses its own `water/water_novice_village` shader (`modules/world/novice_village/shaders/water_novice_village.gdshader`) with muted opaque pond colors, subdued small ripples, procedural surface variation, and restrained shoreline foam; it does not use the generic pond shader. `water/spiritual_water` remains a separate Novice Village-local library variant.
- Implemented `wall/wall_brick`: staggered brick courses with per-brick irregularity, edge wear, bottom grime, and per-instance tint/variation. Visible wall faces need normalized UVs with U horizontal and V vertical.
- Implemented `roof/roof_ceramic`: staggered ceramic tiles with per-tile irregularity, edge wear, bottom grime, and per-instance tint/variation. Use normalized roof UVs; the shader does not displace geometry or create raised tile silhouettes. Pavilion roof panels request this variant through `WorldShaderLibrary`.
- Implemented `rock/rock_stone`: three 3D value-noise evaluations produce broad stone regions, fine grain, and strata; warm mineral seams, local-normal moss, wet-dark ground contact, and slope darkening add surface variation. The shader colors the existing silhouette and does not displace geometry.
- Compatibility renderer shader fix: converted per-instance shader declarations to regular uniforms and duplicate the shared ShaderMaterial per configured mesh before applying variation, avoiding unsupported or inconsistent per-instance uniform behavior on Android GL Compatibility.
- Map composition selects asset IDs, transforms, and configuration only. Asset scenes and shader implementations remain independently reusable and replaceable.
- Novice Village high-detail geometry pass uses shared cached 32×24 sphere meshes for terrain ridges, shoreline stones, tree canopies, and rocks, plus 16/24-segment cylinders for vegetation and pavilion columns. Geometry remains shared across instances to control mobile draw and memory cost.
- Asset and shader categories are documented in their respective directory README files. README files are architecture placeholders, not implemented assets or shader variants.
- Map `novice_village` (Novice Village) alone currently opts into procedural ground, rock ridge, pond water, tree bark, foliage, and scattered rock materials. Other maps retain their existing StandardMaterial3D appearance. The pond plane is subdivided for the water shader's vertex waves.
- Novice Village uses simulated game time for its sky/ambient/fog/sun presentation. Night ambient energy and moonlight retain a minimum visibility floor so the ground and gameplay area remain readable; dynamic shadows are disabled for mobile stability.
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
- Visual pass 2 complete: add simulated-time day/night sky and sun lighting to Novice Village only.
- Visual pass 3 complete: increase shared terrain, shoreline, foliage, rock, bamboo, and pavilion-column mesh resolution while retaining mesh reuse for Android.
- Visual pass 4 complete: improve ground material layering, natural stone surface variation, and grass blade color detail using texture-free procedural shader changes only.
- Visual pass 5 complete: procedural ground patch/path/fake-normal detail; foliage wind/backlighting/AO/tint; bark and rock strata/moss/wet edges; brick/roof irregularity, wear and grime; depth-free pond/spiritual water foam, Fresnel and sparkles; and Novice Village fog tuning with dynamic shadows disabled for mobile stability. Visual work remains in progress;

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
[ ] M7b-9 Novice Village procedural realism shader pass (implementation complete; CI blocked by existing file-length lint violations outside this task)
[ ] M8 migrate map composition from inline primitives/props to reusable asset IDs
