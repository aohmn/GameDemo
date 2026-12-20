class_name BobberVisual
extends Node3D

var _bobber: MeshInstance3D
var _ripple: MeshInstance3D
var _line_instance: MeshInstance3D
var _line_mesh: ImmediateMesh
var _base_pos: Vector3 = Vector3.ZERO
var _bobbing_bite: bool = false
var _time: float = 0.0
var _active: bool = false


func _ready() -> void:
	_build_bobber()
	_build_ripple()
	_build_line()
	set_active(false)


func set_active(active: bool) -> void:
	_active = active
	visible = active
	if not active:
		_bobbing_bite = false
		_line_mesh.clear_surfaces()


func set_bobber_world_pos(pos: Vector3) -> void:
	_base_pos = pos
	_bobber.global_position = pos
	_ripple.global_position = Vector3(pos.x, pos.y + 0.02, pos.z)


func set_bite_telegraph(enabled: bool) -> void:
	_bobbing_bite = enabled
	_ripple.visible = enabled


func update_line(rod_tip_pos: Vector3, delta: float) -> void:
	if not _active:
		return
	_time += delta
	var bob_y: float = sin(_time * (18.0 if _bobbing_bite else 3.2)) * (0.14 if _bobbing_bite else 0.03)
	var cur_pos: Vector3 = _base_pos + Vector3(0.0, bob_y, 0.0)
	_bobber.global_position = cur_pos
	_ripple.global_position = Vector3(_base_pos.x, _base_pos.y + 0.02, _base_pos.z)
	if _bobbing_bite:
		var s: float = 0.8 + fmod(_time * 2.4, 1.0) * 1.4
		_ripple.scale = Vector3(s, 1.0, s)

	_line_mesh.clear_surfaces()
	_line_mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	_line_mesh.surface_add_vertex(rod_tip_pos)
	_line_mesh.surface_add_vertex(cur_pos)
	_line_mesh.surface_end()


func _build_bobber() -> void:
	_bobber = MeshInstance3D.new()
	var sphere: SphereMesh = SphereMesh.new()
	sphere.radius = 0.11
	sphere.height = 0.22
	sphere.radial_segments = 8
	sphere.rings = 4
	_bobber.mesh = sphere
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = Color(0.95, 0.28, 0.22, 1.0)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_bobber.material_override = mat
	add_child(_bobber)


func _build_ripple() -> void:
	_ripple = MeshInstance3D.new()
	var torus: TorusMesh = TorusMesh.new()
	torus.inner_radius = 0.22
	torus.outer_radius = 0.3
	torus.rings = 12
	torus.ring_segments = 6
	_ripple.mesh = torus
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = Color(0.851, 0.957, 0.961, 0.9)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_ripple.material_override = mat
	_ripple.visible = false
	add_child(_ripple)


func _build_line() -> void:
	_line_mesh = ImmediateMesh.new()
	_line_instance = MeshInstance3D.new()
	_line_instance.mesh = _line_mesh
	_line_instance.top_level = true
	var mat: StandardMaterial3D = StandardMaterial3D.new()
	mat.albedo_color = Color(0.96, 0.97, 1.0, 1.0)
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_line_instance.material_override = mat
	add_child(_line_instance)
