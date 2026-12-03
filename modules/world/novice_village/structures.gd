extends Node3D

func _ready() -> void:
	_build_dock()
	_build_pavilion()
	_build_path()

func _build_dock() -> void:
	var wood := _material(Color(0.31, 0.19, 0.11))
	var plank := BoxMesh.new()
	plank.size = Vector3(3.8, 0.18, 0.86)
	for index: int in range(15):
		var board := MeshInstance3D.new()
		board.mesh = plank
		board.material_override = wood
		board.position = Vector3(0.0, 0.12, 0.45 - float(index) * 0.96)
		add_child(board)
	var beam := BoxMesh.new()
	beam.size = Vector3(0.22, 0.22, 14.5)
	for side: float in [-1.0, 1.0]:
		var rail := MeshInstance3D.new()
		rail.mesh = beam
		rail.material_override = wood
		rail.position = Vector3(side * 1.72, 0.0, -6.25)
		add_child(rail)
	var post := CylinderMesh.new()
	post.height = 1.5
	post.top_radius = 0.13
	post.bottom_radius = 0.17
	for side: float in [-1.0, 1.0]:
		for z: float in [0.0, -6.5, -13.0]:
			var support := MeshInstance3D.new()
			support.mesh = post
			support.material_override = wood
			support.position = Vector3(side * 1.65, -0.48, z)
			add_child(support)

func _build_pavilion() -> void:
	var wood := _material(Color(0.29, 0.16, 0.09))
	var roof_material := _material(Color(0.12, 0.24, 0.27))
	var center := Vector3(23.0, 0.0, -4.0)
	var pillar := CylinderMesh.new()
	pillar.height = 3.0
	pillar.top_radius = 0.14
	pillar.bottom_radius = 0.2
	for x: float in [-2.35, 2.35]:
		for z: float in [-2.0, 2.0]:
			_add_mesh(pillar, wood, center + Vector3(x, 1.5, z))
	var beam := BoxMesh.new()
	beam.size = Vector3(5.3, 0.28, 0.28)
	_add_mesh(beam, wood, center + Vector3(0.0, 2.85, -2.0))
	_add_mesh(beam, wood, center + Vector3(0.0, 2.85, 2.0))
	beam.size = Vector3(0.28, 0.28, 4.0)
	_add_mesh(beam, wood, center + Vector3(-2.35, 2.85, 0.0))
	_add_mesh(beam, wood, center + Vector3(2.35, 2.85, 0.0))
	var roof := BoxMesh.new()
	roof.size = Vector3(3.25, 0.24, 5.8)
	_add_mesh(roof, roof_material, center + Vector3(-1.55, 3.35, 0.0), Vector3.ONE, 19.0)
	_add_mesh(roof, roof_material, center + Vector3(1.55, 3.35, 0.0), Vector3.ONE, -19.0)
	var ridge := BoxMesh.new()
	ridge.size = Vector3(0.28, 0.34, 6.0)
	_add_mesh(ridge, wood, center + Vector3(0.0, 3.92, 0.0))
	_add_lamp(center + Vector3(0.0, 2.25, 0.0))

func _build_path() -> void:
	var stone_material := _material(Color(0.42, 0.46, 0.41))
	var stone := CylinderMesh.new()
	stone.height = 0.18
	stone.top_radius = 0.55
	stone.bottom_radius = 0.68
	stone.radial_segments = 7
	for index: int in range(17):
		var ratio := float(index) / 16.0
		var point := Vector3(0.0, -0.22, 1.2).lerp(Vector3(20.0, -0.22, -4.0), ratio)
		point.x += sin(float(index) * 1.7) * 0.38
		point.z += cos(float(index) * 1.2) * 0.25
		var slab := MeshInstance3D.new()
		slab.mesh = stone
		slab.material_override = stone_material
		slab.position = point
		slab.scale = Vector3(1.0 + float(index % 3) * 0.12, 1.0, 0.82 + float(index % 2) * 0.2)
		slab.rotation_degrees.y = float(index * 23 % 37)
		add_child(slab)

func _add_lamp(at: Vector3) -> void:
	var light := OmniLight3D.new()
	light.position = at
	light.light_color = Color(1.0, 0.73, 0.42)
	light.light_energy = 0.55
	light.omni_range = 8.0
	add_child(light)

func _add_mesh(mesh: Mesh, material: Material, at: Vector3, scale: Vector3 = Vector3.ONE, rotation_z: float = 0.0) -> void:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.position = at
	instance.scale = scale
	instance.rotation_degrees.z = rotation_z
	add_child(instance)

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	return material
