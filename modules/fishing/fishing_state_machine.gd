class_name FishingStateMachine
extends RefCounted

signal state_changed(state: State)

enum State { IDLE, CHARGING, CASTING, WAITING, BITE, REELING, RESULT }

const STATE_NAMES: Dictionary = {
	State.IDLE: &"IDLE",
	State.CHARGING: &"CHARGING",
	State.CASTING: &"CASTING",
	State.WAITING: &"WAITING",
	State.BITE: &"BITE",
	State.REELING: &"REELING",
	State.RESULT: &"RESULT",
}

const VALID_TRANSITIONS: Dictionary = {
	State.IDLE: [State.CHARGING],
	State.CHARGING: [State.CASTING, State.IDLE],
	State.CASTING: [State.WAITING, State.RESULT],
	State.WAITING: [State.BITE, State.RESULT],
	State.BITE: [State.REELING, State.RESULT],
	State.REELING: [State.RESULT],
	State.RESULT: [State.IDLE],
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
