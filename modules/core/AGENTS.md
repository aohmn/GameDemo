# core — Shared runtime services, events, data lookup, stats, and persistence.

## Map

| Logic | File | Entry (func/signal) |
|---|---|---|
| Cross-module event declarations | `core/event_bus.gd` | `map_change_requested, map_changed, map_unlocked, realm_changed` |
| Export-safe static data scan and lookup | `core/registry.gd` | `_ready, _scan_data (ResourceLoader.list_directory), get_data, list_ids` |
| Module service registration and lookup | `core/registry.gd` | `register_service, service` |
| Base stats and additive modifiers | `core/stats.gd` | `set_base, add_modifier, get_value` |
| Module save sections | `core/save.gd` | `load_module, save_module` |

## Contract
- API: Registry.get_data/list_ids/register_service/service; Stats.set_base/add_modifier(op="add")/get_value; Save.load_module/save_module.
- Emits: EventBus declares map_change_requested, map_changed, map_unlocked, realm_changed.
- Listens: None.
- Data: data/<kind>/*.tres; user://save.cfg.
- Stats keys: No stat keys owned by core.

## Needs

## Roadmap
[x] M1 API stable
[ ] M2 Stats ops add+mult, remove by source
[ ] M3 save versioning
[ ] M4 Registry validation
