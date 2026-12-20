class_name PlayerController
extends CharacterBody3D

signal moved(world_pos: Vector3)
signal facing_changed(dir: Vector3)

@export var move_speed: float = 3.8
@export var gravity: float = 18.0

var _move_input: Vector2 = Vector2.ZERO
var _locked: bool = false
var _facing_dir: Vector3 = Vector3.RIGHT
var _rod_tip: Marker3D
var _rig_adapter: PlayerRigAdapter
var _last_emitted_pos: Vector3 = Vector3.ZERO


func _ready() -> void:
	if get_node_or_null("CollisionShape3D") == null:
		var col: CollisionShape3D = CollisionShape3D.new()
		col.name = "CollisionShape3D"
		var capsule: CapsuleShape3D = CapsuleShape3D.new()
		capsule.radius = 0.28
		capsule.height = 1.4
		col.shape = capsule
		col.position = Vector3(0.0, 0.7, 0.0)
		add_child(col)
	_rod_tip = get_node_or_null("RodTip") as Marker3D
	if _rod_tip == null:
		_rod_tip = Marker3D.new()
		_rod_tip.name = "RodTip"
		_rod_tip.position = Vector3(1.15, 1.35, 0.0)
		add_child(_rod_tip)
	_rig_adapter = get_node_or_null("RigAdapter") as PlayerRigAdapter
	if _rig_adapter == null:
		_rig_adapter = PlayerRigAdapter.new()
		_rig_adapter.name = "RigAdapter"
		add_child(_rig_adapter)
	_last_emitted_pos = global_position


func set_move_input(dir: Vector2) -> void:
	_move_input = dir.limit_length(1.0)


func set_locked(locked: bool) -> void:
	_locked = locked
	if _locked:
		_move_input = Vector2.ZERO


func get_facing_dir() -> Vector3:
	return _facing_dir


func get_rod_tip_world_pos() -> Vector3:
	return _rod_tip.global_position if _rod_tip != null else global_position


func get_rig_adapter() -> PlayerRigAdapter:
	return _rig_adapter


func teleport_to(pos: Vector3) -> void:
	global_position = pos
	velocity = Vector3.ZERO
	_last_emitted_pos = pos
	moved.emit(pos)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = 0.0

	if _locked or _move_input.length_squared() < 0.001:
		velocity.x = 0.0
		velocity.z = 0.0
		if not _locked and _rig_adapter != null:
			_rig_adapter.play_anim(&"idle")
	else:
		var move_vec: Vector3 = Vector3(_move_input.x, 0.0, _move_input.y).normalized()
		velocity.x = move_vec.x * move_speed
		velocity.z = move_vec.z * move_speed
		if move_vec.distance_squared_to(_facing_dir) > 0.001:
			_facing_dir = move_vec
			_update_rod_tip_offset()
			facing_changed.emit(_facing_dir)
		if _rig_adapter != null:
			_rig_adapter.set_facing_x(_facing_dir.x)
			_rig_adapter.play_anim(&"walk")

	move_and_slide()
	if global_position.distance_squared_to(_last_emitted_pos) > 0.0004:
		_last_emitted_pos = global_position
		moved.emit(global_position)


func _update_rod_tip_offset() -> void:
	if _rod_tip != null:
		_rod_tip.position = Vector3(_facing_dir.x * 1.15, 1.35, _facing_dir.z * 1.15)
