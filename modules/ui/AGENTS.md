# ui — Touch-first game screens, controls, HUD, and debug controls.

## Map

| Logic | File | Entry (func/signal) |
|---|---|---|
| Debug map buttons and rank control | `modules/ui/debug_panel.gd` | `_ready, _refresh_maps, _on_map_pressed, _on_rank_pressed` |
| Debug state refresh | `modules/ui/debug_panel.gd` | `_on_map_unlocked, _on_realm_changed` |
| Floating touch and mouse joystick | `modules/ui/virtual_joystick.gd` | `_gui_input, _begin, _update_stick, _finish` |

## Contract
- API: DebugPanel scene node created by main.gd; VirtualJoystick scene sends a normalized Vector2 to InputRouter.
- Emits: EventBus.map_change_requested, EventBus.realm_changed.
- Listens: EventBus.map_unlocked, EventBus.realm_changed.
- Data: Map list via Registry and WorldService.
- Stats keys: None.

## Needs
- Core: `InputRouter.set_joystick_vector(Vector2)` and `get_move_vector()` consume the UI joystick value.

## Roadmap
[ ] M1 debug map buttons, fishing HUD
[ ] M2 cultivation panel
[ ] M3 inventory/shop/skills panels
[ ] M4 settings, polish
