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
| Map host creation and map_changed wiring | `modules/world/map_host.gd` | `_ready, _on_map_changed` |
| Map visuals | `modules/world/map_view.gd` | `set_map, _draw` |
| World service registration and node composition | `main.gd` | `_ready` |

## Contract
- API: WorldService.initialize/list_maps/is_unlocked/get_fish_pool/get_spots/save_data/load_data.
- Emits: EventBus.map_changed, EventBus.map_unlocked.
- Listens: EventBus.map_change_requested, EventBus.realm_changed.
- Data: data/maps/*.tres; world section in user://save.cfg.
- Stats keys: None.

## Needs

## Roadmap
[x] M1 3 maps, switch, unlock by rank, save
[ ] M2 real realm rank
[ ] M3 per-spot modifiers
[ ] M4 weather/time, scene_override
