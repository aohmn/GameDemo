# gdlint: disable=max-file-lines,max-public-methods
class_name FishingRod
extends Node3D

const FISHING_LINE_SCENE: PackedScene = preload("res://modules/fishing/lines/fishing_line.tscn")
const FISHING_HOOK_SCENE: PackedScene = preload("res://modules/fishing/hooks/fishing_hook.tscn")
const FISHING_BOBBER_SCENE: PackedScene = preload("res://modules/fishing/bobbers/fishing_bobber.tscn")

const BOBBER_HEIGHT: float = 0.04
const BOBBER_AMPLITUDE: float = 0.025
const BOBBER_SPEED: float = 3.2
const BITE_DIP: float = 0.08
const BITE_DIP_SPEED: float = 11.0
const HOOK_DEPTH: float = 0.14

var max_durability: float = 100.0
var durability: float = 100.0
var _configured_rod_id: StringName = &""
var _rod_mesh: MeshInstance3D
var _rod_tip: Node3D
var _line_node: FishingLine
var _equipped_line_id: StringName = &"line_hemp"
var _hook_node: FishingHook
var _equipped_hook_id: StringName = &"hook_iron"
var _bobber_node: FishingBobber
var _equipped_bobber_id: StringName = &"bobber_cork"
var _anim_player: AnimationPlayer
var _target_position: Vector3 = Vector3.ZERO
var _is_cast: bool = false
var _bite_active: bool = false
var _bobber_time: float = 0.0
var _rod_material: StandardMaterial3D


func _ready() -> void:
	_build_rod_mesh()
	_build_line()
	_build_bobber()
	_build_hook()
	_build_animations()
	retract()


func configure(rod_id: StringName, rod_data: RodData) -> void:
	if rod_data == null:
		return
	var rod_changed: bool = _configured_rod_id != rod_id
	_configured_rod_id = rod_id
	if _rod_material != null:
		_rod_material.albedo_color = rod_data.rod_color
	if rod_changed:
		if rod_data.default_line_id != &"":
			equip_line(rod_data.default_line_id, Registry.get_data(&"lines", rod_data.default_line_id) as LineData)
		if rod_data.default_hook_id != &"":
			equip_hook(rod_data.default_hook_id, Registry.get_data(&"hooks", rod_data.default_hook_id) as HookData)
		if rod_data.default_bobber_id != &"":
			equip_bobber(rod_data.default_bobber_id, Registry.get_data(&"bobbers", rod_data.default_bobber_id) as BobberData)


func equip_line(line_id: StringName, data: LineData = null) -> bool:
	if _line_node == null:
		return false
	_equipped_line_id = line_id
	_line_node.configure(line_id, data)
	return true


func get_line() -> FishingLine:
	return _line_node


func get_equipped_line_id() -> StringName:
	return _equipped_line_id


func equip_hook(hook_id: StringName, data: HookData = null) -> bool:
	if _hook_node == null:
		return false
	_equipped_hook_id = hook_id
	_hook_node.configure(hook_id, data)
	return true


func get_hook() -> FishingHook:
	return _hook_node


func get_equipped_hook_id() -> StringName:
	return _equipped_hook_id


func equip_bobber(bobber_id: StringName, data: BobberData = null) -> bool:
	if _bobber_node == null:
		return false
	_equipped_bobber_id = bobber_id
	_bobber_node.configure(bobber_id, data)
	return true


func get_bobber() -> FishingBobber:
	return _bobber_node


func get_equipped_bobber_id() -> StringName:
	return _equipped_bobber_id


func is_usable() -> bool:
	return durability > 0.0


func consume_durability(amount: float) -> bool:
	durability = maxf(0.0, durability - maxf(0.0, amount))
	return is_usable()


func repair(amount: float = -1.0) -> void:
	if amount < 0.0:
		durability = max_durability
	else:
		durability = minf(max_durability, durability + amount)


func get_durability_ratio() -> float:
	if max_durability <= 0.0:
		return 0.0
	return clampf(durability / max_durability, 0.0, 1.0)


