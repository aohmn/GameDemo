extends Node

var _joystick_vector: Vector2 = Vector2.ZERO

func set_joystick_vector(value: Vector2) -> void:
    _joystick_vector = value.limit_length(1.0)

func get_move_vector() -> Vector3:
    var keyboard: Vector2 = Vector2(
        float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)),
        float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
    )
    if keyboard.length() > 1.0:
        keyboard = keyboard.normalized()
    var movement: Vector2 = (keyboard + _joystick_vector).limit_length(1.0)
    return Vector3(movement.x, 0.0, movement.y)
