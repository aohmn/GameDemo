# world — Map data, map switching, rank-based unlocks, and map presentation.

## Map

| Logic | File | Entry (func/signal) |
|---|---|---|
| Map resource fields | `modules/world/map_data.gd` | `@export fields` |
| Service boot and save restore | `modules/world/world_service.gd` | `initialize` |
| Current map state | `modules/world/world_service.gd` | `current_map_id` |
| Map listing and lock state | `modules/world/world_service.gd` | `list_maps, is_unlocked` |
| Map switch and rank unlock handlers | `modules/world/world_service.gd` | `_on_map_change_requested, _on_realm_changed` |
| Fishing pool and spot lookup | `modules/world/world_service.gd` | `get_fish_pool, get_spots` |
| Map state persistence | `modules/world/world_service.gd` | `save_data, load_data, _save_state` |
| 3D world composition: sky/fog, ground, pond, player, and touch UI | `scenes/world_3d.tscn` | `World3D` scene |
| Runtime world services and fishing/cultivation modules | `scenes/main_3d.gd` | `_ready` |
| Project entry scene | `main.tscn` | `Main` scene |
| Fishing interaction test layout and three spots | `scenes/test_world_3d.tscn` | `Player, FishingSpotA/B/C, GroundBody` |
| Legacy 2D map host | `_legacy_2d/modules/world/map_host.gd` | `_ready, _on_map_changed` |
| Legacy 2D map drawing | `_legacy_2d/modules/world/map_view.gd` | `set_map, _draw` |

## Contract
- API: WorldService.initialize/list_maps/is_unlocked/get_fish_pool/get_spots/save_data/load_data.
- Emits: EventBus.map_changed, EventBus.map_unlocked.
- Listens: EventBus.map_change_requested, EventBus.realm_changed.
- Composition: world_3d.tscn owns the 3D play area and Player/UI nodes; main_3d.gd registers WorldService and creates FishingModule, CultivationModule, DebugPanel, TimingBar, and CultivationHUD. Modules communicate through EventBus.
- Data: data/maps/*.tres; world section in user://save.cfg.
- Stats keys: None.

## Needs
- Fishing: FishingModule script instantiated by main_3d.gd; FishingSpot scenes placed in Water.
- Player: Player scene instantiated by world_3d.tscn at (0, 1, 0).
- UI: VirtualJoystick and FishingPrompt scenes placed in UILayer; TimingBar and CultivationHUD created by main_3d.gd.

## Roadmap
[x] M1 3 maps, switch, unlock by rank, save
[ ] M2 real realm rank
[ ] M3 per-spot modifiers
[ ] M4 weather/time, scene_override
