extends CharacterBody3D

const MOVE_SPEED: float = 4.2
const TURN_SPEED: float = 10.0
const CAMERA_OFFSET: Vector3 = Vector3(0.0, 13.0, 12.0)

var move_input: Vector2 = Vector2.ZERO
var gravity: float = 9.8

@onready var joystick: TouchMoveJoystick = $Hud/MoveJoystick
@onready var follow_camera: Camera3D = $FollowCamera


func _ready() -> void:
    gravity = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
    joystick.vector_changed.connect(_on_vector_changed)
    follow_camera.top_level = true
    follow_camera.current = true
    _update_camera(1.0)


func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0.0

    var direction: Vector3 = Vector3.ZERO
    if move_input.length() > 0.08:
        var camera_right: Vector3 = follow_camera.global_basis.x
        var camera_forward: Vector3 = -follow_camera.global_basis.z
        camera_right.y = 0.0
        camera_forward.y = 0.0
        direction = (camera_right.normalized() * move_input.x
            + camera_forward.normalized() * -move_input.y).normalized()

    if direction.length_squared() > 0.001:
        velocity.x = direction.x * MOVE_SPEED
        velocity.z = direction.z * MOVE_SPEED
        var target_yaw: float = atan2(-direction.x, -direction.z)
        rotation.y = lerp_angle(rotation.y, target_yaw, TURN_SPEED * delta)
    else:
        velocity.x = move_toward(velocity.x, 0.0, MOVE_SPEED * 4.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, MOVE_SPEED * 4.0 * delta)

    move_and_slide()
    _update_camera(delta)


func _update_camera(delta: float) -> void:
    var target_position: Vector3 = global_position + CAMERA_OFFSET
    follow_camera.global_position = follow_camera.global_position.lerp(
        target_position, clampf(delta * 8.0, 0.0, 1.0)
    )
    follow_camera.look_at(global_position + Vector3(0.0, 1.0, 0.0), Vector3.UP)


func _on_vector_changed(value: Vector2) -> void:
    move_input = value
