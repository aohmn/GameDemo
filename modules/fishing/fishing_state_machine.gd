class_name FishingStateMachine
extends RefCounted

enum State { IDLE, CASTING, WAITING, BITE, REELING, RESULT }

signal state_changed(state: State)

var current_state: State = State.IDLE

func transition_to(next_state: State) -> bool:
	if not _is_valid_transition(next_state):
		return false
	current_state = next_state
	state_changed.emit(current_state)
	return true

func get_state_name() -> StringName:
	match current_state:
		State.IDLE: return &"IDLE"
		State.CASTING: return &"CASTING"
		State.WAITING: return &"WAITING"
		State.BITE: return &"BITE"
		State.REELING: return &"REELING"
		State.RESULT: return &"RESULT"
	return &"UNKNOWN"

func _is_valid_transition(next_state: State) -> bool:
	match current_state:
		State.IDLE: return next_state == State.CASTING
		State.CASTING: return next_state == State.WAITING or next_state == State.RESULT
		State.WAITING: return next_state == State.BITE or next_state == State.RESULT
		State.BITE: return next_state == State.REELING or next_state == State.RESULT
		State.REELING: return next_state == State.RESULT
		State.RESULT: return next_state == State.IDLE
	return false
