# ui — Touch-first game screens, controls, HUD, and debug controls.

## Map

| Logic | File | Entry (func/signal) |
|---|---|---|
| Shared code-built theme and safe-area geometry | `modules/ui/ui_theme.gd` | `build_theme, safe_area_rect` |
| Highest-priority contextual action button | `modules/ui/action_button.gd` | `_ready, _layout_button, _on_action_offered, _on_action_cleared, _refresh_button, _on_pressed` |
| Queued top-center notifications | `modules/ui/toast.gd` | `_ready, _layout_toast, _on_toast_requested, _show_next` |
| Modal panel host and settings/cultivation panels | `modules/ui/panel_host.gd` | `_ready, _layout_panel, _on_panel_requested, _on_interact_requested, close_panel` |
| Debug map buttons and rank control | `modules/ui/debug_panel.gd` | `_ready, _refresh_maps, _on_map_pressed, _on_rank_pressed, _on_map_unlocked` |
| Fixed bottom-left touch and mouse joystick | `modules/ui/virtual_joystick.gd` | `_ready, _update_origin, _gui_input, _begin, _update_stick, _finish` |
| Center-screen fishing timing bar | `modules/ui/timing_bar.gd` | `_ready, _build_ui, _layout_panel, _on_fishing_state_changed, _on_fishing_tension_changed, _show_bar, _hide_bar, _reset_marker, _hide_panel` |

## Contract
- UI renders data and sends requests through EventBus; gameplay systems own state and behavior.
- UITheme builds the shared dark-ink Theme with jade #3FB68B accents, gold #E8C45A highlights, layered shadows/borders, disabled states, common header/gold-button helpers, and safe-area geometry.
- ActionButton tracks context-action offers and displays the highest-priority valid source in a 112px jade/gold round control with a gentle offer pulse; press emits EventBus.context_action_pressed(action_id, source). It is hidden when there are no offers.
- Toast queues EventBus.toast_requested messages and displays each for two seconds with a short slide/fade entrance.
- PanelHost opens settings on panel_requested(&"settings") and cultivation on interact_requested(&"tinh_that"); modal panels fade/scale over a dim overlay with a gold title underline; unknown panel ids toast "Sắp có". DebugPanel is embedded only in debug builds.
- Layout: cultivation HUD top-left; settings button top-right; safe-area anchored joystick bottom-left; ActionButton bottom-right; TimingBar centered. Anchors/containers and DisplayServer safe area are used for UI placement. Touch controls are at least 64px.
- DebugPanel lists unlocked maps and exposes "+1 rank" only in debug builds; it sends debug_rank_requested.
- Emits: EventBus.map_change_requested, EventBus.panel_requested, EventBus.breakthrough_requested, EventBus.debug_rank_requested.
- Listens: EventBus.context_action_offered/cleared, toast_requested, panel_requested, interact_requested, map_unlocked, cultivation_state_changed, fishing_state_changed, fishing_tension_changed.
- Data: Map list via Registry and WorldService.
- Stats keys: None.

## Needs
- Core: EventBus context-action, toast, panel, map, realm, cultivation and fishing UI signals; InputRouter.set_joystick_vector/get_move_vector.
- Cultivation: EventBus.cultivation_state_changed.
- Fishing: EventBus.fishing_state_changed/fishing_tension_changed.

## Roadmap
[x] M1 debug map buttons, fishing HUD
[x] P1 touch-first theme, context action, toast, modal host, and safe-area HUD layout
[x] M2 cultivation panel
[ ] M3 inventory/shop/skills panels
[x] M4 visual polish
