# world — Data-driven maps, reusable world assets, shader library, portals, interactables, and map lifecycle.

## Map

| Logic | File/Directory | Entry (func/signal) |
|---|---|---|
| Flat map resource schema | `modules/world/map_data.gd` | exported fields |
| Per-map pond placement, fish pools, portals, fishing-spot coordinates, and spawn data | `data/maps/*.tres` | `MapData` resources; each pond is the default fishing area |
| Public MapBuilder entry point, map build orchestration, data-positioned fishing spots, portals, and interactables | `modules/world/map_builder.gd` | `build, _add_fishing_spots, _add_portals, _add_interactables` |
| Ground plane and collision, rolling-hill delegation, ground-cover batching, profile-selected square or circular perimeter collision, public helper wrappers | `modules/world/map_builder_terrain.gd` | `build, _add_ground, _add_ground_cover, _add_terrain_ridges, _add_boundary_collisions, _mesh_node, _box_mesh, _sphere_mesh, _material, _add_shader_mesh` |
| Shared terrain mesh/material and shader mesh helper implementations | `modules/world/map_builder_terrain_meshes.gd` | `MapBuilderTerrainMeshes._add_mesh, _add_shader_mesh, _mesh_node, _box_mesh, _sphere_mesh, _material` |
| Novice Village crest-limited polar heightfield skirt (96 angular × 24 radial steps), closed down-turned outer lip, Godot-clockwise face winding with explicit height-gradient normals, smooth ground-shader surface, 70–135 m fog fade, and shared `height_at, crest_radius, is_beyond_crest` APIs | `modules/world/novice_village/novice_village_terrain_hills.gd` | `NoviceVillageTerrainHills.build_rolling_hills, height_at, crest_radius, is_beyond_crest`; crest sampled every 0.5 m, lip extends 8 m and closes at y=-6; no collision |
| Shared seeded paths, irregular pond bowls, radial water, shoreline MultiMeshes, lotus pads/flowers, pond collision, and raycast-only water surface collision | `modules/world/map_builder_water.gd` | `build, _add_stone_paths, _add_ponds, _add_pond_cast_surface, _add_pond_collision` |
| Pond geometry and shared bank/plant MultiMeshes | `modules/world/map_builder_pond_geometry.gd`, `map_builder_pond_bank.gd`, `map_builder_pond_meshes.gd`, `map_builder_pond_plants.gd` | procedural geometry and repeated-instance builders |
| Detailed pavilion platforms, 24-segment round columns, column bases/caps, beams, pitched layered roofs with the ceramic roof shader | `modules/world/map_builder_architecture.gd` | `build_pavilion, _add` |
| Shared seeded prop placement and fallback path | `modules/world/map_builder_props.gd` | `scatter, _is_blocked, _add_prop` |
| Novice Village seeded batched props and low-poly rock geometry | `modules/world/novice_village/novice_village_props_batch.gd`, `novice_village_props_geometry.gd` | `NoviceVillagePropsBatch.scatter`; tree transforms use the shared hill `height_at` surface; `NoviceVillagePropsGeometry.rock_mesh` |
| Novice Village procedural broadleaf, willow, cypress, and blossom trees with near/far MultiMesh LOD | `modules/world/novice_village/novice_village_trees.gd`, `novice_village_tree_geometry.gd`, `novice_village_tree_leaves.gd` | `NoviceVillageTrees.add_near_far, add_far_instances`; four variants, 4 shape seeds per variant, 40 near terminal + 16 mid-branch cards per tip (at least 840 broadleaf cards), 0–40 m near and 36 m+ far; budgets remain ≤3,000 near / ≤400 far triangles |
| Novice Village tree trunk/branch and leaf-card geometry | `modules/world/novice_village/novice_village_tree_geometry.gd`, `novice_village_tree_leaves.gd` | `NoviceVillageTreeGeometry.trunk_mesh, leaf_mesh`; recursive tapered tubes, 8 radial segments, curved two-triangle leaf cards, outward crown normals; counters increment before indices |
| Shared low-poly prop meshes, shader materials, and standard materials | `modules/world/map_builder_props_resources.gd` | `sphere, cylinder, box, shader, standard` |
| Shared legacy terrain ridge fallback | `modules/world/map_builder_terrain_ridges.gd` | `MapBuilderTerrainRidges.build_legacy_ridges` |
| Novice Village distant trees and perimeter bamboo placed only on the visible near side of each directional hill crest and rooted at the shared terrain height | `modules/world/novice_village/novice_village_horizon.gd` | `NoviceVillageHorizon.scatter`; collision-free MultiMeshes skip origins beyond the directional crest |
| Novice Village seeded low-poly grass blade clusters (36 m playable-radius limit, shared hill-crest culling, reserved gameplay clearances) | `modules/world/novice_village/novice_village_grass.gd` | `NoviceVillageGrass.scatter, _is_blocked, _add_cluster`; uses `NoviceVillageTerrainHills.is_beyond_crest` |
| Novice Village 760-instance pebble, leaf-litter, and grass-tuft ground cover (36 m playable-radius limit, shared hill-crest culling, grass gameplay clearances) | `modules/world/novice_village/novice_village_ground_cover.gd` | `NoviceVillageGroundCover.scatter`; one collision-free MultiMesh, 15 triangles per instance; preloads `NoviceVillageTerrainHills` for crest checks |
| Reusable building, vegetation, water, terrain, rock, and prop scenes | `modules/world/assets/` | Asset library structure; scene API pending |
| Map-owned procedural shader variants | `modules/world/<mapname>/shaders/` | Each map selects and maintains its own shader files |
| Novice Village bush/grass foliage shader variants and retained legacy tree shader | `modules/world/novice_village/shaders/foliage_tree.gdshader`, `foliage_bush.gdshader`, `foliage_grass.gdshader` | spatial shaders: legacy tree variant plus bush/grass wind, tint, backlighting, and bottom AO |
| Novice Village legacy stump bark shader | `modules/world/novice_village/shaders/trunk_bark.gdshader` | spatial shader: vertical grooves/strata, moss, wet base edge, instance tint |
| Novice Village detailed tree bark and opaque procedural leaf shaders | `modules/world/novice_village/shaders/tree_bark.gdshader`, `tree_leaves.gdshader` | world-space bark noise/grooves/fake bump/base moss; alpha-scissored leaf outline/midrib, green/pink vertex-color variation, transformed crown normals, backlighting, wind |
| Novice Village ground shader | `modules/world/novice_village/shaders/ground_grass_dirt_rock.gdshader` | spatial shader: world-space three-scale soil variation, warped grass/dirt boundary, smooth value-noise pebble speckle, XY/ZY projected slope patches, grass/soil on gentle slopes, rock restricted to steep faces with lighter rock palette, 0.16 slope-weighted ambient emission, gradient-correct normals and hill-to-fog fade |
| Novice Village water shaders | `modules/world/novice_village/shaders/water_novice_village.gdshader`, `water_pond.gdshader` | map-owned water shaders; floating plants reuse optional bobbing uniforms on `foliage_bush.gdshader` |
| Novice Village brick wall shader | `modules/world/novice_village/shaders/wall_brick.gdshader` | spatial shader: irregular staggered bricks, edge wear, bottom grime, instance variation |
| Novice Village ceramic roof shader | `modules/world/novice_village/shaders/roof_ceramic.gdshader` | spatial shader: irregular ceramic tiles, edge wear, bottom grime, instance variation |
| Novice Village rock shader | `modules/world/novice_village/shaders/rock_stone.gdshader` | spatial shader: noise strata, moss, wet base edge, slope shading, instance variation |
| Shader ID to shared ShaderMaterial/Shader lookup/cache and per-mesh material parameter isolation | `modules/world/world_shader_library.gd` | `get_material, get_shader, apply_instance_parameters, clear_cache` |
| Default no-op map behavior hooks, including square-boundary default | `modules/world/map_profile.gd` | `MapProfile` virtual-style hooks; `get_boundary_collision_radius` returns -1 to retain existing square walls |
| Per-map profile loading, validation, and cache | `modules/world/world_map_profile_library.gd` | `get_profile, clear_cache` |
| Tong Mon map profile skeleton | `modules/world/tong_mon/tong_mon_profile.gd` | extends `MapProfile`; no overrides |
| Bien Dong map profile skeleton | `modules/world/bien_dong/bien_dong_profile.gd` | extends `MapProfile`; no overrides |
| Suoi Linh map profile skeleton | `modules/world/suoi_linh/suoi_linh_profile.gd` | extends `MapProfile`; no overrides |
| Novice Village-owned feature selection and builder references | `modules/world/novice_village/novice_village_profile.gd` | `MapProfile` overrides for day/night, 100 × 100 visual ground, 36.5 m circular boundary, pond water, pier, and map-local builders |
| Novice Village simulated-time sky, ambient color, fog tint, and sun direction/intensity | `modules/world/novice_village/day_night.gd` | `configure(environment, sun, game_hour), update_time(game_hour)` |
| Novice Village pier geometry and flower-patch mesh/material | `modules/world/novice_village/novice_village_pier.gd`, `novice_village_flower_patch.gd` | `NoviceVillagePier.build`; `NoviceVillageFlowerPatch.flower_mesh, flower_material` |
| Shared legacy terrain ridge fallback | `modules/world/map_builder_terrain_ridges.gd` | `MapBuilderTerrainRidges.build_legacy_ridges` |
| Novice Village procedural atmospheric sky shader | `modules/world/novice_village/shaders/sky_atmosphere.gdshader` | gradient, sun disc/halo, animated multi-octave clouds |
| Novice Village map-specific environment, terrain, structures, scene, and shader set | `modules/world/novice_village/` | `environment.gd`, `terrain.gd`, `structures.gd`, `scene.tscn`, `shaders/*.gdshader` |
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
- MapBuilderTerrain selects its boundary through the profile hook: the default profile retains four invisible 12 m-high square walls, while Novice Village builds a closed 64-segment overlapping circular wall with 3 m thickness, 12 m height, and inner face at radius 36.5 m. Novice Village's collision-free ground-shader skirt is a crest-limited polar heightfield (96 angular × 24 radial steps) whose outer rim turns down to y=-6; each direction ends 8 m beyond its sampled maximum-height crest. `NoviceVillageTerrainHills.height_at(x, z)`, `crest_radius(angle)`, and `is_beyond_crest(x, z)` share the directional terrain profile; horizon vegetation, seeded map props, grass clusters, and ground-cover instances beyond the crest are skipped. Gameplay vegetation and props are also kept inside a 36 m radius of the circular boundary. The visual ground plane is 100 × 100 m, while the original 80 × 80 m gameplay ground collision remains unchanged. Both the ground plane and rolling heightfield use fog fade start 70 m, end 135 m, and strength 0.7. MapBuilder creates the map's base ground and ridges through MapBuilderTerrain, then builds stone paths and pond banks/water through MapBuilderWater before adding gameplay placements; the public MapBuilder.build(MapData) entry point and creation order remain unchanged.
- Novice Village's pond uses one 22 × 16 m irregular oval footprint. A seven-ring basin slopes from a soft green shallow shelf to a blue-grey center; radial water adds subtle waves, edge tint, faint animated fish silhouettes, Fresnel, and restrained foam/sparkle. Shoreline dressing uses low-poly MultiMeshes for packed dirt, rounded varied stones, reeds/cattails, wind-swayed grass, lily pads, and pink lotus flowers. A single vertex-colored pier mesh contains the timber deck, support posts, one-sided bamboo rails, chair, clay jar, and crate. Pond collision follows the wobbled shoreline with tangent-length segments sized to overlap into a continuous ring; the default profile keeps the ring closed. Novice Village skips only pier-side segments within 1.675 m of the pier centerline (1.375 m deck half-width plus 0.3 m margin), while retaining the overlapping ring segments outside that corridor. Each water mesh also has a matching ConcavePolygonShape3D StaticBody on collision layer 2 (mask 0), with backface_collision enabled so explicit water-surface raycasts hit from above and below without entering the Player's default ground collision mask. Novice Village pond water uses alpha blending (62% opacity) so the basin floor remains visible. Invisible layer-1 barriers run along both sides and the end of the pier, preventing the Player from stepping into the pond while preserving access to the fishing position; a 2.75 m-wide layer-1 ramp wedge at the south end rises from y=0 at shore_z+1.6 to y=0.695 at shore_z.
- The fishing Area3D scene and interaction logic are unchanged. MapBuilder places instances using MapData.fishing_spots, falling back to pond centers when the array is empty; Novice Village's first spot is at the pier end, with two additional spots around the pond.
- MapData is flat and typed. A map's geometry and gameplay placements come entirely from one `.tres`; MapBuilder creates primitives and FishingSpot instances without per-map scripts/scenes.
- MapBuilderArchitecture creates shared-mesh pavilion structures for interactable locations; it does not own interaction logic.
- MapData includes kind, rank, element, spirit density, environment colors, ground, XZ ponds, spawn, fishing spots, portal targets/positions, interactable IDs/positions/labels, seeded prop settings, fish pool, and optional scene override.
- Portals offer `enter_portal` at priority 20 when unlocked; locked entry emits `map_locked(map_id, required_rank)`. Interactables offer `interact` at priority 15 and emit `interact_requested(id)`. Both clear their offer on player exit.
- WorldService preserves `unlocked` and `current` save keys, defaults a fresh save to the first rank-0 hub, and updates `world.spirit_density` through `Stats.set_modifier(&"world:map", ...)` on activation.
- Rank changes unlock eligible maps, emit `map_unlocked`, and toast "Mở khóa: <map name>". Locked-map feedback uses the realm name for required_rank.
- MapHost replaces the active map, applies map environment/light values, enables simulated-time directional shadows for Novice Village, and calls the registered Player service's `teleport_to(spawn)`.
- Map changes are emitted by WorldService after accepted requests; main_3d emits the initial current map once after initialize.
- Asset library owns reusable visual scenes grouped by category. Each asset has a stable ID and owns only its geometry, local hierarchy, pivot, and asset-specific collision where gameplay requires it.
- Each map owns its shader implementations and variants under `modules/world/<mapname>/shaders/`; maps may choose different shader files or omit shaders and use StandardMaterial fallbacks. `WorldShaderLibrary` is only a map-aware loader/cache and per-instance parameter helper.
- Shader filenames are map-local, not global IDs. Water shaders follow `water_<mapname>.gdshader`; other shaders use descriptive filenames such as `foliage_tree.gdshader`. A map loads only its own `modules/world/<mapname>/shaders/` files.
- `WorldShaderLibrary.get_material(map_id, shader_name)` loads `res://modules/world/<map_id>/shaders/<shader_name>.gdshader` and caches one shared ShaderMaterial per map/file pair. `get_shader(map_id, shader_name)` loads and caches the Shader resource for Sky and other direct shader consumers. Missing map shaders return null so builders can use StandardMaterial fallbacks.
- `WorldShaderLibrary.apply_instance_parameters(geometry_instance, parameters)` duplicates the cached ShaderMaterial for that mesh and applies values to regular shader uniforms. Parameter names must match the selected shader; this keeps per-mesh variation isolated without relying on renderer-specific instance uniforms.
- `WorldShaderLibrary.clear_cache()` clears cached material references; it does not alter source shader files.
- Novice Village owns `foliage_tree`, `foliage_bush`, and `foliage_grass` shaders: double-sided foliage with height-weighted vertex wind, light-direction backlighting, darker bottom ambient occlusion, and per-instance tint variation. Tree/bush expose wind phase, sway strength, tint variation, and instance tint; grass also uses blade UVs and `blade_height`. Novice Village creates 360 seeded grass clusters (twelve UV-mapped blades each) in one mesh instance, with 300 clusters distributed around spawn and gameplay clearances preserved. Detailed trees use separate bark and leaf-card MultiMeshes, per-instance tint/wind phase, and visibility-range LOD; near geometry stays below 3,000 triangles and far geometry below 400; the grass field receives a seeded tint variation.
- Novice Village's `trunk_bark` shader uses two-noise vertical bark grooves and strata, root-to-tip color gradient, moss on upward-facing local normals, and a wet-dark base edge. The mesh local Y runs from base to top; configure `trunk_height` to match the mesh. Instance parameters: `instance_tint`, `bark_variation`.
- Novice Village's `ground_grass_dirt_rock` shader uses three-octave ground patches, procedural dirt paths, slope-based rock blend, analytic micro detail, and derivative-based fake normals with distance fade. No textures or screen/depth reads.
- Novice Village owns `water_pond.gdshader` for its active pond surface and `water_novice_village.gdshader` as a local alternative. `spiritual_water.gdshader` is another map-local water variant. The Novice Village environment loads it with `WorldShaderLibrary.get_material(&"novice_village", &"spiritual_water")`; `get_material` always requires both map ID and shader name.
- Novice Village's `wall_brick` shader uses staggered brick courses with per-brick irregularity, edge wear, bottom grime, and per-instance tint/variation. Visible wall faces need normalized UVs with U horizontal and V vertical.
- Novice Village's `roof_ceramic` shader uses staggered ceramic tiles with per-tile irregularity, edge wear, bottom grime, and per-instance tint/variation. Use normalized roof UVs; the shader does not displace geometry or create raised tile silhouettes. Pavilion roof panels request this variant through `WorldShaderLibrary`.
- Novice Village's `rock_stone` shader uses 3D value noise for broad stone regions, fine grain, strata, mineral seams, moss, wet ground contact, and slope darkening. The shader colors the existing silhouette and does not displace geometry.
- Compatibility renderer shader fix: converted per-instance shader declarations to regular uniforms and duplicate the shared ShaderMaterial per configured mesh before applying variation, avoiding unsupported or inconsistent per-instance uniform behavior on Android GL Compatibility.
- GL Compatibility vertex-color contract: every MultiMesh using a shader that reads the built-in `COLOR` must set `use_colors = true` before assigning `instance_count`, then write an explicit per-instance color (use `Color.WHITE` when no instance tint is intended). Detailed tree bark/leaf batches follow this rule; tree leaf mesh vertex colors remain authored per vertex.
- Godot shading-language matrix compatibility: avoid scalar-argument `mat2(...)` constructors; express 2D rotations with explicit `vec2` arithmetic (or vector-column constructors) so Android Compatibility shader compilation accepts them.
- Spatial shader world positions use `(MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz`; `INSTANCE_TRANSFORM` is not a valid spatial-shader built-in in Godot 4.7.
- Map composition selects asset IDs, transforms, and configuration. Each map selects shader files by placing them in its own `shaders/` directory; missing files use StandardMaterial3D fallbacks.
- Novice Village high-detail geometry pass uses shared cached 32×24 sphere meshes for shoreline stones and bush props, plus 16/24-segment cylinders for vegetation and pavilion columns. Rock props retain dedicated low-poly merged meshes; tree props use the procedural near/far tree meshes documented in Visual pass 14. Geometry remains shared across instances to control mobile draw and memory cost.
- Shared asset categories remain documented under `assets/`; every map documents its own shader set in its local `shaders/README.md`.
- Map builders look for optional map-owned ground, rock, water, bark, foliage, and roof shader files for every map. Novice Village currently supplies the complete procedural set; maps without a matching file retain StandardMaterial3D fallbacks. Water shader lookup uses `water_pond.gdshader` for Novice Village and `water_<mapname>.gdshader` for other maps.
- Novice Village daytime presentation uses exposure 1.0, reduced fog sky influence, blue-grey fog/ambient colors, ambient energy 0.62, restrained glow, and saturation 1.05; night ambient and moonlight floors remain unchanged. Novice Village uses simulated game time for its sky/ambient/fog/sun presentation. The directional sun follows a daily elevation and azimuth arc; single-split orthogonal directional shadows (`SUN_SHADOW_MODE = SHADOW_ORTHOGONAL`, `SUN_SHADOW_MAX_DISTANCE = 32.0`) are enabled during daylight, fade with daylight intensity, and turn off at night. GrassField and SoilGroundCover are split into 20 × 20 m tiles with `custom_aabb`, `visibility_range_end = 45.0`, `visibility_range_end_margin = 6.0`, `VISIBILITY_RANGE_FADE_SELF`, and `cast_shadow = OFF`. MapBuilderArchitecture merges each pavilion into a single multi-surface `ArrayMesh`.
- The map registry resource remains `data/maps/novice_village.tres` because Registry indexes map definitions from `data/maps/*.tres`. Map-specific implementation files are grouped under `modules/world/novice_village/`; its stable ID and display name are `novice_village` and `Novice Village`.

