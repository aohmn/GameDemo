extends Node3D

const SEGMENTS: int = 60
const TERRAIN_MATERIAL: StandardMaterial3D = preload("res://modules/base/presentation/terrain/island_terrain_material.tres")
const PLATEAU_HEIGHT: float = -3.35

func _ready() -> void:
	_build_island_mesh()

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
	var walkable_faces: PackedVector3Array = PackedVector3Array()
	var rings: Array[PackedVector3Array] = []
	var radii: Array[float] = [12.4, 14.0, 16.0, 18.2, 20.4, 22.8, 25.0, 27.2]
	var heights: Array[float] = [PLATEAU_HEIGHT, -3.45, -3.65, -3.90, -4.15, -4.45, -4.95, -5.65]
	var amplitudes: Array[float] = [0.03, 0.07, 0.11, 0.14, 0.16, 0.17, 0.14, 0.11]
	for ring_index in range(radii.size()):
		var ring: PackedVector3Array = PackedVector3Array()
		for point_index in range(SEGMENTS):
			var angle: float = TAU * float(point_index) / float(SEGMENTS)
			var shape: float = _coast_shape(angle, ring_index, amplitudes[ring_index])
			var radius: float = radii[ring_index] * (1.0 + shape)
			if ring_index == 0:
				radius = maxf(radius, 12.25)
			var x_scale: float = 1.22 + sin(angle * 2.0 + 0.7) * 0.08
			var z_scale: float = 0.88 + cos(angle * 3.0 - 0.5) * 0.06
			var y: float = heights[ring_index]
			if ring_index > 0:
				y += sin(angle * 3.0 + float(ring_index) * 1.1) * 0.035
				y += cos(angle * 6.0 - float(ring_index)) * 0.025
			ring.append(Vector3(cos(angle) * radius * x_scale, y, sin(angle) * radius * z_scale))
		rings.append(ring)
	var center: Vector3 = Vector3(0.0, PLATEAU_HEIGHT, 0.0)
	var grass: Color = Color(0.28, 0.48, 0.22)
	for point_index in range(SEGMENTS):
		var next_index: int = (point_index + 1) % SEGMENTS
		var grass_tint: float = 0.94 + 0.06 * absf(sin(float(point_index) * 1.7))
		var face_grass: Color = grass * grass_tint
		_add_triangle(center, rings[0][next_index], rings[0][point_index], face_grass, face_grass, face_grass, vertices, normals, colors)
		_append_upward_face(walkable_faces, center, rings[0][next_index], rings[0][point_index])
	var band_colors: Array[Color] = [
		Color(0.45, 0.52, 0.28),
		Color(0.80, 0.71, 0.49),
		Color(0.86, 0.77, 0.55),
		Color(0.66, 0.57, 0.41),
		Color(0.46, 0.53, 0.44),
		Color(0.24, 0.36, 0.37),
		Color(0.14, 0.25, 0.28)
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
			if band_index < 4:
				_append_upward_face(walkable_faces, upper_a, upper_b, lower_a)
				_append_upward_face(walkable_faces, upper_b, lower_b, lower_a)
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
	_build_walkable_collision(walkable_faces)
	_build_shore_boundary(rings[4])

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

func _append_upward_face(faces: PackedVector3Array, a: Vector3, b: Vector3, c: Vector3) -> void:
	if (c - a).cross(b - a).y >= 0.0:
		faces.append_array([a, b, c])
	else:
		faces.append_array([a, c, b])

func _build_walkable_collision(faces: PackedVector3Array) -> void:
	var body: StaticBody3D = StaticBody3D.new()
	body.name = "WalkableTerrainBody"
	var shape: ConcavePolygonShape3D = ConcavePolygonShape3D.new()
	shape.backface_collision = true
	shape.set_faces(faces)
	var col: CollisionShape3D = CollisionShape3D.new()
	col.shape = shape
	body.add_child(col)
	add_child(body)

func _build_shore_boundary(shore_ring: PackedVector3Array) -> void:
	var boundary: StaticBody3D = StaticBody3D.new()
	boundary.name = "ShoreBoundary"
	add_child(boundary)
	var count: int = shore_ring.size()
	for i in range(count):
		var a: Vector3 = shore_ring[i]
		var b: Vector3 = shore_ring[(i + 1) % count]
		var mid: Vector3 = (a + b) * 0.5
		if mid.x > 0.0 and absf(mid.z) < 2.8:
			continue
		if mid.z > 0.0 and absf(mid.x) < 4.2:
			continue
		var seg_len: float = Vector2(b.x - a.x, b.z - a.z).length() + 0.4
		var wall_shape: BoxShape3D = BoxShape3D.new()
		wall_shape.size = Vector3(1.0, 4.0, seg_len)
		var col: CollisionShape3D = CollisionShape3D.new()
		col.shape = wall_shape
		col.position = Vector3(mid.x, mid.y + 1.5, mid.z)
		col.rotation.y = -atan2(b.z - a.z, b.x - a.x) + PI * 0.5
		boundary.add_child(col)
