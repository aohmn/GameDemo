class_name MapBuilderPropsGeometry
extends RefCounted

const TREE_VARIANT_COUNT: int = 3
const ROCK_VARIANT_COUNT: int = 3
const TREE_MAX_TRIANGLES: int = 216
const ROCK_TRIANGLES: int = 80
const CANOPY_RADIAL_SEGMENTS: int = 8
const CANOPY_RINGS: int = 4

func tree_mesh(variant: int, meshes: Dictionary) -> ArrayMesh:
	var key := StringName("novice_tree_variant_%d" % variant)
	if meshes.has(key):
		return meshes[key] as ArrayMesh
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bark := Color(1.0, 1.0, 1.0, 0.0)
	_add_segment(surface, Vector3.ZERO, Vector3(0.0, 2.5, 0.0), 0.31, 0.105, 6, bark)
	_add_segment(surface, Vector3(0.0, 1.25, 0.0), Vector3(-0.48, 1.82, 0.12), 0.095, 0.035, 3, bark)
	_add_segment(surface, Vector3(0.0, 1.42, 0.0), Vector3(0.42, 1.95, -0.12), 0.085, 0.032, 3, bark)
	var centers: Array[Vector3] = []
	var radii: Array[Vector3] = []
	_add_canopy_layout(variant, centers, radii)
	for index: int in range(centers.size()):
		_add_blob(surface, centers[index], radii[index])
	surface.generate_normals()
	var mesh := surface.commit() as ArrayMesh
	meshes[key] = mesh
	return mesh

func rock_mesh(variant: int, meshes: Dictionary) -> ArrayMesh:
	var key := StringName("novice_rock_variant_%d" % variant)
	if meshes.has(key):
		return meshes[key] as ArrayMesh
	var vertices: Array[Vector3] = _icosahedron_vertices()
	var faces: Array[Vector3i] = _icosahedron_faces()
	var refined: Array[Vector3i] = []
	for face: Vector3i in faces:
		var a: Vector3 = (vertices[face.x] + vertices[face.y]).normalized()
		var b: Vector3 = (vertices[face.y] + vertices[face.z]).normalized()
		var c: Vector3 = (vertices[face.z] + vertices[face.x]).normalized()
		var offset: int = vertices.size()
		vertices.append_array([a, b, c])
		refined.append_array([Vector3i(face.x, offset, offset + 2), Vector3i(offset, face.y, offset + 1), Vector3i(offset + 2, offset + 1, face.z), Vector3i(offset, offset + 1, offset + 2)])
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for face: Vector3i in refined:
		var a := _displace_rock(vertices[face.x], variant)
		var b := _displace_rock(vertices[face.y], variant)
		var c := _displace_rock(vertices[face.z], variant)
		var normal := (b - a).cross(c - a).normalized()
		if normal.dot((a + b + c) / 3.0) < 0.0:
			var swap := b
			b = c
			c = swap
			normal = -normal
		var moss: float = smoothstep(0.22, 0.86, normal.y) * 0.52
		var tint := Color(0.69, 0.64, 0.55).lerp(Color(0.39, 0.49, 0.29), moss)
		_add_triangle(surface, a, b, c, tint)
	surface.generate_normals()
	var mesh := surface.commit() as ArrayMesh
	meshes[key] = mesh
	return mesh

func _add_canopy_layout(variant: int, centers: Array[Vector3], radii: Array[Vector3]) -> void:
	if variant == 0:
		centers.append_array([Vector3(0.0, 2.75, 0.0), Vector3(-0.48, 2.48, 0.08), Vector3(0.46, 2.5, -0.12), Vector3(0.0, 3.18, 0.36), Vector3(0.0, 3.28, -0.38)])
		radii.append_array([Vector3(0.78, 0.68, 0.76), Vector3(0.62, 0.55, 0.6), Vector3(0.64, 0.58, 0.62), Vector3(0.58, 0.55, 0.58), Vector3(0.56, 0.54, 0.58)])
	elif variant == 1:
		centers.append_array([Vector3(0.0, 2.7, 0.0), Vector3(0.08, 3.22, 0.0), Vector3(-0.04, 3.72, 0.05), Vector3(0.02, 4.18, -0.02)])
		radii.append_array([Vector3(0.54, 0.58, 0.52), Vector3(0.5, 0.58, 0.49), Vector3(0.43, 0.52, 0.44), Vector3(0.36, 0.43, 0.37)])
	else:
		centers.append_array([Vector3(0.0, 2.05, 0.0), Vector3(0.0, 2.55, 0.0), Vector3(0.0, 3.05, 0.0), Vector3(0.0, 3.55, 0.0), Vector3(0.0, 4.05, 0.0), Vector3(0.0, 4.48, 0.0)])
		radii.append_array([Vector3(0.78, 0.48, 0.78), Vector3(0.69, 0.46, 0.69), Vector3(0.59, 0.43, 0.59), Vector3(0.49, 0.4, 0.49), Vector3(0.39, 0.36, 0.39), Vector3(0.28, 0.32, 0.28)])