## Map ownership

- Every map owns its implementation profile, map-specific GDScript, and shader sources under `modules/world/<map_id>/`; shader files live under that map's `shaders/` directory.
- Novice Village-only classes use the `NoviceVillage` class prefix and live under `modules/world/novice_village/`. Only `novice_village_profile.gd` selects those builders; moved Novice builders may depend on other files within the same map folder.
- `WorldMapProfileLibrary.get_profile(map_id)` loads the optional `res://modules/world/<map_id>/<map_id>_profile.gd`, caches one profile per ID, and returns a default `MapProfile` when no profile exists. IDs containing `/`, `..`, or backslashes are rejected.
- `MapProfile` supplies default no-op hooks and default behavior for day/night, ground visual size, water shader naming, extra builders, pier features, and pond-ring gaps. A map overrides only the hooks it owns.
- Shared files directly under `modules/world/` must obtain behavior through the profile API; they must never compare or branch on a map ID or contain map-specific feature identifiers.
- Shared builder files must not preload, type, or call Novice Village builder classes. Shared fallback behavior belongs in shared files such as `map_builder_terrain_ridges.gd`.
- A map must never load another map's shaders or code. `WorldShaderLibrary` accepts an explicit map ID and resolves shader resources only beneath that map's own `shaders/` directory.

