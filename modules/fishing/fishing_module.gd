class_name FishingModule
extends Node

signal state_changed(state_name: StringName)

const CAST_DURATION: float = 0.5
const BITE_DURATION: float = 1.5
const REEL_DURATION: float = 1.0
const RESULT_DURATION: float = 0.8

var _machine: FishingStateMachine = FishingStateMachine.new()
var _elapsed: float = 0.0
var _wait_duration: float = 0.0
var _fish_data: FishData
var _active_spot: Area3D
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

func _ready() -> void:
	_rng.randomize()
	_machine.state_changed.connect(_on_state_changed)
	EventBus.fishing_started.connect(_on_fishing_started)

func _process(delta: float) -> void:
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
			print("Fish hooked: %s" % _fish_data.display_name)
		FishingStateMachine.State.BITE:
			_finish(false, "bite_missed")
		FishingStateMachine.State.REELING:
			_finish(true, "")
		FishingStateMachine.State.RESULT:
			_reset_session()

func submit_tap() -> void:
	if _machine.current_state != FishingStateMachine.State.BITE:
		return
	_elapsed = 0.0
	_machine.transition_to(FishingStateMachine.State.REELING)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event as InputEventScreenTouch
		if touch.pressed:
			submit_tap()
	elif event is InputEventMouseButton:
		var mouse: InputEventMouseButton = event as InputEventMouseButton
		if mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT:
			submit_tap()

func _on_fishing_started(spot: Area3D) -> void:
	if _machine.current_state != FishingStateMachine.State.IDLE:
		return
	_active_spot = spot
	_fish_data = null
	_elapsed = 0.0
	_machine.transition_to(FishingStateMachine.State.CASTING)
	print("Fishing state: CASTING")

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
	_machine.transition_to(FishingStateMachine.State.RESULT)
	if caught and _fish_data != null:
		EventBus.fish_caught.emit(_fish_data)
		print("Fishing result: caught %s" % _fish_data.display_name)
	else:
		EventBus.fishing_failed.emit(reason)
		print("Fishing result: failed (%s)" % reason)

func _reset_session() -> void:
	_machine.transition_to(FishingStateMachine.State.IDLE)
	_active_spot = null
	_fish_data = null

func _current_duration() -> float:
	match _machine.current_state:
		FishingStateMachine.State.CASTING: return CAST_DURATION
		FishingStateMachine.State.WAITING: return _wait_duration
		FishingStateMachine.State.BITE: return BITE_DURATION
		FishingStateMachine.State.REELING: return REEL_DURATION
		FishingStateMachine.State.RESULT: return RESULT_DURATION
	return 0.0

func _on_state_changed(_state: FishingStateMachine.State) -> void:
	var state_name: StringName = _machine.get_state_name()
	state_changed.emit(state_name)
	EventBus.fishing_state_changed.emit(state_name)