func is_equipment_usable() -> bool:
	if not is_usable():
		return false
	if _line_node != null and not _line_node.is_usable():
		return false
	if _hook_node != null and not _hook_node.is_usable():
		return false
	return true


func apply_reel_tension(tension: float, delta: float) -> bool:
	if _line_node != null:
		return _line_node.apply_tension(tension, delta)
	return true


func consume_catch_durability(rod_wear: float = 1.0, hook_wear: float = 1.0) -> void:
	consume_durability(rod_wear)
	if _hook_node != null:
		_hook_node.consume_durability(hook_wear)


func cast_to(target_position: Vector3) -> void:
	if _line_node != null and not _line_node.is_usable():
		return
	if _hook_node != null and not _hook_node.is_usable():
		return
	_target_position = target_position
	_is_cast = true
	_bite_active = false
	_bobber_time = 0.0
	if _bobber_node != null:
		_bobber_node.set_active(true, _target_position)
	if _hook_node != null:
		_hook_node.set_active(true)
		_hook_node.set_world_position(_target_position - Vector3.UP * HOOK_DEPTH)
	if _line_node != null:
		_line_node.set_active(true)
	_update_line()
	play_animation(&"cast")


func set_bite_active(active: bool) -> void:
	_bite_active = active
	if _bobber_node != null:
		_bobber_node.set_bite_active(active)
	if active:
		play_animation(&"bite")


func retract() -> void:
	_is_cast = false
	_bite_active = false
	_bobber_time = 0.0
	if _bobber_node != null:
		_bobber_node.set_active(false)
	if _hook_node != null:
		_hook_node.set_active(false)
	if _line_node != null:
		_line_node.set_active(false)
	play_animation(&"idle")


func get_bobber_position() -> Vector3:
	if _bobber_node != null:
		return _bobber_node.get_world_position()
	return _target_position + Vector3.UP * BOBBER_HEIGHT


func get_tip_position() -> Vector3:
	if _rod_tip != null:
		return _rod_tip.global_position
	return global_position


func play_animation(anim_name: StringName) -> void:
	if _anim_player != null and _anim_player.has_animation(anim_name):
		_anim_player.play(anim_name)


func _process(_delta: float) -> void:
	if not _is_cast or _bobber_node == null:
		return
	var bobber_pos: Vector3 = _bobber_node.get_world_position()
	if _hook_node != null:
		_hook_node.set_world_position(bobber_pos - Vector3.UP * (BOBBER_HEIGHT + HOOK_DEPTH))
	_update_line()


func _build_rod_mesh() -> void:
	_rod_material = StandardMaterial3D.new()
	_rod_material.albedo_color = Color(0.34, 0.19, 0.09, 1.0)
	_rod_material.roughness = 0.78
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.012
	mesh.bottom_radius = 0.025
	mesh.height = 1.0
	_rod_mesh = MeshInstance3D.new()
	_rod_mesh.name = "RodMesh"
	_rod_mesh.mesh = mesh
	_rod_mesh.material_override = _rod_material
	_rod_mesh.position = Vector3(0.34, 0.9, 0.16)
	_rod_mesh.rotation.z = -0.58
	add_child(_rod_mesh)
	_rod_tip = Node3D.new()
	_rod_tip.name = "RodTip"
	_rod_tip.position = Vector3(0.0, 0.53, 0.0)
	_rod_mesh.add_child(_rod_tip)


func _build_line() -> void:
	_line_node = FISHING_LINE_SCENE.instantiate() as FishingLine
	add_child(_line_node)


func _build_bobber() -> void:
	_bobber_node = FISHING_BOBBER_SCENE.instantiate() as FishingBobber
	add_child(_bobber_node)


func _build_hook() -> void:
	_hook_node = FISHING_HOOK_SCENE.instantiate() as FishingHook
	add_child(_hook_node)


func _build_animations() -> void:
	_anim_player = AnimationPlayer.new()
	_anim_player.name = "RodAnimationPlayer"
	add_child(_anim_player)


func _update_line() -> void:
	if _rod_tip == null or _bobber_node == null or _line_node == null:
		return
	_line_node.update_endpoints(_rod_tip.global_position, _bobber_node.get_world_position())