## Legacy, unused

- `modules/world/novice_village/terrain.gd`
- `modules/world/novice_village/structures.gd`
- `modules/world/novice_village/environment.gd`
- `modules/world/novice_village/scene.tscn`

These are retained for owner review. A repository-wide external-reference search was not performed, so their unused status is not confirmed.

## Needs

- Core: EventBus map/context-action/interact/lock/realm/toast signals; Registry service/data lookup; Stats.set_modifier.
- Player: registered `player` service exposing `teleport_to(Vector3)`.
- Fishing: water-surface raycasts target collision layer 2; cast coordinates are world-space primitives passed through the Core event contract. Legacy FishingSpot placement remains until Fishing switches to coordinate-based casts.
- Data: map resources are owned by `data/maps/*.tres`; the `novice_village` resource is the stable ID and display name.

## Owner-authorized exceptions

- By explicit project-owner instruction, Map 1 visual polish may be prioritized ahead of the first unchecked roadmap milestone. This is a scoped exception, not a roadmap reorder: M3, M4, and other unchecked milestones remain pending and are resumed after the owner-directed Map 1 visual task is complete.
- Scope of this exception: improve Novice Village's visual quality and presentation only; do not silently add gameplay systems or mark unrelated milestones complete.
- Visual pass 1 complete: connect existing procedural ground, water, rock, bark, and foliage shader variants to Novice Village only.
- Visual pass 2 complete: add simulated-time day/night sky and sun lighting to Novice Village only.
- Visual pass 3 complete: increase shared terrain, shoreline, foliage, rock, bamboo, and pavilion-column mesh resolution while retaining mesh reuse for Android.
- Visual pass 4 complete: improve ground material layering, natural stone surface variation, and grass blade color detail using texture-free procedural shader changes only.
- Visual pass 5 complete: procedural ground patch/path/fake-normal detail; foliage wind/backlighting/AO/tint; bark and rock strata/moss/wet edges; brick/roof irregularity, wear and grime; depth-free pond/spiritual water foam, Fresnel and sparkles; and Novice Village fog tuning; dynamic shadows were initially disabled for mobile stability and are now re-enabled selectively in Visual pass 8. Visual work remains in progress;
- Visual pass 6 complete: rebuild the Novice Village pond as an irregular 22 × 16 m basin with procedural dirt/stone banks, MultiMesh reeds/grass/lily pads/lotus, a one-sided timber/bamboo fishing pier, and map-data fishing spots anchored at the pier and pond edge.
- Visual pass 7 complete: improve pond readability with green low-poly lily pads and visible veins, richer reeds/cattails, brighter blue-green water reflections, and a soft muddy shoreline transition. Player-attached water ripples are outside this module and remain a separate Player-module task.
- Visual pass 8 complete: enable simulated-time directional sun shadows for Novice Village with a moving daily light arc, two-split mobile shadow coverage, daylight-weighted opacity, and night-time shadow shutdown; the pond shader receives standard spatial lighting shadows.


