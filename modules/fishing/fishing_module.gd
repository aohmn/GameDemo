class_name FishingModule
extends Node
signal state_changed(state_name: StringName)
const CAST_DURATION: float = 0.5
const BITE_DURATION: float = 1.5
const RESULT_DURATION: float = 0.8
const CATCH_PROGRESS_REQUIRED: float = 1.0
const STATE_DURATIONS: Dictionary = {
	FishingStateMachine.State.CASTING: CAST_DURATION,
	FishingStateMachine.State.BITE: BITE_DURATION,
	FishingStateMachine.State.RESULT: RESULT_DURATION,
}
var _machine: FishingStateMachine = FishingStateMachine.new()
var _elapsed: float = 0.0
var _wait_duration: float = 0.0
var _fish_data: FishData
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _reel_held: bool = false
var _tension: float = 0.0
var _catch_progress: float = 0.0
func _ready() -> void:
	_rng.randomize()
	_machine.state_changed.connect(_on_state_changed)
	EventBus.fishing_started.connect(_on_fishing_started)
	EventBus.context_action_pressed.connect(_on_context_action_pressed)
func _process(delta: float) -> void:
	if _machine.current_state == FishingStateMachine.State.REELING:
		_update_reeling(delta)
		return
	if _machine.current_state == FishingStateMachine.State.IDLE:
		return
	_elapsed += delta
	if _elapsed < _current_duration():
		return
	_elapsed = 0.0
	match _machine.current_state:
		FishingStateMachine.State.CASTING:
			_begin_waiting()
		FishingStateMachine.State.WAITING:
			_machine.transition_to(FishingStateMachine.State.BITE)
			EventBus.fish_hooked.emit(_fish_data)
		FishingStateMachine.State.BITE:
			_finish(false, "bite_missed")
		FishingStateMachine.State.RESULT:
			_reset_session()
func submit_tap() -> void:
	_start_reeling()
func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_handle_reel_input((event as InputEventScreenTouch).pressed)
	elif event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		_handle_reel_input((event as InputEventMouseButton).pressed)
func _handle_reel_input(pressed: bool) -> void:
	if pressed and _machine.current_state == FishingStateMachine.State.BITE:
		_start_reeling()
	elif _machine.current_state == FishingStateMachine.State.REELING:
		_reel_held = pressed
func _start_reeling() -> void:
	if _machine.current_state != FishingStateMachine.State.BITE:
		return
	_elapsed = 0.0
	_reel_held = true
	_machine.transition_to(FishingStateMachine.State.REELING)
func _update_reeling(delta: float) -> void:
	if _fish_data == null:
		_finish(false, "fish_data_lost")
		return
	if _reel_held:
		var resistance: float = clampf(_fish_data.reel_resistance, 0.0, 1.0)
		_catch_progress += delta * (1.0 - _tension)
		_set_tension(_tension + resistance * delta)
	else:
		_set_tension(_tension - delta)
	if _catch_progress >= CATCH_PROGRESS_REQUIRED:
		_finish(true, "")
	elif _tension >= 1.0:
		_finish(false, "fish_escaped_over_tension")
func _set_tension(value: float) -> void:
	var next_tension: float = clampf(value, 0.0, 1.0)
	if is_equal_approx(next_tension, _tension):
		return
	_tension = next_tension
	EventBus.fishing_tension_changed.emit(_tension)
func _on_context_action_pressed(action_id: StringName, source: Node) -> void:
	if action_id != &"fish":
		return
	var spot: Area3D = source as Area3D
	if spot == null:
		return
	EventBus.fishing_started.emit(spot)
func _on_fishing_started(_spot: Area3D) -> void:
	if _machine.current_state != FishingStateMachine.State.IDLE:
		return
	_elapsed = 0.0
	_wait_duration = 0.0
	_fish_data = null
	_reel_held = false
	_tension = 0.0
	_catch_progress = 0.0
	_machine.transition_to(FishingStateMachine.State.CASTING)
func _begin_waiting() -> void:
	_fish_data = _choose_fish()
	if _fish_data == null:
		_finish(false, "no_fish_data")
		return
	_wait_duration = _rng.randf_range(2.0, 5.0)
	_machine.transition_to(FishingStateMachine.State.WAITING)
func _choose_fish() -> FishData:
	var candidates: Array[FishData] = []
	var total_weight: float = 0.0
	for fish_id: StringName in Registry.list_ids(&"fish"):
		var fish: FishData = Registry.get_data(&"fish", fish_id) as FishData
		if fish == null or fish.spawn_weight <= 0.0:
			continue
		candidates.append(fish)
		total_weight += fish.spawn_weight
	if candidates.is_empty() or total_weight <= 0.0:
		return null
	var roll: float = _rng.randf_range(0.0, total_weight)
	for fish: FishData in candidates:
		roll -= fish.spawn_weight
		if roll <= 0.0:
			return fish
	return candidates.back()
func _finish(caught: bool, reason: String) -> void:
	_reel_held = false
	_set_tension(0.0)
	_machine.transition_to(FishingStateMachine.State.RESULT)
	if caught and _fish_data != null:
		EventBus.fish_caught.emit(_fish_data)
	else:
		EventBus.fishing_failed.emit(reason if not reason.is_empty() else "catch_failed")
func _reset_session() -> void:
	_machine.transition_to(FishingStateMachine.State.IDLE)
	_fish_data = null
	_wait_duration = 0.0
	_elapsed = 0.0
	_reel_held = false
	_tension = 0.0
	_catch_progress = 0.0
func _current_duration() -> float:
	if _machine.current_state == FishingStateMachine.State.WAITING:
		return _wait_duration
	return float(STATE_DURATIONS.get(_machine.current_state, 0.0))
func _on_state_changed(_state: FishingStateMachine.State) -> void:
	var state_name: StringName = _machine.get_state_name()
	state_changed.emit(state_name)
	EventBus.fishing_state_changed.emit(state_name)
