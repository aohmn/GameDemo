class_name FishingLine
extends Node3D

var line_id: StringName = &"line_hemp"
var max_durability: float = 100.0
var durability: float = 100.0
var strength: float = 10.0
var tension_resistance: float = 1.0
var current_tension: float = 0.0

var _mesh_instance: MeshInstance3D
var _material: StandardMaterial3D
var _mesh: CylinderMesh


func _ready() -> void:
	_build_model()
	set_active(false)


func configure(id: StringName, data: LineData) -> void:
	var part_changed: bool = line_id != id
	line_id = id
	if data == null:
		return
	max_durability = data.max_durability
	if part_changed:
		durability = max_durability
	else:
		durability = clampf(durability, 0.0, max_durability)
	strength = data.strength
	tension_resistance = data.tension_resistance
	if _material != null:
		_material.albedo_color = data.line_color
	if _mesh != null:
		_mesh.top_radius = data.line_thickness
		_mesh.bottom_radius = data.line_thickness


func is_broken() -> bool:
	return durability <= 0.0


func is_usable() -> bool:
	return durability > 0.0


func apply_tension(tension: float, delta: float) -> bool:
	current_tension = maxf(0.0, tension)
	if is_broken():
		return false
	if current_tension > strength:
		var excess: float = current_tension - strength
		var wear: float = (excess / maxf(tension_resistance, 0.1)) * delta
		consume_durability(wear)
	return is_usable()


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


func set_active(active: bool) -> void:
	if _mesh_instance != null:
		_mesh_instance.visible = active and is_usable()


func update_endpoints(start: Vector3, finish: Vector3) -> void:
	if _mesh_instance == null or not _mesh_instance.visible:
		return
	var difference: Vector3 = finish - start
	var distance: float = difference.length()
	if distance < 0.001:
		return
	_mesh_instance.global_position = (start + finish) * 0.5
	_mesh_instance.global_basis = Basis(Quaternion(Vector3.UP, difference / distance))
	_mesh_instance.scale = Vector3(1.0, distance, 1.0)


func _build_model() -> void:
	_mesh = CylinderMesh.new()
	_mesh.top_radius = 0.004
	_mesh.bottom_radius = 0.004
	_mesh.height = 1.0
	_material = StandardMaterial3D.new()
	_material.albedo_color = Color(0.88, 0.91, 0.86, 0.9)
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mesh_instance = MeshInstance3D.new()
	_mesh_instance.name = "LineMesh"
	_mesh_instance.mesh = _mesh
	_mesh_instance.material_override = _material
	_mesh_instance.top_level = true
	add_child(_mesh_instance)
