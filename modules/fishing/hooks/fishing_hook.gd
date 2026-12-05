class_name FishingHook
extends Node3D

var hook_id: StringName = &"hook_iron"
var max_durability: float = 100.0
var durability: float = 100.0
var hooking_strength: float = 1.0

var _mesh_instance: MeshInstance3D
var _material: StandardMaterial3D


func _ready() -> void:
	_build_model()
	set_active(false)


func configure(id: StringName, data: HookData) -> void:
	var part_changed: bool = hook_id != id
	hook_id = id
	if data == null:
		return
	max_durability = data.max_durability
	if part_changed:
		durability = max_durability
	else:
		durability = clampf(durability, 0.0, max_durability)
	hooking_strength = data.hooking_strength
	if _material != null:
		_material.albedo_color = data.hook_color
	if _mesh_instance != null:
		_mesh_instance.scale = Vector3.ONE * data.hook_scale


func is_broken() -> bool:
	return durability <= 0.0


func is_usable() -> bool:
	return durability > 0.0


func consume_durability(amount: float) -> bool:
	durability = maxf(0.0, durability - maxf(0.0, amount))
	if is_broken():
		set_active(false)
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


func get_hooking_strength() -> float:
	return hooking_strength if is_usable() else 0.0


func set_active(active: bool) -> void:
	if _mesh_instance != null:
		_mesh_instance.visible = active and is_usable()


func set_world_position(pos: Vector3) -> void:
	if _mesh_instance != null:
		_mesh_instance.global_position = pos


func _build_model() -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.008
	mesh.bottom_radius = 0.002
	mesh.height = 0.06
	_material = StandardMaterial3D.new()
	_material.albedo_color = Color(0.75, 0.78, 0.82, 1.0)
	_material.metallic = 0.6
	_material.roughness = 0.3
	_mesh_instance = MeshInstance3D.new()
	_mesh_instance.name = "HookMesh"
	_mesh_instance.mesh = mesh
	_mesh_instance.material_override = _material
	_mesh_instance.top_level = true
	add_child(_mesh_instance)
