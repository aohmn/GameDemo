# ui — Touch-first game screens, controls, HUD, and debug controls.

## Map

| Logic | File | Entry (func/signal) |
|---|---|---|
| Debug map buttons and rank control | `modules/ui/debug_panel.gd` | `_ready, _refresh_maps, _on_map_pressed, _on_rank_pressed` |
| Debug state refresh | `modules/ui/debug_panel.gd` | `_on_map_unlocked, _on_realm_changed` |
| Floating touch and mouse joystick | `modules/ui/virtual_joystick.gd` | `_gui_input, _begin, _update_stick, _finish` |
| Contextual fishing prompt button | `modules/ui/fishing_prompt.gd` | `_ready, _on_spot_entered, _on_spot_exited, _on_button_pressed` |
| Center-screen fishing timing bar | `modules/ui/timing_bar.gd` | `_ready, _build_ui, _on_fishing_state_changed, _on_fishing_tension_changed, _show_bar, _hide_bar, _reset_marker` |

## Contract
- API: DebugPanel scene node created by main_3d.gd; VirtualJoystick sends a normalized Vector2 to InputRouter; FishingPrompt displays the active FishingSpot and emits EventBus.fishing_started on button press; TimingBar is created by main_3d.gd.
- Emits: EventBus.map_change_requested, EventBus.realm_changed, EventBus.fishing_started.
- Listens: EventBus.map_unlocked, EventBus.realm_changed, EventBus.fishing_spot_entered, EventBus.fishing_spot_exited, EventBus.fishing_state_changed, EventBus.fishing_tension_changed(float).
- Data: Map list via Registry and WorldService; active spot via EventBus.
- Stats keys: None.

## Needs
- Core: EventBus.fishing_state_changed(state_name); EventBus.fishing_tension_changed(tension: float), normalized to 0.0–1.0; InputRouter.set_joystick_vector(Vector2) and get_move_vector(); EventBus fishing_spot_entered/fishing_spot_exited/fishing_started signals carry the Area3D spot instance.

## Roadmap
[x] M1 debug map buttons, fishing HUD
[ ] M2 cultivation panel
[ ] M3 inventory/shop/skills panels
[ ] M4 settings, polish
