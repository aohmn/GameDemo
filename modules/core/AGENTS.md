# core — Shared runtime services, events, data lookup, stats, and persistence.

## Map

| Logic | File | Entry (func/signal) |
|---|---|---|
| Cross-module event declarations | `core/event_bus.gd` | map, realm, player, fishing, inventory, wallet/shop, skills, context-action, toast, panel, interact, map-lock, breakthrough signals |
| Export-safe static data scan, validation, and lookup | `core/registry.gd` | `_ready, _scan_data, get_data, list_ids` |
| Generic service registration and lookup | `core/registry.gd` | `register_service, service` |
| Keyboard and UI joystick normalization to XZ movement | `core/input_router.gd` | `set_joystick_vector, get_move_vector` |
| Base stats and additive modifiers | `core/stats.gd` | `set_base, add_modifier, set_modifier, get_value` |
| Versioned module save sections and migration hooks | `core/save.gd` | `load_module, save_module, register_migration_hook` |

## Contract

- Autoloads: EventBus, Registry, Stats, Save, InputRouter.
- API: Registry.register_service/service; Registry.get_data/list_ids; InputRouter.set_joystick_vector clamps UI Vector2 input to unit length and get_move_vector returns combined keyboard/joystick Vector3 on XZ; Stats.set_base/add_modifier(op="add")/set_modifier(source_id, stat_key, value) upserts one additive modifier per source/stat pair/get_value; Save.load_module/save_module; Save.register_migration_hook(module_id, callable) registers an optional per-module migration callback receiving data, source version, and target version.
- Events: map_change_requested/map_changed/map_unlocked carry map ids; cultivation_state_changed carries realm name, rank, total, threshold and breakthrough availability; realm_changed carries realm id and rank; player_moved carries global position; camera_shook carries intensity; fishing_spot_entered/fishing_spot_exited/fishing_started carry the spot; fishing_state_changed carries the current state; fishing_cast_requested carries a world-space water position as Vector3 (no Node payload); fish_hooked/fish_caught carry FishData; inventory_changed carries item_id and total count; wallet_changed carries the current linh thach balance; shop_sell_requested carries an item id and quantity; skill_requested carries a skill id; skill_state_changed carries skill id, state, and remaining duration/cooldown; fishing_failed carries a reason; context-action signals carry provider/action/source data; toast_requested carries text; panel_requested carries a panel id; interact_requested carries an interaction id; map_locked carries map id and required rank; breakthrough_requested and debug_rank_requested have no payload.
- Persistence: Save uses `user://save.cfg`, one ConfigFile section per module, with `_version` and `data` keys. Current section version is 1; sections without a version are treated as version 0. Missing/invalid data returns an empty Dictionary with a warning where appropriate. Modules without a registered migration hook use the no-op migration.
- Registry: data resources are indexed by top-level category and filename basename. Debug builds recursively load and validate every `.tres` under `res://data`, except resources inside directories named `ranks`, warning for load failures, duplicate ids within a category, and missing/empty `display_name`. Release builds skip validation warnings and continue without crashing on invalid resources.
- Stats keys: No stat keys owned by core.

## Needs

## Roadmap

[x] M1 API stable
[x] M2 realm progression event contracts
[x] M3 save versioning
[x] M4 Registry validation
[x] M5 coordinate-based fishing cast event contract
