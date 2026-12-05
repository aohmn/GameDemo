# cultivation — Player cultivation progress, realm thresholds, and breakthrough flow.

## Map

| Logic | File | Entry (func/signal) |
|---|---|---|
| Realm resource schema | `modules/cultivation/realm_data.gd` | exported fields |
| Realm progression, fish yield, and persistence | `modules/cultivation/cultivation_module.gd` | `_ready, _on_fish_caught, _on_breakthrough_requested, save_data, load_data` |
| Top-left cultivation progress HUD | `modules/cultivation/ui/cultivation_hud.gd` | `_ready, _build_ui, _layout_panel, _on_cultivation_state_changed` |
| Cultivation panel | `modules/cultivation/ui/cultivation_panel.gd` | `_ready, _on_state_changed, _on_breakthrough_pressed, _build_realm_rows, _refresh_realm_states` |
| Realm progression data | `data/realms/*.tres` | `RealmData.qi_force` per realm |

## Contract
- API: CultivationModule.rank and total_cultivation; save_data/load_data; realm thresholds and qi_force are data-driven.
- Persistence: Save.load_module/save_module(&"cultivation") stores rank and total in user://save.cfg. No JSON or separate save file.
- Emits: EventBus.cultivation_state_changed(realm_name, rank, total, threshold, can_breakthrough) on boot and state changes; realm_changed(realm_id, rank) on boot and breakthrough.
- Stats integration: publishes current realm qi_force to Stats key `fishing.pull_power` with Stats.set_base; updates on boot and every realm/state refresh. Fishing reads it through Stats.get_value and must not access Cultivation internals.
- Fish yield is multiplied by max(Stats.get_value(&"world.spirit_density"), 1.0).
- Breakthrough subtracts the current threshold and advances one realm. The final realm has no next breakthrough.
- UI: HUD and cultivation panel display realm and progress; panel sends breakthrough_requested.

## Needs
- Core: EventBus cultivation-state, realm, fish-caught, breakthrough and debug-rank signals; Save.load_module/save_module; Stats.set_base/get_value.
- Fishing data: FishData.cultivation_yield.
- UI: UITheme.safe_area_rect supplies safe-area placement; PanelHost opens the panel from interact_requested(&"tinh_that").
- World integration: WorldService listens to realm_changed and unlocks rank-gated maps.

## Roadmap
[x] M1 fish yield, persisted cultivation total, and progress HUD
[x] P1 top-left safe-area cultivation HUD
[x] M2 realms, persistence, breakthrough and panel
[x] M4 visual polish — cultivation HUD and realm panel
[x] Fishing dependency — publish realm-based qi_force through Stats
