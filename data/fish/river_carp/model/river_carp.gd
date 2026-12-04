extends Node3D

const FISH_SHADER: Shader = preload("res://data/fish/river_carp/model/river_carp.gdshader")
const RANK_COLORS: Array[Color] = [
	Color(0.72, 0.42, 0.16),
	Color(0.48, 0.62, 0.28),
	Color(0.22, 0.58, 0.48),
	Color(0.24, 0.48, 0.78),
	Color(0.62, 0.32, 0.82)
]

var _fish_parts: Array[MeshInstance3D] = []
var _rank_order: int = 0
var _is_boss: bool = false

func _ready() -> void:
	_build_model()
	_apply_rank_style()

func set_rank_style(rank_order: int, is_boss: bool) -> void:
	_rank_order = rank_order
	_is_boss = is_boss
	if not _fish_parts.is_empty():
		_apply_rank_style()

func _apply_rank_style() -> void:
	var color_index: int = clampi(_rank_order, 0, RANK_COLORS.size() - 1)
	var body_color: Color = Color(0.82, 0.48, 0.16) if _is_boss else RANK_COLORS[color_index]
	var accent_color: Color = body_color.lightened(0.28)
	var glow_color: Color = Color(0.3, 0.75, 1.0) if _is_boss else body_color
	for part: MeshInstance3D in _fish_parts:
		var material: ShaderMaterial = part.material_override as ShaderMaterial
		if material == null:
			continue
		material.set_shader_parameter("base_color", body_color)
		material.set_shader_parameter("accent_color", accent_color)
		material.set_shader_parameter("glow_color", glow_color)
		material.set_shader_parameter("glow_strength", 0.75 if _is_boss else 0.0)

func _build_model() -> void:
	var body_mesh: SphereMesh = SphereMesh.new()
	body_mesh.radius = 0.34
	body_mesh.height = 0.9
	body_mesh.radial_segments = 12
	body_mesh.rings = 6
	_add_fish_part(body_mesh, Vector3(0.0, 0.0, 0.0), Vector3(0.82, 0.78, 1.45))

	var head_mesh: SphereMesh = SphereMesh.new()
	head_mesh.radius = 0.24
	head_mesh.height = 0.48
	head_mesh.radial_segments = 10
	head_mesh.rings = 5
	_add_fish_part(head_mesh, Vector3(0.0, -0.015, -0.48), Vector3(0.9, 0.78, 0.9))

	var tail_mesh: SphereMesh = SphereMesh.new()
	tail_mesh.radius = 0.22
	tail_mesh.height = 0.58
	tail_mesh.radial_segments = 8
	tail_mesh.rings = 4
	_add_fish_part(tail_mesh, Vector3(0.0, 0.0, 0.82), Vector3(0.18, 0.95, 1.0))

	var fin_mesh: SphereMesh = SphereMesh.new()
	fin_mesh.radius = 0.2
	fin_mesh.height = 0.48
	fin_mesh.radial_segments = 7
	fin_mesh.rings = 3
	_add_fish_part(fin_mesh, Vector3(0.0, 0.29, 0.12), Vector3(0.24, 0.22, 1.0))
	_add_fish_part(fin_mesh, Vector3(-0.27, -0.08, -0.08), Vector3(0.18, 0.12, 0.75), Vector3(0.0, 0.0, 0.55))
	_add_fish_part(fin_mesh, Vector3(0.27, -0.08, -0.08), Vector3(0.18, 0.12, 0.75), Vector3(0.0, 0.0, -0.55))
	_add_fish_part(fin_mesh, Vector3(0.0, -0.28, 0.35), Vector3(0.2, 0.12, 0.55))

	var eye_mesh: SphereMesh = SphereMesh.new()
	eye_mesh.radius = 0.045
	eye_mesh.height = 0.09
	_add_eye(eye_mesh, Vector3(-0.19, 0.075, -0.61))
	_add_eye(eye_mesh, Vector3(0.19, 0.075, -0.61))

func _add_fish_part(mesh: PrimitiveMesh, part_position: Vector3, part_scale: Vector3, part_rotation: Vector3 = Vector3.ZERO) -> void:
	var part: MeshInstance3D = MeshInstance3D.new()
	part.mesh = mesh
	part.position = part_position
	part.scale = part_scale
	part.rotation = part_rotation
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = FISH_SHADER
	part.material_override = material
	add_child(part)
	_fish_parts.append(part)

func _add_eye(mesh: SphereMesh, eye_position: Vector3) -> void:
	var eye: MeshInstance3D = MeshInstance3D.new()
	eye.mesh = mesh
	eye.position = eye_position
	var eye_material: StandardMaterial3D = StandardMaterial3D.new()
	eye_material.albedo_color = Color(0.025, 0.018, 0.012)
	eye_material.roughness = 0.2
	eye.material_override = eye_material
	add_child(eye)
