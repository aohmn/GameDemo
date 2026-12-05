# ui — Touch-first game screens, controls, HUD, and debug controls.

## Map

| Logic | File | Entry (func/signal) |
|---|---|---|
| Shared code-built theme and safe-area geometry | `modules/ui/ui_theme.gd` | `build_theme, safe_area_rect` |
| Highest-priority contextual action button, including hold-to-reel input while REELING | `modules/ui/action_button.gd` | `_ready, _connect_fishing_service, _layout_button, _on_action_offered, _on_action_cleared, _refresh_button, _on_button_down, _on_button_up, _on_fishing_state_changed, _on_pressed` |
| Queued top-center notifications | `modules/ui/toast.gd` | `_ready, _layout_toast, _on_toast_requested, _show_next` |
| Modal panel host, toolbar, settings/cultivation/data panels | `modules/ui/panel_host.gd` | `_ready, _layout_panel, _on_panel_requested, close_panel` |
| Inventory, shop, skill data views, and game-clock HUD status | `modules/ui/game_panels.gd` | `create_hud_wallet_label, _refresh_game_clock, build_panel, refresh, _refresh_items, _refresh_skills` |
| Debug map buttons and rank control | `modules/ui/debug_panel.gd` | `_ready, _refresh_maps, _on_map_pressed, _on_rank_pressed, _on_map_unlocked` |
| Fixed bottom-left touch and mouse joystick script | `modules/ui/virtual_joystick.gd` | `_ready, _update_origin, _gui_input, _begin, _update_stick, _finish` |
| Fixed bottom-left touch and mouse joystick scene | `modules/ui/virtual_joystick.tscn` | `VirtualJoystick` scene |
| Bottom-center reeling tension meter, fish skill warning, and CastPowerBar mounting | `modules/ui/timing_bar.gd` | `_ready, _connect_fishing_service, _build_ui, _layout_panel, _on_fishing_state_changed` |
| Center-screen cast power bar, subscribed to FishingModule display updates | `modules/ui/cast_power_bar.gd` | `_ready, _connect_fishing_service, _build_ui, _layout_panel, _on_cast_power_updated` |

## Contract
- UI renders data and sends requests through EventBus; gameplay systems own state and behavior.
- UITheme builds the shared dark-ink Theme with jade #3FB68B accents, gold #E8C45A highlights, layered shadows/borders, disabled states, common header/gold-button helpers, and safe-area geometry.
- ActionButton tracks context-action offers and displays the highest-priority valid source in a 112px jade/gold round control with a gentle offer pulse; the fish action label is "QUĂNG CÂU / KÉO CÁ". While FishingModule is REELING, pressing and holding this same button calls FishingModule.set_reel_held(true); releasing calls set_reel_held(false). Outside REELING, release emits EventBus.context_action_pressed(action_id, source).
- Toast queues EventBus.toast_requested messages and displays each for two seconds with a short slide/fade entrance.
- PanelHost opens settings, cultivation, inventory, shop, and skills panels; modal panels fade/scale over a dim overlay with a gold title underline. Top-right HUD uses one safe-area-anchored HBoxContainer: wallet and simulated day/time/weather status stacked in one compact area, then settings, inventory, and skills buttons with 12px separation; buttons are at least 64x64. The clock reads WorldService.get_game_state() and refreshes once per second. Unknown panel ids toast "Sắp có".
- GamePanels renders inventory.list() counts, inventory-backed shop rows with ItemData.sell_price and "Bán 1"/"Bán hết" requests, wallet balance, simulated day/time/weather from WorldService, and Registry skill resources with skill state/cooldown. It only reads World/Inventory/Economy services and emits shop_sell_requested/skill_requested.
- DebugPanel lists unlocked maps and exposes "+1 rank" only in debug builds; it sends debug_rank_requested.
- Emits: EventBus.map_change_requested, panel_requested, breakthrough_requested, debug_rank_requested, shop_sell_requested, skill_requested.
- Listens: EventBus.context_action_offered/cleared, fishing_state_changed, toast_requested, panel_requested, interact_requested, map_unlocked, cultivation_state_changed, inventory_changed, wallet_changed, skill_state_changed.
- TimingBar mounts CastPowerBar as a HUD child; CastPowerBar only renders FishingModule.cast_power_updated(power, is_charging), fills a horizontal ProgressBar from 0–100%, shows "QUĂNG CÂU" while charging, and hides when charging ends. During REELING, TimingBar shows the tension meter and fish skill warning only. Layout respects the safe area.
- Data: Map list via Registry and WorldService; items and skills via Registry; inventory/economy via read-only service APIs.
- Stats keys: None.

## Needs
- Core: EventBus context-action, toast, panel, map, realm, cultivation, fishing, inventory, wallet, and skill UI signals; Registry get_data/list_ids/service; InputRouter.set_joystick_vector/get_move_vector.
- World: Registry service `world` read-only `get_game_state()`.
- Inventory: Registry service `inventory` read-only `list()`.
- Economy: Registry service `economy` read-only `balance()`.
- Skills: Registry `skills` data and skill_state_changed/skill_requested events.
- Cultivation: EventBus.cultivation_state_changed.
- Fishing: EventBus.fishing_state_changed; Registry.service(&"fishing") exposes `cast_power_updated(power: float, is_charging: bool)`, `set_reel_held(is_held: bool)`, `reeling_tension_updated(ratio: float)`, `reeling_skill_warning_shown(text: String)`, and `reeling_skill_warning_cleared()`.

## Roadmap
[x] M1 debug map buttons, fishing HUD
[x] P1 touch-first theme, context action, toast, modal host, and safe-area HUD layout
[x] M2 cultivation panel
[x] M3 inventory/shop/skills panels
[x] M4 visual polish
[x] P5 center-screen cast power bar using FishingModule display signal
[x] P6 touch-to-reel input on the fishing context button; retain tension and fish-skill feedback in the reeling HUD
