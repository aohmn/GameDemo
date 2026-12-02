# cultivation — Player cultivation progress, realm thresholds, and breakthrough flow.

## Map

| Logic | File | Entry (func/signal) |
|---|---|---|

## Contract
- API: CultivationModule exposes the current cultivation total and threshold.
- Emits: EventBus.cultivation_changed(total, threshold).
- Listens: EventBus.fish_caught(fish_data); adds FishData.cultivation_yield to the total.
- Persistence: project architecture requires module save_data/load_data through Save (user://save.cfg). The task requests user://save.json; this conflicts with the root persistence contract and needs an explicit architecture decision.
- Threshold: M1 uses one threshold, 100 cultivation.
- UI: CultivationHUD displays progress and listens to EventBus.cultivation_changed.
- Stats keys: None.

## Needs
- Core: add EventBus.cultivation_changed(total, threshold); confirm whether M1 may override the shared Save contract and use user://save.json instead of user://save.cfg.
- UI: add modules/cultivation/ui/cultivation_hud.gd (or approve a cultivation-owned UI script) to display the progress bar.
- Data: add FishData.cultivation_yield; existing FishData currently exports only display_name and spawn_weight.

## Roadmap
[ ] M1 rank + realm_changed stub
[ ] M2 linh khi, meditate, first breakthrough
[ ] M3 realms 2-3 .tres, risk
[ ] M4 to Hoa Than
