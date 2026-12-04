extends Node3D

const FISH_SHADER: Shader = preload("res://data/fish/silver_minnow/model/silver_minnow.gdshader")
const BODY_COLORS: Array[Color] = [
	Color(0.48, 0.58, 0.64), Color(0.58, 0.68, 0.73),
	Color(0.68, 0.77, 0.82), Color(0.78, 0.86, 0.91),
	Color(0.62, 0.78, 0.9)
]
const ACCENT_COLORS: Array[Color] = [
	Color(0.72, 0.82, 0.86), Color(0.78, 0.88, 0.92),
	Color(0.84, 0.92, 0.96), Color(0.9, 0.96, 1.0),
	Color(0.72, 0.9, 1.0)
]
const FIN_COLORS: Array[Color] = [
	Color(0.25, 0.42, 0.52), Color(0.3, 0.5, 0.6),
	Color(0.36, 0.58, 0.68), Color(0.44, 0.68, 0.78),
	Color(0.34, 0.58, 0.78)
]
const EMISSION_LEVELS: Array[float] = [0.0, 0.0, 0.1, 0.4, 1.0]

var _rank_order: int = 0
var _is_boss: bool = false
var _material: ShaderMaterial


func _ready() -> void:
	var surface: SurfaceTool = SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	_build_geometry(surface)
	surface.generate_normals()
	var fish_mesh: ArrayMesh = surface.commit()
	var fish_instance: MeshInstance3D = MeshInstance3D.new()
	fish_instance.name = "SilverMinnowMesh"
	fish_instance.mesh = fish_mesh
	_material = ShaderMaterial.new()
	_material.shader = FISH_SHADER
	fish_instance.material_override = _material
	add_child(fish_instance)
	_apply_rank_style()


func set_rank_style(rank_order: int, is_boss: bool) -> void:
	_rank_order = clampi(rank_order, 0, 4)
	_is_boss = is_boss
	if _material != null:
		_apply_rank_style()


func _apply_rank_style() -> void:
	var index: int = clampi(_rank_order, 0, 4)
	_material.set_shader_parameter("base_color", BODY_COLORS[index])
	_material.set_shader_parameter("accent_color", ACCENT_COLORS[index])
	_material.set_shader_parameter("fin_color", FIN_COLORS[index])
	_material.set_shader_parameter("glow_color", ACCENT_COLORS[index])
	_material.set_shader_parameter("emission_strength", EMISSION_LEVELS[index])
	_material.set_shader_parameter("boss_pulse", 1.0 if _is_boss else 0.0)


func _build_geometry(surface: SurfaceTool) -> void:
	_add_ellipsoid(surface, Vector3(0.0, 0.0, 0.0), Vector3(0.145, 0.15, 0.62), 0.0, 8, 4)
	_add_ellipsoid(surface, Vector3(0.0, 0.0, -0.47), Vector3(0.125, 0.12, 0.2), 0.0, 8, 3)
	_add_ellipsoid(surface, Vector3(-0.105, 0.065, -0.57), Vector3(0.032, 0.032, 0.032), 0.9, 6, 1)
	_add_ellipsoid(surface, Vector3(0.105, 0.065, -0.57), Vector3(0.032, 0.032, 0.032), 0.9, 6, 1)
	_add_fin(surface, Vector3(0.0, 0.0, 0.48), Vector3(-0.035, 0.22, 0.82), Vector3(0.0, 0.06, 0.72), 0.25)
	_add_fin(surface, Vector3(0.0, 0.0, 0.48), Vector3(0.035, -0.22, 0.82), Vector3(0.0, -0.06, 0.72), 0.25)
	_add_fin(surface, Vector3(0.0, 0.12, 0.0), Vector3(0.0, 0.27, 0.32), Vector3(0.0, 0.13, 0.22), 0.25)
	_add_fin(surface, Vector3(-0.09, -0.02, -0.08), Vector3(-0.28, -0.12, 0.18), Vector3(-0.12, -0.09, 0.12), 0.25)
	_add_fin(surface, Vector3(0.09, -0.02, -0.08), Vector3(0.28, -0.12, 0.18), Vector3(0.12, -0.09, 0.12), 0.25)
	_add_fin(surface, Vector3(0.0, -0.12, 0.28), Vector3(0.0, -0.22, 0.52), Vector3(0.0, -0.13, 0.42), 0.25)
	_add_fin(surface, Vector3(-0.125, 0.015, -0.28), Vector3(-0.12, 0.035, 0.34), Vector3(-0.135, 0.045, 0.34), 0.55)
	_add_fin(surface, Vector3(-0.125, 0.015, -0.28), Vector3(-0.135, 0.045, 0.34), Vector3(-0.14, 0.025, -0.28), 0.55)


func _add_ellipsoid(surface: SurfaceTool, center: Vector3, radii: Vector3, part: float, segments: int, rings: int) -> void:
	var bottom: Vector3 = center + Vector3.DOWN * radii.y
	var top: Vector3 = center + Vector3.UP * radii.y
	for segment: int in range(segments):
		var next_segment: int = (segment + 1) % segments
		var lower_a: Vector3 = _ellipsoid_point(center, radii, 0, segment, rings, segments)
		var lower_b: Vector3 = _ellipsoid_point(center, radii, 0, next_segment, rings, segments)
		_triangle(surface, bottom, lower_a, lower_b, part)
	for ring: int in range(rings - 1):
		for segment: int in range(segments):
			var next_segment: int = (segment + 1) % segments
			var p00: Vector3 = _ellipsoid_point(center, radii, ring, segment, rings, segments)
			var p01: Vector3 = _ellipsoid_point(center, radii, ring, next_segment, rings, segments)
			var p10: Vector3 = _ellipsoid_point(center, radii, ring + 1, segment, rings, segments)
			var p11: Vector3 = _ellipsoid_point(center, radii, ring + 1, next_segment, rings, segments)
			_triangle(surface, p00, p10, p11, part)
			_triangle(surface, p00, p11, p01, part)
	for segment: int in range(segments):
		var next_segment: int = (segment + 1) % segments
		var upper_a: Vector3 = _ellipsoid_point(center, radii, rings - 1, next_segment, rings, segments)
		var upper_b: Vector3 = _ellipsoid_point(center, radii, rings - 1, segment, rings, segments)
		_triangle(surface, top, upper_a, upper_b, part)


func _ellipsoid_point(center: Vector3, radii: Vector3, ring: int, segment: int, rings: int, segments: int) -> Vector3:
	var latitude: float = -PI * 0.5 + PI * float(ring + 1) / float(rings + 1)
	var longitude: float = TAU * float(segment) / float(segments)
	return center + Vector3(cos(latitude) * cos(longitude) * radii.x, sin(latitude) * radii.y, cos(latitude) * sin(longitude) * radii.z)


func _add_fin(surface: SurfaceTool, root: Vector3, tip: Vector3, outer: Vector3, part: float) -> void:
	_triangle(surface, root, tip, outer, part)
	_triangle(surface, outer, tip, root, part)


func _triangle(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, part: float) -> void:
	_add_vertex(surface, a, part)
	_add_vertex(surface, b, part)
	_add_vertex(surface, c, part)


func _add_vertex(surface: SurfaceTool, point: Vector3, part: float) -> void:
	surface.set_color(Color(part, 0.0, 0.0, 1.0))
	surface.set_uv(Vector2(point.x * 3.0 + 0.5, point.z * 1.5 + 0.5))
	surface.add_vertex(point)
