class_name CameraRig
extends Node3D

@export var target_path: NodePath
@export var fov_deg: float = 35.0
@export var pitch_deg: float = -42.0
@export var follow_distance: float = 13.0
@export var look_offset: Vector3 = Vector3(1.2, 0.4, -0.3)
@export var smooth_speed: float = 7.0
@export var use_bounds: bool = true
@export var bounds_min: Vector2 = Vector2(-4.5, -2.0)
@export var bounds_max: Vector2 = Vector2(4.5, 4.5)

var _camera: Camera3D
var _target: Node3D


func _ready() -> void:
	_camera = Camera3D.new()
	_camera.name = "Camera3D"
	_camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	_camera.fov = fov_deg
	_camera.rotation_degrees = Vector3(pitch_deg, 0.0, 0.0)
	add_child(_camera)

	var pitch_rad: float = deg_to_rad(-pitch_deg)
	var offset_y: float = sin(pitch_rad) * follow_distance
	var offset_z: float = cos(pitch_rad) * follow_distance
	_camera.position = Vector3(0.0, offset_y, offset_z)

	if not target_path.is_empty():
		_target = get_node_or_null(target_path) as Node3D


func set_target(target: Node3D) -> void:
	_target = target
	if _target != null:
		global_position = _clamped_target(_target.global_position + look_offset)


func _process(delta: float) -> void:
	if _target == null or not is_instance_valid(_target):
		return
	var desired: Vector3 = _clamped_target(_target.global_position + look_offset)
	var weight: float = 1.0 - exp(-smooth_speed * delta)
	global_position = global_position.lerp(desired, weight)


func _clamped_target(pos: Vector3) -> Vector3:
	if not use_bounds:
		return pos
	return Vector3(
		clampf(pos.x, bounds_min.x, bounds_max.x),
		pos.y,
		clampf(pos.z, bounds_min.y, bounds_max.y)
	)
