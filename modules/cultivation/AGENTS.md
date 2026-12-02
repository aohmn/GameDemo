# cultivation — Player cultivation progress, realm thresholds, and breakthrough flow.

## Map

| Logic | File | Entry (func/signal) |
|---|---|---|
| Fish-catch yield accumulation, JSON persistence, and module data API | `modules/cultivation/cultivation_module.gd` | `_ready, _on_fish_caught, save_data, load_data, _load_json, _save_json` |
| Cultivation progress HUD | `modules/cultivation/ui/cultivation_hud.gd` | `_ready, _build_ui, _on_cultivation_changed` |

## Contract
- API: CultivationModule.total_cultivation; save_data/load_data; one M1 threshold of 100.0.
- Emits: EventBus.cultivation_changed(total, threshold).
- Listens: EventBus.fish_caught(fish_data); adds positive FishData.cultivation_yield.
- Persistence: reads/writes user://save.json as JSON; missing/invalid data starts at zero.
- UI: CultivationHUD listens only to EventBus.cultivation_changed and clamps the progress bar to the threshold.
- Stats keys: None.

## Needs
- Core: EventBus.cultivation_changed(total, threshold).
- Fishing data: FishData.cultivation_yield.
- World composition: scenes/main_3d.gd instantiates CultivationModule and CultivationHUD.

## Roadmap
[x] M1 fish yield, persisted cultivation total, and progress HUD
[ ] M2 linh khi, meditate, first breakthrough
[ ] M3 realms 2-3 .tres, risk
[ ] M4 to Hoa Than
