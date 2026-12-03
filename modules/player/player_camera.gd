extends Node3D

const LOOK_SENSITIVITY: float = 0.006
const MIN_PITCH: float = -1.05
const MAX_PITCH: float = 0.15
const BASE_FOV: float = 70.0
const RUN_FOV: float = 76.0

@export var follow_speed: float = 10.0
@export var follow_height: float = 1.5
@export var start_pitch: float = -0.28

var _target: Node3D
var _camera: Camera3D
var _touch_index: int = -1
var _mouse_look: bool = false
var _shake_tween: Tween
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

func _ready() -> void:
	_target = get_parent() as Node3D
	_camera = get_node_or_null("SpringArm3D/Camera3D") as Camera3D
	rotation.x = clampf(start_pitch, MIN_PITCH, MAX_PITCH)
	if _camera != null:
		_camera.fov = BASE_FOV
	if _target != null:
		global_position = _target.global_position + Vector3.UP * follow_height
	EventBus.camera_shook.connect(_on_camera_shook)

func _process(delta: float) -> void:
	if _target == null:
		return
	var target_position: Vector3 = _target.global_position + Vector3.UP * follow_height
	global_position = global_position.lerp(target_position, 1.0 - exp(-follow_speed * delta))
	if _camera != null:
		var move_strength: float = InputRouter.get_move_vector().length()
		var target_fov: float = RUN_FOV if move_strength > 0.8 else BASE_FOV
		_camera.fov = lerpf(_camera.fov, target_fov, 1.0 - exp(-5.0 * delta))

func _input(event: InputEvent) -> void:
	var screen_width: float = get_viewport().get_visible_rect().size.x
	if event is InputEventScreenTouch:
		var touch: InputEventScreenTouch = event as InputEventScreenTouch
		if touch.pressed and touch.position.x >= screen_width * 0.5 and _touch_index == -1:
			_touch_index = touch.index
		elif not touch.pressed and touch.index == _touch_index:
			_touch_index = -1
	elif event is InputEventScreenDrag:
		var drag: InputEventScreenDrag = event as InputEventScreenDrag
		if drag.index == _touch_index:
			_orbit(drag.relative)
	elif event is InputEventMouseButton:
		var mouse_button: InputEventMouseButton = event as InputEventMouseButton
		if mouse_button.button_index == MOUSE_BUTTON_LEFT:
			_mouse_look = mouse_button.pressed and mouse_button.position.x >= screen_width * 0.5
	elif event is InputEventMouseMotion and _mouse_look:
		var mouse_motion: InputEventMouseMotion = event as InputEventMouseMotion
		_orbit(mouse_motion.relative)

func _orbit(relative: Vector2) -> void:
	rotation.y -= relative.x * LOOK_SENSITIVITY
	rotation.x = clampf(rotation.x - relative.y * LOOK_SENSITIVITY, MIN_PITCH, MAX_PITCH)

func _on_camera_shook(intensity: float) -> void:
	if _camera == null:
		return
	if _shake_tween != null:
		_shake_tween.kill()
	_camera.position = Vector3.ZERO
	var strength: float = clampf(intensity, 0.0, 1.0) * 0.15
	_shake_tween = create_tween()
	for _index: int in range(3):
		var offset: Vector3 = Vector3(
			_rng.randf_range(-strength, strength),
			_rng.randf_range(-strength, strength),
			0.0
		)
		_shake_tween.tween_property(_camera, "position", offset, 0.045)
		_shake_tween.tween_property(_camera, "position", Vector3.ZERO, 0.045)
