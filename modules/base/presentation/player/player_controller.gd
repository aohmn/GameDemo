extends CharacterBody3D

const MOVE_SPEED: float = 4.2
const TURN_SPEED: float = 10.0
const CAMERA_OFFSET: Vector3 = Vector3(0.0, 13.0, 12.0)
const CAMERA_DRAG_SENSITIVITY: float = 0.006
const CAMERA_MIN_PITCH: float = 0.2
const CAMERA_MAX_PITCH: float = 1.25
const FALL_RECOVERY_Y: float = -9.0

var move_input: Vector2 = Vector2.ZERO
var gravity: float = 9.8
var camera_yaw: float = 0.0
var camera_pitch: float = 0.825
var camera_touch_index: int = -1
var _handoff_active: bool = false
var _spawn_position: Vector3 = Vector3(0.0, -3.32, -9.0)

@onready var joystick: TouchJoystick = $Hud/MoveJoystick
@onready var follow_camera: Camera3D = $FollowCamera
@onready var _collision: CollisionShape3D = $CollisionShape3D
@onready var _player_visual: Node3D = $PlayerVisual


func _ready() -> void:
	_spawn_position = global_position
	motion_mode = CharacterBody3D.MOTION_MODE_GROUNDED
	floor_snap_length = 0.35
	floor_max_angle = deg_to_rad(50.0)
	gravity = float(ProjectSettings.get_setting("physics/3d/default_gravity"))
	joystick.vector_changed.connect(_on_vector_changed)
	follow_camera.top_level = true
	follow_camera.current = true
	camera_pitch = atan2(CAMERA_OFFSET.y, CAMERA_OFFSET.z)
	_update_camera(1.0)


func _input(event: InputEvent) -> void:
	if _handoff_active:
		camera_touch_index = -1
		return
	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event as InputEventScreenTouch
		if touch.pressed and camera_touch_index == -1:
			if touch.position.x >= get_viewport().get_visible_rect().size.x * 0.42:
				camera_touch_index = touch.index
		elif not touch.pressed and touch.index == camera_touch_index:
			camera_touch_index = -1
	elif event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event as InputEventScreenDrag
		if drag.index == camera_touch_index:
			camera_yaw -= drag.relative.x * CAMERA_DRAG_SENSITIVITY
			camera_pitch = clampf(
				camera_pitch + drag.relative.y * CAMERA_DRAG_SENSITIVITY,
				CAMERA_MIN_PITCH,
				CAMERA_MAX_PITCH
			)


func _physics_process(delta: float) -> void:
	if _handoff_active:
		_set_locomotion(0.0)
		return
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
	if global_position.y < FALL_RECOVERY_Y:
		global_position = _spawn_position
		velocity = Vector3.ZERO
	var horizontal_speed: float = Vector2(velocity.x, velocity.z).length()
	_set_locomotion(clampf(horizontal_speed / MOVE_SPEED, 0.0, 1.0))
	_update_camera(delta)


func _set_locomotion(speed_ratio: float) -> void:
	if _player_visual != null and _player_visual.has_method("set_locomotion"):
		_player_visual.call("set_locomotion", speed_ratio)


func _update_camera(delta: float) -> void:
	var horizontal_distance: float = CAMERA_OFFSET.length() * cos(camera_pitch)
	var camera_offset: Vector3 = Vector3(
		sin(camera_yaw) * horizontal_distance,
		sin(camera_pitch) * CAMERA_OFFSET.length(),
		cos(camera_yaw) * horizontal_distance
	)
	var target_position: Vector3 = global_position + camera_offset
	follow_camera.global_position = follow_camera.global_position.lerp(
		target_position, clampf(delta * 8.0, 0.0, 1.0)
	)
	follow_camera.look_at(global_position + Vector3(0.0, 1.0, 0.0), Vector3.UP)


func _on_vector_changed(value: Vector2) -> void:
	if _handoff_active:
		move_input = Vector2.ZERO
		return
	move_input = value


func set_handoff_active(active: bool) -> void:
	_handoff_active = active
	camera_touch_index = -1
	move_input = Vector2.ZERO
	velocity = Vector3.ZERO
	if _collision != null:
		_collision.disabled = active
	if _player_visual != null:
		_player_visual.visible = not active
	if joystick != null:
		joystick.visible = not active
		joystick.set_process_input(not active)
		joystick.mouse_filter = Control.MOUSE_FILTER_IGNORE if active else Control.MOUSE_FILTER_STOP
		if joystick.has_method("reset"):
			joystick.call("reset")
		joystick.vector_changed.emit(Vector2.ZERO)


func set_camera_active(active: bool) -> void:
	if follow_camera != null:
		follow_camera.current = active


func set_world_position(pos: Vector3) -> void:
	global_position = pos
	move_input = Vector2.ZERO
	velocity = Vector3.ZERO
