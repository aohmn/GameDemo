# world — Map metadata, unlocks, persistence, and active map lifecycle.

## Map

| Logic | File | Entry (func/signal) |
|---|---|---|
| Map metadata and scene/spot identifiers | `modules/world/map_data.gd` | `@export fields` |
| World service boot and save restore | `modules/world/world_service.gd` | `initialize` |
| Map listing and metadata lookup | `modules/world/world_service.gd` | `list_maps, get_map, get_current_map` |
| Current map ID and unlock state | `modules/world/world_service.gd` | `get_current_map_id, is_unlocked` |
| Map switch request and event handling | `modules/world/world_service.gd` | `request_map_change, _on_map_change_requested` |
| Map fishing pool and spot metadata | `modules/world/world_service.gd` | `get_fish_pool, get_spot_ids, get_spot_positions` |
| Map state persistence and rank unlocks | `modules/world/world_service.gd` | `save_data, load_data, _save_state, _on_realm_changed` |
| Lang Ho scene orchestration and lake mesh setup | `modules/world/lang_ho_environment.gd` | `_ready, _add_builder, _add_water` |
| Lang Ho ground, irregular ridgelines, shoreline, and mist | `modules/world/lang_ho_terrain.gd` | `_ready, _build_*, _add_ridge` |
| Lang Ho pavilion, dock, and stone path | `modules/world/lang_ho_structures.gd` | `_ready, _build_*` |
| Spiritual lake surface shader | `modules/world/spiritual_water.gdshader` | vertex and fragment stages |
| Lang Ho map root and floor collision | `modules/world/scenes/lang_ho.tscn` | `LangHoEnvironment, GroundBody` |
| Replaceable map container and shared 3D gameplay composition | `scenes/world_3d.tscn` | `MapContainer, Player, UILayer` |
| Runtime map loading and fishing spot composition | `scenes/main_3d.gd` | `_ready, _on_map_changed` |
| Project entry scene | `main.tscn` | `Main` scene |
| Fishing interaction test layout and three spots | `scenes/test_world_3d.tscn` | `Player, FishingSpotA/B/C, GroundBody` |

## Contract
- Service: WorldService is registered as Registry service `world`.
- Public API: `list_maps, get_map, get_current_map_id, get_current_map, is_unlocked, request_map_change, get_fish_pool, get_spot_ids, get_spot_positions, save_data, load_data`.
- Map change request: callers use `WorldService.request_map_change(id)`; World emits/handles EventBus.map_change_requested and emits EventBus.map_changed after an accepted switch.
- Other modules receive map IDs/events or query metadata through the public service. World exposes no scene nodes and does not control Player, Camera, Fishing, UI, Inventory, Economy, or Cultivation.
- MapData fields: `id, display_name, scene_path, fishing_spot_ids, fishing_spot_positions, fish_pool, required_rank`. Empty scene_path means the map is metadata-only and cannot yet be activated.
- Save compatibility: retains the existing `unlocked` and `current` keys in the world section of `user://save.cfg`.
- Active map: Lang Ho is the only active 3D map. Suoi Linh and Bien Dong remain metadata-only records with no scene or spot data.

## Scene architecture
- `main.tscn` loads `scenes/world_3d.tscn`.
- `world_3d.tscn` owns the persistent Player, its Camera, touch controls, HUD layer, lighting, and MapContainer.
- `main_3d.gd` replaces only MapContainer's child when EventBus.map_changed fires. It composes existing FishingSpot instances from WorldService spot metadata under the active map root.
- Map scenes are selected from MapData.scene_path; no future map scenes are created by this milestone.

## Needs
- None. The composition root places the existing FishingSpot scene from Lang Ho spot metadata; no other module or Core changes are required.

## Roadmap
[x] M1 Lang Ho active 3D map; Suoi Linh and Bien Dong metadata-only
[ ] M2 real realm rank
[ ] M3 per-spot modifiers
[ ] M4 weather/time, scene_override
