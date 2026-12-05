class_name FishingStateMachine
extends RefCounted

signal state_changed(state: State)

enum State { IDLE, AIMING, CHARGING, CASTING, WAITING, NIBBLE, BITE, HOOKSET, REELING, CAUGHT, ESCAPED }

const STATE_NAMES: Dictionary = {
	State.IDLE: &"IDLE",
	State.AIMING: &"AIMING",
	State.CHARGING: &"CHARGING",
	State.CASTING: &"CASTING",
	State.WAITING: &"WAITING",
	State.NIBBLE: &"NIBBLE",
	State.BITE: &"BITE",
	State.HOOKSET: &"HOOKSET",
	State.REELING: &"REELING",
	State.CAUGHT: &"CAUGHT",
	State.ESCAPED: &"ESCAPED",
}

const VALID_TRANSITIONS: Dictionary = {
	State.IDLE: [State.AIMING, State.CHARGING],
	State.AIMING: [State.CHARGING, State.CASTING, State.IDLE, State.ESCAPED],
	State.CHARGING: [State.CASTING, State.IDLE, State.ESCAPED],
	State.CASTING: [State.WAITING, State.ESCAPED],
	State.WAITING: [State.NIBBLE, State.BITE, State.ESCAPED],
	State.NIBBLE: [State.WAITING, State.BITE, State.HOOKSET, State.ESCAPED],
	State.BITE: [State.HOOKSET, State.REELING, State.ESCAPED],
	State.HOOKSET: [State.REELING, State.ESCAPED],
	State.REELING: [State.CAUGHT, State.ESCAPED],
	State.CAUGHT: [State.IDLE],
	State.ESCAPED: [State.IDLE],
}

var current_state: State = State.IDLE


func transition_to(next_state: State) -> bool:
	if not _is_valid_transition(next_state):
		return false
	current_state = next_state
	state_changed.emit(current_state)
	return true


func get_state_name() -> StringName:
	return StringName(STATE_NAMES.get(current_state, &"UNKNOWN"))


func _is_valid_transition(next_state: State) -> bool:
	var allowed_states: Array = VALID_TRANSITIONS.get(current_state, [])
	return next_state in allowed_states
