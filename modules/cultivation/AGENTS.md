# cultivation — Player cultivation progress, realm thresholds, and breakthrough flow.

## Map

| Logic | File | Entry (func/signal) |
|---|---|---|
| Fish-catch yield accumulation and module persistence | `modules/cultivation/cultivation_module.gd` | `_ready, _on_fish_caught, save_data, load_data, _emit_changed` |
| Top-left cultivation progress HUD | `modules/cultivation/ui/cultivation_hud.gd` | `_ready, _build_ui, _layout_panel, _on_cultivation_changed` |

## Contract
- API: CultivationModule.total_cultivation; save_data/load_data; one M1 threshold of 100.0.
- Persistence: Save.load_module/save_module(&"cultivation") stores a Dictionary section in user://save.cfg. No JSON or separate save file.
- Emits: EventBus.cultivation_changed(total, threshold).
- Listens: EventBus.fish_caught(fish_data); adds positive FishData.cultivation_yield.
- UI: CultivationHUD listens to EventBus.cultivation_changed, clamps progress to threshold, and anchors top-left inside DisplayServer safe area.
- Stats keys: None.

## Needs
- Core: EventBus.cultivation_changed(total, threshold), Save.load_module/save_module.
- Fishing data: FishData.cultivation_yield.
- UI: UITheme.safe_area_rect supplies safe-area placement.
- World composition: scenes/main_3d.gd instantiates CultivationModule and CultivationHUD.
- World integration required for P3: WorldService must listen to EventBus.realm_changed and unlock rank-gated maps; edit requires `world` to be added to the task's Allowed modules.

## Roadmap
[x] M1 fish yield, persisted cultivation total, and progress HUD
[x] P1 top-left safe-area cultivation HUD
[ ] M2 linh khi, meditate, first breakthrough
[ ] M3 realms 2-3 .tres, risk
[ ] M4 to Hoa Than