- Visual pass 15 implementation (runtime verification pending): remove periodic trigonometric ground grain, replace cell-hash pebble squares with smooth value-noise speckles masked off slopes, use normal-weighted XY/ZY noise projections for hill faces, retain grass/soil variation on gentle slopes, restrict rock blending to steep faces, and add a restrained upward-weighted ambient emission lift. Verify the requested 08:26 camera view and warning-free Godot startup before marking complete.
- Visual pass 16 implementation (pending Claude runtime checks): enable MultiMesh instance colors and explicitly write white per-instance colors for detailed tree batches so vertex-color shaders render correctly on GL Compatibility; brighten tree bark root/tip defaults; add 16 mid-branch leaf cards per terminal tip while retaining near/far triangle budgets; lighten the ground rock palette and set slope-weighted emission to 0.16 without reintroducing periodic patterns.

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
[x] V1 Novice Village pond and fishing pier procedural rebuild
[x] M7b-9 Novice Village procedural realism shader pass
[ ] M8 migrate map composition from inline primitives/props to reusable asset IDs

- Visual pass 9: replace the flat sky with a time-driven procedural gradient, sun disc and soft drifting clouds; apply filmic tone mapping, restrained glow, subtle color adjustment, and distant horizon haze. All effects remain atmosphere-only and use no new textures.
- Visual pass 10: raise Novice Village prop density to 70 with batched MultiMesh trees, bamboo, bushes, flower palettes, small rocks, and stumps; add collision-free distant vegetation and rounded, partly buried low-poly hills using the ground shader with fog-color fade; replace the old floating grey ridge discs with a shared low-poly rolling-hill MultiMesh. Prop and horizon geometry share low-resolution meshes and materials; path, pond, pavilion, pier, and spawn clearances remain reserved.
- Visual pass 11: replace Novice Village's lollipop trees with three single-surface merged low-poly tree variants (tapered six-sided flared trunks, two branch stubs, four-to-six eight-sided canopy blobs); canopy vertex colors darken the base and brighten the top, while the shared tree shader preserves bark parameters and foliage wind using a vertex-alpha material split. Replace grey ellipsoids and small rocks with three flat-shaded, noise-displaced icosphere variants, moss-tinted on upward faces and sunk 25% into the ground. One MultiMesh draw per tree variant and rock variant; max 216 triangles per tree, 80 per rock, and 60 trees to hold the 70-prop budget below 15,000 generated triangles.
- Visual pass 12: replace flat brown ground with world-space multi-scale soil/clay variation, warped grass/dirt edges, fine grain and pebble speckle, derivative-driven micro-relief, damp pond/path fringes, and distant ground-to-fog fading. Add one collision-free 760-instance MultiMesh combining pebbles, leaf litter and short grass, using existing pond/path/spawn/pavilion clearances. Extend only the Novice Village visual ground mesh to 500 × 500 m; retain the 80 × 80 m gameplay collision bounds. No textures or new gameplay collision.
- Visual pass 13 complete: replace floating ellipsoid hills with one smooth collision-free polar heightfield skirt; share its `height_at(x, z)` surface function with horizon trees and bamboo; reduce daytime exposure, fog washout, ambient energy, glow, and saturation while preserving night lighting values.
- Visual pass 14 complete: replace Novice Village lollipop trees with four procedural tree variants (broadleaf, pond-side weeping willow, slim cypress, pink blossom). Each variant uses four deterministic shape seeds, recursive curved/tapered trunk and branch tubes with root flare, separate curved leaf cards, world-space bark and opaque alpha-scissor leaf shaders, randomized instance yaw/scale/tint/wind, and near/far MultiMesh LOD (0–40 m / 36 m+). Near geometry stays below 3,000 triangles and far geometry below 400; tree-specific batches are capped at 24 draw calls. Horizon trees use far meshes and the shared terrain `height_at`; no texture files or collision changes.

- Visual pass 14 corrective changes (runtime verification pending): restore the local rock triangle helper, use plain nested seed arrays, fix leaf-card vertex/index ordering, generate at least 600 near broadleaf cards with outward crown normals, compute rolling-hill normals from the height gradient, anchor prop and horizon trees/bamboo to `height_at`, and align ground/hill fog fade to 70–135 m at strength 0.7. Confirm all four leaf meshes, profile selection, MultiMesh population, horizon anchoring, and warning-free startup with Godot before marking this correction complete.

- Tree geometry API correction: `SurfaceTool` has no `get_vertex_count()` method. Tree tube and leaf-card builders reset local vertex counters per mesh; counters increment after vertices are added and before indices are emitted, with assertions guarding index ranges.
