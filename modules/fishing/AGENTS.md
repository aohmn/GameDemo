# fishing — Fishing interaction flow, fish encounters, and catch results.

## Map

| Logic | File | Entry (func/signal) |
|---|---|---|
| Fish resource schema | `modules/fishing/fish_data.gd` | `FishData` |
| Fishing state transitions and transition validation | `modules/fishing/fishing_state_machine.gd` | `transition_to, get_state_name` |
| Fishing timers, weighted fish selection, tap input, and result events | `modules/fishing/fishing_module.gd` | `_ready, _process, submit_tap, _on_fishing_started, _choose_fish, _finish` |
| Player fishing animation, bite shake request, and caught-fish visual | `modules/fishing/fishing_visual.gd` | `_ready, _on_fishing_state_changed, _play_cast, _on_fish_caught` |
| Fishing test UI and event logging | `modules/fishing/test_fishing_3d.gd` | `_ready, _start_test, _tap_test` |
| Fishing test scene | `modules/fishing/test_fishing_3d.tscn` | `TestFishing3D` |
| Fishing area detection, visuals, and start-event logging | `modules/fishing/fishing_spot.gd` | `_ready, _build_visuals, _on_body_entered, _on_body_exited, _on_fishing_started` |
| Fishing spot collision and script attachment | `modules/fishing/fishing_spot.tscn` | `FishingSpot` scene |

## Contract
- API: FishingModule listens to EventBus.fishing_started and accepts tap input during BITE; FishData exports display_name, spawn_weight, and cultivation_yield.
- Emits: EventBus.fishing_state_changed carries the current state name on every transition; EventBus.fish_hooked/fish_caught carry FishData; EventBus.fishing_failed carries a reason string. FishingModule.state_changed remains a local notification.
- Listens: EventBus.fishing_started.
- Data: Registry.list_ids/get_data(`&"fish"`) loads data/fish/*.tres; weighted selection ignores missing or non-positive weights. Each fish resource supplies cultivation_yield.
- Timing: CASTING 0.5s; WAITING random 2–5s; BITE 1.5s; REELING 1s; RESULT displays for 0.8s before IDLE.
- Visuals: CASTING and caught-fish motion use Tween; BITE requests camera shake at intensity 0.3. Player scene attaches FishingVisual.
- Stats keys: None.

## Needs
- Core: EventBus.fishing_state_changed(state_name) and EventBus.camera_shook(intensity).
- Player: Player scene hosts FishingVisual; PlayerCamera consumes camera_shook and animates the Camera3D offset.
- UI: TimingBar listens to fishing_state_changed and displays only during REELING.

## Roadmap
[ ] M1 cast>bite>tension bar>catch, 5 fish, emit fish_caught
[ ] M2 rod tiers via Stats
[ ] M3 bait, element, skill hooks
[ ] M4 boss fish, auto-fish
