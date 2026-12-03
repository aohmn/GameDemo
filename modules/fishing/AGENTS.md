# fishing — Fishing interaction flow, fish encounters, and catch results.

## Map

| Logic | File | Entry (func/signal) |
|---|---|---|
| Fish resource schema and normalized encounter/fighting balance | `modules/fishing/fish_data.gd` | `FishData, reel_resistance` |
| Fishing state transitions and transition validation | `modules/fishing/fishing_state_machine.gd` | `transition_to, get_state_name, _is_valid_transition` |
| Context action routing, cast/wait/bite timers, weighted fish selection, reeling, result events, and session reset | `modules/fishing/fishing_module.gd` | `_ready, _process, _input, submit_tap, _handle_reel_input, _start_reeling, _update_reeling, _set_tension, _on_context_action_pressed, _on_fishing_started, _begin_waiting, _choose_fish, _finish, _reset_session, _current_duration, _on_state_changed` |
| Player fishing animation, bite shake request, and caught-fish visual instantiation | `modules/fishing/fishing_visual.gd` | `_ready, _on_fishing_state_changed, _play_cast, _on_fish_caught, _spawn_fish, _build_placeholder_fish` |
| Fishing test UI and event logging | `modules/fishing/test_fishing_3d.gd` | `_ready, _start_test, _tap_test` |
| Fishing area detection, visuals, and context-action offer/clear | `modules/fishing/fishing_spot.gd` | `_ready, _build_visuals, _on_body_entered, _on_body_exited, _on_fishing_started` |
| Fishing spot collision and script attachment | `modules/fishing/fishing_spot.tscn` | `FishingSpot` scene |

## Contract
- API: FishingModule listens to EventBus.context_action_pressed and EventBus.fishing_started; fish action from a spot emits fishing_started(spot). submit_tap starts reeling from BITE.
- FishingSpot offers action id &"fish", label "Câu cá", priority 10 when the player enters; it clears the offer when the player exits.
- FishData exports display_name, spawn_weight, reel_resistance, cultivation_yield, model_3d, and catch_offset.
- Fish balance: reel_resistance is normalized 0.0–1.0 and independent of spawn_weight. Registry.list_ids/get_data(&"fish") loads data/fish/*.tres; weighted selection ignores missing or non-positive spawn_weight.
- Emits: EventBus.fishing_state_changed carries the current state name; fish_hooked/fish_caught carry FishData; fishing_failed carries a reason; fishing_tension_changed carries normalized tension (0.0–1.0). FishingModule.state_changed remains a local notification.
- Reeling: holding increases tension and catch progress scaled by remaining tension; release lowers tension at 1.0 per second and preserves progress. Reaching 1.0 tension before progress reaches 1.0 causes escape.
- Timing: CASTING 0.5s; WAITING random 2–5s; BITE 1.5s; RESULT 0.8s before IDLE.
- State timing uses constant Dictionary values; only WAITING reads its per-session random duration.
- Visuals: CASTING and caught-fish motion use Tween; BITE requests camera shake at intensity 0.3. Player scene attaches FishingVisual. A caught fish instantiates FishData.model_3d at spot.global_position + catch_offset, with primitive fallback.
- Stats keys: None.

## Needs
- Core: EventBus.context_action_offered/cleared/pressed, fishing_started, fishing_state_changed, fish_hooked, fish_caught, fishing_failed, fishing_tension_changed.
- Player: Player scene hosts FishingVisual; PlayerCamera consumes camera_shook.
- UI: ActionButton renders offered context actions; TimingBar listens to fishing_state_changed and fishing_tension_changed.

## Roadmap
[x] M1 cast>bite>hold/release tension>catch or escape>result>idle, 5 fish, emit fish_caught/fishing_failed
[x] P1 route fish context action through ActionButton
[ ] M2 rod tiers via Stats
[ ] M3 bait, element, skill hooks
[ ] M4 boss fish, auto-fish
