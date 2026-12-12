extends Node3D
class_name FishingSurfaceShadow

var _tail_pivot: Node3D
var _swim_clock: float = 0.0
var _has_position: bool = false


func _ready() -> void:
	_build()


func _build() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.012, 0.025, 0.035)
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_add_voxel(self, Vector3(0.20, 0.035, 0.20), Vector3(0.0, 0.0, 0.44), material)
	_add_voxel(self, Vector3(0.12, 0.035, 0.14), Vector3(0.0, 0.0, 0.56), material)
	_add_voxel(self, Vector3(0.28, 0.035, 0.52), Vector3(0.0, 0.0, 0.12), material)
	_add_voxel(self, Vector3(0.20, 0.035, 0.28), Vector3(0.0, 0.0, -0.22), material)
	_add_voxel(self, Vector3(0.28, 0.025, 0.18), Vector3(0.22, 0.0, 0.08), material)
	_add_voxel(self, Vector3(0.28, 0.025, 0.18), Vector3(-0.22, 0.0, 0.08), material)
	_tail_pivot = Node3D.new()
	_tail_pivot.position = Vector3(0.0, 0.0, -0.34)
	add_child(_tail_pivot)
	_add_voxel(_tail_pivot, Vector3(0.12, 0.035, 0.20), Vector3(0.0, 0.0, -0.10), material)
	_add_voxel(_tail_pivot, Vector3(0.10, 0.035, 0.20), Vector3(0.09, 0.0, -0.24), material)
	_add_voxel(_tail_pivot, Vector3(0.10, 0.035, 0.20), Vector3(-0.09, 0.0, -0.24), material)


func _add_voxel(parent: Node3D, size: Vector3, offset: Vector3, material: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.position = offset
	part.material_override = material
	parent.add_child(part)


func _process(delta: float) -> void:
	if not visible or _tail_pivot == null:
		return
	_swim_clock += delta
	_tail_pivot.rotation.y = sin(_swim_clock * 7.5) * 0.22


func set_species(fish_id: String) -> void:
	var length_scale: float = 1.0
	match fish_id:
		"anchovy":
			length_scale = 0.8
		"mackerel":
			length_scale = 1.45
		"grouper":
			length_scale = 2.1
	scale = Vector3(1.0, 1.0, length_scale)


func follow_position(target_position: Vector3) -> void:
	if _has_position:
		var dx: float = target_position.x - global_position.x
		var dz: float = target_position.z - global_position.z
		if dx * dx + dz * dz > 0.0004:
			rotation.y = lerp_angle(rotation.y, atan2(dx, dz), 0.18)
	_has_position = true
	global_position = Vector3(target_position.x, 0.035, target_position.z)
