extends Node
## Converts screen taps and virtual joystick input into public module signals.

signal world_tap(screen_position: Vector2)
signal movement_input_changed(input_vector: Vector2)


func set_ui_movement_input(input_vector: Vector2) -> void:
	var movement := input_vector.limit_length(1.0)
	movement_input_changed.emit(movement)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and event.pressed:
		world_tap.emit(event.position)
		get_viewport().set_input_as_handled()
