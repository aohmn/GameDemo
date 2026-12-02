# core — Shared runtime services, events, data lookup, stats, and persistence.

## Map

| Logic | File | Entry (func/signal) |
|---|---|---|
| Cross-module event declarations | `core/event_bus.gd` | `map_change_requested, map_changed, map_unlocked, cultivation_changed, realm_changed, player_moved, camera_shook, fishing_spot_entered, fishing_spot_exited, fishing_started, fishing_state_changed, fish_hooked, fish_caught, fishing_failed` |
| Export-safe static data scan and lookup | `core/registry.gd` | `_ready, _scan_data, get_data, list_ids` |
| Generic singleton service registration and lookup | `core/registry.gd` | `register, _get (Object.get), register_service, service` |
| Keyboard and UI joystick normalization to XZ movement | `core/input_router.gd` | `set_joystick_vector, get_move_vector` |
| Base stats and additive modifiers | `core/stats.gd` | `set_base, add_modifier, get_value` |
| Module save sections | `core/save.gd` | `load_module, save_module` |

## Contract
- Autoloads: EventBus, Registry, Stats, Save, InputRouter.
- API: Registry.register/get (Object.get via _get) and register_service/service; Registry.get_data/list_ids; InputRouter.set_joystick_vector clamps UI Vector2 input to unit length and get_move_vector returns combined keyboard/joystick Vector3 on XZ; Stats.set_base/add_modifier(op="add")/get_value; Save.load_module/save_module.
- Events: map_change_requested/map_changed/map_unlocked carry map ids; cultivation_changed carries total and threshold; realm_changed carries realm id and rank; player_moved carries the player's global position while moving; camera_shook carries shake intensity; fishing_spot_entered/fishing_spot_exited/fishing_started carry the FishingSpot Area3D instance; fishing_state_changed carries the current fishing state name; fish_hooked/fish_caught carry FishData; fishing_failed carries a reason string.
- Listens: None.
- Data: data/<kind>/*.tres; shared Save uses user://save.cfg. Cultivation M1 owns its explicit user://save.json file.
- Stats keys: No stat keys owned by core.

## Needs

## Roadmap
[x] M1 API stable
[ ] M2 Stats ops add+mult, remove by source
[ ] M3 save versioning
[ ] M4 Registry validation
