# fishing — Fishing interaction flow, fish encounters, and catch results.

## Map

| Logic | File | Entry (func/signal) |
|---|---|---|
| Fish resource schema | `modules/fishing/fish_data.gd` | `FishData` |
| Fishing state transitions and transition validation | `modules/fishing/fishing_state_machine.gd` | `transition_to, get_state_name, _is_valid_transition` |
| Cast/wait/bite timers, weighted Registry fish selection, touch/mouse hold input, reeling tension/progress, result events, and session reset | `modules/fishing/fishing_module.gd` | `_ready, _process, _input, submit_tap, _handle_reel_input, _start_reeling, _update_reeling, _set_tension, _on_fishing_started, _begin_waiting, _choose_fish, _finish, _reset_session, _current_duration, _on_state_changed` |
| Player fishing animation, bite shake request, and caught-fish visual instantiation | `modules/fishing/fishing_visual.gd` | `_ready, _on_fishing_state_changed, _play_cast, _on_fish_caught, _spawn_fish, _build_placeholder_fish` |
| Fishing test UI and event logging | `modules/fishing/test_fishing_3d.gd` | `_ready, _start_test, _tap_test` |
| Fishing test scene | `modules/fishing/test_fishing_3d.tscn` | `TestFishing3D` |
| Fishing area detection, visuals, and start-event logging | `modules/fishing/fishing_spot.gd` | `_ready, _build_visuals, _on_body_entered, _on_body_exited, _on_fishing_started` |
| Fishing spot collision and script attachment | `modules/fishing/fishing_spot.tscn` | `FishingSpot` scene |

## Contract
- API: FishingModule listens to EventBus.fishing_started; submit_tap starts reeling from BITE. FishData schema remains display_name, spawn_weight, cultivation_yield, model_3d, and catch_offset.
- Input: Touch and left-mouse press starts reeling at BITE and holds pulling force while pressed; release stops pulling. Reeling only advances catch progress while held.
- Emits: EventBus.fishing_state_changed carries the current state name on every transition; EventBus.fish_hooked/fish_caught carry FishData; EventBus.fishing_failed carries a meaningful reason string. EventBus.fishing_tension_changed carries normalized tension (0.0–1.0) when it changes; tension resets to 0.0 when an attempt ends. FishingModule.state_changed remains a local notification.
- Listens: EventBus.fishing_started.
- Data: Registry.list_ids/get_data(`&"fish"`) loads data/fish/*.tres; weighted selection ignores missing or non-positive weights. Five FishData resources are available. FishData supplies cultivation_yield and optional model_3d.
- Reeling: Fish resistance is deterministic and derived from inverse spawn_weight. Holding raises tension and adds catch progress scaled by remaining tension; releasing lowers tension and adds no progress. Reaching normalized tension 1.0 escapes; catch requires accumulated held-input progress, not a REELING timer.
- Timing: CASTING 0.5s; WAITING random 2–5s; BITE 1.5s; REELING ends by catch progress or over-tension escape; RESULT displays for 0.8s before IDLE.
- Visuals: CASTING and caught-fish motion use Tween; BITE requests camera shake at intensity 0.3. Player scene attaches FishingVisual. A caught fish instantiates FishData.model_3d at spot.global_position + catch_offset, with a primitive fallback if no scene is assigned.
- Stats keys: None.

## Needs
- Fishing: FishingModule produces normalized tension; touch/mouse press-hold and release control pulling force and catch progress. Fish resistance is derived from selected FishData.spawn_weight.
- Core: EventBus.fishing_started(spot), fishing_state_changed(state_name), fish_hooked(FishData), fish_caught(FishData), fishing_failed(reason), and fishing_tension_changed(tension: float) are provided.
- Player: Player scene hosts FishingVisual; PlayerCamera consumes camera_shook and animates the Camera3D offset.
- UI: Existing TimingBar listens to fishing_state_changed and fishing_tension_changed; it displays live normalized tension during REELING. No UI changes are required.

## Roadmap
[x] M1 cast>bite>hold/release tension>catch or escape>result>idle, 5 fish, emit fish_caught/fishing_failed
[ ] M2 rod tiers via Stats
[ ] M3 bait, element, skill hooks
[ ] M4 boss fish, auto-fish
