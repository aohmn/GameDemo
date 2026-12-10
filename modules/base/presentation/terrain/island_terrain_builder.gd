extends Node3D

const SEGMENTS: int = 48
const TERRAIN_MATERIAL: StandardMaterial3D = preload("res://modules/base/presentation/terrain/island_terrain_material.tres")

func _ready() -> void:
	_build_island_mesh()

func _build_island_mesh() -> void:
	var vertices: PackedVector3Array = PackedVector3Array()
	var normals: PackedVector3Array = PackedVector3Array()
	var colors: PackedColorArray = PackedColorArray()
	var rings: Array[PackedVector3Array] = []
	var radii: Array[float] = [11.9, 12.8, 14.1, 15.4, 16.5, 17.6, 19.0, 20.2]
	var heights: Array[float] = [3.82, 3.62, 2.9, 1.65, 0.65, 0.0, -2.2, -4.45]
	var amplitudes: Array[float] = [0.018, 0.045, 0.075, 0.105, 0.095, 0.075, 0.055, 0.035]
	for ring_index in range(radii.size()):
		var ring: PackedVector3Array = PackedVector3Array()
		for point_index in range(SEGMENTS):
			var angle: float = TAU * float(point_index) / float(SEGMENTS)
			var amplitude: float = amplitudes[ring_index]
			var shape: float = sin(angle * 2.0 + 0.6) * amplitude
			shape += cos(angle * 5.0 - 0.8 + float(ring_index) * 0.3) * amplitude * 0.52
			shape += sin(angle * 9.0 + float(ring_index)) * amplitude * 0.2
			var radius: float = radii[ring_index] * (1.0 + shape)
			var x_scale: float = 1.0 + sin(angle * 2.0 + 0.9) * 0.035
			var z_scale: float = 1.0 + cos(angle * 3.0 - 0.4) * 0.025
			var y: float = heights[ring_index]
			if ring_index > 0:
				y += sin(angle * 3.0 + float(ring_index) * 1.2) * (0.08 + float(ring_index) * 0.045)
				y += cos(angle * 7.0 - float(ring_index)) * 0.055
			ring.append(Vector3(cos(angle) * radius * x_scale, y, sin(angle) * radius * z_scale))
		rings.append(ring)
	var center: Vector3 = Vector3(0.0, 3.82, 0.0)
	var grass: Color = Color(0.25, 0.43, 0.20)
	for point_index in range(SEGMENTS):
		var next_index: int = (point_index + 1) % SEGMENTS
		_add_triangle(center, rings[0][next_index], rings[0][point_index], grass, grass, grass, vertices, normals, colors)
	var band_colors: Array[Color] = [
		Color(0.31, 0.46, 0.22),
		Color(0.48, 0.34, 0.20),
		Color(0.59, 0.43, 0.26),
		Color(0.78, 0.67, 0.47),
		Color(0.67, 0.61, 0.46),
		Color(0.36, 0.38, 0.34),
		Color(0.15, 0.25, 0.27)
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
	vertices.append(b)
	vertices.append(c)
	normals.append(normal)
	normals.append(normal)
	normals.append(normal)
	colors.append(color_a)
	colors.append(color_b)
	colors.append(color_c)
