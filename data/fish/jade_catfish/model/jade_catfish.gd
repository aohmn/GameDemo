extends Node3D

const FISH_SHADER: Shader = preload("res://data/fish/jade_catfish/model/jade_catfish.gdshader")
const BODY_COLORS: Array[Color] = [
	Color(0.1, 0.32, 0.2), Color(0.11, 0.4, 0.25),
	Color(0.13, 0.49, 0.3), Color(0.18, 0.59, 0.37),
	Color(0.24, 0.72, 0.46)
]
const ACCENT_COLORS: Array[Color] = [
	Color(0.3, 0.68, 0.42), Color(0.34, 0.74, 0.46),
	Color(0.4, 0.82, 0.52), Color(0.5, 0.9, 0.6),
	Color(0.62, 1.0, 0.7)
]
const FIN_COLORS: Array[Color] = [
	Color(0.055, 0.2, 0.13), Color(0.07, 0.25, 0.16),
	Color(0.08, 0.31, 0.19), Color(0.1, 0.38, 0.23),
	Color(0.15, 0.48, 0.3)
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
	fish_instance.name = "JadeCatfishMesh"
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
	_material.set_shader_parameter("rim_color", ACCENT_COLORS[index])
	_material.set_shader_parameter("glow_color", ACCENT_COLORS[index])
	_material.set_shader_parameter("rim_strength", 0.3 + float(index) * 0.12)
	_material.set_shader_parameter("emission_strength", EMISSION_LEVELS[index])
	_material.set_shader_parameter("boss_pulse", 1.0 if _is_boss else 0.0)


func _build_geometry(surface: SurfaceTool) -> void:
	_add_ellipsoid(surface, Vector3(0.0, 0.0, 0.06), Vector3(0.22, 0.19, 0.76), 0.0, 8, 4)
	_add_ellipsoid(surface, Vector3(0.0, 0.0, -0.58), Vector3(0.27, 0.105, 0.2), 0.0, 8, 4)
	_add_ellipsoid(surface, Vector3(-0.225, 0.035, -0.65), Vector3(0.035, 0.035, 0.035), 0.9, 6, 1)
	_add_ellipsoid(surface, Vector3(0.225, 0.035, -0.65), Vector3(0.035, 0.035, 0.035), 0.9, 6, 1)
	_add_fin(surface, Vector3(0.0, 0.0, 0.68), Vector3(-0.07, 0.24, 1.02), Vector3(0.0, 0.08, 0.86), 0.25)
	_add_fin(surface, Vector3(0.0, 0.0, 0.68), Vector3(0.07, -0.24, 1.02), Vector3(0.0, -0.08, 0.86), 0.25)
	_add_fin(surface, Vector3(0.0, 0.17, -0.02), Vector3(0.0, 0.32, 0.36), Vector3(0.0, 0.18, 0.2), 0.25)
	_add_fin(surface, Vector3(-0.18, -0.04, -0.18), Vector3(-0.4, -0.16, 0.1), Vector3(-0.2, -0.11, 0.06), 0.25)
	_add_fin(surface, Vector3(0.18, -0.04, -0.18), Vector3(0.4, -0.16, 0.1), Vector3(0.2, -0.11, 0.06), 0.25)
	_add_fin(surface, Vector3(0.0, -0.17, 0.38), Vector3(0.0, -0.27, 0.64), Vector3(0.0, -0.18, 0.53), 0.25)
	_add_barbel(surface, Vector3(-0.16, -0.04, -0.68), Vector3(-0.36, -0.15, -0.98), 0.014)
	_add_barbel(surface, Vector3(0.16, -0.04, -0.68), Vector3(0.36, -0.15, -0.98), 0.014)
	_add_barbel(surface, Vector3(-0.12, -0.075, -0.66), Vector3(-0.23, -0.2, -0.94), 0.01)
	_add_barbel(surface, Vector3(0.12, -0.075, -0.66), Vector3(0.23, -0.2, -0.94), 0.01)


func _add_barbel(surface: SurfaceTool, start: Vector3, finish: Vector3, radius: float) -> void:
	var direction: Vector3 = (finish - start).normalized()
	var axis_a: Vector3 = direction.cross(Vector3.UP).normalized()
	var axis_b: Vector3 = direction.cross(axis_a).normalized()
	for section: int in range(2):
		var t0: float = float(section) * 0.5
		var t1: float = float(section + 1) * 0.5
		var center_a: Vector3 = start.lerp(finish, t0)
		var center_b: Vector3 = start.lerp(finish, t1)
		var radius_a: float = radius * lerpf(1.0, 0.35, t0)
		var radius_b: float = radius * lerpf(1.0, 0.35, t1)
		for side: int in range(4):
			var next_side: int = (side + 1) % 4
			var p0: Vector3 = _tube_point(center_a, axis_a, axis_b, radius_a, side)
			var p1: Vector3 = _tube_point(center_a, axis_a, axis_b, radius_a, next_side)
			var p2: Vector3 = _tube_point(center_b, axis_a, axis_b, radius_b, next_side)
			var p3: Vector3 = _tube_point(center_b, axis_a, axis_b, radius_b, side)
			_triangle(surface, p0, p1, p2, 0.55)
			_triangle(surface, p0, p2, p3, 0.55)


func _tube_point(center: Vector3, axis_a: Vector3, axis_b: Vector3, radius: float, side: int) -> Vector3:
	var angle: float = TAU * float(side) / 4.0
	return center + (axis_a * cos(angle) + axis_b * sin(angle)) * radius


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
	surface.set_uv(Vector2(point.x * 2.5 + 0.5, point.z * 1.4 + 0.5))
	surface.add_vertex(point)
