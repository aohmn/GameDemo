extends Node3D

const SEGMENTS: int = 60
const TERRAIN_MATERIAL: StandardMaterial3D = preload("res://modules/base/presentation/terrain/island_terrain_material.tres")
const PLATEAU_HEIGHT: float = 1.6

func _ready() -> void:
	_build_island_mesh()
	_build_shore_boundary()

func _coast_shape(angle: float, ring_index: int, amplitude: float) -> float:
	var phase: float = float(ring_index) * 0.22
	var shape: float = sin(angle * 2.0 + 0.55) * amplitude
	shape += cos(angle * 3.0 - 0.85 + phase) * amplitude * 0.62
	shape += sin(angle * 5.0 + 1.15 - phase) * amplitude * 0.36
	shape += cos(angle * 7.0 + phase * 1.4) * amplitude * 0.18
	return shape

func _build_island_mesh() -> void:
	var vertices: PackedVector3Array = PackedVector3Array()
	var normals: PackedVector3Array = PackedVector3Array()
	var colors: PackedColorArray = PackedColorArray()
	var rings: Array[PackedVector3Array] = []
	var radii: Array[float] = [12.5, 13.7, 15.2, 16.9, 19.6, 21.8, 23.8, 25.8]
	var heights: Array[float] = [PLATEAU_HEIGHT, 1.3, 0.45, -0.8, -2.85, -3.95, -4.85, -6.4]
	var amplitudes: Array[float] = [0.025, 0.065, 0.11, 0.145, 0.175, 0.19, 0.16, 0.12]
	for ring_index in range(radii.size()):
		var ring: PackedVector3Array = PackedVector3Array()
		for point_index in range(SEGMENTS):
			var angle: float = TAU * float(point_index) / float(SEGMENTS)
			var shape: float = _coast_shape(angle, ring_index, amplitudes[ring_index])
			var radius: float = radii[ring_index] * (1.0 + shape)
			if ring_index == 0:
				radius = maxf(radius, 12.25)
			var x_scale: float = 1.08 + sin(angle * 2.0 + 0.7) * 0.05
			var z_scale: float = 0.94 + cos(angle * 3.0 - 0.5) * 0.04
			var y: float = heights[ring_index]
			if ring_index > 0:
				y += sin(angle * 3.0 + float(ring_index) * 1.1) * (0.07 + float(ring_index) * 0.04)
				y += cos(angle * 6.0 - float(ring_index)) * 0.05
			ring.append(Vector3(cos(angle) * radius * x_scale, y, sin(angle) * radius * z_scale))
		rings.append(ring)
	var center: Vector3 = Vector3(0.0, PLATEAU_HEIGHT, 0.0)
	var grass: Color = Color(0.24, 0.45, 0.19)
	for point_index in range(SEGMENTS):
		var next_index: int = (point_index + 1) % SEGMENTS
		var grass_tint: float = 0.94 + 0.06 * absf(sin(float(point_index) * 1.7))
		var face_grass: Color = grass * grass_tint
		_add_triangle(center, rings[0][next_index], rings[0][point_index], face_grass, face_grass, face_grass, vertices, normals, colors)
	var band_colors: Array[Color] = [
		Color(0.32, 0.46, 0.21),
		Color(0.49, 0.36, 0.21),
		Color(0.56, 0.48, 0.34),
		Color(0.84, 0.74, 0.52),
		Color(0.64, 0.55, 0.39),
		Color(0.26, 0.34, 0.35),
		Color(0.13, 0.22, 0.25)
	]
	for band_index in range(rings.size() - 1):
		for point_index in range(SEGMENTS):
			var next_index: int = (point_index + 1) % SEGMENTS
			var upper_a: Vector3 = rings[band_index][point_index]
			var upper_b: Vector3 = rings[band_index][next_index]
			var lower_a: Vector3 = rings[band_index + 1][point_index]
			var lower_b: Vector3 = rings[band_index + 1][next_index]
			var tint: float = 0.86 + 0.14 * absf(sin(float(point_index) * 1.37 + float(band_index) * 0.8))
			var face_color: Color = band_colors[band_index] * tint
			_add_triangle(upper_a, upper_b, lower_a, face_color, face_color, face_color, vertices, normals, colors)
			_add_triangle(upper_b, lower_b, lower_a, face_color, face_color, face_color, vertices, normals, colors)
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	var terrain_mesh: ArrayMesh = ArrayMesh.new()
	terrain_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var terrain_instance: MeshInstance3D = MeshInstance3D.new()
	terrain_instance.name = "SculptedIslandTerrain"
	terrain_instance.mesh = terrain_mesh
	terrain_instance.material_override = TERRAIN_MATERIAL
	terrain_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(terrain_instance)

func _add_triangle(a: Vector3, b: Vector3, c: Vector3, color_a: Color, color_b: Color, color_c: Color, vertices: PackedVector3Array, normals: PackedVector3Array, colors: PackedColorArray) -> void:
	var normal: Vector3 = (b - a).cross(c - a).normalized()
	vertices.append(a)
	vertices.append(c)
	vertices.append(b)
	normals.append(normal)
	normals.append(normal)
	normals.append(normal)
	colors.append(color_a)
	colors.append(color_c)
	colors.append(color_b)

func _build_shore_boundary() -> void:
	var boundary: StaticBody3D = StaticBody3D.new()
	boundary.name = "ShoreBoundary"
	add_child(boundary)
	var wall_count: int = 24
	var radius: float = 12.45
	var wall_shape: BoxShape3D = BoxShape3D.new()
	wall_shape.size = Vector3(1.0, 4.0, 3.6)
	for i in range(wall_count):
		var angle: float = TAU * float(i) / float(wall_count)
		var pos: Vector3 = Vector3(cos(angle) * radius, PLATEAU_HEIGHT + 1.2, sin(angle) * radius)
		if pos.x > 0.0 and absf(pos.z) < 2.4:
			continue
		if pos.z > 0.0 and absf(pos.x) < 4.0:
			continue
		var col: CollisionShape3D = CollisionShape3D.new()
		col.shape = wall_shape
		col.position = pos
		col.rotation.y = -angle
		boundary.add_child(col)
