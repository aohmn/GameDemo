extends Node3D

const SEGMENTS: int = 64
const RADII: Array[float] = [18.5, 24.0, 32.0, 44.0, 62.0, 92.0]
const DEPTHS: Array[float] = [-4.45, -4.85, -5.65, -7.10, -9.80, -14.2]
const COLORS: Array[Color] = [
	Color(0.78, 0.69, 0.48),
	Color(0.56, 0.60, 0.46),
	Color(0.28, 0.44, 0.40),
	Color(0.12, 0.26, 0.32),
	Color(0.06, 0.16, 0.24)
]

const FISH_SHADOWS_SCRIPT: Script = preload("res://modules/base/presentation/terrain/seabed_fish_shadows.gd")

func _ready() -> void:
	_build_seabed()
	_build_underwater_details()
	_build_shore_trees()
	var shadows := Node3D.new()
	shadows.name = "SeabedFishShadows"
	shadows.set_script(FISH_SHADOWS_SCRIPT)
	add_child(shadows)

func _build_seabed() -> void:
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var rings: Array[PackedVector3Array] = []
	for ring_index in range(RADII.size()):
		var ring := PackedVector3Array()
		for i in range(SEGMENTS):
			var angle := TAU * float(i) / float(SEGMENTS)
			var wave := sin(angle * 3.0 + float(ring_index)) * 0.035
			wave += cos(angle * 7.0 - float(ring_index)) * 0.018
			var radius := RADII[ring_index] * (1.0 + wave)
			var ripple := sin(radius * 1.3 + angle * 3.0) * (0.06 if ring_index < 3 else 0.12)
			var depth := DEPTHS[ring_index] + ripple + sin(angle * 4.0 + float(ring_index)) * 0.08
			ring.append(Vector3(cos(angle) * radius, depth, sin(angle) * radius))
		rings.append(ring)
	for band in range(rings.size() - 1):
		for i in range(SEGMENTS):
			var j := (i + 1) % SEGMENTS
			var color := COLORS[band] * (0.9 + 0.1 * absf(sin(float(i) * 1.7)))
			_add_face(rings[band][i], rings[band + 1][i], rings[band][j], color, vertices, normals, colors)
			_add_face(rings[band][j], rings[band + 1][i], rings[band + 1][j], color, vertices, normals, colors)
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var floor := MeshInstance3D.new()
	floor.name = "ShallowToDeepSeabed"
	floor.mesh = mesh
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.roughness = 1.0
	floor.material_override = material
	add_child(floor)

func _add_face(a: Vector3, b: Vector3, c: Vector3, color: Color, vertices: PackedVector3Array, normals: PackedVector3Array, colors: PackedColorArray) -> void:
	var normal := (c - a).cross(b - a).normalized()
	vertices.append(a)
	vertices.append(c)
	vertices.append(b)
	normals.append(normal)
	normals.append(normal)
	normals.append(normal)
	colors.append(color)
	colors.append(color)
	colors.append(color)

func _build_underwater_details() -> void:
	var rocks := SphereMesh.new()
	rocks.radius = 0.42
	rocks.height = 0.58
	rocks.radial_segments = 6
	rocks.rings = 3
	var rock_material := StandardMaterial3D.new()
	rock_material.albedo_color = Color(0.36, 0.48, 0.43)
	rock_material.roughness = 1.0
	for i in range(22):
		var angle := float(i) * 2.399
		var radius := 21.0 + float((i * 7) % 17)
		var rock := MeshInstance3D.new()
		rock.mesh = rocks
		rock.material_override = rock_material
		rock.position = Vector3(cos(angle) * radius, _floor_depth(radius) + 0.18, sin(angle) * radius)
		rock.scale = Vector3(0.65 + float(i % 4) * 0.22, 0.55 + float(i % 3) * 0.18, 0.7 + float(i % 5) * 0.15)
		add_child(rock)
	var plant_material := StandardMaterial3D.new()
	plant_material.albedo_color = Color(0.22, 0.55, 0.39)
	plant_material.roughness = 0.9
	for i in range(28):
		var angle := float(i) * 2.17
		var radius := 19.5 + float((i * 11) % 18)
		var plant := MeshInstance3D.new()
		var blade := PrismMesh.new()
		blade.size = Vector3(0.16, 0.75 + float(i % 4) * 0.16, 0.12)
		plant.mesh = blade
		plant.material_override = plant_material
		plant.position = Vector3(cos(angle) * radius, _floor_depth(radius) + 0.35, sin(angle) * radius)
		plant.rotation.y = angle
		add_child(plant)

func _floor_depth(radius: float) -> float:
	return -4.48 - maxf(0.0, radius - 17.8) * 0.105

func _build_shore_trees() -> void:
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.15
	trunk_mesh.bottom_radius = 0.26
	trunk_mesh.height = 2.1
	trunk_mesh.radial_segments = 6
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 0.88
	crown_mesh.height = 0.94
	crown_mesh.radial_segments = 7
	crown_mesh.rings = 4
	var trunk_mat := StandardMaterial3D.new()
	trunk_mat.albedo_color = Color(0.34, 0.23, 0.14)
	var leaf_mat := StandardMaterial3D.new()
	leaf_mat.albedo_color = Color(0.22, 0.44, 0.19)
	var tree_angles: Array[float] = [2.25, 3.65, 5.15]
	for i in range(tree_angles.size()):
		var angle := tree_angles[i]
		var tree := Node3D.new()
		tree.position = Vector3(cos(angle) * 10.6, -3.35, sin(angle) * 10.6)
		var trunk := MeshInstance3D.new()
		trunk.mesh = trunk_mesh
		trunk.material_override = trunk_mat
		trunk.position.y = 1.05
		tree.add_child(trunk)
		for lobe in range(3):
			var crown := MeshInstance3D.new()
			crown.mesh = crown_mesh
			crown.material_override = leaf_mat
			var offset := Vector3(cos(float(lobe) * TAU / 3.0) * 0.48, 2.0 + float(lobe % 2) * 0.16, sin(float(lobe) * TAU / 3.0) * 0.48)
			crown.position = offset
			tree.add_child(crown)
		add_child(tree)