func _add_blob(surface: SurfaceTool, center: Vector3, radius: Vector3) -> void:
	var top := center + Vector3.UP * radius.y
	var bottom := center - Vector3.UP * radius.y
	var upper: Array[Vector3] = []
	var lower: Array[Vector3] = []
	for side: int in range(CANOPY_RADIAL_SEGMENTS):
		var angle: float = TAU * float(side) / float(CANOPY_RADIAL_SEGMENTS)
		var x: float = cos(angle) * 0.78
		var z: float = sin(angle) * 0.78
		upper.append(center + Vector3(x * radius.x, radius.y * 0.38, z * radius.z))
		lower.append(center + Vector3(x * radius.x, -radius.y * 0.38, z * radius.z))
	for side: int in range(CANOPY_RADIAL_SEGMENTS):
		var next: int = (side + 1) % CANOPY_RADIAL_SEGMENTS
		_add_leaf_triangle(surface, top, upper[next], upper[side])
		_add_leaf_triangle(surface, upper[side], lower[next], lower[side])
		_add_leaf_triangle(surface, upper[side], upper[next], lower[next])
		_add_leaf_triangle(surface, bottom, lower[side], lower[next])

func _add_segment(surface: SurfaceTool, start: Vector3, finish: Vector3, start_radius: float, end_radius: float, sides: int, color: Color) -> void:
	var axis := (finish - start).normalized()
	var tangent := axis.cross(Vector3.UP).normalized()
	if tangent.length_squared() < 0.01:
		tangent = Vector3.RIGHT
	var bitangent := axis.cross(tangent).normalized()
	for side: int in range(sides):
		var a0: float = TAU * float(side) / float(sides)
		var a1: float = TAU * float(side + 1) / float(sides)
		var radial0 := tangent * cos(a0) + bitangent * sin(a0)
		var radial1 := tangent * cos(a1) + bitangent * sin(a1)
		_add_triangle(surface, start + radial0 * start_radius, finish + radial1 * end_radius, finish + radial0 * end_radius, color)
		_add_triangle(surface, start + radial0 * start_radius, start + radial1 * start_radius, finish + radial1 * end_radius, color)

func _add_leaf_triangle(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3) -> void:
	_add_colored_triangle(surface, a, b, c, _leaf_color(a.y), _leaf_color(b.y), _leaf_color(c.y))

func _leaf_color(height: float) -> Color:
	var blend: float = smoothstep(1.8, 4.7, height)
	return Color(0.10, 0.24, 0.11, 1.0).lerp(Color(0.48, 0.68, 0.31, 1.0), blend)

func _add_triangle(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, color: Color) -> void:
	_add_colored_triangle(surface, a, b, c, color, color, color)

func _add_colored_triangle(surface: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, color_a: Color, color_b: Color, color_c: Color) -> void:
	surface.set_color(color_a)
	surface.add_vertex(a)
	surface.set_color(color_b)
	surface.add_vertex(b)
	surface.set_color(color_c)
	surface.add_vertex(c)

func _displace_rock(point: Vector3, variant: int) -> Vector3:
	var noise: float = sin(point.x * 5.1 + point.y * 3.7 + float(variant) * 1.9) * cos(point.z * 4.6 - point.y * 2.8 + float(variant) * 2.3)
	return point.normalized() * (1.0 + noise * (0.09 + float(variant) * 0.018))

func _icosahedron_vertices() -> Array[Vector3]:
	var t: float = (1.0 + sqrt(5.0)) * 0.5
	var values: Array[Vector3] = [Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), Vector3(1, -t, 0), Vector3(0, -1, t), Vector3(0, 1, t), Vector3(0, -1, -t), Vector3(0, 1, -t), Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1)]
	for index: int in range(values.size()):
		values[index] = values[index].normalized()
	return values

func _icosahedron_faces() -> Array[Vector3i]:
	var faces: Array[Vector3i] = [Vector3i(0, 11, 5), Vector3i(0, 5, 1), Vector3i(0, 1, 7), Vector3i(0, 7, 10), Vector3i(0, 10, 11), Vector3i(1, 5, 9), Vector3i(5, 11, 4), Vector3i(11, 10, 2), Vector3i(10, 7, 6), Vector3i(7, 1, 8), Vector3i(3, 9, 4), Vector3i(3, 4, 2), Vector3i(3, 2, 6), Vector3i(3, 6, 8), Vector3i(3, 8, 9), Vector3i(4, 9, 5), Vector3i(2, 4, 11), Vector3i(6, 2, 10), Vector3i(8, 6, 7), Vector3i(9, 8, 1)]
	return faces
