class_name PlayerAPI
extends Node

signal moved(world_pos: Vector3)
signal facing_changed(dir: Vector3)
signal action_anim_finished(anim_name: StringName)

var _controller: PlayerController
var _rig_adapter: PlayerRigAdapter


func bind_controller(controller: PlayerController) -> void:
	if _controller == controller:
		return
	_controller = controller
	if _controller == null:
		return
	_controller.moved.connect(_on_moved)
	_controller.facing_changed.connect(_on_facing_changed)
	_rig_adapter = _controller.get_rig_adapter()
	if _rig_adapter != null:
		_rig_adapter.anim_finished.connect(_on_anim_finished)


func set_move_input(dir: Vector2) -> void:
	if _controller != null:
		_controller.set_move_input(dir)


func set_locked(locked: bool) -> void:
	if _controller != null:
		_controller.set_locked(locked)


func play_action_anim(anim_name: StringName) -> void:
	if _rig_adapter != null:
		_rig_adapter.play_anim(anim_name)


func get_world_position() -> Vector3:
	return _controller.global_position if _controller != null else Vector3.ZERO


func get_facing_dir() -> Vector3:
	return _controller.get_facing_dir() if _controller != null else Vector3.RIGHT


func get_rod_tip_world_pos() -> Vector3:
	return _controller.get_rod_tip_world_pos() if _controller != null else Vector3.ZERO


func teleport_to(pos: Vector3) -> void:
	if _controller != null:
		_controller.teleport_to(pos)


func _on_moved(world_pos: Vector3) -> void:
	moved.emit(world_pos)


func _on_facing_changed(dir: Vector3) -> void:
	facing_changed.emit(dir)


func _on_anim_finished(anim_name: StringName) -> void:
	action_anim_finished.emit(anim_name)
